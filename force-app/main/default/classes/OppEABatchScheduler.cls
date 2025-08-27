global class OppEABatchScheduler implements Schedulable{
    global void execute(SchedulableContext sc){
        OppEABatch batch = new OppEABatch();
        Id batchprocessid = Database.executeBatch(batch);
    }
}