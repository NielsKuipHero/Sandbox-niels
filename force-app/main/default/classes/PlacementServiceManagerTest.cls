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
private class PlacementServiceManagerTest {

    @isTest
    static void testGetInstance() {
        // Test singleton pattern
        PlacementServiceManager instance1 = PlacementServiceManager.getInstance();
        PlacementServiceManager instance2 = PlacementServiceManager.getInstance();
        
        System.assertNotEquals(null, instance1, 'Instance should not be null');
        System.assertEquals(instance1, instance2, 'Should return the same instance');
    }

    @isTest
    static void testResetInstance() {
        // Get initial instance
        PlacementServiceManager instance1 = PlacementServiceManager.getInstance();
        
        // Reset instance
        PlacementServiceManager.resetInstance();
        
        // Get new instance
        PlacementServiceManager instance2 = PlacementServiceManager.getInstance();
        
        System.assertNotEquals(instance1, instance2, 'Should return different instances after reset');
    }

    @isTest
    static void testGetPlacementPremiumServicesService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PlacementPremiumServicesService service1 = manager.getPlacementPremiumServicesService();
        PlacementPremiumServicesService service2 = manager.getPlacementPremiumServicesService();
        
        System.assertNotEquals(null, service1, 'PlacementPremiumServicesService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetPlacementStatusService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PlacementStatusService service1 = manager.getPlacementStatusService();
        PlacementStatusService service2 = manager.getPlacementStatusService();
        
        System.assertNotEquals(null, service1, 'PlacementStatusService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetAgreementGenerationService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        AgreementGenerationService service1 = manager.getAgreementGenerationService();
        AgreementGenerationService service2 = manager.getAgreementGenerationService();
        
        System.assertNotEquals(null, service1, 'AgreementGenerationService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetPortalActivationService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PortalActivationService service1 = manager.getPortalActivationService();
        PortalActivationService service2 = manager.getPortalActivationService();
        
        System.assertNotEquals(null, service1, 'PortalActivationService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetPlacementEmailService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PlacementEmailService service1 = manager.getPlacementEmailService();
        PlacementEmailService service2 = manager.getPlacementEmailService();
        
        System.assertNotEquals(null, service1, 'PlacementEmailService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetPlacementDossierPhaseService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PlacementDossierPhaseService service1 = manager.getPlacementDossierPhaseService();
        PlacementDossierPhaseService service2 = manager.getPlacementDossierPhaseService();
        
        System.assertNotEquals(null, service1, 'PlacementDossierPhaseService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetDossierItemEligibilityServiceCreation() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        DossierItemEligibilityService service1 = manager.getDossierItemEligibilityServiceCreation();
        DossierItemEligibilityService service2 = manager.getDossierItemEligibilityServiceCreation();
        
        System.assertNotEquals(null, service1, 'DossierItemEligibilityService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetDossierItemEligibilityServiceRenewal() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        DossierItemEligibilityService service1 = manager.getDossierItemEligibilityServiceRenewal();
        DossierItemEligibilityService service2 = manager.getDossierItemEligibilityServiceRenewal();
        
        System.assertNotEquals(null, service1, 'DossierItemEligibilityService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetPlacementDossierItemCollectionService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PlacementDossierItemCollectionService service1 = manager.getPlacementDossierItemCollectionService();
        PlacementDossierItemCollectionService service2 = manager.getPlacementDossierItemCollectionService();
        
        System.assertNotEquals(null, service1, 'PlacementDossierItemCollectionService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetCombinedDossierProgressService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        CombinedDossierProgressService service1 = manager.getCombinedDossierProgressService();
        CombinedDossierProgressService service2 = manager.getCombinedDossierProgressService();
        
        System.assertNotEquals(null, service1, 'CombinedDossierProgressService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetActiveOrFuturePlacementService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        ActiveOrFuturePlacementService service1 = manager.getActiveOrFuturePlacementService();
        ActiveOrFuturePlacementService service2 = manager.getActiveOrFuturePlacementService();
        
        System.assertNotEquals(null, service1, 'ActiveOrFuturePlacementService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetPlacementFieldService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        PlacementFieldService service1 = manager.getPlacementFieldService();
        PlacementFieldService service2 = manager.getPlacementFieldService();
        
        System.assertNotEquals(null, service1, 'PlacementFieldService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetInsuranceRequirementsService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        InsuranceRequirementsService service1 = manager.getInsuranceRequirementsService();
        InsuranceRequirementsService service2 = manager.getInsuranceRequirementsService();
        
        System.assertNotEquals(null, service1, 'InsuranceRequirementsService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetDossierCreationService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        DossierCreationService service1 = manager.getDossierCreationService();
        DossierCreationService service2 = manager.getDossierCreationService();
        
        System.assertNotEquals(null, service1, 'DossierCreationService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }

    @isTest
    static void testGetDocumentationGenerationService() {
        PlacementServiceManager manager = PlacementServiceManager.getInstance();
        
        DocumentationGenerationService service1 = manager.getDocumentationGenerationService();
        DocumentationGenerationService service2 = manager.getDocumentationGenerationService();
        
        System.assertNotEquals(null, service1, 'DocumentationGenerationService should not be null');
        System.assertEquals(service1, service2, 'Should return the same service instance');
    }
}