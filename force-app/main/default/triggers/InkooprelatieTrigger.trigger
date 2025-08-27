trigger InkooprelatieTrigger on Inkooprelatie__c (before insert, before update, after insert, after update, before delete, after delete) {
    InkooprelatieTriggerHandler handler = new InkooprelatieTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}