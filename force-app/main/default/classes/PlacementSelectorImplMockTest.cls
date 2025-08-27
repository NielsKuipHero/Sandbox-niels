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
private class PlacementSelectorImplMockTest {

    @isTest
    static void testDefaultConstructor() {
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock();
        
        System.assertNotEquals(null, mock.dmlTracker, 'DML tracker should be initialized');
        System.assertNotEquals(null, mock.calledMethods, 'Called methods map should be initialized');
        System.assertEquals(0, mock.dmlTracker.recordsUpdated, 'Records updated should start at 0');
        System.assertEquals(0, mock.calledMethods.size(), 'Called methods should start empty');
    }

    @isTest
    static void testConstructorWithPlacement() {
        Placement__c testPlacement = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacement);
        
        System.assertEquals(testPlacement, mock.getPlacementById(null), 'Should return the placement passed to constructor');
    }

    @isTest
    static void testConstructorWithPlacements() {
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType)),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType))
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        System.assertEquals(testPlacements, mock.getPlacementsByIds(new Set<Id>()), 'Should return the placements passed to constructor');
    }

    @isTest
    static void testConstructorWithInsuranceRequirements() {
        Map<Id, Map<String, Object>> insuranceRequirements = new Map<Id, Map<String, Object>>();
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(insuranceRequirements);
        
        System.assertEquals(insuranceRequirements, mock.getMaxInsuranceRequirementsByVendorIds(new Set<Id>()), 'Should return the insurance requirements passed to constructor');
    }

    @isTest
    static void testGetPlacementById() {
        Placement__c testPlacement = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacement);
        
        Placement__c result = mock.getPlacementById(fflib_IDGenerator.generate(Placement__c.SObjectType));
        System.assertEquals(testPlacement, result, 'Should return the placement from constructor');
    }

    @isTest
    static void testGetPlacementsByIds() {
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType)),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType))
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getPlacementsByIds(new Set<Id>{fflib_IDGenerator.generate(Placement__c.SObjectType)});
        System.assertEquals(testPlacements, result, 'Should return the placements from constructor');
    }

    @isTest
    static void testGetPlacementsByProfessionalId() {
        Id professionalId = fflib_IDGenerator.generate(Contact.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Professional__c = professionalId),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Professional__c = professionalId)
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getPlacementsByProfessionalId(professionalId);
        System.assertEquals(2, result.size(), 'Should return 2 placements for the specified professional');
        System.assertEquals(professionalId, result[0].Professional__c, 'First result should have correct professional ID');
        System.assertEquals(professionalId, result[1].Professional__c, 'Second result should have correct professional ID');
    }

    @isTest
    static void testGetActiveAndNewPlacementsByVendorIds() {
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Active'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Not started'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Cancelled'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = fflib_IDGenerator.generate(Account.SObjectType), Status__c = 'Active')
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getActiveAndNewPlacementsByVendorIds(new Set<Id>{vendorId});
        System.assertEquals(2, result.size(), 'Should return 2 active/new placements for the specified vendor');
    }

    @isTest
    static void testGetMaxInsuranceRequirementsByVendorIds() {
        Map<Id, Map<String, Object>> insuranceRequirements = new Map<Id, Map<String, Object>>();
        insuranceRequirements.put(fflib_IDGenerator.generate(Account.SObjectType), new Map<String, Object>{'test' => 'value'});
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(insuranceRequirements);
        
        Map<Id, Map<String, Object>> result = mock.getMaxInsuranceRequirementsByVendorIds(new Set<Id>{fflib_IDGenerator.generate(Account.SObjectType)});
        System.assertEquals(insuranceRequirements, result, 'Should return the insurance requirements from constructor');
    }

    @isTest
    static void testGetActivePlacementsByEntityFieldMap() {
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Active'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Cancelled')
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        Map<String, Set<Id>> entityMap = new Map<String, Set<Id>>{'Vendor__c' => new Set<Id>{vendorId}};
        List<Placement__c> result = mock.getActivePlacementsByEntityFieldMap(entityMap);
        System.assertEquals(1, result.size(), 'Should return 1 active placement for the specified vendor');
        System.assertEquals('Active', result[0].Status__c, 'Should only return active placements');
    }

    @isTest
    static void testGetPlacementsByEntityFieldMap() {
        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Active'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Not started'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Vendor__c = vendorId, Status__c = 'Cancelled')
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        Map<String, Set<Id>> entityMap = new Map<String, Set<Id>>{'Vendor__c' => new Set<Id>{vendorId}};
        List<Placement__c> result = mock.getPlacementsByEntityFieldMap(entityMap);
        System.assertEquals(2, result.size(), 'Should return 2 active/new placements for the specified vendor');
    }

    @isTest
    static void testGetPlacementsForActivation() {
        Date today = Date.today();
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Start_date__c = today, Status__c = 'Not started', Expected_end_date__c = today.addDays(1)),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Start_date__c = today.addDays(1), Status__c = 'Not started', Expected_end_date__c = today.addDays(2)),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Start_date__c = today, Status__c = 'Active', Expected_end_date__c = today.addDays(1))
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getPlacementsForActivation();
        System.assertEquals(1, result.size(), 'Should return 1 placement ready for activation');
        System.assertEquals('Not started', result[0].Status__c, 'Should only return non-active, non-cancelled placements');
    }

    @isTest
    static void testGetPlacementsForEnd() {
        Date today = Date.today();
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), End_date__c = today, Status__c = 'Active'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), End_date__c = today, Status__c = 'Ended'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), End_date__c = today.addDays(1), Status__c = 'Active')
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getPlacementsForEnd();
        System.assertEquals(1, result.size(), 'Should return 1 placement ready for ending');
        System.assertEquals('Active', result[0].Status__c, 'Should only return non-ended, non-cancelled placements');
    }

    @isTest
    static void testGetActivePlacementsWithStartDateTodayAndHeroPortalTimesheet() {
        Date today = Date.today();
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Start_date__c = today, Time_registration_via__c = 'Hero portal', Status__c = 'Active'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Start_date__c = today.addDays(1), Time_registration_via__c = 'Hero portal', Status__c = 'Active'),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType), Start_date__c = today, Time_registration_via__c = 'Customer timesheet', Status__c = 'Active')
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getActivePlacementsWithStartDateTodayAndHeroPortalTimesheet();
        System.assertEquals(1, result.size(), 'Should return 1 placement with today start date and Hero portal timesheet');
        System.assertEquals('Hero portal', result[0].Time_registration_via__c, 'Should only return Hero portal timesheet placements');
    }

    @isTest
    static void testGetPlacementsForAgreementGeneration() {
        Id placementId1 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id placementId2 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = placementId1),
            new Placement__c(Id = placementId2)
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        Map<Id, Placement__c> result = mock.getPlacementsForAgreementGeneration(new Set<Id>{placementId1, placementId2});
        System.assertEquals(2, result.size(), 'Should return 2 placements for agreement generation');
        System.assert(result.containsKey(placementId1), 'Should contain first placement ID');
        System.assert(result.containsKey(placementId2), 'Should contain second placement ID');
    }

    @isTest
    static void testGetPlacementsForDocumentationGeneration() {
        Id placementId1 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id placementId2 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = placementId1),
            new Placement__c(Id = placementId2)
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        Map<Id, Placement__c> result = mock.getPlacementsForDocumentationGeneration(new Set<Id>{placementId1, placementId2});
        System.assertEquals(2, result.size(), 'Should return 2 placements for documentation generation');
        System.assert(result.containsKey(placementId1), 'Should contain first placement ID');
        System.assert(result.containsKey(placementId2), 'Should contain second placement ID');
    }

    @isTest
    static void testGetPlacementsForWelcomeEmail() {
        Id placementId1 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id placementId2 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = placementId1),
            new Placement__c(Id = placementId2)
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getPlacementsForWelcomeEmail(new Set<Id>{placementId1, placementId2});
        System.assertEquals(0, result.size(), 'Should return 0 placements ready for welcome email');
    }

    @isTest
    static void testGetPlacementsForDossierItemCreation() {
        Id placementId1 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id placementId2 = fflib_IDGenerator.generate(Placement__c.SObjectType);
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = placementId1),
            new Placement__c(Id = placementId2)
        };
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock(testPlacements);
        
        List<Placement__c> result = mock.getPlacementsForDossierItemCreation(new Set<Id>{placementId1, placementId2});
        System.assertEquals(2, result.size(), 'Should return 2 placements ready for dossier item creation');
    }

    @isTest
    static void testUpdatePlacement() {
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock();
        Placement__c testPlacement = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));
        
        mock.updatePlacement(testPlacement);
        
        System.assertEquals(1, mock.dmlTracker.recordsUpdated, 'Should increment records updated counter');
        System.assertEquals(1, mock.calledMethods.get('updatePlacement'), 'Should track updatePlacement method call');
    }

    @isTest
    static void testUpdatePlacements() {
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock();
        List<Placement__c> testPlacements = new List<Placement__c>{
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType)),
            new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType))
        };
        
        mock.updatePlacements(testPlacements);
        
        System.assertEquals(2, mock.dmlTracker.recordsUpdated, 'Should increment records updated counter by list size');
        System.assertEquals(1, mock.calledMethods.get('updatePlacements'), 'Should track updatePlacements method call');
    }

    @isTest
    static void testClearState() {
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock();
        Placement__c testPlacement = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));
        
        // Set some state
        mock.updatePlacement(testPlacement);
        System.assertEquals(1, mock.dmlTracker.recordsUpdated, 'State should be set');
        
        // Clear state
        mock.clearState();
        
        System.assertEquals(0, mock.dmlTracker.recordsUpdated, 'DML tracker should be reset');
        System.assertEquals(0, mock.calledMethods.size(), 'Called methods should be cleared');
        System.assertEquals(null, mock.getPlacementById(null), 'Placement should be cleared');
    }

    @isTest
    static void testMultipleMethodCalls() {
        PlacementSelectorImplMock mock = new PlacementSelectorImplMock();
        Placement__c testPlacement = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));
        
        // Call methods multiple times
        mock.updatePlacement(testPlacement);
        mock.updatePlacement(testPlacement);
        mock.updatePlacements(new List<Placement__c>{testPlacement});
        
        System.assertEquals(3, mock.dmlTracker.recordsUpdated, 'Should track total records updated');
        System.assertEquals(2, mock.calledMethods.get('updatePlacement'), 'Should track multiple updatePlacement calls');
        System.assertEquals(1, mock.calledMethods.get('updatePlacements'), 'Should track updatePlacements call');
    }
}