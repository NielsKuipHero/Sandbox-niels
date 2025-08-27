@isTest
public class PlacementEventServiceTest {
    
    @TestSetup
    static void setupTestData() {
        PlacementEventService.resetInstance();

        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            AccountId = testAccount.Id,
            Email = 'test.contact@invalid.invalid'
        );
        insert testContact;
        
        Contact testProfessional = new Contact(
            FirstName = 'Test',
            LastName = 'Professional',
            AccountId = testAccount.Id,
            Email = 'test.professional@invalid.invalid'
        );
        insert testProfessional;
    }
    
    @isTest
    static void testPublishWelcomeEmailEvents() {
        Contact professional = [SELECT Id FROM Contact WHERE LastName = 'Professional' LIMIT 1];
        Contact vendorContact = [SELECT Id FROM Contact WHERE LastName = 'Contact' LIMIT 1];
        
        Placement__c testPlacement = TestDataFactory.getCompleteNPlacement();
        testPlacement.Professional__c = professional.Id;
        testPlacement.Vendor_contact__c = vendorContact.Id;
        insert testPlacement;
        
        Test.startTest();
        PlacementEventService.publishWelcomeEmailEvents(new List<Placement__c>{testPlacement});
        Test.stopTest();
        
        System.assertEquals(1, PlacementEventService.publishedEvents.get('Welcome_email'));
    }
    
    @isTest
    static void testPublishDossierItemCreationEvents() {
        Contact professional = [SELECT Id FROM Contact WHERE LastName = 'Professional' LIMIT 1];
        Contact vendorContact = [SELECT Id FROM Contact WHERE LastName = 'Contact' LIMIT 1];
        
        Placement__c testPlacement = TestDataFactory.getCompleteNPlacement();
        testPlacement.Professional__c = professional.Id;
        testPlacement.Vendor_contact__c = vendorContact.Id;
        insert testPlacement;
        
        Test.startTest();
        PlacementEventService.publishDossierItemCreationEvents(new List<Placement__c>{testPlacement});
        Test.stopTest();
        
        System.assertEquals(1, PlacementEventService.publishedEvents.get('Dossier_item_creation'));
    }
    
    @isTest
    static void testPublishEvents_MultipleTypes() {
        Contact professional = [SELECT Id FROM Contact WHERE LastName = 'Professional' LIMIT 1];
        Contact vendorContact = [SELECT Id FROM Contact WHERE LastName = 'Contact' LIMIT 1];
        
        Placement__c testPlacement = TestDataFactory.getCompleteNPlacement();
        testPlacement.Professional__c = professional.Id;
        testPlacement.Vendor_contact__c = vendorContact.Id;
        insert testPlacement;
        
        Map<String, Set<Id>> placementIdsByUpdateType = new Map<String, Set<Id>>();
        placementIdsByUpdateType.put('Welcome_email', new Set<Id>{testPlacement.Id});
        placementIdsByUpdateType.put('Dossier_item_creation', new Set<Id>{testPlacement.Id});
        
        Test.startTest();
        PlacementEventService.resetInstance();
        PlacementEventService.publishEvents(placementIdsByUpdateType);
        Test.stopTest();
        
        System.assertEquals(1, PlacementEventService.publishedEvents.get('Welcome_email'));
        System.assertEquals(1, PlacementEventService.publishedEvents.get('Dossier_item_creation'));
    }
    
    @isTest
    static void testPublishEvents_EmptyAndNull() {
        Test.startTest();
        PlacementEventService.publishWelcomeEmailEvents(new List<Placement__c>());
        PlacementEventService.publishWelcomeEmailEvents(null);
        PlacementEventService.publishEvents(new Map<String, Set<Id>>());
        PlacementEventService.publishEvents(null);
        Test.stopTest();
        
        System.assertEquals(null, PlacementEventService.publishedEvents.get('Welcome_email'));
        System.assertEquals(null, PlacementEventService.publishedEvents.get('Dossier_item_creation'));
    }
    
    @isTest
    static void testDeduplication() {
        Contact professional = [SELECT Id FROM Contact WHERE LastName = 'Professional' LIMIT 1];
        Contact vendorContact = [SELECT Id FROM Contact WHERE LastName = 'Contact' LIMIT 1];
        
        Placement__c testPlacement = TestDataFactory.getCompleteNPlacement();
        testPlacement.Professional__c = professional.Id;
        testPlacement.Vendor_contact__c = vendorContact.Id;
        insert testPlacement;
        
        // Publish the same event twice
        Test.startTest();
        PlacementEventService.publishWelcomeEmailEvents(new List<Placement__c>{testPlacement});
        PlacementEventService.publishWelcomeEmailEvents(new List<Placement__c>{testPlacement});
        Test.stopTest();
        
        // Should only count as 1 event published (deduplicated)
        System.assertEquals(1, PlacementEventService.publishedEvents.get('Welcome_email'));
    }
}