global with sharing class Soap_Cost_Unit {
    
    webservice static boolean sUpsert(List<VM_Cost_Unit>  costunits) {
        string accountId = '0010X00004N7wyOQAR';
        if(test.isRunningTest()) accountId = [SELECT id FROM Account WHERE Name = 'Test Account' LIMIT 1].id;
        
        //Create Cost center list to update
        //list<HERO_Cost_Unit__c> costerUnitsFromAccount = [SELECT id, name FROM HERO_Cost_Unit__c WHERE HERO_Account__c = :accountId];
        
        //Create Map instead
        Map<String, HERO_Cost_Unit__c> costUnitMap = new Map<String, HERO_Cost_Unit__c>();
        for(HERO_Cost_Unit__c cu : [SELECT id, name FROM HERO_Cost_Unit__c WHERE HERO_Account__c = :accountId]){
            costUnitMap.put(cu.name, cu);
        }
        
        //Loop through objects
        for(VM_Cost_Unit cs : costunits) {
            HERO_Cost_Unit__c cuToAdd = new HERO_Cost_Unit__c();
            //id idIfExists = listContains(costerUnitsFromAccount, cs.name.trim());
            //if(idIfExists != Null) {
            if(costUnitMap.containskey(cs.name.trim())){
                //if variable exist update
                //cuToAdd.Id = idIfExists;
                cuToAdd.Id = costUnitMap.get(cs.name.trim()).Id;
                if(cs.description != Null) cuToAdd.HERO_Description__c = cs.description.trim();
                if(cs.blocked != Null) cuToAdd.HERO_Blocked__c = cs.blocked;
                upsert cuToAdd;
            } else {
                // Create and insert new object
                cuToAdd.Name = cs.Name.trim();
                if(cs.description != Null) cuToAdd.HERO_Description__c = cs.description.trim();
                cuToAdd.HERO_Account__c = accountId;
                if(cs.blocked != Null){
                    cuToAdd.HERO_Blocked__c = cs.blocked;
                } else {
                    cuToAdd.HERO_Blocked__c = FALSE;
                }
                insert cuToAdd;
            }
        }
        return  true;
    }
    
    /*private static  Id listContains(list<HERO_Cost_Unit__c> source, string target) {
        Id id = null;
        for(HERO_Cost_Unit__c costunit : source) {
            if(costunit.Name == target) {
                id = costunit.Id;
                return id;
            }
        }
        return id;
    }*/
    
    global with sharing class VM_Cost_Unit {
        webservice string Name {get;set;}
        webservice string description {get;set;}
        webservice boolean blocked {get;set;}
    }
}