trigger DossierItemDefinitionTrigger on Dossier_item_definition__c (before insert, after insert, before update, after update, before delete, after delete) {
    DossierItemDefinitionTriggerHandler handler = new DossierItemDefinitionTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute();
}