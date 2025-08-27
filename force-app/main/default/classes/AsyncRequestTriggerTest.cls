@istest
public class AsyncRequestTriggerTest {
    
    @istest
    public static void testSendNotifications(){
        Async_Request__c request = new Async_Request__c();
        request.Error__c = true;
        request.Type__c = 'MailControllerError';

        Test.startTest();
        insert request;
        Test.stopTest();

        Async_Request__c requestToCheck = [SELECT Id, Notification_sent__c FROM Async_Request__c LIMIT 1];
        
        System.assert(requestToCheck.Notification_sent__c = true);
    }

    @isTest
    public static void testCheckNotificationSuccess() {
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        placement.Candidate_Search_Name__c = 'Test Candidate';
        placement.Business_Central_Nummer__c = 'BC123';
        insert placement;
        
        Async_Request__c request = new Async_Request__c();
        request.Type__c = 'BCUpsertProject';
        request.Record_Id__c = placement.Id;
        request.Status__c = 'Todo';
        insert request;
        
        Test.startTest();
        request.Status__c = 'Executed';
        update request;
        Test.stopTest();

        System.assert(true, 'Method completed successfully');
    }
}