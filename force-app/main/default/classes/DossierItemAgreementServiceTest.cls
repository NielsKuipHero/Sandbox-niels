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
private class DossierItemAgreementServiceTest {
    @isTest
    static void testCreateNewVersionOfDossierItem() {
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract'),
            Agreement__c = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = fflib_IDGenerator.generate(Placement__c.SObjectType))
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = dossierItem.Dossier__r.NPlacement__c,
            Type__c = 'Purchase agreement'
        );

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        dossierItemAgreementService.setAgreementLookup(new Map<Id, Map<AgreementConstants.AgreementType, Id>>{
            dossierItem.Dossier__r.NPlacement__c => new Map<AgreementConstants.AgreementType, Id>{
                AgreementConstants.AgreementType.PURCHASE => agreement.Id
            }
        });

        System.assertEquals(1, dossierItemSelector.dmlTracker.recordsInserted);
        System.assertEquals(agreement.Id, dossierItemSelector.insertedDossierItems[0].Agreement__c);
    }

    @isTest
    static void testSetAgreementLookupOnExistingDossierItem() {
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract')
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = dossierItem.Dossier__r.NPlacement__c,
            Type__c = 'Purchase agreement'
        );

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        dossierItemAgreementService.setAgreementLookup(new Map<Id, Map<AgreementConstants.AgreementType, Id>>{
            dossierItem.Dossier__r.NPlacement__c => new Map<AgreementConstants.AgreementType, Id>{
                AgreementConstants.AgreementType.PURCHASE => agreement.Id
            }
        });

        System.assertEquals(1, dossierItemSelector.dmlTracker.recordsUpdated);
        System.assertEquals(agreement.Id, dossierItem.Agreement__c);
    }
    
    @isTest
    static void testGetDossierItemByAgreementTypeByPlacementId() {
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);

        Dossier_item__c purchaseAgreementDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = placementId),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract')
        );

        Dossier_item__c salesAgreementDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = placementId),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Verkoopcontract')
        );

        Dossier_item__c marginOnlyDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Margin only')
        );

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{purchaseAgreementDossierItem, salesAgreementDossierItem, marginOnlyDossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        Map<Id, Map<AgreementConstants.AgreementType, Dossier_item__c>> dossierItemByAgreementTypeByPlacementId = 
            dossierItemAgreementService.getDossierItemByAgreementTypeByPlacementId(new Set<Id>{placementId});
        
        System.assertEquals(1, dossierItemByAgreementTypeByPlacementId.size());
        System.assertEquals(
            purchaseAgreementDossierItem.Id, 
            dossierItemByAgreementTypeByPlacementId.get(placementId).get(AgreementConstants.AgreementType.PURCHASE).Id);
        System.assertEquals(
            salesAgreementDossierItem.Id, 
            dossierItemByAgreementTypeByPlacementId.get(placementId).get(AgreementConstants.AgreementType.SALES).Id);
    }

    @isTest
    static void testGetDossierItemsWithAgreementsSet() {
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        
        Dossier_item__c purchaseAgreementDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = placementId),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract'),
            Agreement__c = null // No agreement set initially
        );

        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{purchaseAgreementDossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementId = 
            new Map<Id, Map<AgreementConstants.AgreementType, Id>>();
        agreementIdByAgreementTypeByPlacementId.put(
            placementId, 
            new Map<AgreementConstants.AgreementType, Id>{
                AgreementConstants.AgreementType.PURCHASE => agreementId
            });

        List<Dossier_item__c> processedDossierItems = dossierItemAgreementService.getDossierItemsWithAgreementsSet(agreementIdByAgreementTypeByPlacementId);
        System.assertEquals(1, processedDossierItems.size());
        System.assertEquals(agreementId, processedDossierItems[0].Agreement__c);
    }

    @isTest
    static void testProcessDossierItemForAgreement_WithExistingAgreement() {
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id existingAgreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        Id newAgreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = placementId),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract'),
            Agreement__c = existingAgreementId // Already has an agreement
        );

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        // Test that when Agreement__c is already set, it returns a cloned item (no Id)
        Dossier_item__c processedItem = dossierItemAgreementService.processDossierItemForAgreement(dossierItem, newAgreementId);
        System.assertEquals(newAgreementId, processedItem.Agreement__c);
        System.assertEquals(null, processedItem.Id); // Should be a new cloned item
    }

    @isTest
    static void testProcessDossierItemForAgreement_WithoutExistingAgreement() {
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id newAgreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__r = new Dossier__c(NPlacement__c = placementId),
            Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract'),
            Agreement__c = null // No agreement set initially
        );

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        // Test that when Agreement__c is null, it returns the same item with updated agreement
        Dossier_item__c processedItem = dossierItemAgreementService.processDossierItemForAgreement(dossierItem, newAgreementId);
        System.assertEquals(newAgreementId, processedItem.Agreement__c);
        System.assertEquals(dossierItem.Id, processedItem.Id); // Should be the same item
    }

    @isTest
    static void testGetAgreementIdByTypeByPlacementId() {
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(new DossierItemSelectorImpl(), new DossierItemVersionService());

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Type__c = 'Purchase agreement'
        );
    }

    @isTest
    static void updateStatusOnArchiveItemOnAgreementSigned() {
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Agreement__c = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Status__c = 'Open'
        );

        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
        DossierItemAgreementService dossierItemAgreementService = new DossierItemAgreementService(dossierItemSelector, new DossierItemVersionService());

        List<Dossier_item__c> dossierItemsToUpdate = dossierItemAgreementService.getUpdatedDossierItems(
            new Set<Id>{dossierItem.Agreement__c});
        System.assertEquals(1, dossierItemsToUpdate.size());
        System.assertEquals(DossierConstants.COMPLETED_STATUS, dossierItemsToUpdate[0].Status__c);
    }
}