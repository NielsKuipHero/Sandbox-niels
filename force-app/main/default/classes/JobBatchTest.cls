@istest
public class JobBatchTest {

    @istest
    public static void testJobBatch(){
        cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
        job.Name = 'test testtesttest test';
        job.cxsrec__Position_name__c = 'test testtesttest test';
        job.cxsrec__Status__c = 'Beschikbaar om over te nemen';
        job.HERO_External_deadline__c = DateTime.now().addDays(-1);
        insert job;

        Test.startTest();
        JobBatch batch = new JobBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        cxsrec__cxsPosition__c newJob = [SELECT Id, cxsrec__Status__c FROM cxsrec__cxsPosition__c LIMIT 1];
        System.assert(newJob.cxsrec__Status__c == 'Niet opgepakt');
    }

}