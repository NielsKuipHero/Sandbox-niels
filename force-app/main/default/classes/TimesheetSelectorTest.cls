@isTest
private class TimesheetSelectorTest {

    @testSetup
    static void setupTestData() {
        // Create a Placement__c record.
        Placement__c placement = new Placement__c();
        placement.Start_date__c  = Date.today().addDays(-1);
        placement.Expected_end_date__c = Date.today().addDays(30);
        // (Populate any required fields on Placement__c as necessary)
        insert placement;
        
        // Create a Timesheet__c record linked to the Placement.
        Timesheet__c ts = new Timesheet__c();
        ts.Placement__c = placement.Id;
        // Set Start_date__c and End_date__c so that today's date falls within this range.
        ts.Start_date__c = Date.today().addDays(-1);
        ts.End_date__c   = Date.today().addDays(100);
        insert ts;
        
        // Create a Timesheet_entry__c record linked to the Timesheet.
        Timesheet_entry__c tse = new Timesheet_entry__c();
        tse.Timesheet__c = ts.Id;
        tse.Date__c = Date.today();
        // (Populate additional required fields if needed)
        insert tse;
        
        // Insert a Placement_Timesheet_Entry_Specification__c record linked to the Placement.
        Placement_Timesheet_Entry_Specification__c spec = new Placement_Timesheet_Entry_Specification__c();
        spec.Placement__c = placement.Id;
        // (Populate additional required fields if needed)
        insert spec;
        
        // Create the parent Rate_Percentage__c record.
        Rate_Percentage__c parentRate = new Rate_Percentage__c();
        parentRate.Name = 'Test Rate Percentage';
        insert parentRate;
        
        // Insert a Placement_Rate_Percentage__c record linked to the Placement and the parent rate record.
        Placement_Rate_Percentage__c rate = new Placement_Rate_Percentage__c();
        rate.Placement__c = placement.Id;
        rate.Rate_percentage__c = parentRate.Id;
        // (Populate additional required fields if needed)
        insert rate;
    }
    
    @isTest
    static void testGetTimesheetDataForPlacementByDate() {
        // Retrieve the Placement__c record including its child relationships.
        Placement__c placement = [SELECT Id, 
            (SELECT Id FROM Timesheets__r WHERE Start_date__c <= :Date.today() AND End_date__c >= :Date.today()),
            (SELECT Id, Timesheet_entry_specification__c FROM Placement_Timesheet_Entry_Specifications__r),
            (SELECT Id, Rate_percentage__c FROM Placement_Rate_Percentages__r)
            FROM Placement__c 
            LIMIT 1];
        
        // Call the selector, passing today's date as the entry date.
        List<Placement__c> results = TimesheetSelector.getTimesheetDataForPlacementByDate(placement.Id, Date.today());
        
        System.assertNotEquals(0, results.size(), 'Selector should return at least one placement.');
        
        Placement__c resultPlacement = results[0];
        
        System.assertNotEquals(null, resultPlacement.Timesheets__r, 'Timesheets__r should be populated.');
        System.assert(resultPlacement.Timesheets__r.size() > 0, 'There should be at least one Timesheet__c record.');
        
        System.assertNotEquals(null, resultPlacement.Placement_Timesheet_Entry_Specifications__r, 'Specification child records should be populated.');
        System.assert(resultPlacement.Placement_Timesheet_Entry_Specifications__r.size() > 0, 'There should be at least one specification record.');
        
        System.assertNotEquals(null, resultPlacement.Placement_Rate_Percentages__r, 'Rate percentage child records should be populated.');
        System.assert(resultPlacement.Placement_Rate_Percentages__r.size() > 0, 'There should be at least one rate percentage record.');
    }

}