trigger DocumentationTrigger on Documentation__c (before insert, after insert, before update, after update, before delete, after delete) {
    TriggerContext context = new TriggerContext(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);

    DocumentationTriggerHandler handler = new DocumentationTriggerHandler(context);
    handler.execute();
}