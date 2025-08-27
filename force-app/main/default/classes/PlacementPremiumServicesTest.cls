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
private class PlacementPremiumServicesTest {

    @isTest
    static void testUpdateSelectedServices() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Premium_service__c premiumService1 = new Premium_service__c(
            Id = fflib_IDGenerator.generate(Premium_service__c.SObjectType),
            Name = 'Selfbilling'
        );

        Premium_service__c premiumService2 = new Premium_service__c(
            Id = fflib_IDGenerator.generate(Premium_service__c.SObjectType),
            Name = 'Bedrijfs/beroepsaansprakelijkheidsverzekering'
        );

        Placement_premium_services__c placementPremiumService = new Placement_premium_services__c(
            Id = fflib_IDGenerator.generate(Placement_premium_services__c.SObjectType),
            Placement__c = placement.Id,
            Premium_service__c = premiumService1.Id,
            Premium_service__r = premiumService1,
            Price__c = 100
        );

        Placement_premium_services__c placementPremiumService2 = new Placement_premium_services__c(
            Id = fflib_IDGenerator.generate(Placement_premium_services__c.SObjectType),
            Placement__c = placement.Id,
            Premium_service__c = premiumService2.Id,
            Premium_service__r = premiumService2,
            Price__c = 100
        );

        PlacementPremiumServiceSelectorImplMock placementPremiumServiceSelector = new PlacementPremiumServiceSelectorImplMock(new List<Placement_premium_services__c>{placementPremiumService, placementPremiumService2});
        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        PlacementPremiumServicesService placementPremiumServicesService = new PlacementPremiumServicesService(placementPremiumServiceSelector, placementSelector);

        Test.startTest();
        List<Placement__c> placementsToUpdate = placementPremiumServicesService.getPlacementsWithUpdatedSelectedServices(new Set<Id>{placement.Id});
        Test.stopTest();

        System.assertEquals(1, placementsToUpdate.size());
        List<String> heroPremiumServices = placementsToUpdate[0].Hero_premium_services__c.split(';');
        System.assertEquals(2, heroPremiumServices.size());
        System.assertEquals(true, heroPremiumServices.contains('Selfbilling - Customer prepares the invoice on behalf of Contractor'));
        System.assertEquals(true, heroPremiumServices.contains('Customer\'s business and professional liability insurance'));
    }

    @isTest
    static void testGetPicklistValueByPremiumServiceName() {
        PlacementPremiumServicesService placementPremiumServicesService = new PlacementPremiumServicesService(new PlacementPremiumServiceSelectorImpl(), new PlacementSelectorImpl());
        System.assertEquals('Selfbilling - Customer prepares the invoice on behalf of Contractor', placementPremiumServicesService.picklistValueByPremiumServiceName.get('Selfbilling'));
        System.assertEquals('Customer\'s business and professional liability insurance', placementPremiumServicesService.picklistValueByPremiumServiceName.get('Bedrijfs/beroepsaansprakelijkheidsverzekering'));
        System.assertEquals('An abbreviated payment period of 30 days', placementPremiumServicesService.picklistValueByPremiumServiceName.get('Betaaltermijn van jouw factuur naar 30 dagen'));
        System.assertEquals('An abbreviated payment period of 15 days', placementPremiumServicesService.picklistValueByPremiumServiceName.get('Betaaltermijn van jouw factuur naar 15 dagen'));
        System.assertEquals('An abbreviated payment period of 7 days', placementPremiumServicesService.picklistValueByPremiumServiceName.get('Betaaltermijn van jouw factuur naar 7 dagen'));
        System.assertEquals('An abbreviated payment period of 48 hours', placementPremiumServicesService.picklistValueByPremiumServiceName.get('Betaaltermijn van jouw factuur naar 48 uur'));
    }
}