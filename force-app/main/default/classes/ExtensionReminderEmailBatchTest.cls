@IsTest
public with sharing class ExtensionReminderEmailBatchTest {
    
    @istest
    public static void testBatchExtensionsSwitchDisabled() {
        Account acc = TestdataFactory.getAccount();
        insert acc;

        Contact contactInternal = TestdataFactory.getSimpleContact(acc.Id);
        contactInternal.Email = 'test@ExtensionReminderEmailBatchTest2.com';
        insert contactInternal;

        Verkooprelatie__c verkooprelatie = TestdataFactory.getVerkooprelatie();
        verkooprelatie.Extension_reminder_internal__c = contactInternal.Id;
        verkooprelatie.Start_extension_reminders__c = 1;
        verkooprelatie.Start_extension_reminders_internal__c = 1;
        insert verkooprelatie;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        contact.Email = 'test@ExtensionReminderEmailBatchTest.com';
        contact.Verkooprelatie__c = verkooprelatie.Id;
        insert contact;

        cxsrec__Placement__c placement = TestdataFactory.getPlacement();
        placement.Inhurende_manager__c = contact.Id;
        placement.Werkelijke_Einddatum__c = null;
        placement.Verwachte_einddatum__c = Date.today().addDays(1);
        placement.Verkooprelatie__c = verkooprelatie.Id;
        insert placement;

        Test.startTest();
        ExtensionReminderEmailBatch batch = new ExtensionReminderEmailBatch();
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

        Verkooprelatie__c verkooprelatie = TestdataFactory.getVerkooprelatie();
        verkooprelatie.Extension_reminder_internal__c = contactInternal.Id;
        verkooprelatie.Start_extension_reminders__c = 1;
        verkooprelatie.Start_extension_reminders_internal__c = 1;
        insert verkooprelatie;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        contact.Email = 'test@ExtensionReminderEmailBatchTest.com';
        contact.Verkooprelatie__c = verkooprelatie.Id;
        insert contact;

        cxsrec__Placement__c placement = TestdataFactory.getPlacement();
        placement.Inhurende_manager__c = contact.Id;
        placement.Werkelijke_Einddatum__c = null;
        placement.Verwachte_einddatum__c = Date.today().addDays(1);
        placement.Verkooprelatie__c = verkooprelatie.Id;
        insert placement;

        Test.startTest();
        ExtensionReminderEmailBatch batch = new ExtensionReminderEmailBatch();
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

        Verkooprelatie__c verkooprelatie = TestdataFactory.getVerkooprelatie();
        verkooprelatie.Extension_reminder_internal__c = contactInternal.Id;
        verkooprelatie.Start_extension_reminders__c = 1;
        verkooprelatie.Start_extension_reminders_internal__c = 1;
        insert verkooprelatie;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        contact.Verkooprelatie__c = verkooprelatie.Id;
        insert contact;

        cxsrec__Placement__c placement = TestdataFactory.getPlacement();
        placement.Inhurende_manager__c = contact.Id;
        placement.Werkelijke_Einddatum__c = null;
        placement.Verwachte_einddatum__c = Date.today().addDays(1);
        placement.Verkooprelatie__c = verkooprelatie.Id;
        insert placement;

        Test.startTest();
        ExtensionReminderEmailBatch batch = new ExtensionReminderEmailBatch();
        Boolean result = batch.hasErrors(placement);
        Test.stopTest();

        System.assert(true, result);
    }
    
    
    
    @istest
    public static void testBatchWithError() {
        Account acc = TestdataFactory.getAccount();
        insert acc;

        Contact contactInternal = TestdataFactory.getSimpleContact(acc.Id);
        contactInternal.Email = 'test@ExtensionReminderEmailBatchTest2.com';
        insert contactInternal;

        Verkooprelatie__c verkooprelatie = TestdataFactory.getVerkooprelatie();
        verkooprelatie.Extension_reminder_internal__c = contactInternal.Id;
        verkooprelatie.Start_extension_reminders__c = 1;
        insert verkooprelatie;

        Contact contact = TestdataFactory.getSimpleContact(acc.Id);
        contact.Verkooprelatie__c = verkooprelatie.Id;
        insert contact;

        cxsrec__Placement__c placement = TestdataFactory.getPlacement();
        placement.Inhurende_manager__c = contact.Id;
        placement.Werkelijke_Einddatum__c = null;
        placement.Verwachte_einddatum__c = Date.today().addDays(1);
        placement.Verkooprelatie__c = verkooprelatie.Id;
        insert placement;

        Test.startTest();
        ExtensionReminderEmailBatch batch = new ExtensionReminderEmailBatch();
        Database.executeBatch(batch);
        Test.stopTest();

    }

}