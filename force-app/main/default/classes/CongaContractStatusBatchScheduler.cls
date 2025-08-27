global with sharing class CongaContractStatusBatchScheduler  implements Schedulable {
    global void execute(SchedulableContext ctx) {
        CongaContractStatusBatch s = new CongaContractStatusBatch();
        Database.executeBatch(s, 200);
    }
}