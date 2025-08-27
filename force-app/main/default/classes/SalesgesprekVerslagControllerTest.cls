@istest
public class SalesgesprekVerslagControllerTest {
   
    @istest
    public static void testSaveGesprek(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        insert c;

        Opportunity opp = TestDataFactory.getOpportunity();
        opp.StageName = 'Research';
        opp.Stap__c = 'Algemene info';
        opp.AccountId = acc.id;
        insert opp;
    
        String witys = '[{"id":0,"name":"test","first":"Kostenbesparingen","second":"Vergroten flexibiliteit","third":"Dashboarding","fourth":"Compliancy","fifth":"Benchmark"},{"id":1,"name":"test2","first":"Kwaliteit externe verhogen","second":"Grip op contracten","third":"1 facturatiestroom","fourth":"Tijdbesparen","fifth":"Kennispartner"}]';
        Test.startTest();
        SalesgesprekVerslagController.handleSaveGesprek(witys, 'bereiken', 'probleemDefinitie', 'decisionMakingUnit', 'notitie', 'notitieWity', c.id, c.id, c.id, 'name', 'name', 'name', opp.id);
        Test.stopTest();

        List<Gespreksverslag__c> gsv = [SELECT id FROM Gespreksverslag__c];
        System.assert(gsv.size() == 3);
    }

    @istest
    public static void testsearch(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        insert c;

        Test.startTest();
        SalesgesprekVerslagController.search('te', new List<String>());
        Test.stopTest();

    }
}