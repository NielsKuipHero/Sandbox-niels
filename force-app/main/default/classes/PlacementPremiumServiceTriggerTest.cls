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
private class PlacementPremiumServiceTriggerTest {
    @TestSetup
    static void makeData() {
        User vendorContactUser = TestDataFactory.getVendorContactUser('test.vendorcontactuser@invalid.invalid');
        insert vendorContactUser;
    }

    @isTest
    static void testCreatePlacementPremiumService() {
        User vendorContactUser = [SELECT Id, ContactId FROM User WHERE Email = 'test.vendorcontactuser@invalid.invalid'];

        Placement__c placement = TestDataFactory.getNPlacement();
        placement.Vendor_contact__c = vendorContactUser.ContactId;
        insert placement;

        Premium_service__c premiumService = TestDataFactory.getPremiumService();
        premiumService.Name = 'Selfbilling';
        insert premiumService;

        Placement_premium_services__c placementPremiumService = TestDataFactory.getPlacementPremiumService(placement.Id, premiumService.Id);
        placementPremiumService.Price__c = 100;

        Test.startTest();
        insert placementPremiumService;
        Test.stopTest();

        Placement__c updatedPlacement = [SELECT Id, Hero_premium_services__c, Hero_premium_fee__c FROM Placement__c WHERE Id = :placement.Id];
        System.assertEquals('Selfbilling - Customer prepares the invoice on behalf of Contractor', updatedPlacement.Hero_premium_services__c);
        System.assertEquals(100, updatedPlacement.Hero_premium_fee__c);
    }
}