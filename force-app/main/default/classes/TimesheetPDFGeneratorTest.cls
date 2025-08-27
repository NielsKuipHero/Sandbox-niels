@IsTest
public with sharing class TimesheetPDFGeneratorTest {

    @TestSetup
    static void makeData(){
        // Create Contact
        Contact c = TestDataFactory.getContact();
        insert c;

        // Create Timesheet
        Timesheet__c ts = TestDataFactory.getTimesheetComplete(c.Id);
        insert ts;

        // Create TimesheetEntries
        List<Timesheet_entry__c> tse = TestDataFactory.getTimesheetEntries(ts.id);
        insert tse;
    }

    @isTest
    static void testGeneratePDFForSingleTimesheet() {
        // Retrieve the Timesheet record inserted in TestSetup.
        Timesheet__c ts = [SELECT Id FROM Timesheet__c LIMIT 1];

        // Build a request list containing one request.
        TimesheetPDFGenerator.Request req = new TimesheetPDFGenerator.Request();
        req.timesheetId = String.valueOf(ts.Id);
        List<TimesheetPDFGenerator.Request> reqList = new List<TimesheetPDFGenerator.Request>{ req };

        Test.startTest();
            List<TimesheetPDFGenerator.Response> responses = TimesheetPDFGenerator.generatePDF(reqList);
        Test.stopTest();

        // Assert that one response is returned and contains a non-null ContentVersion Id.
        System.assertEquals(1, responses.size(), 'One response should be returned.');
        TimesheetPDFGenerator.Response res = responses[0];
        System.assertNotEquals(null, res.contentVersionId, 'Response should have a non-null contentVersionId.');
        
        // Query the inserted ContentVersion record.
        ContentVersion cv = [
            SELECT Id, Title, ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :res.contentVersionId LIMIT 1
        ];
        System.assertEquals('timesheet_' + req.timesheetId, cv.Title, 'The ContentVersion title should match the naming pattern.');
        
        // Query and verify that a ContentDocumentLink exists linking the file to the Timesheet.
        ContentDocumentLink cdl = [
            SELECT LinkedEntityId, ShareType, Visibility
            FROM ContentDocumentLink 
            WHERE ContentDocumentId = :cv.ContentDocumentId 
            AND LinkedEntityId = :ts.Id
            LIMIT 1
        ];
        System.assertNotEquals(null, cdl, 'Expected a ContentDocumentLink linking the file to the Timesheet was not found.');
        System.assertEquals('V', cdl.ShareType, 'The ShareType should be "V" for Viewer.');
        System.assertEquals('InternalUsers', cdl.Visibility, 'The Visibility should be "InternalUsers".');
    }

    @isTest
    static void testGeneratePDFForMultipleRequests() {
        // Retrieve the Timesheet record from TestSetup.
        Timesheet__c ts = [SELECT Id FROM Timesheet__c LIMIT 1];

        // Build a request list with two requests (using the same Timesheet record for simplicity).
        TimesheetPDFGenerator.Request req1 = new TimesheetPDFGenerator.Request();
        req1.timesheetId = String.valueOf(ts.Id);
        TimesheetPDFGenerator.Request req2 = new TimesheetPDFGenerator.Request();
        req2.timesheetId = String.valueOf(ts.Id);
        
        List<TimesheetPDFGenerator.Request> reqList = new List<TimesheetPDFGenerator.Request>{ req1, req2 };

        Test.startTest();
            List<TimesheetPDFGenerator.Response> responses = TimesheetPDFGenerator.generatePDF(reqList);
        Test.stopTest();

        // Assert that two responses are returned.
        System.assertEquals(2, responses.size(), 'Two responses should be returned when two requests are passed.');

        // Query for the ContentVersion records that were created.
        Set<Id> cvIds = new Set<Id>();
        for(TimesheetPDFGenerator.Response res : responses) {
            System.assertNotEquals(null, res.contentVersionId, 'Response should have a non-null contentVersionId.');
            cvIds.add(res.contentVersionId);
        }
        List<ContentVersion> cvs = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id IN :cvIds];
        System.assertEquals(2, cvs.size(), 'Two distinct ContentVersion records should be created.');

        // Confirm that each ContentVersion has the proper title naming convention.
        for (ContentVersion cv : cvs) {
            System.assert(cv.Title.contains(String.valueOf(ts.Id)), 'ContentVersion title should include the Timesheet Id.');
        }
    }
}