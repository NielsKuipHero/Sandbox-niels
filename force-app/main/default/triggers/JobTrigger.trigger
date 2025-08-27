trigger JobTrigger on cxsrec__cxsPosition__c (before insert, after insert, before update, after update) {

    JobTriggerHandler handler = new JobTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}