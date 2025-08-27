trigger CongaContractTrigger on Conga_Contract__c (before insert, before update, after insert, after update) {
    CongaContractTriggerHandler handler = new CongaContractTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}