@istest
public class OppBannerControllerTest {

    @istest 
    public static void testGetPicklistvalues(){
        Opportunity opp = TestDataFactory.getOpportunity();
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        opp.StageName = 'Research';
        opp.Verwachte_omzet_per_jaar__c = 12;
        opp.Verwacht_aantal_inzetten_per_jaar__c = 12;
        opp.AccountId = acc.id;
        insert opp;

        Test.startTest();
        OppBannerController.PicklistWrapper wrapper = OppBannerController.getPicklistValues(opp.id);
        Test.stopTest();

        System.assert(wrapper != null);
    }

    @istest 
    public static void testUpdateStep(){
        Opportunity opp = TestDataFactory.getOpportunity();
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;
        opp.StageName = 'Research';
        opp.Verwachte_omzet_per_jaar__c = 12;
        opp.Verwacht_aantal_inzetten_per_jaar__c = 12;
        opp.AccountId = acc.id;

        opp.Stap__c = 'Recap';
        insert opp;

        Test.startTest();
        String response = OppBannerController.updateStep(opp.id, 'Recap');
        Test.stopTest();

        System.assert(response != null);
    }

    
}