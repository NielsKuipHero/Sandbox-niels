@istest
public with sharing class InteresseOverzichtContactControllerTest {

    @istest
    public static void testInteresses(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        insert c;

        Test.startTest();
        InteresseOverzichtContactController.InteresseWrapper wrapper = InteresseOverzichtContactController.getCurrentInteresse(c.Id);
        Test.stopTest();

        System.assert(wrapper != null);
    }

    
    @istest
    public static void testSearchInteresses(){
        Test.startTest();
        List<Interesse__c> tps = InteresseOverzichtContactController.getSearchResults('test', '[{"Id":"test"}]');
        Test.stopTest();

        System.assert(tps.size() == 0);
    }

    @istest
    public static void testNieuwInteresse(){
        User u = TestDataFactory.getSimpleUser();
        insert u;

        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        insert c;

        Test.startTest();
        InteresseOverzichtContactController.InteresseWrapper wrapper = InteresseOverzichtContactController.createNieuwInteresse(c.id, 'Tester', u.id);
        Test.stopTest();

        System.assert(wrapper != null);

    }
    
    @istest
    public static void testAddInteresse(){
        User u = TestDataFactory.getSimpleUser();
        insert u;

        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        insert c;

        Interesse__c interesse = TestDataFactory.getInteresse();
        insert interesse;

        Test.startTest();
        InteresseOverzichtContactController.InteresseWrapper wrapper = InteresseOverzichtContactController.addInteresse(c.Id, interesse.Id, u.id);
        Test.stopTest();

        System.assert(wrapper != null);

    }

    @istest
    public static void testDeleteInteresse(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        insert c;

        Interesse__c interesse = TestDataFactory.getInteresse();
        insert interesse;

        Account_Interesse__c ai = TestDataFactory.getAccountInteresse(acc, interesse);
        insert ai;

        Test.startTest();
        String result = InteresseOverzichtContactController.deleteInteresse(ai.id);
        Test.stopTest();

        System.assert(result == 'OK');
    }
}