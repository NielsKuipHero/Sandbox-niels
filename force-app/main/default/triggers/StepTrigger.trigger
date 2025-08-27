trigger StepTrigger on cxsrec__cxsStep__c (after insert, after update, before insert, before update, before delete, after delete) {
    StepTriggerHandler handler = new StepTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}