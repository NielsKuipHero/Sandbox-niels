trigger PlacementTrigger on cxsrec__Placement__c (after insert, after update, before insert, before update, before delete, after delete) {
    if (ApexSwitchesState.oldPlacementTriggerEnabled) {
        PlacementTriggerHandler handler = new PlacementTriggerHandler(Trigger.operationType, Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        handler.execute(); 
    }
}


/*  NK: 13-3 Changed setup of trigger, removed below code. 
    if(Trigger.isBefore){
        if(Trigger.isInsert){

        //Before Trigger to check status of the job application and put it in the placement. Should not be a job application present before insert, but before update the status can be checked. 
        
        Map<Id,Map<Id,cxsrec__Placement__c>> idMap = new Map<Id,Map<Id,cxsrec__Placement__c>>();
        Set<Id> jobIdSet = new Set<Id>(); 
        for(cxsrec__Placement__c p : Trigger.New){
            if(p.cxsrec__Candidate__c != NULL && p.HERO_Job_placement__c != NULL){
                jobIdSet.add(p.HERO_Job_placement__c);
                Map<Id, cxsrec__Placement__c> tempMap = new Map<Id, cxsrec__Placement__c>();
                tempMap.put(p.HERO_Job_placement__c, p);
                idMap.put(p.cxsrec__Candidate__c, tempMap);
            }
        }
        
        if(idMap.keySet().size()>0){
            Set<Id> candidateIdSet = idMap.keySet();
            for(cxsrec__cxsJob_application__c app : [SELECT Id, cxsrec__Position__c, cxsrec__Candidate__c, CXSREC__STATUS__C FROM cxsrec__cxsJob_application__c WHERE cxsrec__Position__c IN :jobIdSet AND cxsrec__Candidate__c IN :candidateIdSet]){
                if(idMap.keySet().contains(app.cxsrec__Candidate__c)){
                    if(idMap.get(app.cxsrec__Candidate__c).keySet().contains(app.cxsrec__Position__c)){
                        idMap.get(app.cxsrec__Candidate__c).get(app.cxsrec__Position__c).Application_Status__c = app.cxsrec__Status__c;
                    }                    
                }                
            }
        }        
    } else if (Trigger.isAfter){
        //Update the status (active/inactive) from the profit project into the Candidate so a report can be made on the Candidates with active Profit Projects
        
       
    }    */