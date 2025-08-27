@istest
public class PlacementStatusBatchSchedulerTest {
    @IsTest
    public static void testPlacementStatusBatchScheduler() {
        Test.startTest();
        new PlacementStatusBatchScheduler().execute(null);
        Test.stopTest();
    }
}