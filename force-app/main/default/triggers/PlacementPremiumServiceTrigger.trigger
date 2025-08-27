trigger PlacementPremiumServiceTrigger on Placement_premium_services__c (before insert, after insert, before update, after update, before delete, after delete) {
    TriggerContext triggerContext = new TriggerContext(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    PlacementPremiumServiceTriggerHandler handler = new PlacementPremiumServiceTriggerHandler(triggerContext);
    handler.execute();
}