trigger OpportunityTrigger on Opportunity (before insert, before update, after update) {
        OpportunityTriggerHandler handler = new OpportunityTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        handler.execute(); 
}