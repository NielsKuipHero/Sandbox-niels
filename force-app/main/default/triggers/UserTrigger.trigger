trigger UserTrigger on User (before insert, after insert, before update, after update, before delete, after delete) {
    if (ApexSwitchesState.userTriggerEnabled) {
        UserTriggerHandler handler = new UserTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        handler.execute();
    }
}