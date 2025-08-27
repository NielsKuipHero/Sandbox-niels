@istest
public class JobBatchSchedulerTest {
    
    @istest
    public static void testSchedule(){
        Test.startTest();
        new JobBatchScheduler().execute(null);
        Test.stopTest();
    }
}