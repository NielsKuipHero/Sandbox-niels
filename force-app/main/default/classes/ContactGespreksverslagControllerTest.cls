@istest
public class ContactGespreksverslagControllerTest {

    @istest
    public static void testGetWrapper(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        insert c;

        Test.startTest();
        ContactGespreksverslagController.Wrapper wrapper = ContactGespreksverslagController.getWrapper(c.id);
        Test.stopTest();

        System.assert(wrapper != null);
    }


    @istest
    public static void testHandleSave(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        insert c;

        Test.startTest();
        ContactGespreksverslagController.handleSave(c.id, 'note', 'Hot', 'Superfan', '', true, true);
        Test.stopTest();

        Gespreksverslag__c gv = [SELECT id FROM Gespreksverslag__c LIMIT 1];
        System.assert(gv != null);
    }
}