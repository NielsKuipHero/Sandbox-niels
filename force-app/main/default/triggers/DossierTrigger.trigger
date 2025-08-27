trigger DossierTrigger on Dossier__c (before insert, before update, after insert, after update, before delete, after delete) {
    TriggerContext triggerContext = new TriggerContext(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    if (ApexSwitchesState.dossierTriggerEnabled) {
        DossierTriggerHandler handler = new DossierTriggerHandler(triggerContext);
        handler.execute(); 
    }
}