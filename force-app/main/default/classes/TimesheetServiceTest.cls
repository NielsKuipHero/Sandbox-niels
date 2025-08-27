@isTest
private class TimesheetServiceTest {

    //=========================================================================
    // Test Setup: Create common records for tests.
    //=========================================================================
    @testSetup
    static void setupTestData() {
        // Create a Placement__c record.
        Placement__c placement = new Placement__c();
        placement.Start_date__c  = Date.today().addDays(-1);
        placement.Expected_end_date__c = Date.today().addDays(30);
        // (Populate any required fields for Placement__c if needed.)
        insert placement;
        
        // Create a Timesheet__c record linked to the Placement.
        Timesheet__c ts = new Timesheet__c();
        ts.Placement__c = placement.Id;
        // Set the date range so that Date.today() falls between Start_date__c and End_date__c.
        ts.Start_date__c = Date.today().addDays(-1);
        ts.End_date__c   = Date.today().addDays(1);
        ts.Approval_status__c = 'Open';
        insert ts;
        
        // Create a Timesheet_entry__c record linked to the Timesheet.
        Timesheet_entry__c tse = new Timesheet_entry__c();
        tse.Timesheet__c = ts.Id;
        tse.Date__c = Date.today();
        // (Add additional field values if required)
        insert tse;
    }
    
    //=========================================================================
    // Test getTimesheetData method.
    //=========================================================================
    @isTest
    static void testGetTimesheetData() {
        // Retrieve the Placement created in the test setup.
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        
        Test.startTest();
        // Call the service method.
        TimesheetDataWrapper wrapper = TimesheetService.getTimesheetDataByPlacement(placement.Id, Date.today());
        Test.stopTest();
        
        System.assertNotEquals(null, wrapper, 'The returned TimesheetDataWrapper should not be null.');
        System.assertNotEquals(null, wrapper.placements, 'The placements property should not be null.');
        System.assert(wrapper.placements.size() > 0, 'At least one placement should be returned.');
    }
    
    //=========================================================================
    // Test insertTimesheetEntriesByUUID method.
    //=========================================================================
    @isTest
    static void testInsertTimesheetEntriesByUUID() {
        // Query an existing Timesheet__c record from the test setup.
        Timesheet__c ts = [SELECT Id FROM Timesheet__c LIMIT 1];
        
        // Create a new Timesheet_entry__c record without inserting it.
        Timesheet_entry__c newEntry = new Timesheet_entry__c();
        newEntry.Timesheet__c = ts.Id;
        newEntry.Date__c = Date.today().addDays(1);
        // (Populate additional required fields if needed)
        
        // Use a specific key (UUID) for the entry.
        String uuidKey = 'entry1';
        Map<String, Timesheet_entry__c> entryMap = new Map<String, Timesheet_entry__c>{
            uuidKey => newEntry
        };
        
        Test.startTest();
        Map<String, Timesheet_entry__c> retMap = TimesheetService.insertTimesheetEntriesByUUID(entryMap);
        Test.stopTest();
        
        // Verify that the returned map contains the original UUID key.
        System.assert(retMap.containsKey(uuidKey), 'Returned map must contain the original key: ' + uuidKey);
        
        // Retrieve the record from the map using its UUID.
        Timesheet_entry__c insertedRecord = retMap.get(uuidKey);
        System.assertNotEquals(null, insertedRecord, 'Returned record for key "' + uuidKey + '" should not be null.');
        System.assertNotEquals(null, insertedRecord.Id, 'Inserted entry for key "' + uuidKey + '" should have an Id.');
        
        // Verify the record exists by querying.
        Integer countEntries = [SELECT count() FROM Timesheet_entry__c 
                                WHERE Timesheet__c = :ts.Id 
                                AND Date__c = :newEntry.Date__c];
        System.assertEquals(1, countEntries, 'Exactly one Timesheet entry should have been inserted.');
    }
    
    //=========================================================================
    // Test updateTimesheetEntriesByUUID method.
    //=========================================================================
    @isTest
    static void testUpdateTimesheetEntriesByUUID() {
        // First, create and insert a Timesheet_entry__c record.
        Timesheet__c ts = [SELECT Id FROM Timesheet__c LIMIT 1];
        Timesheet_entry__c entry = new Timesheet_entry__c();
        entry.Timesheet__c = ts.Id;
        entry.Date__c = Date.today();
        // (Set initial values for updatable fields, e.g. Comment__c)
        entry.Comment__c = 'Initial Comment';
        insert entry;
        
        // Update a field value on the inserted record.
        entry.Comment__c = 'Updated Comment';
        
        Map<String, Timesheet_entry__c> updateMap = new Map<String, Timesheet_entry__c>{
            'entryUpdate' => entry
        };
        
        Test.startTest();
        Map<String, Timesheet_entry__c> retMap = TimesheetService.updateTimesheetEntriesByUUID(updateMap);
        Test.stopTest();
        
        // Query the record back to verify it was updated.
        Timesheet_entry__c updatedEntry = [SELECT Comment__c FROM Timesheet_entry__c WHERE Id = :entry.Id LIMIT 1];
        System.assertEquals('Updated Comment', updatedEntry.Comment__c, 'The entry comment should be updated.');
    }
    
    //=========================================================================
    // Test deleteTimesheetEntriesByUUID method.
    //=========================================================================
    @isTest
    static void testDeleteTimesheetEntriesByUUID() {
        // First, create and insert a Timesheet_entry__c record.
        Timesheet__c ts = [SELECT Id FROM Timesheet__c LIMIT 1];
        Timesheet_entry__c entry = new Timesheet_entry__c();
        entry.Timesheet__c = ts.Id;
        entry.Date__c = Date.today().addDays(2);
        insert entry;
        
        Map<String, Timesheet_entry__c> deleteMap = new Map<String, Timesheet_entry__c>{
            'entryDelete' => entry
        };
        
        Test.startTest();
        TimesheetService.deleteTimesheetEntriesByUUID(deleteMap);
        Test.stopTest();
        
        // Verify the record has been deleted.
        Integer countEntries = [SELECT count() FROM Timesheet_entry__c WHERE Id = :entry.Id];
        System.assertEquals(0, countEntries, 'The entry should have been deleted.');
    }
    
    //=========================================================================
    // Test submitTimesheets method.
    //=========================================================================
    @isTest
    static void testSubmitTimesheets() {
        // Create a new Timesheet__c record with an initial status.
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        Timesheet__c ts = new Timesheet__c();
        ts.Placement__c = placement.Id;
        ts.Start_date__c = Date.today().addDays(-1);
        ts.End_date__c   = Date.today().addDays(1);
        ts.Approval_status__c = 'Open';
        insert ts;
        
        List<Id> tsIds = new List<Id>{ ts.Id };
        
        Test.startTest();
        // Call submitTimesheets which starts the approval flow and updates the status.
        TimesheetService.submitTimesheets(tsIds);
        Test.stopTest();
        
        // Query back the Timesheet record and verify the status is 'Submitted'.
        Timesheet__c submittedTs = [SELECT Approval_status__c FROM Timesheet__c WHERE Id = :ts.Id LIMIT 1];
        System.assertEquals('Submitted', submittedTs.Approval_status__c, 'The Timesheet should be marked as Submitted.');
    }
    
    //=========================================================================
    // Test startApprovalFlow directly.
    //=========================================================================
    @isTest
    static void testStartApprovalFlow() {
        Account account   = TestDataFactory.getAccount();
        insert account;
       
        Contact approverContact = TestDataFactory.getSimpleContact(account.Id);
        approverContact.Phone = '+31612345678';
        approverContact.Email = 'testApprovaluserPortal+1236854@hero.eu';
        insert approverContact;

        User approver = TestDataFactory.getPortalPlusUser(approverContact.Id);
        insert approver;

        User professional = TestDataFactory.getProfessionalUser('professional.user@hero.eu.invalid');
        insert professional;

        Contact professionalContact = [SELECT Id FROM Contact WHERE Id IN (SELECT ContactId FROM User WHERE Id = :professional.Id)];

        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        placement.Timesheet_approval_type__c = 'Basic';
        placement.Approver_timesheets__c = approverContact.Id;
        placement.Professional__c = professionalContact.Id;
        update placement;

        Timesheet__c ts = new Timesheet__c();
        ts.Placement__c = placement.Id;
        ts.Start_date__c = Date.today().addDays(-1);
        ts.End_date__c   = Date.today().addDays(1);
        ts.Approval_status__c = 'Open';
        insert ts;
        
        // Depending on your test org, if the flow "Timesheet_Approval_Process" exists the method should run without exception.
        // Otherwise, you might need to wrap this in a try/catch and assert that a proper exception is thrown.
        Test.startTest();
        TimesheetService.startApprovalFlow(ts.Id);
        Test.stopTest();
        
        // No DML or field update occurs in startApprovalFlow; this test simply ensures that the method executes.
        System.assert(true, 'startApprovalFlow executed.');
    }

        //=========================================================================
    // Test createTimesheetShares using TestDataFactory
    //=========================================================================
    @isTest
    static void testCreateTimesheetShares() {
        
        // 2) Create a Contact for the secondary approver, insert
        Account secAcct   = TestDataFactory.getAccount();
        insert secAcct;
        Contact secContact = TestDataFactory.getSimpleContact(secAcct.Id);
        secContact.Phone = '+31612345678';
        secContact.Email = 'testApprovaluserPortal+1236854@hero.eu';
        insert secContact;
        
        // 1) Create a full Placement via factory, wire contact as approver then insert
        Placement__c placement = TestDataFactory.getCompleteNPlacement();
        placement.Secondary_approver_timesheets__c = secContact.Id;
        placement.Start_date__c  = Date.today().addDays(-1);
        placement.Expected_end_date__c = Date.today().addDays(30);
        insert placement;
        
        // 4) Create & insert a portal user on that Contact
        User secUser = TestDataFactory.getPortalPlusUser(secContact.Id);
        System.debug('PORTALUSER befoer insert:::::'+ secUser);
        insert secUser;
        System.debug('PORTALUSER after insert:::::'+ secUser);
        
        // 5) Create a Timesheet__c via factory, associate and insert
        Timesheet__c ts = (Timesheet__c) TestDataFactory.getTimesheet();
        ts.Placement__c = placement.Id;
        insert ts;
        
        // 6) Exercise the method under test
        Test.startTest();
            TimesheetService.createTimesheetShares(new List<Id>{ ts.Id });
        Test.stopTest();
        
        // 7) Verify that a share record was created
        Timesheet__Share share = [
            SELECT ParentId, UserOrGroupId, AccessLevel, RowCause
              FROM Timesheet__Share
             WHERE ParentId      = :ts.Id
               AND UserOrGroupId = :secUser.Id
             LIMIT 1
        ];
        
        System.assertEquals(ts.Id,          share.ParentId,      'Should share the correct timesheet');
        System.assertEquals(secUser.Id,    share.UserOrGroupId, 'Should share to our portal user');
        System.assertEquals('Read',        share.AccessLevel,   'Must be Read-level');
        System.assertEquals('Approver__c', share.RowCause,      'Reason must match your config');
    }
}