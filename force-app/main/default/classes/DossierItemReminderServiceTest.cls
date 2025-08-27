/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class DossierItemReminderServiceTest {

    @isTest
    static void testReminderExceptions() {
        Dossier_item_reminder_exception__c validAccountReminderException = new Dossier_item_reminder_exception__c(
            Assigned_to_account__c = fflib_IDGenerator.generate(Account.SObjectType),
            End_date__c = System.today() + 1
        );

        Dossier_item_reminder_exception__c validContactReminderException = new Dossier_item_reminder_exception__c(
            Assigned_to_contact__c = fflib_IDGenerator.generate(Contact.SObjectType),
            End_date__c = System.today() + 1
        );

        Dossier_item_reminder_exception__c invalidAccountReminderException = new Dossier_item_reminder_exception__c(
            Assigned_to_account__c = fflib_IDGenerator.generate(Account.SObjectType),
            End_date__c = System.today() - 1
        );

        Dossier_item_reminder_exception__c invalidContactReminderException = new Dossier_item_reminder_exception__c(
            Assigned_to_contact__c = fflib_IDGenerator.generate(Contact.SObjectType),
            End_date__c = System.today() - 1
        );

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock();
        dossierItemSelectorMock.setDossierItemReminderExceptions(new List<Dossier_item_reminder_exception__c>{
            validAccountReminderException,
            validContactReminderException,
            invalidAccountReminderException,
            invalidContactReminderException
        });

        DossierItemReminderService reminderService = new DossierItemReminderService(dossierItemSelectorMock);
        
        DossierItemReminderService.ReminderExceptions reminderExceptions = reminderService.getReminderExceptions();
        System.assertEquals(1, reminderExceptions.getAccountsToExclude().size());
        System.assertEquals(1, reminderExceptions.getContactsToExclude().size());

        System.assertEquals(validAccountReminderException.Assigned_to_account__c, reminderExceptions.getAccountsToExclude().iterator().next());
        System.assertEquals(validContactReminderException.Assigned_to_contact__c, reminderExceptions.getContactsToExclude().iterator().next());
    }

    @isTest
    static void getContactsToRemind() {
        Id activePortalContactId = fflib_IDGenerator.generate(Contact.SObjectType);
        Id inactivePortalContactId = fflib_IDGenerator.generate(Contact.SObjectType);

        Contact accountContact = new Contact(
            Id = fflib_IDGenerator.generate(Contact.SObjectType)
        );

        Account validAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Valid Account',
            Active_in_portal__c = true,
            Point_of_contact_contracting__c = accountContact.Id,
            Point_of_contact_contracting__r = accountContact
        );

        Set<Id> accountContactIds = new Set<Id>{accountContact.Id};
        Set<Id> contactIds = new Set<Id>{activePortalContactId, inactivePortalContactId};

        PortalSelectorImplMock portalSelectorMock = new PortalSelectorImplMock();
        portalSelectorMock.setActivePortalContactIds(new Set<Id>{activePortalContactId});

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock();

        DossierItemReminderService reminderService = new DossierItemReminderService(dossierItemSelectorMock, portalSelectorMock);

        DossierItemReminderService.ReminderContact reminderContact = reminderService.getContactsToRemind(accountContactIds, contactIds);
        System.assertEquals(1, reminderContact.getContactsToRemind().size());
        System.assertEquals(1, reminderContact.getVendorContactsToRemind().size());

        System.assertEquals(activePortalContactId, reminderContact.getContactsToRemind().iterator().next(), 'Active portal contact should be reminded');
        System.assertEquals(accountContact.Id, reminderContact.getVendorContactsToRemind().iterator().next(), 'Vendor contact should be reminded');
    }

    @isTest
    static void testGetDossierItemsToRemind() {
        Integer validDelta = -(DossierItemReminderService.DAYS_TO_REMIND + 1);
        Integer invalidDelta = -1;

        Account validAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Valid Account',
            Active_in_portal__c = true
        );

        Account invalidAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Invalid Account',
            Active_in_portal__c = false
        );

        Contact validContact = new Contact(
            Id = fflib_IDGenerator.generate(Contact.SObjectType)
        );

        /* DO NOT REMIND */
        
        Dossier_item__c dossierItemWrongStatus = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Submitted',
            Most_recent__c = true,
            Timestamp_requested__c = System.today() + validDelta,
            Assigned_to_account__c = validAccount.Id,
            Assigned_to_account__r = validAccount
        );
        
        Dossier_item__c dossierItemNonActiveAccount = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open',
            Timestamp_requested__c = System.today() + validDelta,
            Most_recent__c = true,
            Assigned_to_account__c = invalidAccount.Id,
            Assigned_to_account__r = invalidAccount
        );
        
        Dossier_item__c dossierItemJustRequested = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open',
            Timestamp_requested__c = System.today() + invalidDelta,
            Most_recent__c = true,
            Assigned_to__c = validContact.Id,
            Assigned_to__r = validContact
        );

        Dossier_item__c dossierItemNotMostRecent = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open',
            Timestamp_reopened__c = System.today() + validDelta,
            Most_recent__c = false,
            Assigned_to_account__c = validAccount.Id,
            Assigned_to_account__r = validAccount
        );

        /* REMIND */

        Dossier_item__c dossierItemActiveAccount = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open',
            Timestamp_reopened__c = System.today() + validDelta,
            Most_recent__c = true,
            Assigned_to_account__c = validAccount.Id,
            Assigned_to_account__r = validAccount
        );

        Dossier_item__c dossierItemActiveContact = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Rejected',
            Timestamp_rejected__c = System.today() + validDelta,
            Most_recent__c = true,
            Assigned_to__c = validContact.Id,
            Assigned_to__r = validContact
        );

        Dossier_item__c dossierItemRejectedNeedsReminder = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Rejected',
            Timestamp_rejected__c = System.today() + validDelta,
            Most_recent__c = true,
            Assigned_to_account__c = validAccount.Id,
            Assigned_to_account__r = validAccount
        );

        Dossier_item__c dossierItemOpenNeedsReminder = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = 'Open',
            Timestamp_requested__c = System.today() + validDelta,
            Most_recent__c = true,
            Assigned_to__c = validContact.Id,
            Assigned_to__r = validContact
        );

        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>{
            dossierItemWrongStatus,
            dossierItemNonActiveAccount,
            dossierItemJustRequested,
            dossierItemActiveAccount,
            dossierItemActiveContact,
            dossierItemRejectedNeedsReminder,
            dossierItemOpenNeedsReminder
        };

        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(dossierItems);

        DossierItemReminderService reminderService = new DossierItemReminderService(dossierItemSelectorMock);

        List<Dossier_item__c> dossierItemsToRemind = reminderService.getDossierItemsToRemind();
        System.assertEquals(4, dossierItemsToRemind.size());

        Set<Id> dossierItemsToRemindIds = new Map<Id, Dossier_item__c>(dossierItemsToRemind).keySet();
        System.assert(dossierItemsToRemindIds.contains(dossierItemActiveAccount.Id));
        System.assert(dossierItemsToRemindIds.contains(dossierItemActiveContact.Id));
        System.assert(dossierItemsToRemindIds.contains(dossierItemRejectedNeedsReminder.Id));
        System.assert(dossierItemsToRemindIds.contains(dossierItemOpenNeedsReminder.Id));
    }
}