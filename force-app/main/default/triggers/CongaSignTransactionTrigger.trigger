trigger CongaSignTransactionTrigger on APXT_CongaSign__Transaction__c (before insert, before update, after insert, after update) {
    TriggerContext context = new TriggerContext(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    NCongaSignTransactionTriggerHandler handler = new NCongaSignTransactionTriggerHandler(context);
    handler.execute(); 
}