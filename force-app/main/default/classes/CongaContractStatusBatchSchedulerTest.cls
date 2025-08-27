@istest
public  class CongaContractStatusBatchSchedulerTest {
    @IsTest
    public static void testCongaContractStatusBatchScheduler() {
        Test.startTest();
        new CongaContractStatusBatchScheduler().execute(null);
        Test.stopTest();
    }
}