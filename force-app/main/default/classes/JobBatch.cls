global class JobBatch implements Database.Batchable<SObject>{
    global Database.QueryLocator start(Database.BatchableContext context) {
        String query = 'SELECT Id FROM cxsrec__cxsPosition__c WHERE HERO_External_deadline__c < TODAY AND cxsrec__Status__c = \'Beschikbaar om over te nemen\'';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext context, List<cxsrec__cxsPosition__c> scope) {
        List<cxsrec__cxsPosition__c> jobsToUpdate = new List<cxsrec__cxsPosition__c>();
        for(cxsrec__cxsPosition__c job : scope){
            job.cxsrec__Status__c = 'Niet opgepakt';
            jobsToUpdate.add(job);
        }

        update jobsToUpdate;
    }

    global void finish(Database.BatchableContext context) {

    }   
}