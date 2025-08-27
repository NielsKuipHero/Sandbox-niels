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
private class PlacementPremiumServiceSelectorImplTest {

    @isTest
    static void testGetPlacementPremiumServicesForPlacements() {
        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Premium_service__c premiumService = TestDataFactory.getPremiumService();
        insert premiumService;

        Placement_premium_services__c placementPremiumService = TestDataFactory.getPlacementPremiumService(placement.Id, premiumService.Id);
        insert placementPremiumService;

        PlacementPremiumServiceSelectorImpl placementPremiumServiceSelector = new PlacementPremiumServiceSelectorImpl();
        List<Placement_premium_services__c> placementPremiumServices = placementPremiumServiceSelector.getPlacementPremiumServicesForPlacements(new Set<Id>{placement.Id}, new Set<String>{premiumService.Name});

        System.assertEquals(1, placementPremiumServices.size());
        System.assertEquals(placement.Id, placementPremiumServices[0].Placement__c);
        System.assertEquals(premiumService.Name, placementPremiumServices[0].Premium_service__r.Name);
    }
}