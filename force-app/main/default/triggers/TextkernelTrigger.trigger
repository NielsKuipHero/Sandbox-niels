trigger TextkernelTrigger on Textkernel1__ImportedCandidate__c (before insert, before update, after insert, after update) {
    TextkernelTriggerHandler handler = new TextkernelTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute(); 
}