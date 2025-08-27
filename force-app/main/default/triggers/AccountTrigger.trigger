trigger AccountTrigger on Account (before insert, after insert, before update, after update) {
    if (ApexSwitchesState.accountTriggerEnabled) {
        AccountTriggerHandler handler = new AccountTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        handler.execute();
    }
}