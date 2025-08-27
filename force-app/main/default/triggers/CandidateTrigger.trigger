trigger CandidateTrigger on cxsrec__cxsCandidate__c (after insert, after update, before delete) {
    CandidateTriggerHandler handler = new CandidateTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
    handler.execute();
    
    //REMOVED BY Niels Kuip
    //REASON: No longer necessary
    /* 
    //Makes sure the relationship from candidate to contact goes both ways, also update Profit project status if applicable. 
    Map<Id,cxsrec__cxsCandidate__c> contactIds = new Map<Id,cxsrec__cxsCandidate__c>();
    
    for(cxsrec__cxsCandidate__c ca : Trigger.new){
        if(ca.HERO_is_also_contact__c != NULL){
            contactIds.put(ca.HERO_is_also_contact__c, ca);
        }
    }

    if(contactIds.keySet().size()>0){
        List<Contact> updateContacts = new List<Contact>();
        Set<Id> ids = contactIds.keySet();
        for(Contact co : [SELECT id, HERO_is_also_candidate__c, Actief_project_in_profit__c FROM Contact WHERE id IN :ids]){
            if(co.HERO_is_also_candidate__c != contactIds.get(co.Id).Id || co.Actief_project_in_profit__c != contactIds.get(co.Id).Actief_project_in_profit__c){
                co.HERO_is_also_candidate__c = contactIds.get(co.Id).Id;
                co.Actief_project_in_profit__c = contactIds.get(co.Id).Actief_project_in_profit__c;
                updateContacts.add(co);
            }
        }
        if(updateContacts.size()>0){
            Update updateContacts;
        }
    }*/
}