trigger DossierItemTrigger on Dossier_item__c (before insert, after insert, before update, after update, before delete, after delete) {
    TriggerContext triggerContext = new TriggerContext(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    if (ApexSwitchesState.dossierItemTriggerEnabled) {
        DossierItemTriggerHandler handler = new DossierItemTriggerHandler(triggerContext);
        handler.execute();
    }
}