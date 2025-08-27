trigger ContactTrigger on Contact (before insert, before update, after insert, after update) {
	ContactTriggerHandler handler = new ContactTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute();
}
// trigger ContactTrigger on Contact (after insert, after update) {
	
//     Map<Id,Id> candidateIds = new Map<Id,Id>();
    
//     for(contact co : Trigger.new){
//         if(co.HERO_is_also_candidate__c != NULL){
//             candidateIds.put(co.HERO_is_also_candidate__c, co.Id);
//         }
//     }
    
//     if(candidateIds.keySet().size()>0){
//         List<cxsrec__cxsCandidate__c> updateCandidates = new List<cxsrec__cxsCandidate__c>();
//         Set<Id> ids = candidateIds.keySet();
//         for(cxsrec__cxsCandidate__c ca : [SELECT id, HERO_is_also_contact__c FROM cxsrec__cxsCandidate__c WHERE id IN :ids]){
//             if(ca.HERO_is_also_contact__c != candidateIds.get(ca.Id)){
//                 ca.HERO_is_also_contact__c = candidateIds.get(ca.Id);
//                 updateCandidates.add(ca);
//             }
//         }
//         if(updateCandidates.size()>0){
//             Update updateCandidates;
//         }
//     }
// }