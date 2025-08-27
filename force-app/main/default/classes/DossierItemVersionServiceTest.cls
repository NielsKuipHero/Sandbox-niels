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
private class DossierItemVersionServiceTest {
    @isTest
    static void testSetVersionInfoOnInsert() {
        Id dossierItemDefinitionId = TestDataFactory.getDossierItemDefinition().Id;
        Id dossierId = TestDataFactory.getDossier().Id;

        Dossier_item__c dossierItem = new Dossier_item__c(
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new Map<String, Decimal>{dossierItem.Unique_id__c => 0});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        dossierItemVersionService.setVersionInfoOnInsert(new List<Dossier_item__c>{dossierItem});

        System.assertEquals(1, dossierItem.Version__c);
        System.assertEquals(true, dossierItem.Most_recent__c);
        System.assertEquals(true, dossierItem.Most_recent_non_cancelled__c);
        // System.assertEquals(dossierItemDefinitionId + ' - ' + dossierId, dossierItem.Unique_id__c);
    }

    @isTest
    static void testSetVersionInfoOnInsertWithDuplicateUniqueId() {
        Id dossierItemDefinitionId = TestDataFactory.getDossierItemDefinition().Id;
        Id dossierId = TestDataFactory.getDossier().Id;

        Dossier_item__c dossierItem = new Dossier_item__c(
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId
        );

        Dossier_item__c dossierItem2 = new Dossier_item__c(
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new Map<String, Decimal>{dossierItem.Unique_id__c => 0});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        try {
            dossierItemVersionService.setVersionInfoOnInsert(new List<Dossier_item__c>{dossierItem, dossierItem2});
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Multiple dossier items with the same Unique ID cannot be created in a single operation.'));
        }
    }

    @isTest
    static void testSetVersionInfoOnInsertWithCancelledItem() {
        Id dossierItemDefinitionId = TestDataFactory.getDossierItemDefinition().Id;
        Id dossierId = TestDataFactory.getDossier().Id;
        
        Dossier_item__c dossierItem = new Dossier_item__c(
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new Map<String, Decimal>{dossierItem.Unique_id__c => 0});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        dossierItemVersionService.setVersionInfoOnInsert(new List<Dossier_item__c>{dossierItem});

        System.assertEquals(1, dossierItem.Version__c);
        System.assertEquals(true, dossierItem.Most_recent__c);
        System.assertEquals(false, dossierItem.Most_recent_non_cancelled__c);
        // System.assertEquals(dossierItemDefinitionId + ' - ' + dossierId, dossierItem.Unique_id__c);
    }

    @isTest
    static void testSetVersionInfoOnInsertWithOlderVersion() {
        Id dossierItemDefinitionId = TestDataFactory.getDossierItemDefinition().Id;
        Id dossierId = TestDataFactory.getDossier().Id;
        
        Dossier_item__c dossierItem = new Dossier_item__c(
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new Map<String, Decimal>{dossierItem.Unique_id__c => 3});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        dossierItemVersionService.setVersionInfoOnInsert(new List<Dossier_item__c>{dossierItem});

        System.assertEquals(4, dossierItem.Version__c);
        System.assertEquals(true, dossierItem.Most_recent__c);
        System.assertEquals(true, dossierItem.Most_recent_non_cancelled__c);
        // System.assertEquals(dossierItemDefinitionId + ' - ' + dossierId, dossierItem.Unique_id__c);
    }
    
    @isTest
    static void testGetDossierOlderVersionsToUpdateOnInsertResetBothFlags() {
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);

        Dossier_item__c newDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Submitted',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = true
        );

        Dossier_item__c oldDossierItem1 = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 1,
            Most_recent__c = false,
            Most_recent_non_cancelled__c = true
        );
        
        Dossier_item__c oldDossierItem2 = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 2,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = false
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{newDossierItem, oldDossierItem1, oldDossierItem2});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        List<Dossier_item__c> itemsToUpdate = dossierItemVersionService.getDossierOlderVersionsToUpdateOnInsert(new Map<Id, Dossier_item__c>{
            newDossierItem.Id => newDossierItem
        });

        System.assertEquals(2, itemsToUpdate.size());
        for (Dossier_item__c item : itemsToUpdate) {
            if (item.Id == oldDossierItem1.Id) {
                System.assertEquals(false, item.Most_recent__c);
                System.assertEquals(false, item.Most_recent_non_cancelled__c);
            } else if (item.Id == oldDossierItem2.Id) {
                System.assertEquals(false, item.Most_recent__c);
                System.assertEquals(false, item.Most_recent_non_cancelled__c);
            }
        }
    }

    @isTest
    static void testGetDossierOlderVersionsToUpdateOnInsertNewItemIsCancelled() {
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);

        Dossier_item__c newDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = false
        );

        Dossier_item__c oldDossierItem1 = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 1,
            Most_recent__c = false,
            Most_recent_non_cancelled__c = true
        );
        
        Dossier_item__c oldDossierItem2 = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 2,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = false
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{newDossierItem, oldDossierItem1, oldDossierItem2});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        List<Dossier_item__c> itemsToUpdate = dossierItemVersionService.getDossierOlderVersionsToUpdateOnInsert(new Map<Id, Dossier_item__c>{
            newDossierItem.Id => newDossierItem
        });

        System.assertEquals(1, itemsToUpdate.size());
        System.assertEquals(oldDossierItem2.Id, itemsToUpdate[0].Id);
        System.assertEquals(false, itemsToUpdate[0].Most_recent__c);
        System.assertEquals(false, itemsToUpdate[0].Most_recent_non_cancelled__c);
    }

    @isTest
    static void testGetUpdatedDossierItemsOnCancellation() {
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);

        Dossier_item__c dossierItemCancelled = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 2,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = true
        );

        Dossier_item__c dossierItemApproved = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 1,
            Most_recent__c = false,
            Most_recent_non_cancelled__c = false
        );
        
        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItemCancelled, dossierItemApproved});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        List<Dossier_item__c> itemsToUpdate = dossierItemVersionService.getUpdatedDossierItemsOnCancellation(new Map<Id, Dossier_item__c>{
            dossierItemCancelled.Id => dossierItemCancelled
        });

        System.assertEquals(2, itemsToUpdate.size());
        for (Dossier_item__c item : itemsToUpdate) {
            if (item.Id == dossierItemCancelled.Id) {
                System.assertEquals(false, item.Most_recent_non_cancelled__c, 'Most recent non cancelled should be false');
            } else if (item.Id == dossierItemApproved.Id) {
                System.assertEquals(true, item.Most_recent_non_cancelled__c, 'Most recent non cancelled should be true');
            }
        }
    }

    @isTest
    static void testGetUpdatedDossierItemsOnUnCancellation() {
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);

        Dossier_item__c dossierItemUncancelled = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 2,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = false
        );

        Dossier_item__c dossierItemApproved = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Version__c = 1,
            Most_recent__c = false,
            Most_recent_non_cancelled__c = true
        );
        
        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItemUncancelled, dossierItemApproved});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);

        List<Dossier_item__c> itemsToUpdate = dossierItemVersionService.getUpdatedDossierItemsOnUncancellation(new Map<Id, Dossier_item__c>{
            dossierItemUncancelled.Id => dossierItemUncancelled
        });

        System.assertEquals(2, itemsToUpdate.size());
        for (Dossier_item__c item : itemsToUpdate) {
            if (item.Id == dossierItemUncancelled.Id) {
                System.assertEquals(true, item.Most_recent_non_cancelled__c, 'Most recent non cancelled should be false');
            } else if (item.Id == dossierItemApproved.Id) {
                System.assertEquals(false, item.Most_recent_non_cancelled__c, 'Most recent non cancelled should be true');
            }
        }
    }

    @isTest
    static void getUpdatedDossierItemsOnDeletion() {
        Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);

        Dossier_item__c dossierItemToDelete = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Most_recent__c = true,
            Most_recent_non_cancelled__c = true,
            Version__c = 10
        );

        Dossier_item__c dossierItemMostRecentNonCancelled = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Approved',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Most_recent__c = false,
            Most_recent_non_cancelled__c = false,
            Version__c = 8
        );

        Dossier_item__c dossierItemMostRecent = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled',
            Dossier_item_definition__c = dossierItemDefinitionId,
            Dossier__c = dossierId,
            Unique_id__c = dossierItemDefinitionId + ' - ' + dossierId,
            Most_recent__c = false,
            Most_recent_non_cancelled__c = false,
            Version__c = 9
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItemToDelete, dossierItemMostRecentNonCancelled, dossierItemMostRecent});
        DossierItemVersionService dossierItemVersionService = new DossierItemVersionService(dossierItemSelectorMock);
        
        List<Dossier_item__c> itemsToUpdate = dossierItemVersionService.getUpdatedDossierItemsOnDeletion(new Map<Id, Dossier_item__c>{
            dossierItemToDelete.Id => dossierItemToDelete
        });

        System.assertEquals(2, itemsToUpdate.size());
        for (Dossier_item__c item : itemsToUpdate) {
            if (item.Id == dossierItemMostRecentNonCancelled.Id) {
                System.assertEquals(true, item.Most_recent_non_cancelled__c, 'Most recent non cancelled should be true');
                System.assertEquals(false, item.Most_recent__c, 'Most recent should be false');
            } else if (item.Id == dossierItemMostRecent.Id) {
                System.assertEquals(true, item.Most_recent__c, 'Most recent should be true');
                System.assertEquals(false, item.Most_recent_non_cancelled__c, 'Most recent non cancelled should be false');
            }
        }
    }
}