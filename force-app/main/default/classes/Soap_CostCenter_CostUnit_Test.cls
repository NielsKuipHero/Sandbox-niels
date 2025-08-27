@isTest
public class Soap_CostCenter_CostUnit_Test {
    
    public static List<Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit> init_Soap_CostCenter_CostUnit_Test(){
        List<Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit> listCostCenterCostUnit = new List<Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit>();
        
        for(integer i = 0; i<5; i++){
            Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit tempUnit = new Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit();
            tempUnit.costCenterName = 'Cost Center ' + i;
            tempUnit.costUnitName = 'Cost Unit ' + i;
            tempUnit.blocked = FALSE;
            listCostCenterCostUnit.add(tempUnit);
        }
        return listCostCenterCostUnit;
    }
    
    public static Account insertAccount(){
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        return acc;
    }
    
    public static void insertCostCenter(id accId){
        list<HERO_Cost_Center__c> tempList = new List<HERO_Cost_Center__c>();
        for(integer i = 0; i<5; i++){
        	HERO_Cost_Center__c hcc = new HERO_Cost_Center__c(name = 'Cost Center ' + i, HERO_Account__c = accId); 
        	tempList.add(hcc);      
        }
        insert tempList;
    }
    
    public static void insertCostUnit(id accId){
        List<HERO_Cost_Unit__c> tempList = new List<HERO_Cost_Unit__c>();
        for(integer i = 0; i<5; i++){
        	HERO_Cost_Unit__c hcu = new HERO_Cost_Unit__c(name = 'Cost Unit ' + i, HERO_Account__c = accId);
            tempList.add(hcu);
        }
        insert tempList;
    }   
    
    @isTest
    static void testUpsert(){
        Account acc = insertAccount();
        insertCostCenter(acc.id);
        insertCostUnit(acc.id);
        List<Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit> testList = new List<Soap_CostCenter_CostUnit.VM_CostCenter_CostUnit>();
        testList = init_Soap_CostCenter_CostUnit_Test();
        Soap_CostCenter_CostUnit.sUpsert(testList);
        //Match on second run
        Soap_CostCenter_CostUnit.sUpsert(testList);
    }
}