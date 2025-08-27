trigger EmailMessageTrigger on EmailMessage (before insert, before update, after insert, after update, before delete, after delete) {
    TriggerContext context = new TriggerContext(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    EmailMessageTriggerHandler handler = new EmailMessageTriggerHandler(context);
    handler.execute(); 
}