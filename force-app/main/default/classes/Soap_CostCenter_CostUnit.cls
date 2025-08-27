global with sharing class Soap_CostCenter_CostUnit {
    
    webservice static boolean sUpsert(List<VM_CostCenter_CostUnit>  vmcscu) {
        string accountId = '0010X00004N7wyOQAR';
        if(test.isRunningTest()) accountId = [SELECT id FROM Account WHERE Name = 'Test Account' LIMIT 1].id;
        
        for(VM_CostCenter_CostUnit cscu :  vmcscu) {
            list<HERO_Cost_Center_Cost_Unit__c> MatchingCostcenter = [SELECT id, HERO_Blocked__c FROM HERO_Cost_Center_Cost_Unit__c WHERE HERO_Account__c = :accountId AND HERO_Cost_Center__r.Name = :cscu.costCenterName AND HERO_Cost_Unit__r.Name = :cscu.costUnitName LIMIT 1];
            
            if(MatchingCostcenter.isEmpty()) {
                HERO_Cost_Center_Cost_Unit__c cscuToAdd = new HERO_Cost_Center_Cost_Unit__c();
                cscuToAdd.HERO_Cost_Center__c = [SELECT id FROM HERO_Cost_Center__c WHERE Name = :cscu.costCenterName LIMIT 1].Id ;
                cscuToAdd.HERO_Cost_Unit__c = [SELECT id FROM HERO_Cost_Unit__c WHERE Name =:cscu.costUnitName LIMIT 1].Id;
                if(cscu.blocked != Null){
                    cscuToAdd.HERO_Blocked__c = cscu.blocked;
                } else {
                    cscuToAdd.HERO_Blocked__c = false;
                }
                cscuToAdd.HERO_Account__c = accountId;
                insert cscuToAdd;
            } else if(cscu.blocked != Null && MatchingCostcenter[0].HERO_Blocked__c != cscu.blocked){
                MatchingCostcenter[0].HERO_Blocked__c = cscu.blocked;
                upsert MatchingCostcenter[0];
            }
        }
        return  true;
    }
    
    global with sharing class VM_CostCenter_CostUnit {
        webservice string costCenterName {get;set;}
        webservice string costUnitName{get;set;}
        webservice boolean blocked {get;set;}
    }
}