@IsTest
public with sharing class NExtensionReminderEmailBatchTest {
    
    @istest
    public static void testBatchExtensionsSwitchDisabled() {
        Account acc = TestdataFactory.getAccount();
        insert acc;

        Contact contactInternal = TestdataFactory.getSimpleContact(acc.Id);
        contactInternal.Email = 'test@ExtensionReminderEmailBatchTest2.com';
        insert contactInternal;

        Account customer = TestdataFactory.getAccount();
        customer.Extension_reminder_internal__c = contactInternal.Id;
        customer.Start_extension_reminders__c = 1;
        customer.Start_extension_reminders_internal__c = 1;
        customer.Name = 'testBatchExtensionsSwitchDisabled';
        insert customer;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        contact.Email = 'test@ExtensionReminderEmailBatchTest.com';
        insert contact;

        Placement__c placement = TestdataFactory.getNPlacement();
        placement.Hiring_manager__c = contact.Id;
        placement.End_date__c = null;
        placement.Expected_end_date__c = Date.today().addDays(1);
        placement.Customer__c = customer.Id;
        insert placement;

        Test.startTest();
        NExtensionReminderEmailBatch batch = new NExtensionReminderEmailBatch();
        Database.executeBatch(batch);
        Test.stopTest();
    }

    @istest
    public static void testBatchExtensionsSetContent() {
        Account acc = TestdataFactory.getAccount();
        insert acc;

        Contact contactInternal = TestdataFactory.getSimpleContact(acc.Id);
        contactInternal.Email = 'test@ExtensionReminderEmailBatchTest2.com';
        insert contactInternal;

        Account customer = TestdataFactory.getAccount();
        customer.Extension_reminder_internal__c = contactInternal.Id;
        customer.Start_extension_reminders__c = 1;
        customer.Start_extension_reminders_internal__c = 1;
        customer.Name = 'testBatchExtensionsSetContent';
        insert customer;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        contact.Email = 'test@ExtensionReminderEmailBatchTest.com';
        insert contact;

        Placement__c placement = TestdataFactory.getNPlacement();
        placement.Hiring_manager__c = contact.Id;
        placement.End_date__c = null;
        placement.Expected_end_date__c = Date.today().addDays(1);
        placement.Customer__c = customer.Id;
        insert placement;

        Test.startTest();
        NExtensionReminderEmailBatch batch = new NExtensionReminderEmailBatch();
        Map<String, Emailtemplate> templateByDeveloperName = new Map<String, Emailtemplate>();
        Map<Id, String> result = batch.setContentPerContact(new Map<Id, Contact>{contact.id => contact}, templateByDeveloperName);
        Test.stopTest();

        System.assert(result.containsKey(contact.Id));
    }

    @istest
    public static void testBatchExtensionsHasErrors() {
        Account acc = TestdataFactory.getAccount();
        insert acc;

        Contact contactInternal = TestdataFactory.getSimpleContact(acc.Id);
        contactInternal.Email = 'test@ExtensionReminderEmailBatchTest2.com';
        insert contactInternal;

        Account customer = TestdataFactory.getAccount();
        customer.Extension_reminder_internal__c = contactInternal.Id;
        customer.Start_extension_reminders__c = 1;
        customer.Start_extension_reminders_internal__c = 1;
        customer.Name = 'testBatchExtensionsHasErrors';
        insert customer;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        // Intentionally not setting email to trigger error
        insert contact;

        Placement__c placement = TestdataFactory.getNPlacement();
        placement.Hiring_manager__c = contact.Id;
        placement.End_date__c = null;
        placement.Expected_end_date__c = Date.today().addDays(1);
        placement.Customer__c = customer.Id;
        insert placement;

        Test.startTest();
        NExtensionReminderEmailBatch batch = new NExtensionReminderEmailBatch();
        Boolean result = batch.hasErrors(placement);
        Test.stopTest();

        System.assert(result);
    }
    
    @istest
    public static void testBatchWithError() {
        Account acc = TestdataFactory.getAccount();
        insert acc;

        Contact contactInternal = TestdataFactory.getSimpleContact(acc.Id);
        contactInternal.Email = 'test@ExtensionReminderEmailBatchTest2.com';
        insert contactInternal;

        Account customer = TestdataFactory.getAccount();
        customer.Extension_reminder_internal__c = contactInternal.Id;
        customer.Start_extension_reminders__c = 1;
        customer.Name = 'testBatchWithError';
        // Intentionally not setting Start_extension_reminders_internal__c to trigger error
        insert customer;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        insert contact;

        Placement__c placement = TestdataFactory.getNPlacement();
        placement.Hiring_manager__c = contact.Id;
        placement.End_date__c = null;
        placement.Expected_end_date__c = Date.today().addDays(1);
        placement.Customer__c = customer.Id;
        insert placement;

        Test.startTest();
        NExtensionReminderEmailBatch batch = new NExtensionReminderEmailBatch();
        Database.executeBatch(batch);
        Test.stopTest();
    }

    @istest
    public static void testBatchFinishWithErrorsReachesLine260() {
        // Create contact with email
        Contact contact = TestdataFactory.getSimpleContact(null);
        contact.Email = 'test@ExtensionReminderEmailBatchTest.com';
        insert contact;

        // Create placement that will have errors
        Placement__c placement = TestdataFactory.getNPlacement();
        placement.Hiring_manager__c = contact.Id;
        placement.End_date__c = null;
        placement.Expected_end_date__c = Date.today().addDays(1);
        insert placement;

        Test.startTest();
        NExtensionReminderEmailBatch batch = new NExtensionReminderEmailBatch();
        Database.executeBatch(batch);
        Test.stopTest();
    }
}