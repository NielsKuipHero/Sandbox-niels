@IsTest
public class Test_ProfitProject {
    
    @istest
    static void testUpdate(){        
        cxsrec__Placement__c pl = TestDataFactory.getPlacement();
        insert pl;
        ProfitProject.updateBrokering();
        ProfitProject.updateProjects();
    }
    
    @isTest
    static void TestProfitCount(){
        ProfitCount.retrieveProfitCount();
    }
    
    @isTest
    static void testProfitForecast(){
        List<ProfitWorkdays__c> dayList = new List<ProfitWorkdays__c>();
        For(Integer year=Date.today().Year()-1; year<=Date.today().Year()+1; year++ ){
            for(Integer month=1; month<13; month++){
                daylist.add(new ProfitWorkdays__c(Name=year+'-'+month, Year__c=year, Month__c=month, Workdays__c=(Integer)18));
            }
        }
        insert dayList;
        profitForecast.retrieveProfitRealization();
    }
    
    @isTest
    static void testMargins(){
        ProfitBilledMargin.retrieveTeamMargins();
		ProfitBilledMargin.retrieveCustomerMargins();
    }
    

}