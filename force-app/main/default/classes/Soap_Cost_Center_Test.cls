@isTest
public class Soap_Cost_Center_Test {
    
    public static List<Soap_Cost_Center.VM_Cost_Center> init_Soap_Cost_Center_Test(){
        List<Soap_Cost_Center.VM_Cost_Center> ListCostCenters = new List<Soap_Cost_Center.VM_Cost_Center>();
                
        for(integer j = 0; j<5;j++){
            Soap_Cost_Center.VM_Cost_Center tempCostCenter = new Soap_Cost_Center.VM_Cost_Center();
            tempCostCenter.Name = 'Cost Center ' + j;
            tempCostCenter.description = '000' + j; //add description to match with Cost Center Custom Object
            tempCostCenter.blocked = FALSE;
            
            List<Soap_Cost_Center.VM_Cost_Center_Approver> ListCostCenterApprovers = new List<Soap_Cost_Center.VM_Cost_Center_Approver>();
            for(integer i = 0;i<2;i++){
                Soap_Cost_Center.VM_Cost_Center_Approver tempApprover = new Soap_Cost_Center.VM_Cost_Center_Approver();
                tempApprover.name = 'gebruiker' + i;
                tempApprover.code = '123';
                tempApprover.email = 'gebruiker' + i +  '@hero.eu';
                tempApprover.costcenterId = '';
                tempApprover.level = 1;
                tempApprover.blocked = FALSE;                
                ListCostCenterApprovers.add(tempApprover);
            }
            
            tempCostCenter.costCenterApprovers = ListCostCenterApprovers;
            ListCostCenters.add(tempCostCenter);
        }
        return ListCostCenters;        
    }
    
    public static Account insertAccount(){
		Account acc = new Account(Name = 'Test Account');
        insert acc;
        return acc;
    }
    
    @isTest
    static void testGet(){
        Account acc = insertAccount();
        System.debug(Soap_Cost_Center.sGet(acc.id));
    }
    
    @isTest
    static void testUpsert(){
        insertAccount();
        List<Soap_Cost_Center.VM_Cost_Center> testList = new List<Soap_Cost_Center.VM_Cost_Center>();
        testList = init_Soap_Cost_Center_Test();
        Soap_Cost_Center.sUpsert(testList);
        //Second time there should be a match
        Soap_Cost_Center.sUpsert(testList);
    }
    

    
}