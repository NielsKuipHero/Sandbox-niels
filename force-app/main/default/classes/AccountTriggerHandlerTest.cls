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
private class AccountTriggerHandlerTest {

    @isTest
    static void testCreateDossiers() {
        Account account = new Account(Name = 'Test Account');
        insert account;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id];

        System.assertEquals(1, [SELECT COUNT() FROM Dossier__c WHERE Account__c = :account.Id]);
        System.assertEquals(dossier.Id, [SELECT Dossier__c FROM Account WHERE Id = :account.Id][0].Dossier__c);
    }

    @isTest
    static void testCreateDossierItemsForVendorAccounts() {
        Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Unique_name__c = 'KvK-uittreksel';
        dossierItemDefinition.Required_for_every__c = 'Vendor';
        dossierItemDefinition.Create_only_if_active_relation__c = false;

        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
        insert dossierItemApplicability;

        Dossier_item_definition__c dossierItemDefinition2 = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition2.Unique_name__c = 'Bedrijfsgegevens';
        dossierItemDefinition2.Required_for_every__c = 'Vendor';
        dossierItemDefinition2.Create_only_if_active_relation__c = true;

        insert dossierItemDefinition2;

        Dossier_item_applicability__c dossierItemApplicability1 = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition2.Id);
        insert dossierItemApplicability1;

        Dossier_item_definition__c dossierItemDefinition3 = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition3.Unique_name__c = 'Persoonsgegevens';
        dossierItemDefinition3.Required_for_every__c = 'Placement';
        dossierItemDefinition3.Create_only_if_active_relation__c = false;

        insert dossierItemDefinition3;

        Dossier_item_applicability__c dossierItemApplicability3 = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition3.Id);
        insert dossierItemApplicability3;

        Account account = new Account(Name = 'Test Account', Is_a_vendor__c = true);
        Account account2 = new Account(Name = 'Test Account 2', Is_a_vendor__c = false);

        Test.startTest();
        insert new List<Account>{account, account2};
        Test.stopTest();

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id];
        Dossier__c dossier2 = [SELECT Id FROM Dossier__c WHERE Account__c = :account2.Id];
        System.assertEquals(1, [SELECT COUNT() FROM Dossier_item__c WHERE Dossier__c = :dossier.Id]);
        System.assertEquals(dossierItemDefinition.Id, [SELECT Dossier_item_definition__c FROM Dossier_item__c WHERE Dossier__c = :dossier.Id][0].Dossier_item_definition__c);
        
        System.assertEquals(0, [SELECT COUNT() FROM Dossier_item__c WHERE Dossier__c = :dossier2.Id]);
    }

    @isTest
    static void testSendVendorActivationEmail() {
        Contact contact = new Contact(
            Email = 'test@test.com.invalid',
            FirstName = 'Test',
            LastName = 'Contact'
        );
        insert contact;

        Account account = new Account(
            Name = 'Test Account', 
            Point_of_contact_contracting__c = contact.Id,
            Active_in_portal__c = false,
            Is_a_vendor__c = true
        );

        insert account;

        Integer emailsSent = 0;
        Test.startTest();
        account.Active_in_portal__c = true;
        update account;
        emailsSent = AccountServiceManager.getInstance().getPortalEmailService().getEmailInvocations();
        Test.stopTest();

        System.assert(emailsSent == 1, 'Email should be sent');
    }

    @isTest
    static void testValidateAccountPointOfContactContractingSet() {
        Account account = new Account(
            Name = 'Test Account', 
            Point_of_contact_contracting__c = null,
            Active_in_portal__c = false
        );
        insert account;

        try {
            account.Active_in_portal__c = true;
            update account;
        } catch (System.DmlException e) {
            System.assert(e.getDmlMessage(0).contains('Account point of contact contracting is required'), 'Unexpected error message: ' + e.getDmlMessage(0));
        }
    }

    @isTest
    static void testDeleteDossiers() {
        Account account = new Account(Name = 'Test Account', Is_a_vendor__c = true);
        insert account;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id];
        System.assertEquals(1, [SELECT COUNT() FROM Dossier__c WHERE Account__c = :account.Id]);

        Test.startTest();
        delete account;
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Dossier__c WHERE Account__c = :account.Id]);
    }
}