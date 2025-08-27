/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class DossierPhaseProgressServiceTest {
    @isTest
    static void testUpdatePhaseProgressVendorAndMarginOnlyVendor() {
        Dossier__c marginOnlyVendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier__c vendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Id definitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);

        Dossier_item_definition__c kvkMarginOnlyVendor = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.MARGIN_ONLY_VENDOR),
            Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING
        );

        Dossier_item_definition__c kvkVendor = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR),
            Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING
        );
        
        Dossier_item__c kvkMarginOnlyVendorItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = marginOnlyVendorDossier.Id,
            Dossier_item_definition__c = kvkMarginOnlyVendor.Id,
            Status__c = DossierConstants.OPEN_STATUS
        );
        
        Dossier_item__c kvkVendorItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = kvkVendor.Id,
            Status__c = DossierConstants.OPEN_STATUS
        );
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{marginOnlyVendorDossier, vendorDossier});

        DossierItemDefinitionSelector dossierItemDefinitionSelectorMock = new DossierItemDefinitionSelectorImplMock(new Map<Id, Dossier_item_definition__c>{
            kvkMarginOnlyVendor.Id => kvkMarginOnlyVendor,
            kvkVendor.Id => kvkVendor
        });
        DossierSelector dossierSelectorMock = new DossierSelectorImplMock(
            new List<Dossier__c>{marginOnlyVendorDossier, vendorDossier}, 
            new List<Dossier_item_definition__c>{kvkMarginOnlyVendor, kvkVendor}
        );
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService(dossierSelectorMock, dossierItemDefinitionSelectorMock);
        DossierPhaseProgressService.ContextRecords contextRecords = phaseProgressService.getContextRecords(new List<Dossier_item__c>{kvkMarginOnlyVendorItem, kvkVendorItem});

        System.assertEquals(2, contextRecords.dossiers.size(), 'Should have 2 dossiers');
        System.assertEquals(2, contextRecords.dossierItemDefinitions.size(), 'Should have 2 dossier item definitions');

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasForAdd(
            new Map<Id, Dossier_item__c>{kvkMarginOnlyVendorItem.Id => kvkMarginOnlyVendorItem, kvkVendorItem.Id => kvkVendorItem}, 
            contextRecords);

        System.assertEquals(1, deltas.get(marginOnlyVendorDossier.Account__c).get(kvkMarginOnlyVendor.Required_for_every__c).get(kvkMarginOnlyVendor.Prerequisite_for__c).get('Open'));
        System.assertEquals(1, deltas.get(vendorDossier.Account__c).get(kvkVendor.Required_for_every__c).get(kvkVendor.Prerequisite_for__c).get('Open'));
    }

    @isTest
    static void testGetContextRecords() {
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        
        Dossier__c dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        System.Formula.recalculateFormulas(new List<Dossier__c>{dossier});

        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Id = dossierItemDefinitionId,
            Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING,
            Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR)
        );

        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossier.Id,
            Dossier_item_definition__c = dossierItemDefinition.Id
        );
        
        DossierItemDefinitionSelector dossierItemDefinitionSelectorMock = new DossierItemDefinitionSelectorImplMock(new Map<Id, Dossier_item_definition__c>{dossierItemDefinition.Id => dossierItemDefinition});
        DossierSelector dossierSelectorMock = new DossierSelectorImplMock(new List<Dossier__c>{dossier}, new List<Dossier_item_definition__c>{dossierItemDefinition});
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService(dossierSelectorMock, dossierItemDefinitionSelectorMock);

        DossierPhaseProgressService.ContextRecords contextRecords = phaseProgressService.getContextRecords(new List<Dossier_item__c>{dossierItem});

        System.assertEquals(1, contextRecords.dossiers.size());
        System.assertEquals(dossier.Id, contextRecords.dossiers.get(dossier.Id).Id);
        System.assertEquals(1, contextRecords.dossierItemDefinitions.size());
        System.assertEquals(dossierItemDefinition.Id, contextRecords.dossierItemDefinitions.get(dossierItemDefinition.Id).Id);
    }

    @isTest
    static void testUpdateDeltasStatusChangeSimple() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id placementDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);

        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.PLACEMENT);

        Dossier_item__c oldItemVendor = new Dossier_item__c();
        oldItemVendor.Id = dossierItemId1;
        oldItemVendor.Status__c = DossierConstants.SUBMITTED_STATUS;
        oldItemVendor.Dossier__c = vendorDossierId;
        oldItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        oldItemVendor.Most_recent__c = true;

        Dossier_item__c newItemVendor = new Dossier_item__c();
        newItemVendor.Id = dossierItemId1;
        newItemVendor.Status__c = DossierConstants.OPEN_STATUS;
        newItemVendor.Dossier__c = vendorDossierId;
        newItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        newItemVendor.Most_recent__c = true;

        Dossier_item__c oldItemPlacement = new Dossier_item__c();
        oldItemPlacement.Id = dossierItemId2;
        oldItemPlacement.Status__c = DossierConstants.OPEN_STATUS;
        oldItemPlacement.Dossier__c = placementDossierId;
        oldItemPlacement.Dossier_item_definition__c = dossierItemDefinitionId2;
        oldItemPlacement.Most_recent__c = true;

        Dossier_item__c newItemPlacement = new Dossier_item__c();
        newItemPlacement.Id = dossierItemId2;
        newItemPlacement.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemPlacement.Dossier__c = placementDossierId;
        newItemPlacement.Dossier_item_definition__c = dossierItemDefinitionId2;
        newItemPlacement.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;

        Dossier__c placementDossier = new Dossier__c();
        placementDossier.Id = placementDossierId;
        placementDossier.NPlacement__c = placementId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier, placementDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier, placementDossierId => placementDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId1 => oldItemVendor, dossierItemId2 => oldItemPlacement}, 
            new Map<Id, Dossier_item__c>{dossierItemId1 => newItemVendor, dossierItemId2 => newItemPlacement}, 
            contextRecords);

        System.assertEquals(1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Open'), 'Open delta should be updated');
        System.assertEquals(-1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Submitted'), 'Submitted delta should be updated');
        
        System.assertEquals(-1, deltas.get(placementId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Open'), 'Open delta should be updated');
        System.assertEquals(1, deltas.get(placementId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Submitted'), 'Submitted delta should be updated');
    }

    @isTest
    static void testUpdateDeltasStatusChangeSameEntityAndPhaseCancelOut() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item__c oldItemVendor = new Dossier_item__c();
        oldItemVendor.Id = dossierItemId1;
        oldItemVendor.Status__c = DossierConstants.SUBMITTED_STATUS;
        oldItemVendor.Dossier__c = vendorDossierId;
        oldItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        oldItemVendor.Most_recent__c = true;

        Dossier_item__c newItemVendor = new Dossier_item__c();
        newItemVendor.Id = dossierItemId1;
        newItemVendor.Status__c = DossierConstants.OPEN_STATUS;
        newItemVendor.Dossier__c = vendorDossierId;
        newItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        newItemVendor.Most_recent__c = true;

        Dossier_item__c oldItemVendor2 = new Dossier_item__c();
        oldItemVendor2.Id = dossierItemId2;
        oldItemVendor2.Status__c = DossierConstants.OPEN_STATUS;
        oldItemVendor2.Dossier__c = vendorDossierId;
        oldItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        oldItemVendor2.Most_recent__c = true;

        Dossier_item__c newItemVendor2 = new Dossier_item__c();
        newItemVendor2.Id = dossierItemId2;
        newItemVendor2.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemVendor2.Dossier__c = vendorDossierId;
        newItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        newItemVendor2.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId1 => oldItemVendor, dossierItemId2 => oldItemVendor2}, 
            new Map<Id, Dossier_item__c>{dossierItemId1 => newItemVendor, dossierItemId2 => newItemVendor2}, 
            contextRecords);

        System.assertEquals(0, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Open'));
        System.assertEquals(0, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Submitted'));
    }

    @isTest
    static void testUpdateDeltasStatusChangeSameEntityAndPhaseAdd() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item__c oldItemVendor = new Dossier_item__c();
        oldItemVendor.Id = dossierItemId1;
        oldItemVendor.Status__c = DossierConstants.OPEN_STATUS;
        oldItemVendor.Dossier__c = vendorDossierId;
        oldItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        oldItemVendor.Most_recent__c = true;

        Dossier_item__c newItemVendor = new Dossier_item__c();
        newItemVendor.Id = dossierItemId1;
        newItemVendor.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemVendor.Dossier__c = vendorDossierId;
        newItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        newItemVendor.Most_recent__c = true;

        Dossier_item__c oldItemVendor2 = new Dossier_item__c();
        oldItemVendor2.Id = dossierItemId2;
        oldItemVendor2.Status__c = DossierConstants.OPEN_STATUS;
        oldItemVendor2.Dossier__c = vendorDossierId;
        oldItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        oldItemVendor2.Most_recent__c = true;

        Dossier_item__c newItemVendor2 = new Dossier_item__c();
        newItemVendor2.Id = dossierItemId2;
        newItemVendor2.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemVendor2.Dossier__c = vendorDossierId;
        newItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        newItemVendor2.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId1 => oldItemVendor, dossierItemId2 => oldItemVendor2}, 
            new Map<Id, Dossier_item__c>{dossierItemId1 => newItemVendor, dossierItemId2 => newItemVendor2}, 
            contextRecords);

        System.assertEquals(2, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Submitted'));
        System.assertEquals(-2, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Open'));
    }

    @isTest
    static void testUpdateDeltasStatusChangeSameEntityDifferentPhases() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.INVOICING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item__c oldItemVendor = new Dossier_item__c();
        oldItemVendor.Id = dossierItemId1;
        oldItemVendor.Status__c = DossierConstants.OPEN_STATUS;
        oldItemVendor.Dossier__c = vendorDossierId;
        oldItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        oldItemVendor.Most_recent__c = true;

        Dossier_item__c newItemVendor = new Dossier_item__c();
        newItemVendor.Id = dossierItemId1;
        newItemVendor.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemVendor.Dossier__c = vendorDossierId;
        newItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        newItemVendor.Most_recent__c = true;

        Dossier_item__c oldItemVendor2 = new Dossier_item__c();
        oldItemVendor2.Id = dossierItemId2;
        oldItemVendor2.Status__c = DossierConstants.OPEN_STATUS;
        oldItemVendor2.Dossier__c = vendorDossierId;
        oldItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        oldItemVendor2.Most_recent__c = true;

        Dossier_item__c newItemVendor2 = new Dossier_item__c();
        newItemVendor2.Id = dossierItemId2;
        newItemVendor2.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemVendor2.Dossier__c = vendorDossierId;
        newItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        newItemVendor2.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId1 => oldItemVendor, dossierItemId2 => oldItemVendor2}, 
            new Map<Id, Dossier_item__c>{dossierItemId1 => newItemVendor, dossierItemId2 => newItemVendor2}, 
            contextRecords);

        System.assertEquals(-1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Open'));
        System.assertEquals(1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Submitted'));

        System.assertEquals(-1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Open'));
        System.assertEquals(1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Submitted'));
    }

    @isTest
    static void testGetDeltasForAdd() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();
        
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        
        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);
        
        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.INVOICING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);
        
        Dossier_item__c newItemVendor = new Dossier_item__c();
        newItemVendor.Id = dossierItemId1;
        newItemVendor.Status__c = DossierConstants.OPEN_STATUS;
        newItemVendor.Dossier__c = vendorDossierId;
        newItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        
        Dossier_item__c newItemVendor2 = new Dossier_item__c();
        newItemVendor2.Id = dossierItemId2;
        newItemVendor2.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItemVendor2.Dossier__c = vendorDossierId;
        newItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        
        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});
        
        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});
        
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasForAdd(
            new Map<Id, Dossier_item__c>{dossierItemId1 => newItemVendor, dossierItemId2 => newItemVendor2}, 
            contextRecords);
        
        System.assertEquals(1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Open'));
        System.assertEquals(1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Total'));
        
        System.assertEquals(1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Submitted'));
        System.assertEquals(1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Total'));
    }
    
    @isTest
    static void testGetDeltasForRemove() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();
        
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        
        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);
        
        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.INVOICING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);
        
        Dossier_item__c oldItemVendor = new Dossier_item__c();
        oldItemVendor.Id = dossierItemId1;
        oldItemVendor.Status__c = DossierConstants.APPROVED_STATUS;
        oldItemVendor.Dossier__c = vendorDossierId;
        oldItemVendor.Dossier_item_definition__c = dossierItemDefinitionId1;
        
        Dossier_item__c oldItemVendor2 = new Dossier_item__c();
        oldItemVendor2.Id = dossierItemId2;
        oldItemVendor2.Status__c = DossierConstants.SUBMITTED_STATUS;
        oldItemVendor2.Dossier__c = vendorDossierId;
        oldItemVendor2.Dossier_item_definition__c = dossierItemDefinitionId2;
        
        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});
        
        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});
        
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasForRemove(
            new Map<Id, Dossier_item__c>{dossierItemId1 => oldItemVendor, dossierItemId2 => oldItemVendor2}, 
            contextRecords);
                
        System.assertEquals(-1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Approved'));
        System.assertEquals(-1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Total'));
        
        System.assertEquals(-1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Submitted'));
        System.assertEquals(-1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Total'));
    }

    @isTest
    static void testUpdatePhaseInfoCounts() {
        Dossier_phase_info__c phaseInfo = new Dossier_phase_info__c();
        phaseInfo.Completed_items_contracting__c = 2;
        phaseInfo.Open_items_contracting__c = 3;
        phaseInfo.Submitted_items_contracting__c = 1;
        phaseInfo.Total_items_contracting__c = 6;
        
        phaseInfo.Completed_items_invoicing__c = 1;
        phaseInfo.Open_items_invoicing__c = 2;
        phaseInfo.Submitted_items_invoicing__c = 1;
        phaseInfo.Total_items_invoicing__c = 4;
        
        phaseInfo.Completed_items_other__c = 0;
        phaseInfo.Open_items_other__c = 1;
        phaseInfo.Submitted_items_other__c = 0;
        phaseInfo.Total_items_other__c = 1;
        
        Map<String, Map<String, Decimal>> statusDeltaByPhase = new Map<String, Map<String, Decimal>>();
        
        Map<String, Decimal> contractingDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => -1,
            'Submitted' => 0,
            'Total' => 0
        };
        statusDeltaByPhase.put('Contracting', contractingDeltas);
        
        Map<String, Decimal> invoicingDeltas = new Map<String, Decimal>{
            'Completed' => 0,
            'Open' => 1,
            'Submitted' => -1,
            'Total' => 0
        };
        statusDeltaByPhase.put('Invoicing', invoicingDeltas);
        
        Map<String, Decimal> otherDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => 0,
            'Submitted' => 1,
            'Total' => 2
        };
        statusDeltaByPhase.put('Other', otherDeltas);
        
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();
        Test.startTest();
        phaseProgressService.updatePhaseInfoCounts(phaseInfo, statusDeltaByPhase);
        Test.stopTest();
        
        System.assertEquals(3, phaseInfo.Completed_items_contracting__c, 'Completed items in contracting should be updated correctly');
        System.assertEquals(2, phaseInfo.Open_items_contracting__c, 'Open items in contracting should be updated correctly');
        System.assertEquals(1, phaseInfo.Submitted_items_contracting__c, 'Submitted items in contracting should remain unchanged');
        System.assertEquals(6, phaseInfo.Total_items_contracting__c, 'Total items in contracting should remain unchanged');
        
        System.assertEquals(1, phaseInfo.Completed_items_invoicing__c, 'Completed items in invoicing should remain unchanged');
        System.assertEquals(3, phaseInfo.Open_items_invoicing__c, 'Open items in invoicing should be updated correctly');
        System.assertEquals(0, phaseInfo.Submitted_items_invoicing__c, 'Submitted items in invoicing should be updated correctly');
        System.assertEquals(4, phaseInfo.Total_items_invoicing__c, 'Total items in invoicing should remain unchanged');
        
        System.assertEquals(1, phaseInfo.Completed_items_other__c, 'Completed items in other should be updated correctly');
        System.assertEquals(1, phaseInfo.Open_items_other__c, 'Open items in other should remain unchanged');
        System.assertEquals(1, phaseInfo.Submitted_items_other__c, 'Submitted items in other should be updated correctly');
        System.assertEquals(3, phaseInfo.Total_items_other__c, 'Total items in other should be updated correctly');
    }
    
    @isTest
    static void testGetUpdatedPhaseInfos() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();
        
        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id customerDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        Id customerId = fflib_IDGenerator.generate(Account.SObjectType);
        
        Dossier_phase_info__c vendorPhaseInfo = new Dossier_phase_info__c(
            Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType),
            Completed_items_contracting__c = 1,
            Open_items_contracting__c = 2,
            Total_items_contracting__c = 3
        );
        
        Dossier_phase_info__c customerPhaseInfo = new Dossier_phase_info__c(
            Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType),
            Completed_items_invoicing__c = 2,
            Open_items_invoicing__c = 1,
            Total_items_invoicing__c = 3
        );
        
        Dossier__c vendorDossier = new Dossier__c(
            Id = vendorDossierId,
            Account__c = vendorId,
            Dossier_phase_info_vendor__r = vendorPhaseInfo,
            Dossier_phase_info_customer__r = customerPhaseInfo
        );

        Dossier__c customerDossier = new Dossier__c(
            Id = customerDossierId,
            Account__c = customerId,
            Dossier_phase_info_customer__r = customerPhaseInfo
        );

        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier, customerDossier});
        
        Map<Id, Dossier__c> dossiersByRelatedEntityId = new Map<Id, Dossier__c>{
            vendorId => vendorDossier,
            customerId => customerDossier
        };

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = new Map<Id, Map<String, Map<String, Map<String, Decimal>>>>();
        
        Map<String, Map<String, Map<String, Decimal>>> vendorTypeDeltas = new Map<String, Map<String, Map<String, Decimal>>>();
        Map<String, Map<String, Decimal>> vendorPhaseDeltas = new Map<String, Map<String, Decimal>>();
        Map<String, Decimal> vendorContractingDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => -1,
            'Total' => 0
        };
        vendorPhaseDeltas.put('Contracting', vendorContractingDeltas);
        vendorTypeDeltas.put('Vendor', vendorPhaseDeltas);
        deltas.put(vendorId, vendorTypeDeltas);
        
        Map<String, Map<String, Map<String, Decimal>>> customerTypeDeltas = new Map<String, Map<String, Map<String, Decimal>>>();
        Map<String, Map<String, Decimal>> customerPhaseDeltas = new Map<String, Map<String, Decimal>>();
        Map<String, Decimal> customerInvoicingDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => 0,
            'Total' => 1
        };
        customerPhaseDeltas.put('Invoicing', customerInvoicingDeltas);
        customerTypeDeltas.put('Customer', customerPhaseDeltas);
        deltas.put(customerId, customerTypeDeltas);
        
        Test.startTest();
        List<Dossier_phase_info__c> updatedPhaseInfos = phaseProgressService.getUpdatedPhaseInfos(dossiersByRelatedEntityId, deltas);
        Test.stopTest();
        
        System.assertEquals(2, updatedPhaseInfos.size(), 'Should return two updated phase info records');
        
        Dossier_phase_info__c updatedVendorPhaseInfo = null;
        Dossier_phase_info__c updatedCustomerPhaseInfo = null;
        
        for (Dossier_phase_info__c info : updatedPhaseInfos) {
            if (info.Id == vendorPhaseInfo.Id) {
                updatedVendorPhaseInfo = info;
            } else if (info.Id == customerPhaseInfo.Id) {
                updatedCustomerPhaseInfo = info;
            }
        }
        
        System.assertNotEquals(null, updatedVendorPhaseInfo, 'Vendor phase info should be in the results');
        System.assertEquals(2, updatedVendorPhaseInfo.Completed_items_contracting__c, 'Vendor completed items should be updated');
        System.assertEquals(1, updatedVendorPhaseInfo.Open_items_contracting__c, 'Vendor open items should be updated');
        System.assertEquals(3, updatedVendorPhaseInfo.Total_items_contracting__c, 'Vendor total items should remain unchanged');
        
        System.assertNotEquals(null, updatedCustomerPhaseInfo, 'Customer phase info should be in the results');
        System.assertEquals(3, updatedCustomerPhaseInfo.Completed_items_invoicing__c, 'Customer completed items should be updated');
        System.assertEquals(1, updatedCustomerPhaseInfo.Open_items_invoicing__c, 'Customer open items should remain unchanged');
        System.assertEquals(4, updatedCustomerPhaseInfo.Total_items_invoicing__c, 'Customer total items should be updated');
    }

    @isTest
    static void testGetUpdatedPhaseInfos2() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id customerDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id vendorPhaseInfoId = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType);
        Id customerPhaseInfoId = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        Id customerId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_phase_info__c vendorPhaseInfo = new Dossier_phase_info__c();
        vendorPhaseInfo.Id = vendorPhaseInfoId;
        vendorPhaseInfo.Completed_items_contracting__c = 1;
        vendorPhaseInfo.Open_items_contracting__c = 2;
        vendorPhaseInfo.Total_items_contracting__c = 3;

        Dossier_phase_info__c customerPhaseInfo = new Dossier_phase_info__c();
        customerPhaseInfo.Id = customerPhaseInfoId;
        customerPhaseInfo.Completed_items_invoicing__c = 2;
        customerPhaseInfo.Open_items_invoicing__c = 1;
        customerPhaseInfo.Total_items_invoicing__c = 3;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        vendorDossier.Dossier_phase_info_vendor__r = vendorPhaseInfo;

        Dossier__c customerDossier = new Dossier__c();
        customerDossier.Id = customerDossierId;
        customerDossier.Account__c = customerId;
        customerDossier.Dossier_phase_info_customer__r = customerPhaseInfo;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier, customerDossier});
        
        Map<Id, Dossier__c> dossiersByRelatedEntityId = new Map<Id, Dossier__c>{
            vendorId => vendorDossier,
            customerId => customerDossier
        };

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = new Map<Id, Map<String, Map<String, Map<String, Decimal>>>>();

        Map<String, Map<String, Map<String, Decimal>>> vendorTypeDeltas = new Map<String, Map<String, Map<String, Decimal>>>();
        Map<String, Map<String, Decimal>> vendorPhaseDeltas = new Map<String, Map<String, Decimal>>();
        Map<String, Decimal> vendorContractingDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => -1,
            'Total' => 0
        };
        vendorPhaseDeltas.put('Contracting', vendorContractingDeltas);
        vendorTypeDeltas.put('Vendor', vendorPhaseDeltas);
        deltas.put(vendorId, vendorTypeDeltas);

        // Customer deltas
        Map<String, Map<String, Map<String, Decimal>>> customerTypeDeltas = new Map<String, Map<String, Map<String, Decimal>>>();
        Map<String, Map<String, Decimal>> customerPhaseDeltas = new Map<String, Map<String, Decimal>>();
        Map<String, Decimal> customerInvoicingDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => 0,
            'Total' => 1
        };
        customerPhaseDeltas.put('Invoicing', customerInvoicingDeltas);
        customerTypeDeltas.put('Customer', customerPhaseDeltas);
        deltas.put(customerId, customerTypeDeltas);

        Test.startTest();
        List<Dossier_phase_info__c> updatedPhaseInfos = phaseProgressService.getUpdatedPhaseInfos(dossiersByRelatedEntityId, deltas);
        Test.stopTest();

        System.assertEquals(2, updatedPhaseInfos.size(), 'Should return two updated phase info records');

        Dossier_phase_info__c updatedVendorPhaseInfo = null;
        Dossier_phase_info__c updatedCustomerPhaseInfo = null;

        for (Dossier_phase_info__c info : updatedPhaseInfos) {
            if (info.Id == vendorPhaseInfo.Id) {
                updatedVendorPhaseInfo = info;
            } else if (info.Id == customerPhaseInfo.Id) {
                updatedCustomerPhaseInfo = info;
            }
        }

        System.assertNotEquals(null, updatedVendorPhaseInfo, 'Vendor phase info should be in the results');
        System.assertEquals(2, updatedVendorPhaseInfo.Completed_items_contracting__c, 'Vendor completed items should be updated');
        System.assertEquals(1, updatedVendorPhaseInfo.Open_items_contracting__c, 'Vendor open items should be updated');
        System.assertEquals(3, updatedVendorPhaseInfo.Total_items_contracting__c, 'Vendor total items should remain unchanged');

        System.assertNotEquals(null, updatedCustomerPhaseInfo, 'Customer phase info should be in the results');
        System.assertEquals(3, updatedCustomerPhaseInfo.Completed_items_invoicing__c, 'Customer completed items should be updated');
        System.assertEquals(1, updatedCustomerPhaseInfo.Open_items_invoicing__c, 'Customer open items should remain unchanged');
        System.assertEquals(4, updatedCustomerPhaseInfo.Total_items_invoicing__c, 'Customer total items should be updated');
    }

    @isTest
    static void testIsAdd() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Status__c = 'Submitted';
        newItem.Most_recent__c = true;

        Dossier_item__c oldItem = null;

        System.assertEquals(true, phaseProgressService.isAdd(oldItem, newItem), 'Expected true when old item is added');
    }

    @isTest 
    static void testIsRemove() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Dossier_item__c newItem = null;

        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Status__c = 'Open';
        oldItem.Most_recent__c = true;

        System.assertEquals(true, phaseProgressService.isRemove(oldItem, newItem), 'Expected true when new item is removed');
    }
    
    @isTest
    static void testUpdateStatusDeltas() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Map<String, Decimal> phaseDeltas = new Map<String, Decimal>{
            'Completed' => 1,
            'Open' => 2,
            'Submitted' => 3,
            'Total' => 6
        };

        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = 'Submitted';
        newItem.Most_recent__c = true;

        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = 'Open';
        oldItem.Most_recent__c = true;

        phaseProgressService.updateStatusDeltas(phaseDeltas, oldItem, newItem); // add submitted, remove open
        
        System.assertEquals(4, phaseDeltas.get('Submitted'), 'Submitted delta should be updated');
        System.assertEquals(1, phaseDeltas.get('Open'), 'Open delta should remain unchanged');
        System.assertEquals(6, phaseDeltas.get('Total'), 'Total delta should remain unchanged');

        Dossier_item__c oldItem2 = new Dossier_item__c();
        oldItem2.Id = dossierItemId;
        oldItem2.Status__c = 'Open';
        oldItem2.Most_recent__c = true;

        Dossier_item__c newItem2 = new Dossier_item__c();
        newItem2.Id = dossierItemId;
        newItem2.Status__c = 'Open';
        newItem2.Most_recent__c = false;

        phaseProgressService.updateStatusDeltas(phaseDeltas, oldItem2, newItem2); // remove open

        System.assertEquals(4, phaseDeltas.get('Submitted'), 'Submitted delta should be updated');
        System.assertEquals(0, phaseDeltas.get('Open'), 'Open delta should remain unchanged');
        System.assertEquals(5, phaseDeltas.get('Total'), 'Total delta should remain unchanged');

        Dossier_item__c oldItem3 = new Dossier_item__c();
        oldItem3.Id = dossierItemId;
        oldItem3.Status__c = 'Submitted';
        oldItem3.Most_recent__c = false;

        Dossier_item__c newItem3 = new Dossier_item__c();
        newItem3.Id = dossierItemId;
        newItem3.Status__c = 'Submitted';
        newItem3.Most_recent__c = true;

        phaseProgressService.updateStatusDeltas(phaseDeltas, oldItem3, newItem3); // add submitted

        System.assertEquals(5, phaseDeltas.get('Submitted'), 'Submitted delta should be updated');
        System.assertEquals(0, phaseDeltas.get('Open'), 'Open delta should remain unchanged');
        System.assertEquals(6, phaseDeltas.get('Total'), 'Total delta should remain unchanged');
    }

    @isTest
    static void testDeactivationTreatedAsRemoval() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Active status (Open)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.OPEN_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Inactive status (Cancelled)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.CANCELLED_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as removal: -1 from Open, no addition to Cancelled (inactive)
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Open'), 
            'Deactivation should remove 1 from Open count');
        System.assertEquals(null, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Cancelled'), 
            'Cancelled status should not be tracked in deltas');
    }

    @isTest
    static void testActivationTreatedAsAddition() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Inactive status (Cancelled)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.CANCELLED_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Active status (Open)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.OPEN_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as addition: +1 to Open, no removal from Cancelled (inactive)
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Open'), 
            'Activation should add 1 to Open count');
        System.assertEquals(null, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Cancelled'), 
            'Cancelled status should not be tracked in deltas');
    }

    @isTest
    static void testActiveToActiveStatusChange() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Active status (Open)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.OPEN_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Different active status (Submitted)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as status change: -1 from Open, +1 to Submitted
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Open'), 
            'Active to active change should remove 1 from Open count');
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Submitted'), 
            'Active to active change should add 1 to Submitted count');
    }

    @isTest
    static void testInactiveToInactiveStatusChange() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Inactive status (Cancelled)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.CANCELLED_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Different inactive status (Not Applicable)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.NON_APPLICABLE_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should have no impact: no deltas for inactive statuses
        System.assertEquals(null, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Cancelled'), 
            'Cancelled status should not be tracked in deltas');
        System.assertEquals(null, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Not Applicable'), 
            'Not Applicable status should not be tracked in deltas');
    }

    @isTest
    static void testMixedActivationDeactivationScenarios() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId1 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id dossierItemId2 = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition1 = new Dossier_item_definition__c();
        definition1.Id = dossierItemDefinitionId1;
        definition1.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition1.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        Dossier_item_definition__c definition2 = new Dossier_item_definition__c();
        definition2.Id = dossierItemDefinitionId2;
        definition2.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition2.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Item 1: Active to Inactive (deactivation)
        Dossier_item__c oldItem1 = new Dossier_item__c();
        oldItem1.Id = dossierItemId1;
        oldItem1.Status__c = DossierConstants.SUBMITTED_STATUS;
        oldItem1.Dossier__c = vendorDossierId;
        oldItem1.Dossier_item_definition__c = dossierItemDefinitionId1;
        oldItem1.Most_recent__c = true;

        Dossier_item__c newItem1 = new Dossier_item__c();
        newItem1.Id = dossierItemId1;
        newItem1.Status__c = DossierConstants.CANCELLED_STATUS;
        newItem1.Dossier__c = vendorDossierId;
        newItem1.Dossier_item_definition__c = dossierItemDefinitionId1;
        newItem1.Most_recent__c = true;

        // Item 2: Inactive to Active (activation)
        Dossier_item__c oldItem2 = new Dossier_item__c();
        oldItem2.Id = dossierItemId2;
        oldItem2.Status__c = DossierConstants.NON_APPLICABLE_STATUS;
        oldItem2.Dossier__c = vendorDossierId;
        oldItem2.Dossier_item_definition__c = dossierItemDefinitionId2;
        oldItem2.Most_recent__c = true;

        Dossier_item__c newItem2 = new Dossier_item__c();
        newItem2.Id = dossierItemId2;
        newItem2.Status__c = DossierConstants.OPEN_STATUS;
        newItem2.Dossier__c = vendorDossierId;
        newItem2.Dossier_item_definition__c = dossierItemDefinitionId2;
        newItem2.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId1 => definition1, dossierItemDefinitionId2 => definition2});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId1 => oldItem1, dossierItemId2 => oldItem2}, 
            new Map<Id, Dossier_item__c>{dossierItemId1 => newItem1, dossierItemId2 => newItem2}, 
            contextRecords);

        // Deactivation: -1 from Submitted
        System.assertEquals(-1, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Submitted'), 
            'Deactivation should remove 1 from Submitted count');
        
        // Activation: +1 to Open
        System.assertEquals(1, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Open'), 
            'Activation should add 1 to Open count');
        
        // No deltas for inactive statuses
        System.assertEquals(null, deltas.get(vendorId).get(definition1.Required_for_every__c).get(definition1.Prerequisite_for__c).get('Cancelled'), 
            'Cancelled status should not be tracked in deltas');
        System.assertEquals(null, deltas.get(vendorId).get(definition2.Required_for_every__c).get(definition2.Prerequisite_for__c).get('Not Applicable'), 
            'Not Applicable status should not be tracked in deltas');
    }

    // ========== PENDING SPECIFICATION STATUS TESTS ==========

    @isTest
    static void testPendingSpecificationStatusChange() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Open status
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.OPEN_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Pending specification status
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as status change: -1 from Open, +1 to Pending specification
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Open'), 
            'Open to Pending specification should remove 1 from Open count');
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get(DossierConstants.PENDING_SPECIFICATION_STATUS), 
            'Open to Pending specification should add 1 to Pending specification count');
    }

    @isTest
    static void testPendingSpecificationToSubmittedStatusChange() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Pending specification status
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Submitted status
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.SUBMITTED_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as status change: -1 from Pending specification, +1 to Submitted
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get(DossierConstants.PENDING_SPECIFICATION_STATUS), 
            'Pending specification to Submitted should remove 1 from Pending specification count');
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Submitted'), 
            'Pending specification to Submitted should add 1 to Submitted count');
    }

    @isTest
    static void testPendingSpecificationActivation() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Inactive status (Cancelled)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.CANCELLED_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Pending specification status (active)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as activation: +1 to Pending specification, no removal from Cancelled (inactive)
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get(DossierConstants.PENDING_SPECIFICATION_STATUS), 
            'Activation to Pending specification should add 1 to Pending specification count');
        System.assertEquals(null, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Cancelled'), 
            'Cancelled status should not be tracked in deltas');
    }

    @isTest
    static void testPendingSpecificationDeactivation() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Pending specification status (active)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        // New item: Inactive status (Cancelled)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.CANCELLED_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasStatusChange(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should be treated as deactivation: -1 from Pending specification, no addition to Cancelled (inactive)
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get(DossierConstants.PENDING_SPECIFICATION_STATUS), 
            'Deactivation from Pending specification should remove 1 from Pending specification count');
        System.assertEquals(null, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Cancelled'), 
            'Cancelled status should not be tracked in deltas');
    }

    @isTest
    static void testPendingSpecificationInAddScenario() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // New item: Pending specification status (add scenario)
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Id = dossierItemId;
        newItem.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        newItem.Dossier__c = vendorDossierId;
        newItem.Dossier_item_definition__c = dossierItemDefinitionId;
        newItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasForAdd(
            new Map<Id, Dossier_item__c>{dossierItemId => newItem}, 
            contextRecords);

        // Should add 1 to Pending specification and Total
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get(DossierConstants.PENDING_SPECIFICATION_STATUS), 
            'Adding Pending specification item should add 1 to Pending specification count');
        System.assertEquals(1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Total'), 
            'Adding Pending specification item should add 1 to Total count');
    }

    @isTest
    static void testPendingSpecificationInRemoveScenario() {
        DossierPhaseProgressService phaseProgressService = new DossierPhaseProgressService();

        Id vendorDossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier_item_definition__c definition = new Dossier_item_definition__c();
        definition.Id = dossierItemDefinitionId;
        definition.Prerequisite_for__c = DossierConstants.CONTRACTING_PHASE_STRING;
        definition.Required_for_every__c = DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR);

        // Old item: Pending specification status (remove scenario)
        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Id = dossierItemId;
        oldItem.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        oldItem.Dossier__c = vendorDossierId;
        oldItem.Dossier_item_definition__c = dossierItemDefinitionId;
        oldItem.Most_recent__c = true;

        Dossier__c vendorDossier = new Dossier__c();
        vendorDossier.Id = vendorDossierId;
        vendorDossier.Account__c = vendorId;
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{vendorDossier});

        DossierPhaseProgressService.ContextRecords contextRecords = new DossierPhaseProgressService.ContextRecords(
            new Map<Id, Dossier__c>{vendorDossierId => vendorDossier}, 
            new Map<Id, Dossier_item_definition__c>{dossierItemDefinitionId => definition});

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = phaseProgressService.getDeltasForRemove(
            new Map<Id, Dossier_item__c>{dossierItemId => oldItem}, 
            contextRecords);

        // Should remove 1 from Pending specification and Total
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get(DossierConstants.PENDING_SPECIFICATION_STATUS), 
            'Removing Pending specification item should remove 1 from Pending specification count');
        System.assertEquals(-1, deltas.get(vendorId).get(definition.Required_for_every__c).get(definition.Prerequisite_for__c).get('Total'), 
            'Removing Pending specification item should remove 1 from Total count');
    }
}