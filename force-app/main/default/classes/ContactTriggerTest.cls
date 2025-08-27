@istest
public with sharing class ContactTriggerTest {
    @isTest
    static void testCreateDossiers() {
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Contact');
        insert contact;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Professional__c = :contact.Id];

        System.assertEquals(1, [SELECT COUNT() FROM Dossier__c WHERE Professional__c = :contact.Id]);
        System.assertEquals(dossier.Id, [SELECT Dossier__c FROM Contact WHERE Id = :contact.Id][0].Dossier__c);
    }

    @isTest
    static void testDeleteDossiers() {
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Contact');
        insert contact;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Professional__c = :contact.Id];

        System.assertEquals(1, [SELECT COUNT() FROM Dossier__c WHERE Professional__c = :contact.Id]);
        System.assertEquals(dossier.Id, [SELECT Dossier__c FROM Contact WHERE Id = :contact.Id][0].Dossier__c);

        Test.startTest();
        delete contact;
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Dossier__c WHERE Professional__c = :contact.Id]);
    }

    @isTest
    static void testBusinessCentralSyncOnUpdate() {
        // Create test contact
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com',
            Business_Central_Number__c = 'BC001'
        );
        insert contact;

        // Verify no async requests created on insert
        List<Async_Request__c> initialRequests = [
            SELECT Id, Type__c, Record_Id__c 
            FROM Async_Request__c 
            WHERE Record_Id__c = :contact.Id AND Type__c = 'BCUpsertResource'
        ];
        System.assertEquals(0, initialRequests.size(), 'No async requests should be created on insert');

        Test.startTest();
        
        // Update Business Central relevant fields
        contact.FirstName = 'Updated Test';
        contact.LastName = 'Updated Contact';
        contact.Email = 'updated@example.com';
        contact.Business_Central_Number__c = 'BC002';
        update contact;
        
        Test.stopTest();

        // Verify async request was created for Business Central sync
        List<Async_Request__c> asyncRequests = [
            SELECT Id, Type__c, Record_Id__c, Status__c 
            FROM Async_Request__c 
            WHERE Record_Id__c = :contact.Id AND Type__c = 'BCUpsertResource'
        ];
        
        System.assertEquals(1, asyncRequests.size(), 'One async request should be created');
        System.assertEquals('BCUpsertResource', asyncRequests[0].Type__c, 'Request type should be BCUpsertResource');
        System.assertEquals(contact.Id, asyncRequests[0].Record_Id__c, 'Record ID should match contact ID');
        // Note: Status may be 'Todo' or 'Error' depending on test execution timing
        System.assertNotEquals('Executed', asyncRequests[0].Status__c, 'Status should not be Executed in test context');
    }

    @isTest
    static void testNoBusinessCentralSyncOnNonRelevantFieldUpdate() {
        // Create test contact
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com',
            Business_Central_Number__c = 'BC001'
        );
        insert contact;

        Test.startTest();
        
        // Update non-Business Central relevant field
        contact.Phone = '123-456-7890';
        update contact;
        
        Test.stopTest();

        // Verify no async request was created
        List<Async_Request__c> asyncRequests = [
            SELECT Id FROM Async_Request__c 
            WHERE Record_Id__c = :contact.Id AND Type__c = 'BCUpsertResource'
        ];
        
        System.assertEquals(0, asyncRequests.size(), 'No async requests should be created for non-relevant field updates');
    }

}