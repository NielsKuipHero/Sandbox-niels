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
private class DossierItemStatusServiceTest {
    // @isTest
    // static void testGetDossierItemByAgreementTypeByPlacementId() {
    //     Id purchaseAgreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
    //     Id salesAgreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);

    //     Dossier_item__c purchaseAgreementDossierItem = new Dossier_item__c(
    //         Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
    //         Dossier__r = new Dossier__c(NPlacement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)),
    //         Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract')
    //     );

    //     Dossier_item__c salesAgreementDossierItem = new Dossier_item__c(
    //         Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
    //         Dossier__r = new Dossier__c(NPlacement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)),
    //         Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Verkoopcontract')
    //     );

    //     Dossier_item__c marginOnlyDossierItem = new Dossier_item__c(
    //         Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
    //         Dossier__r = new Dossier__c(NPlacement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)),
    //         Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Margin only')
    //     );

    //     DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{purchaseAgreementDossierItem, salesAgreementDossierItem, marginOnlyDossierItem});
    //     DossierItemStatusService dossierItemStatusService = new DossierItemStatusService(dossierItemSelector);

    //     Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementId = dossierItemStatusService.getDossierItemByAgreementTypeByPlacementId(new Set<Id>{purchaseAgreementDossierItem.Dossier__r.Placement__c});
    //     System.assertEquals(2, agreementIdByAgreementTypeByPlacementId.size());
    //     System.assertEquals(
    //         purchaseAgreementId, 
    //         agreementIdByAgreementTypeByPlacementId.get(purchaseAgreementDossierItem.Dossier__r.NPlacement__c).get(AgreementConstants.AgreementType.PURCHASE));
    //     System.assertEquals(
    //         salesAgreementId, 
    //         agreementIdByAgreementTypeByPlacementId.get(salesAgreementDossierItem.Dossier__r.NPlacement__c).get(AgreementConstants.AgreementType.SALES));
    // }

    // @isTest
    // static void testGetDossierItemsWithAgreementsSet() {
    //     Dossier_item__c purchaseAgreementDossierItem = new Dossier_item__c(
    //         Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
    //         Dossier__r = new Dossier__c(NPlacement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)),
    //         Dossier_item_definition__r = new Dossier_item_definition__c(Unique_name__c = 'Inkoopcontract')
    //     );

    //     Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);

    //     DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{purchaseAgreementDossierItem});
    //     DossierItemStatusService dossierItemStatusService = new DossierItemStatusService(dossierItemSelector);

    //     Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementId = 
    //     new Map<Id, Map<AgreementConstants.AgreementType, Id>>();
    //         agreementIdByAgreementTypeByPlacementId.put(
    //             purchaseAgreementDossierItem.Dossier__r.Placement__c, 
    //             new Map<AgreementConstants.AgreementType, Id>{
    //                 AgreementConstants.AgreementType.PURCHASE => agreementId
    //         });

    //     List<Dossier_item__c> updatedDossierItems = dossierItemStatusService.getDossierItemsWithAgreementsSet(agreementIdByAgreementTypeByPlacementId);
    //     System.assertEquals(1, updatedDossierItems.size());
    //     System.assertEquals(agreementId, updatedDossierItems[0].Agreement__c);
    // }

    // @isTest
    // static void testGetAgreementIdByTypeByPlacementId() {
    //     DossierItemStatusService dossierItemStatusService = new DossierItemStatusService();

    //     Agreement__c agreement = new Agreement__c(
    //         Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
    //         Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
    //         Type__c = 'Purchase agreement'
    //     );
    // }

    // @isTest
    // static void updateStatusOnArchiveItemOnTransactionStatusChange() {
    //     Dossier_item__c dossierItem = new Dossier_item__c(
    //         Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
    //         Agreement__c = fflib_IDGenerator.generate(Agreement__c.SObjectType),
    //         Status__c = 'Open'
    //     );

    //     DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
    //     DossierItemStatusService dossierItemStatusService = new DossierItemStatusService(dossierItemSelector);

    //     List<Dossier_item__c> dossierItemsToUpdate = dossierItemStatusService.getUpdatedDossierItems(
    //         new Set<Id>{dossierItem.Agreement__c});
    //     System.assertEquals(1, dossierItemsToUpdate.size());
    //     System.assertEquals(DossierConstants.COMPLETED_STATUS, dossierItemsToUpdate[0].Status__c);
    // }

    @isTest
    static void testGetStatusTransition() {
        DossierItemStatusService dossierItemStatusService = new DossierItemStatusService();

        DossierItemStatusService.StatusTransition statusTransition = dossierItemStatusService.getStatusTransition('Cancelled', 'Open');
        System.assertEquals('Timestamp_reopened__c', statusTransition.timestampField);
        System.assertEquals('Reopened_by__c', statusTransition.userField);

        statusTransition = dossierItemStatusService.getStatusTransition(null, 'Open');
        System.assertEquals('Timestamp_requested__c', statusTransition.timestampField);
        System.assertEquals('Requested_by__c', statusTransition.userField);

        statusTransition = dossierItemStatusService.getStatusTransition('Submitted', 'Open');
        System.assertEquals(null, statusTransition);

        statusTransition = dossierItemStatusService.getStatusTransition('Open', 'Approved');
        System.assertEquals('Timestamp_approval__c', statusTransition.timestampField);
        System.assertEquals('Approved_by__c', statusTransition.userField);

        statusTransition = dossierItemStatusService.getStatusTransition('Open', 'Rejected');
        System.assertEquals('Timestamp_rejected__c', statusTransition.timestampField);
        System.assertEquals('Rejected_by__c', statusTransition.userField);

        statusTransition = dossierItemStatusService.getStatusTransition('Open', 'Cancelled');
        System.assertEquals('Timestamp_cancelled__c', statusTransition.timestampField);
        System.assertEquals('Cancelled_by__c', statusTransition.userField);

        statusTransition = dossierItemStatusService.getStatusTransition('Open', 'Completed');
        System.assertEquals('Timestamp_completed__c', statusTransition.timestampField);
        System.assertEquals('Completed_by__c', statusTransition.userField);

        statusTransition = dossierItemStatusService.getStatusTransition('Open', 'Not applicable');
        System.assertEquals('Timestamp_declared_not_applicable__c', statusTransition.timestampField);
        System.assertEquals('Declared_not_applicable_by__c', statusTransition.userField);

        try {
            dossierItemStatusService.getStatusTransition('Open', 'Invalid');
        }
        catch (DossierItemStatusService.DossierItemStatusServiceException e) {
            System.assertEquals('Invalid status: Invalid', e.getMessage());
        }
    }

    @isTest
    static void testSetStatusTransitionFields() {
        DossierItemStatusService dossierItemStatusService = new DossierItemStatusService();

        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open'
        );

        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_requested__c, 'Timestamp_requested__c should be set');
        System.assertNotEquals(null, dossierItem.Requested_by__c, 'Requested_by__c should be set');

        dossierItem.Status__c = 'Cancelled';
        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_cancelled__c, 'Timestamp_cancelled__c should be set');
        System.assertNotEquals(null, dossierItem.Cancelled_by__c, 'Cancelled_by__c should be set');

        dossierItem.Status__c = 'Not applicable';
        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_declared_not_applicable__c, 'Timestamp_declared_not_applicable__c should be set');
        System.assertNotEquals(null, dossierItem.Declared_not_applicable_by__c, 'Declared_not_applicable_by__c should be set');

        dossierItem.Status__c = 'Submitted';
        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_submitted__c, 'Timestamp_submitted__c should be set');
        System.assertNotEquals(null, dossierItem.Submitted_by__c, 'Submitted_by__c should be set');

        dossierItem.Status__c = 'Approved';
        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_approval__c, 'Timestamp_approval__c should be set');
        System.assertNotEquals(null, dossierItem.Approved_by__c, 'Approved_by__c should be set');

        dossierItem.Status__c = 'Rejected';
        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_rejected__c, 'Timestamp_rejected__c should be set');
        System.assertNotEquals(null, dossierItem.Rejected_by__c, 'Rejected_by__c should be set');

        dossierItem.Status__c = 'Completed';
        dossierItemStatusService.setStatusTransitionFields(new List<Dossier_item__c>{dossierItem});
        System.assertNotEquals(null, dossierItem.Timestamp_completed__c, 'Timestamp_completed__c should be set');
        System.assertNotEquals(null, dossierItem.Completed_by__c, 'Completed_by__c should be set'); 
    }

    // @isTest
    // static void testGetDossierItemsToUpdate() {
    //     DossierItemStatusService dossierItemStatusService = new DossierItemStatusService();

    //     Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
    //     Dossier_item__c oldDossierItem = new Dossier_item__c(
    //         Id = dossierItemId,
    //         Status__c = 'Cancelled'
    //     );

    //     Dossier_item__c newDossierItem = new Dossier_item__c(
    //         Id = dossierItemId,
    //         Status__c = 'Open'
    //     );

    //     List<Dossier_item__c> dossierItems = dossierItemStatusService.getDossierItemsToUpdate(new Map<Id, Dossier_item__c>{oldDossierItem.Id => oldDossierItem}, new Map<Id, Dossier_item__c>{newDossierItem.Id => newDossierItem});
    //     System.assertEquals(1, dossierItems.size());
    //     System.assertEquals(newDossierItem.Id, dossierItems[0].Id);
    //     System.assertNotEquals(null, dossierItems[0].Timestamp_reopened__c);
    //     System.assertNotEquals(null, dossierItems[0].Reopened_by__c);

    //     oldDossierItem.Status__c = 'Open';
    //     newDossierItem.Status__c = 'Cancelled';
    //     dossierItems = dossierItemStatusService.getDossierItemsToUpdate(new Map<Id, Dossier_item__c>{oldDossierItem.Id => oldDossierItem}, new Map<Id, Dossier_item__c>{newDossierItem.Id => newDossierItem});
    //     System.assertEquals(1, dossierItems.size());
    //     System.assertEquals(newDossierItem.Id, dossierItems[0].Id);
    //     System.assertNotEquals(null, dossierItems[0].Timestamp_cancelled__c);
    //     System.assertNotEquals(null, dossierItems[0].Cancelled_by__c);

    //     oldDossierItem.Status__c = 'Open';
    //     newDossierItem.Status__c = 'Not applicable';
    //     dossierItems = dossierItemStatusService.getDossierItemsToUpdate(new Map<Id, Dossier_item__c>{oldDossierItem.Id => oldDossierItem}, new Map<Id, Dossier_item__c>{newDossierItem.Id => newDossierItem});
    //     System.assertEquals(1, dossierItems.size());
    //     System.assertEquals(newDossierItem.Id, dossierItems[0].Id);
    //     System.assertNotEquals(null, dossierItems[0].Timestamp_declared_not_applicable__c);
    //     System.assertNotEquals(null, dossierItems[0].Declared_not_applicable_by__c);

    //     oldDossierItem.Status__c = 'Submitted';
    //     newDossierItem.Status__c = 'Open';
    //     dossierItems = dossierItemStatusService.getDossierItemsToUpdate(new Map<Id, Dossier_item__c>{oldDossierItem.Id => oldDossierItem}, new Map<Id, Dossier_item__c>{newDossierItem.Id => newDossierItem});
    //     System.assertEquals(0, dossierItems.size());
    // }

    @isTest
    static void testUpdateSetStatusTransitionFields() {
        DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock();
        DossierItemStatusService dossierItemStatusService = new DossierItemStatusService(dossierItemSelector);

        Dossier_item__c oldDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open'
        );

        Dossier_item__c newDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Cancelled'
        );
    
        dossierItemStatusService.updateSetStatusTransitionFields(
            new Map<Id, Dossier_item__c>{oldDossierItem.Id => oldDossierItem}, 
            new Map<Id, Dossier_item__c>{newDossierItem.Id => newDossierItem});
        // System.assertEquals(1, dossierItemSelector.dmlTracker.recordsUpdated);
        
        System.assertNotEquals(null, newDossierItem.Timestamp_cancelled__c);
        System.assertNotEquals(null, newDossierItem.Cancelled_by__c);
    }
}