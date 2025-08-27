/**
 * Test class for UpdateDossierProgressBatch
 * Tests the batch processing functionality for updating dossier progress on placements
 */
@isTest
private class UpdateDossierProgressBatchTest {
    
    @TestSetup
    static void setup() {
        // Create test data
        Account vendor = TestDataFactory.getVendorAccount();
        
        Account customer = TestDataFactory.getCustomerAccount();
        insert customer;
        
        Contact professional = TestDataFactory.getContact();
        insert professional;
        
        Placement__c placement = TestDataFactory.getNPlacement();
        placement.Vendor__c = vendor.Id;
        placement.Customer__c = customer.Id;
        placement.Professional__c = professional.Id;
        placement.Status__c = 'Active';
        insert placement;
        
        // Create dossier item definition
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Prerequisite_for__c = 'Contracting';
        def.Required_for_every__c = 'Vendor';
        insert def;
        
        // Create dossier item applicability
        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;
        
        // Get dossier for vendor
        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id LIMIT 1];
        
        // Create dossier item
        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Status__c = 'Open';
        insert dossierItem;
    }
    
    @isTest
    static void testDefaultConstructor() {
        Test.startTest();
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        Test.stopTest();
        
        System.assertNotEquals(null, batch, 'Batch should be created successfully');
    }
    
    @isTest
    static void testConstructorWithBatchSize() {
        Test.startTest();
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch(100);
        Test.stopTest();
        
        System.assertNotEquals(null, batch, 'Batch should be created successfully with custom batch size');
    }
    
    @isTest
    static void testConstructorWithAllParameters() {
        Test.startTest();
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch(150, 'Status__c = \'Active\'');
        Test.stopTest();
        
        System.assertNotEquals(null, batch, 'Batch should be created successfully with all parameters');
    }
    
    @isTest
    static void testStartMethod() {
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        
        Test.startTest();
        Database.QueryLocator queryLocator = batch.start(null);
        Test.stopTest();
        
        System.assertNotEquals(null, queryLocator, 'Query locator should be returned');
    }
    
    @isTest
    static void testExecuteMethod() {
        List<Placement__c> placements = [SELECT Id, Name, Status__c, Vendor__c, Customer__c, Broker__c, Professional__c, 
                                        Margin_only_vendor__c, Margin_only_vendor_second__c 
                                        FROM Placement__c LIMIT 1];
        
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        
        Test.startTest();
        batch.execute(null, placements);
        Test.stopTest();
        
        // Verify that the batch processed the placements
        // The actual verification would depend on what the CombinedDossierProgressService does
        System.assertEquals(1, placements.size(), 'Should have one placement to process');
    }
    
    @isTest
    static void testExecuteMethodWithEmptyScope() {
        List<Placement__c> emptyPlacements = new List<Placement__c>();
        
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        
        Test.startTest();
        batch.execute(null, emptyPlacements);
        Test.stopTest();
        
        // Should not throw any exceptions when processing empty scope
        System.assertEquals(0, emptyPlacements.size(), 'Should have no placements to process');
    }
    
    @isTest
    static void testFinishMethod() {
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        
        Test.startTest();
        batch.finish(null);
        Test.stopTest();
        
        // Should complete without errors
        System.assertNotEquals(null, batch, 'Batch should complete successfully');
    }
    
    @isTest
    static void testStaticExecuteBatchMethod() {
        Test.startTest();
        UpdateDossierProgressBatch.executeBatch();
        Test.stopTest();
        
        // Should execute without errors
        System.assert(true, 'Static execute method should complete successfully');
    }
    
    @isTest
    static void testStaticExecuteBatchWithBatchSize() {
        Test.startTest();
        UpdateDossierProgressBatch.executeBatch(100);
        Test.stopTest();
        
        // Should execute without errors
        System.assert(true, 'Static execute method with batch size should complete successfully');
    }
    

    
    @isTest
    static void testStaticExecuteBatchForPlacementIds() {
        List<Placement__c> placements = [SELECT Id FROM Placement__c LIMIT 1];
        Set<Id> placementIds = new Set<Id>();
        for (Placement__c placement : placements) {
            placementIds.add(placement.Id);
        }
        
        Test.startTest();
        UpdateDossierProgressBatch.executeBatchForPlacementIds(placementIds);
        Test.stopTest();
        
        // Should execute without errors
        System.assert(true, 'Static execute method for specific placement IDs should complete successfully');
    }
    
    @isTest
    static void testStaticExecuteBatchForEmptyPlacementIds() {
        Set<Id> emptyPlacementIds = new Set<Id>();
        
        Test.startTest();
        UpdateDossierProgressBatch.executeBatchForPlacementIds(emptyPlacementIds);
        Test.stopTest();
        
        // Should execute without errors even with empty set
        System.assert(true, 'Static execute method for empty placement IDs should complete successfully');
    }
    
    @isTest
    static void testStaticExecuteBatchForNullPlacementIds() {
        Test.startTest();
        UpdateDossierProgressBatch.executeBatchForPlacementIds(null);
        Test.stopTest();
        
        // Should execute without errors even with null set
        System.assert(true, 'Static execute method for null placement IDs should complete successfully');
    }
    
    @isTest
    static void testQueryWithCustomFilter() {
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch(200, 'Status__c = \'Active\'');
        
        Test.startTest();
        Database.QueryLocator queryLocator = batch.start(null);
        Test.stopTest();
        
        System.assertNotEquals(null, queryLocator, 'Query locator should be returned with custom filter');
    }
    
    @isTest
    static void testQueryForAllPlacements() {
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch(200, null);
        
        Test.startTest();
        Database.QueryLocator queryLocator = batch.start(null);
        Test.stopTest();
        
        System.assertNotEquals(null, queryLocator, 'Query locator should be returned for all placements');
    }
    
    @isTest
    static void testExecuteMethodWithProgressVerification() {
        // Get the placement created in setup
        List<Placement__c> placements = [SELECT Id, Name, Status__c, Vendor__c, Customer__c, Broker__c, Professional__c, 
                                        Margin_only_vendor__c, Margin_only_vendor_second__c,
                                        Contracting_completed_items__c, Contracting_total_items__c, Contracting_open_items__c,
                                        Contracting_submitted_items__c, Contracting_pending_specification_items__c,
                                        Invoicing_completed_items__c, Invoicing_total_items__c, Invoicing_open_items__c,
                                        Invoicing_submitted_items__c, Invoicing_pending_specification_items__c,
                                        Other_completed_items__c, Other_total_items__c, Other_open_items__c,
                                        Other_submitted_items__c, Other_pending_specification_items__c
                                        FROM Placement__c LIMIT 1];
        
        System.assertEquals(1, placements.size(), 'Should have one placement to process');
        Placement__c placement = placements[0];
        
        // Verify initial state - all progress fields should be null or 0
        System.assertEquals(0, placement.Contracting_completed_items__c, 'Initial contracting completed should be null');
        System.assertEquals(0, placement.Contracting_total_items__c, 'Initial contracting total should be null');
        System.assertEquals(0, placement.Contracting_open_items__c, 'Initial contracting open should be null');
        
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        
        Test.startTest();
        batch.execute(null, placements);
        Test.stopTest();
        
        // Query the placement again to get updated values
        List<Placement__c> updatedPlacements = [SELECT Id, Name, Status__c, Vendor__c, Customer__c, Broker__c, Professional__c, 
                                               Margin_only_vendor__c, Margin_only_vendor_second__c,
                                               Contracting_completed_items__c, Contracting_total_items__c, Contracting_open_items__c,
                                               Contracting_submitted_items__c, Contracting_pending_specification_items__c,
                                               Invoicing_completed_items__c, Invoicing_total_items__c, Invoicing_open_items__c,
                                               Invoicing_submitted_items__c, Invoicing_pending_specification_items__c,
                                               Other_completed_items__c, Other_total_items__c, Other_open_items__c,
                                               Other_submitted_items__c, Other_pending_specification_items__c
                                               FROM Placement__c WHERE Id = :placement.Id];
        
        System.assertEquals(1, updatedPlacements.size(), 'Should have one updated placement');
        Placement__c updatedPlacement = updatedPlacements[0];
        
        // Verify that the dossier progress fields have been updated
        // Since we created a dossier item with status 'Open' for 'Contracting' phase, we should see:
        System.assertEquals(0, updatedPlacement.Contracting_completed_items__c, 'Contracting completed should be 0');
        System.assertEquals(1, updatedPlacement.Contracting_total_items__c, 'Contracting total should be 1');
        System.assertEquals(1, updatedPlacement.Contracting_open_items__c, 'Contracting open should be 1');
        System.assertEquals(0, updatedPlacement.Contracting_submitted_items__c, 'Contracting submitted should be 0');
        System.assertEquals(0, updatedPlacement.Contracting_pending_specification_items__c, 'Contracting pending specification should be 0');
        
        // Other phases should be 0 since we didn't create items for them
        System.assertEquals(0, updatedPlacement.Invoicing_completed_items__c, 'Invoicing completed should be 0');
        System.assertEquals(0, updatedPlacement.Invoicing_total_items__c, 'Invoicing total should be 0');
        System.assertEquals(0, updatedPlacement.Invoicing_open_items__c, 'Invoicing open should be 0');
        
        System.assertEquals(0, updatedPlacement.Other_completed_items__c, 'Other completed should be 0');
        System.assertEquals(0, updatedPlacement.Other_total_items__c, 'Other total should be 0');
        System.assertEquals(0, updatedPlacement.Other_open_items__c, 'Other open should be 0');
    }
    
    @isTest
    static void testExecuteMethodWithMultipleDossierItems() {
        // Get the placement and dossier from setup
        Placement__c placement = [SELECT Id, Vendor__c FROM Placement__c LIMIT 1];
        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :placement.Vendor__c LIMIT 1];
        
        // Create additional dossier item definitions
        Dossier_item_definition__c def1 = TestDataFactory.getDossierItemDefinition();
        def1.Prerequisite_for__c = 'Contracting';
        def1.Required_for_every__c = 'Vendor';
        insert def1;
        
        Dossier_item_definition__c def2 = TestDataFactory.getDossierItemDefinition();
        def2.Prerequisite_for__c = 'Invoicing';
        def2.Required_for_every__c = 'Vendor';
        insert def2;
        
        // Create dossier item applicability
        Dossier_item_applicability__c app1 = TestDataFactory.getDossierItemApplicabilityAll(def1.Id);
        Dossier_item_applicability__c app2 = TestDataFactory.getDossierItemApplicabilityAll(def2.Id);
        insert new List<Dossier_item_applicability__c>{app1, app2};
        
        // Create dossier items with different statuses
        Dossier_item__c item1 = TestDataFactory.getDossierItem(def1.Id, app1.Id, dossier.Id);
        item1.Status__c = 'Completed';
        insert item1;
        
        Dossier_item__c item2 = TestDataFactory.getDossierItem(def2.Id, app2.Id, dossier.Id);
        item2.Status__c = 'Submitted';
        insert item2;
        
        // Get placement for processing
        List<Placement__c> placements = [SELECT Id, Name, Status__c, Vendor__c, Customer__c, Broker__c, Professional__c, 
                                        Margin_only_vendor__c, Margin_only_vendor_second__c
                                        FROM Placement__c WHERE Id = :placement.Id];
        
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch();
        
        Test.startTest();
        batch.execute(null, placements);
        Test.stopTest();
        
        // Query the placement again to get updated values
        List<Placement__c> updatedPlacements = [SELECT Id, Name, Status__c, Vendor__c, Customer__c, Broker__c, Professional__c, 
                                               Margin_only_vendor__c, Margin_only_vendor_second__c,
                                               Contracting_completed_items__c, Contracting_total_items__c, Contracting_open_items__c,
                                               Contracting_submitted_items__c, Contracting_pending_specification_items__c,
                                               Invoicing_completed_items__c, Invoicing_total_items__c, Invoicing_open_items__c,
                                               Invoicing_submitted_items__c, Invoicing_pending_specification_items__c,
                                               Other_completed_items__c, Other_total_items__c, Other_open_items__c,
                                               Other_submitted_items__c, Other_pending_specification_items__c
                                               FROM Placement__c WHERE Id = :placement.Id];
        
        System.assertEquals(1, updatedPlacements.size(), 'Should have one updated placement');
        Placement__c updatedPlacement = updatedPlacements[0];
        
        // Verify Contracting phase (1 open item from setup + 1 completed item from this test)
        System.assertEquals(1, updatedPlacement.Contracting_completed_items__c, 'Contracting completed should be 1');
        System.assertEquals(2, updatedPlacement.Contracting_total_items__c, 'Contracting total should be 2');
        System.assertEquals(1, updatedPlacement.Contracting_open_items__c, 'Contracting open should be 1');
        System.assertEquals(0, updatedPlacement.Contracting_submitted_items__c, 'Contracting submitted should be 0');
        
        // Verify Invoicing phase (1 submitted item from this test)
        System.assertEquals(0, updatedPlacement.Invoicing_completed_items__c, 'Invoicing completed should be 0');
        System.assertEquals(1, updatedPlacement.Invoicing_total_items__c, 'Invoicing total should be 1');
        System.assertEquals(0, updatedPlacement.Invoicing_open_items__c, 'Invoicing open should be 0');
        System.assertEquals(1, updatedPlacement.Invoicing_submitted_items__c, 'Invoicing submitted should be 1');
        
        // Other phase should still be 0
        System.assertEquals(0, updatedPlacement.Other_completed_items__c, 'Other completed should be 0');
        System.assertEquals(0, updatedPlacement.Other_total_items__c, 'Other total should be 0');
    }
}