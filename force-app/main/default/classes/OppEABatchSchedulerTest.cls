@istest
public class OppEABatchSchedulerTest {

    @istest
    public static void testSchedule(){
        Test.startTest();
        new OppEABatchScheduler().execute(null);
        Test.stopTest();
    }
 
}