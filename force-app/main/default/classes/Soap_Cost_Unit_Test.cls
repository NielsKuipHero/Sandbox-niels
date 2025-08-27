@isTest
public class Soap_Cost_Unit_Test {

    public static List<Soap_Cost_Unit.VM_Cost_Unit> init_Soap_Cost_Unit_Test(){
        List<Soap_Cost_Unit.VM_Cost_Unit> ListCostUnits = new List<Soap_Cost_Unit.VM_Cost_Unit>();
        
        for(integer i = 0;i<5;i++){
            Soap_Cost_Unit.VM_Cost_Unit tempCostUnit = new Soap_Cost_Unit.VM_Cost_Unit();
            tempCostUnit.Name = 'Cost Unit ' + i;
            tempCostUnit.description = 'Description ' + i;
            tempCostUnit.blocked = FALSE;
            ListCostUnits.add(tempCostUnit);
        }
        
        return ListCostUnits;
    }
    
    public static Account insertAccount(){
		Account acc = new Account(Name = 'Test Account');
        insert acc;
        return acc;
    }
    
    @isTest
    static void testUpsert(){
        insertAccount();
        List<Soap_Cost_Unit.VM_Cost_Unit> testList = new List<Soap_Cost_Unit.VM_Cost_Unit>();
        testList = init_Soap_Cost_Unit_Test();
        Soap_Cost_Unit.sUpsert(testList);
        //Second loop for a match
        Soap_Cost_Unit.sUpsert(testList);
    }

}