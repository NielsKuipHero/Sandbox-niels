@Istest
public with sharing class InteresseOverzichtControllerTest {
    @istest
    public static void testInteresses(){

        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Test.startTest();
        InteresseOverzichtController.InteresseWrapper wrapper = InteresseOverzichtController.getCurrentInteresse(acc.Id);
        Test.stopTest();

        System.assert(wrapper != null);
    }

    
    @istest
    public static void testSearchInteresses(){
        Test.startTest();
        List<Interesse__c> tps = InteresseOverzichtController.getSearchResults('test', '[{"Id":"test"}]');
        Test.stopTest();

        System.assert(tps.size() == 0);
    }

    
    @istest
    public static void testAddInteresse(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Interesse__c interesse = TestDataFactory.getInteresse();
        insert interesse;

        Test.startTest();
        InteresseOverzichtController.InteresseWrapper wrapper = InteresseOverzichtController.addInteresse(acc.Id, interesse.Id);
        Test.stopTest();

        System.assert(wrapper != null);

    }

    @istest
    public static void testDeleteInteresse(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Interesse__c interesse = TestDataFactory.getInteresse();
        insert interesse;

        Account_Interesse__c ai = TestDataFactory.getAccountInteresse(acc, interesse);
        insert ai;

        Test.startTest();
        String result = InteresseOverzichtController.deleteInteresse(ai.id);
        Test.stopTest();

        System.assert(result == 'OK');
    }
}