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
private class UserTriggerTest {
    @TestSetup
    static void setup() {
        Account a = TestDataFactory.getAccount();
        insert a;

        Contact c = TestDataFactory.getContact();
        c.AccountId = a.Id;
        insert c;
    }

    @isTest
    static void testSetRelatedUser() {
        Contact c = [SELECT Id FROM Contact LIMIT 1];
        User u = TestDataFactory.getProfessionalPortalPlusUser(c.Id);
        Test.startTest();
        insert u;
        Test.stopTest();

        Contact updatedC = [SELECT Id, Related_user__c FROM Contact WHERE Id = :c.Id];
        System.assertEquals(u.Id, updatedC.Related_user__c, 'Related user should be set to the new user');
    }

    // @TestSetup
    // static void setup() {
    //     Account acc = new Account(Name = 'ZZP Portaal gebruikers account');
    //     insert acc;

    //     Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];

    //     User adminUser = new User(
    //         FirstName = 'Test',
    //         LastName = 'Admin',
    //         Email = 'testadmin@test.com',
    //         Username = 'testadmin@test.com' + System.currentTimeMillis(),
    //         Alias = 'tadmin',
    //         EmailEncodingKey = 'UTF-8',
    //         LanguageLocaleKey = 'en_US',
    //         LocaleSidKey = 'en_US',
    //         TimeZoneSidKey = 'America/Los_Angeles',
    //         ProfileId = adminProfile.Id
    //     );
    //     insert adminUser;

    //     Id psgId = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'Professional_permissions' LIMIT 1].Id;

    //     Test.calculatePermissionSetGroup(psgId);
    // }

    // @isTest
    // static void testSetDossierItemOwner() {
    //     cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
    //     insert candidate;

    //     Dossier_item__c dossierItem = TestDataFactory.getCompleteDossierItemPlacement();
    //     dossierItem.Assigned_to_candidate__c = candidate.Id;
    //     insert dossierItem;

    //     System.debug('dossierItem: ' + dossierItem);

    //     User adminUser = [SELECT Id FROM User WHERE Email = 'testadmin@test.com'];

    //     Test.startTest();
    //     System.runAs(adminUser) {
    //         // Put user creation in separate context
    //         CandidateFunctions.createProfessionalPortalUserFromCandidate(candidate.Id);
    //     }
    //     Test.stopTest();

    //     User professionalUser = [SELECT Id, ContactId FROM User WHERE ContactId IN (SELECT Id FROM Contact WHERE cxsrec__Candidate__c = :candidate.Id) LIMIT 1];

    //     Dossier_item__c updatedDossierItem = [SELECT Id, OwnerId FROM Dossier_item__c WHERE Id = :dossierItem.Id];
    //     System.assertEquals(professionalUser.Id, updatedDossierItem.OwnerId, 'Dossier item owner should be set to the new user');
    // }

    // @isTest
    // static void testUpdateRelatedCandidates() {
    //     cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
    //     insert candidate;

    //     User adminUser = [SELECT Id FROM User WHERE Email = 'testadmin@test.com'];

    //     Test.startTest();
    //     System.runAs(adminUser) {
    //         CandidateFunctions.createProfessionalPortalUserFromCandidate(candidate.Id);
    //     }
    //     Test.stopTest();

    //     cxsrec__cxsCandidate__c updatedCandidate = [SELECT Id, Has_access_to_portal__c FROM cxsrec__cxsCandidate__c WHERE Id = :candidate.Id];
    //     System.assertEquals(true, updatedCandidate.Has_access_to_portal__c, 'Candidate should have access to portal');
    // }
}