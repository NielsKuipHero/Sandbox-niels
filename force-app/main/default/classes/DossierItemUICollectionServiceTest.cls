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
private class DossierItemUICollectionServiceTest {

    @isTest
    static void testGetMostRecentDossierItems() {
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id entityId = fflib_IDGenerator.generate(Account.SObjectType);

        Account vendor = new Account(
            Id = entityId,
            Name = 'Test Account',
            Vendor_type__c = 'Vendor'
        );

        Placement__c placement = new Placement__c(
            Id = placementId, 
            Vendor__c = vendor.Id
        );

        Dossier__c vendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Name = 'Test Dossier',
            Account__c = vendor.Id
        );

        Dossier__c placementDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Name = 'Test Dossier',
            NPlacement__c = placement.Id
        );
        
        System.Formula.recalculateFormulas(new List<SObject>{vendorDossier, placementDossier});

        Dossier_item_definition__c vendorDossierItemDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Required_for_every__c = 'Vendor'
        );

        Dossier_item_definition__c placementDossierItemDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Required_for_every__c = 'Placement'
        );

        Dossier_item_applicability__c vendorDossierItemApplicability = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = vendorDossierItemDefinition.Id,
            Dossier_item_definition__r = vendorDossierItemDefinition,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        Dossier_item_applicability__c placementDossierItemApplicability = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = placementDossierItemDefinition.Id,
            Dossier_item_definition__r = placementDossierItemDefinition,
            Applies_to__c = 'All',
            Is_active__c = true
        );
        
        Dossier_item__c placementDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Name = 'Test Dossier Item',
            Dossier__c = placementDossier.Id,
            Dossier__r = placementDossier,
            Dossier_item_applicability__c = placementDossierItemApplicability.Id,
            Dossier_item_applicability__r = placementDossierItemApplicability,
            Dossier_item_definition__c = placementDossierItemDefinition.Id,
            Dossier_item_definition__r = placementDossierItemDefinition,
            Most_recent__c = true
        );  

        Dossier_item__c vendorDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Name = 'Test Dossier Item',
            Dossier__c = vendorDossier.Id,
            Dossier__r = vendorDossier,
            Dossier_item_applicability__c = vendorDossierItemApplicability.Id,
            Dossier_item_applicability__r = vendorDossierItemApplicability,
            Dossier_item_definition__c = vendorDossierItemDefinition.Id,
            Dossier_item_definition__r = vendorDossierItemDefinition,
            Most_recent__c = true
        );
        
        DossierItemSelector dossierItemSelector = new DossierItemSelectorImplMock(
            new List<Dossier_item__c>{placementDossierItem, vendorDossierItem}
        );

        PlacementSelector placementSelector = new PlacementSelectorImplMock(
            placement
        );

        DossierItemApplicabilitySelector dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImplMock(
            new List<Dossier_item_applicability__c>{vendorDossierItemApplicability, placementDossierItemApplicability}
        );

        DossierItemEligibilityService dossierItemEligibilityService = new DossierItemEligibilityService(
            dossierItemApplicabilitySelector,
            placementSelector,
            new FormulaEvaluator(),
            DossierItemEligibilityService.EVALUATION_MODE.CREATION
        );

        PlacementDossierItemCollectionService placementDossierItemCollectionService = new PlacementDossierItemCollectionService(
            dossierItemSelector,
            dossierItemEligibilityService
        );

        DossierItemUiCollectionService dossierItemUiCollectionService = new DossierItemUiCollectionService(
            placementDossierItemCollectionService,
            dossierItemSelector,
            placementSelector
        );

        List<Dossier_item__c> dossierItems = dossierItemUiCollectionService.getMostRecentDossierItems(placement.Id);

        System.assertEquals(2, dossierItems.size());

        dossierItems = dossierItemUiCollectionService.getMostRecentDossierItems(vendor.Id);

        System.assertEquals(1, dossierItems.size());

    }
}