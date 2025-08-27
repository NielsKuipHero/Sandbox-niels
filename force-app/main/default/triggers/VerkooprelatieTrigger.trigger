trigger VerkooprelatieTrigger on Verkooprelatie__c (before insert, before update, after insert, after update, before delete, after delete) {
    VerkooprelatieTriggerHandler handler = new VerkooprelatieTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}