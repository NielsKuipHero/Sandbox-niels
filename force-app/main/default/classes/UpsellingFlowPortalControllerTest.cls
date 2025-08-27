@isTest
public class UpsellingFlowPortalControllerTest {
    @isTest
    static void testHasPlacementsForUpsell_found() {
        // Create a Contact
        Account acc = TestDataFactory.getAccount();
		insert acc;
	
		Contact c = TestDataFactory.getContact();
		c.AccountId = acc.Id;
		c.Phone = '+31612345678';
		insert c;

        // Create a User with this Contact
        User u = TestDataFactory.getProfessionalPortalPlusUser(c.Id);
        insert u;

        // Create a Placement__c with Vendor_contact__c = c.Id and Hero_premium__c = null
        Placement__c placement = new Placement__c(Vendor_contact__c = c.Id);
        insert placement;

        Test.startTest();
        Boolean result = UpsellingFlowPortalController.hasPlacementsForUpsell(u.Id);
        Test.stopTest();
        System.assertEquals(true, result, 'Should return true when placement exists');
    }

    @isTest
    static void testHasPlacementsForUpsell_notFound() {
        // Create a Contact
        Account acc = TestDataFactory.getAccount();
		insert acc;
	
		Contact c = TestDataFactory.getContact();
		c.AccountId = acc.Id;
		c.Phone = '+31612345678';
		insert c;

        // Create a User with this Contact
        User u = TestDataFactory.getProfessionalPortalPlusUser(c.Id);
        insert u;

        // Placement__c with Hero_premium__c NOT null
        Placement__c placement = new Placement__c(Vendor_contact__c = c.Id, Hero_premium__c = 'Not interested');
        insert placement;

        Test.startTest();
        Boolean result = UpsellingFlowPortalController.hasPlacementsForUpsell(u.Id);
        Test.stopTest();
        System.assertEquals(false, result, 'Should return false when no placement with Hero_premium__c null');
    }

    @isTest
    static void testHasPlacementsForUpsell_nullUser() {
        Test.startTest();
        Boolean result = UpsellingFlowPortalController.hasPlacementsForUpsell(null);
        Test.stopTest();
        System.assertEquals(false, result, 'Should return false when userId is null');
    }

    @isTest
    static void testHasPlacementsForUpsell_userWithoutContact() {
        // Create a User without a Contact
        User u = TestDataFactory.getSimpleUser();
        insert u;

        Test.startTest();
        Boolean result = UpsellingFlowPortalController.hasPlacementsForUpsell(u.Id);
        Test.stopTest();
        System.assertEquals(false, result, 'Should return false when user has no ContactId');
    }
}