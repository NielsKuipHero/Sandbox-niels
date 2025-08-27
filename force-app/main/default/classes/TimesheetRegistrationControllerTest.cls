@isTest
private class TimesheetRegistrationControllerTest {

    //==========================================================
    // Test Setup: Run once before test methods execute
    //==========================================================
    @testSetup
    static void setupTestData() {
        // Create a common Account and Contact.
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;
        
        Contact con = TestDataFactory.getSimpleContact(acc.Id);
        insert con;
        
        // Create a common Placement__c record and link it to the Contact using Professional__c.
        Placement__c pl = new Placement__c();
        pl.Professional__c = con.Id;
        pl.Start_date__c = Date.today().addDays(-1);
        pl.Expected_end_date__c = Date.today().addDays(1);
        insert pl;
        
        // Insert a Timesheet__c record linked to the Placement.
        Timesheet__c ts = new Timesheet__c();
        ts.Placement__c = pl.Id;
        insert ts;
        
        // Insert two Timesheet_entry__c records linked to the Timesheet.
        Timesheet_entry__c entryToday = new Timesheet_entry__c();
        entryToday.Timesheet__c = ts.Id;
        entryToday.Date__c = Date.today();
        
        Timesheet_entry__c entryTomorrow = new Timesheet_entry__c();
        entryTomorrow.Timesheet__c = ts.Id;
        entryTomorrow.Date__c = Date.today().addDays(1);
        
        insert new List<Timesheet_entry__c>{ entryToday, entryTomorrow };
    }
    
    //==========================================================
    // Helper Methods to retrieve shared test data
    //==========================================================
    private static Contact getTestContact() {
        return [SELECT Id FROM Contact LIMIT 1];
    }
    
    private static Placement__c getTestPlacement() {
        return [SELECT Id, Professional__c FROM Placement__c LIMIT 1];
    }
    
    private static Timesheet__c getTestTimesheet() {
        return [SELECT Id, Placement__c FROM Timesheet__c LIMIT 1];
    }
    
    //==========================================================
    // Test Methods for TimesheetRegistrationController
    //==========================================================
    
    @isTest 
    static void testGetPlacementsForContact() {
        Contact con = getTestContact();
        
        Test.startTest();
        List<Placement__c> placements = TimesheetRegistrationController.getPlacementsForContact(con.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, placements, 'Placements list should not be null');
    }
    
    @isTest 
    static void testGetTimesheetData() {
        Placement__c pl = getTestPlacement();
        Date entryDate = Date.today();
        
        Test.startTest();
        TimesheetDataWrapper wrapper = TimesheetRegistrationController.getTimesheetData(pl.Id, entryDate);
        Test.stopTest();
        
        System.assertNotEquals(null, wrapper, 'TimesheetDataWrapper should not be null');
    }
    
    
    @isTest 
    static void testSubmitTimesheet() {
        // Retrieve the shared Placement__c record and create a new Timesheet__c record linked to it.
        Placement__c pl = getTestPlacement();
        Timesheet__c ts = new Timesheet__c();
        ts.Placement__c = pl.Id;
        insert ts;
        
        Test.startTest();
        TimesheetRegistrationController.submitTimesheet(ts.Id);
        Test.stopTest();
    }
    
    @isTest 
    static void testSaveTimesheetEntries() {
        // Create dummy Timesheet_entry__c records for insert, update, and delete.
        Timesheet_entry__c entryToInsert = new Timesheet_entry__c();
        // Set any required fields for entryToInsert as needed.
        
        Timesheet_entry__c entryToUpdate = new Timesheet_entry__c();
        entryToUpdate.Date__c = Date.today();
        insert entryToUpdate;
        
        Timesheet_entry__c entryToDelete = new Timesheet_entry__c();
        entryToDelete.Date__c = Date.today();
        insert entryToDelete;
        
        Map<String, Timesheet_entry__c> insertMap = new Map<String, Timesheet_entry__c>{ 'ins1' => entryToInsert };
        Map<String, Timesheet_entry__c> updateMap = new Map<String, Timesheet_entry__c>{ 'upd1' => entryToUpdate };
        Map<String, Timesheet_entry__c> deleteMap = new Map<String, Timesheet_entry__c>{ 'del1' => entryToDelete };
        
        Test.startTest();
        Map<String, Timesheet_entry__c> result = 
            TimesheetRegistrationController.saveTimesheetEntries(insertMap, updateMap, deleteMap);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result map from saveTimesheetEntries should not be null');
    }
}