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
private class CandidateFunctionsTest {
    @TestSetup
    static void setup() {
       User contractsUser = TestDataFactory.getContractsUser('contracts.user@example.com.invalid');

        Account acc = new Account();
        acc.Name = 'ZZP Portaal gebruikers account';
        insert acc;

       Id psgId = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'Professional_permissions' LIMIT 1].Id;

       Test.calculatePermissionSetGroup(psgId);
    }

    @isTest
    static void testCreateProfessionalUser() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        insert candidate;

        Test.startTest();
        CandidateFunctions.createProfessionalPortalUserFromCandidate(candidate.Id);
        Test.stopTest();

        Contact contact = [SELECT Id FROM Contact WHERE cxsrec__Candidate__c = :candidate.Id];

        User user = [SELECT Id FROM User WHERE ContactId = :contact.Id];
        System.assert(user != null);
    }

    @isTest
    static void testGetDuplicateContacts() {
        Contact contact = new Contact();
        contact.AccountId = [SELECT Id FROM Account WHERE Name = 'ZZP Portaal gebruikers account' LIMIT 1].Id;
        contact.FirstName = 'Test';
        contact.LastName = 'Candidate';
        contact.Email = 'test@test.com.invalid';
        insert contact;

        Contact duplicateContact = new Contact();
        duplicateContact.AccountId = contact.AccountId;
        duplicateContact.FirstName = contact.FirstName;
        duplicateContact.LastName = contact.LastName;
        duplicateContact.Email = contact.Email;

        Test.startTest();
        List<Contact> duplicateContacts = CandidateFunctions.getDuplicateContacts(duplicateContact);
        Test.stopTest();

        System.assertEquals(1, duplicateContacts.size(), 'There should be one duplicate contact');
        System.assertEquals(contact.Id, duplicateContacts[0].Id, 'Duplicate contact ID should match');
    }

    @isTest
    static void testCreateProfessionalUserWithDuplicateContact() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        candidate.cxsrec__E_mail_address__c = 'test@test.com.invalid';
        candidate.cxsrec__First_name__c = 'Test';
        candidate.cxsrec__Last_name__c = 'Candidate';
        insert candidate;

        Contact contact = new Contact();
        contact.AccountId = [SELECT Id FROM Account WHERE Name = 'ZZP Portaal gebruikers account' LIMIT 1].Id;
        contact.FirstName = candidate.cxsrec__First_name__c;
        contact.LastName = candidate.cxsrec__Last_name__c;
        contact.Email = candidate.cxsrec__E_mail_address__c;
        contact.cxsrec__Candidate__c = candidate.Id;
        insert contact;

        Test.startTest();
        CandidateFunctions.ContactCreationResult result = CandidateFunctions.createProfessionalPortalUserFromCandidate(candidate.Id);
        Test.stopTest();

        // Assert that the result indicates a duplicate contact
        System.assertEquals(false, result.isSuccess, 'Result should indicate failure');
        System.assertEquals(true, result.hasDuplicates, 'Result should indicate a duplicate contact');
        System.assertEquals(1, result.duplicateContacts.size(), 'There should be one duplicate contact');
        System.assertEquals(contact.Id, result.duplicateContacts[0].Id, 'Duplicate contact ID should match');
    }
}