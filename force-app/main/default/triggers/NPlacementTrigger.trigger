trigger NPlacementTrigger on Placement__c (after insert, after update, before insert, before update, before delete, after delete) {
    
    TriggerContext triggerContext = new TriggerContext(
        Trigger.operationType, 
        Trigger.new, 
        Trigger.old, 
        Trigger.newMap, 
        Trigger.oldMap
    );

    if (ApexSwitchesState.placementTriggerEnabled) {
        NPlacementTriggerHandler handler = new NPlacementTriggerHandler(triggerContext);
        handler.execute(); 
    }
}