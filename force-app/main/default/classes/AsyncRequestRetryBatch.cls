public class AsyncRequestRetryBatch implements Database.Batchable<sObject>, Schedulable {
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Status__c, Attempts__c, Type__c, Record_Id__c
            FROM Async_Request__c 
            WHERE Status__c = 'Locked' 
            AND Type__c IN ('BCNewProjectRequest', 'BCUpsertProject', 'BCUpsertJobPrices', 'BCUpsertVendor', 'BCUpsertResource', 'BCUpsertCustomer')
        ]);
    }
    
    public void execute(Database.BatchableContext BC, List<Async_Request__c> scope) {
        List<Async_Request__c> recordsToUpdate = new List<Async_Request__c>();
        
        for (Async_Request__c asyncRequest : scope) {
            asyncRequest.Status__c = 'Todo';
            asyncRequest.Attempts__c = 0;
            recordsToUpdate.add(asyncRequest);
        }
        
        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        QueueableHandler.enqueueRecords(null);
        
    }
    
    // Schedulable interface implementation
    public void execute(SchedulableContext SC) {
        Database.executeBatch(this);
    }
}