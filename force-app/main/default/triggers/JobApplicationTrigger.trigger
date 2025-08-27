trigger JobApplicationTrigger on cxsrec__cxsJob_application__c (after insert, after update) {
    
    //This trigger puts the status of the Job Application in the Placement. 
    
    Map<Id, Map<Id, cxsrec__cxsJob_application__c>> idMap = new Map<Id, Map<Id, cxsrec__cxsJob_application__c>>();
    Set<Id> jobIdSet = new Set<Id>();
    List<cxsrec__Placement__c> updatePlacement = new List<cxsrec__Placement__c>();
    
    for(cxsrec__cxsJob_application__c app : Trigger.New){
        if(app.cxsrec__Candidate__c != NULL && app.cxsrec__Position__c != NULL){
            jobIdSet.add(app.cxsrec__Position__c);
            Map<Id, cxsrec__cxsJob_application__c> tempMap = new Map<Id, cxsrec__cxsJob_application__c>();
            tempMap.put(app.cxsrec__Position__c, app);
            idMap.put(app.cxsrec__Candidate__c, tempMap);
        }
    }
    
    if(idMap.keySet().Size()>0){
        Set<Id> candidateIdSet = idMap.KeySet();
        for(cxsrec__Placement__c p : [SELECT Id, cxsrec__Candidate__c, HERO_Job_placement__c, Application_Status__c FROM cxsrec__Placement__c WHERE cxsrec__Candidate__c IN : candidateIdSet AND HERO_Job_placement__c IN :jobIdSet]){
            if(idMap.keySet().contains(p.cxsrec__Candidate__c)){
                if(idMap.get(p.cxsrec__Candidate__c).keySet().contains(p.HERO_Job_placement__c)){
                    if(p.Application_Status__c != idMap.get(p.cxsrec__Candidate__c).get(p.HERO_Job_placement__c).cxsrec__Status__c){ //cxsrec__Workflow_status__r.Name
                        p.Application_Status__c = idMap.get(p.cxsrec__Candidate__c).get(p.HERO_Job_placement__c).cxsrec__Status__c;
                        updatePlacement.add(p);   
                    }
                }
            }            
        }
        if(updatePlacement.size()>0){
            update updatePlacement;
        }
    }
    
}