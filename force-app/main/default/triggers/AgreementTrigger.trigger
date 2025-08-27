trigger AgreementTrigger on Agreement__c (before insert, before update, after insert, after update) {
    if (ApexSwitchesState.agreementTriggerEnabled) {
        AgreementTriggerHandler handler = new AgreementTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        handler.execute(); 
    }
}