@isTest
private class YoobiCallTest {
    @TestSetup
    static void setupTestData() {
        // Create test professional (Contact)
        Contact professional = new Contact(
            FirstName = 'Test',
            LastName = 'Professional',
            Email = 'test@example.com',
            Business_Central_Number__c = 'TEST001',
            Allow_overtime_in_Yoobi__c = true
        );
        insert professional;

        // Create test contact for Approver_timesheets
        Contact approver = new Contact(
            FirstName = 'Test',
            LastName = 'Approver',
            Email = 'approver@test.com'
        );
        insert approver;

        // Create test Customer (Account)
        Account customer = new Account(
            Name = 'Test Customer',
            Yoobi_organization_id__c = 'TESTORG001'
        );
        insert customer;

        // Create test placement
        Placement__c placement = new Placement__c(
            Professional__c = professional.Id,
            Customer__c = customer.Id,
            Approver_timesheets__c = approver.Id,
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(3),
            Time_registration_via__c = 'Yoobi',
            Business_Central_Number__c = 'TESTPL001',
            Candidate_search_Name__c = 'Test Candidate Search'
        );
        insert placement;
    }

    @isTest
    static void testPlacementIsReadyToBeUpsertedInYoobi() {
        Placement__c placement = [
            SELECT Id, Professional__r.Email,
                   Approver_timesheets__c, Approver_timesheets__r.Email,
                   Start_date__c, Time_registration_via__c,
                   Business_Central_Number__c, End_date__c
            FROM Placement__c 
            LIMIT 1
        ];

        Test.startTest();
        Boolean isReady = YoobiCall.placementIsReadyToBeUpsertedInYoobi(placement);
        Test.stopTest();

        System.assert(isReady, 'Placement should be ready for Yoobi upsert');
    }

    @isTest
    static void testScheduledExecution() {
        Test.startTest();
        String jobId = System.schedule('Test Yoobi Job', 
            '0 0 23 * * ?', 
            new YoobiCall());
        Test.stopTest();

        // Verify the scheduled job was created
        List<CronTrigger> cronTriggers = [
            SELECT Id, CronExpression 
            FROM CronTrigger 
            WHERE Id = :jobId
        ];
        System.assertEquals(1, cronTriggers.size(), 'Job should be scheduled');
    }

    @isTest
    static void testUpsertProjectInYoobi() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new YoobiCalloutMock());
        
        Test.startTest();
        YoobiCall.upsertProjectInYoobi(placement.Id);
        Test.stopTest();
    }

    @isTest
    static void testUpsertEmployeeInYoobi() {
        Contact professional = [SELECT Id FROM Contact WHERE Business_Central_Number__c = 'TEST001' LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new YoobiCalloutMock());
        
        Test.startTest();
        YoobiCall.upsertEmployeeInYoobi(professional.Id);
        Test.stopTest();
    }

    @isTest
    static void testUpsertCustomerInYoobi() {
        Account customer = [SELECT Id FROM Account WHERE Yoobi_organization_id__c = 'TESTORG001' LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new YoobiCalloutMock());
        
        Test.startTest();
        YoobiCall.upsertCustomerInYoobi(customer.Id);
        Test.stopTest();
    }

    // Mock HTTP response for Yoobi API calls
    private class YoobiCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testYoobiCallException() {
        Test.setMock(HttpCalloutMock.class, new YoobiErrorCalloutMock());
        
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        
        Test.startTest();
        try {
            YoobiCall.upsertProjectInYoobi(placement.Id);
            System.assert(false, 'Should have thrown an exception');
        } catch (YoobiCall.YoobiCallException e) {
            System.assert(e.getMessage().contains('Failed to upsert record in Yoobi'), 
                'Exception message should indicate failed upsert');
        }
        Test.stopTest();
    }

    // Mock HTTP response for error scenarios
    private class YoobiErrorCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"error": "Invalid request"}');
            res.setStatusCode(400);
            return res;
        }
    }
}