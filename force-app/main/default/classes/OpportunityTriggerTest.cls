@istest
public class OpportunityTriggerTest {
    
    @istest
    public static void testOppTriggerCounter(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Opportunity opp = TestDataFactory.getOpportunity();
        opp.Name = 'test';
        opp.Verwacht_aantal_inzetten_per_jaar__c = 100;
        opp.Verwachte_omzet_per_jaar__c = 1000000;
        opp.Prijsvoorstel_In_Percentage__c = 1;
        opp.Prijs_Type__c = 'Percentage';
        opp.AccountId = acc.id;
        insert opp;

        Opportunity_Module_Price__c omp = new Opportunity_Module_Price__c();
        omp.Name = 'Name';
        omp.Value__c = 'test';
        omp.FieldName__c = 'Name';
        omp.Price__c = 0.25;
        insert omp;
        AntiRecursionCheck.firstRun = true;
        Test.startTest();
        update opp;
        Test.stopTest();

        Opportunity newOpp = [SELECT Name, Berekende_Prijs__c FROM Opportunity WHERE id = :opp.id LIMIT 1];

        System.assert(newOpp.Berekende_Prijs__c == 0.25);
    }
}