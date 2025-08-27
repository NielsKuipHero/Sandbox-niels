global class PlacementStatusBatchScheduler implements Schedulable {
    global void execute(SchedulableContext ctx) {
        PlacementStatusBatch s = new PlacementStatusBatch();
        Database.executeBatch(s, 1);
    }
}