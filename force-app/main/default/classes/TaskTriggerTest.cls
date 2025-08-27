@istest
public class TaskTriggerTest {
    
    @istest
    public static void testSetLastCallDate(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        c.HERO_Type__c = 'Warm';
        insert c;

        Task t = new Task();
        t.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Task').getRecordTypeId();
        t.Subject = 'test';
        t.WhoId = c.Id;
        t.Priority = 'Normal';

        Test.startTest();
        insert t;
        Test.stopTest();

    }
}