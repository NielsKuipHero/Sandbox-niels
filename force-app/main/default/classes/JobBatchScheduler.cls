global class JobBatchScheduler implements Schedulable{

    global void execute(SchedulableContext sc){
        JobBatch batch = new JobBatch();
        Id batchprocessid = Database.executeBatch(batch);
    }
}