@istest
public class ContactOverviewControllerTest {
    
    @istest
    public static void testContactOverviewController(){
        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        insert c;

        Gespreksverslag__c verslag = TestDataFactory.getGespreksverslag();
        verslag.Contact_1__c = c.id;
        insert verslag;

        Gespreksverslag__c verslag1 = TestDataFactory.getGespreksverslag();
        verslag1.Contact_1__c = c.id;
        insert verslag1;

        Task task = new Task();
        task.WhoId = c.id;
        task.Priority = '1';
        insert task;

        Test.startTest();
        ContactOverviewController.getTimeLineItemsContact(c.id);
        Test.stopTest();
    }
}