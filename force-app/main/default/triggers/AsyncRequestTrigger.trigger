trigger AsyncRequestTrigger on Async_Request__c (before insert, after insert, before update, after update) {
    AsyncRequestTriggerHandler handler = new AsyncRequestTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}