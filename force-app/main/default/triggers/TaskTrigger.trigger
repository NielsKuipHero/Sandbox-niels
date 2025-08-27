trigger TaskTrigger on Task (before insert, before update, after insert, after update) {
    TaskTriggerHandler handler = new TaskTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}