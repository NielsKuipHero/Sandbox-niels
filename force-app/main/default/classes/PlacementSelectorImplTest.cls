/**
 * This class contains unit tests for validating the behavior of PlacementSelectorImpl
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
private class PlacementSelectorImplTest {

    @TestSetup
    static void setupTestData() {
        // Create test user
        TestDataFactory.getContractsUser('test.contractsuser@invalid.invalid');
    }

    @isTest
    static void testGetPlacementById() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            insert placement;

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            Placement__c retrievedPlacement = selector.getPlacementById(placement.Id);

            // Assertions
            System.assertNotEquals(null, retrievedPlacement, 'Placement should be retrieved');
            System.assertEquals(placement.Id, retrievedPlacement.Id, 'Placement ID should match');
            System.assertEquals(placement.Customer__c, retrievedPlacement.Customer__c, 'Customer should match');
            System.assertEquals(placement.Vendor__c, retrievedPlacement.Vendor__c, 'Vendor should match');
            System.assertEquals(placement.Professional__c, retrievedPlacement.Professional__c, 'Professional should match');
        }
    }

    @isTest
    static void testGetPlacementsByIds() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            List<Placement__c> placements = new List<Placement__c>();
            for (Integer i = 0; i < 3; i++) {
                Placement__c placement = TestDataFactory.getCompleteNPlacement();
                placements.add(placement);
            }
            insert placements;

            Set<Id> placementIds = new Set<Id>();
            for (Placement__c placement : placements) {
                placementIds.add(placement.Id);
            }

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getPlacementsByIds(placementIds);

            // Assertions
            System.assertEquals(3, retrievedPlacements.size(), 'Should retrieve 3 placements');
            for (Placement__c retrievedPlacement : retrievedPlacements) {
                System.assert(placementIds.contains(retrievedPlacement.Id), 'Retrieved placement ID should be in the input set');
            }
        }
    }

    @isTest
    static void testGetActiveAndNewPlacementsByVendorIds() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();

            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            // Create placements with different statuses
            List<Placement__c> placements = new List<Placement__c>();
            
            // Active placement
            Placement__c activePlacement = TestDataFactory.getCompleteNPlacement();
            activePlacement.Vendor__c = vendor.Id;
            activePlacement.Customer__c = customer.Id;
            activePlacement.Professional__c = professional.Id;
            activePlacement.Status__c = PlacementConstants.activeStatus;
            activePlacement.Start_date__c = Date.today().addDays(-1);
            activePlacement.Expected_end_date__c = Date.today().addDays(30);
            placements.add(activePlacement);

            // New placement
            Placement__c newPlacement = TestDataFactory.getCompleteNPlacement();
            newPlacement.Vendor__c = vendor.Id;
            newPlacement.Customer__c = customer.Id;
            newPlacement.Professional__c = professional.Id;
            newPlacement.Status__c = PlacementConstants.newStatus;
            newPlacement.Start_date__c = Date.today().addDays(1);
            newPlacement.Expected_end_date__c = Date.today().addDays(30);
            placements.add(newPlacement);

            // Ended placement (should not be returned)
            Placement__c endedPlacement = TestDataFactory.getCompleteNPlacement();
            endedPlacement.Vendor__c = vendor.Id;
            endedPlacement.Customer__c = customer.Id;
            endedPlacement.Professional__c = professional.Id;
            endedPlacement.Status__c = PlacementConstants.endedStatus;
            endedPlacement.Start_date__c = Date.today().addDays(-10);
            endedPlacement.Expected_end_date__c = Date.today().addDays(-1);
            endedPlacement.End_date__c = Date.today().addDays(-1);
            placements.add(endedPlacement);

            insert placements;

            Set<Id> vendorIds = new Set<Id>{ vendor.Id };

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getActiveAndNewPlacementsByVendorIds(vendorIds);

            // Assertions
            System.assertEquals(2, retrievedPlacements.size(), 'Should retrieve 2 placements (active and new)');
            for (Placement__c retrievedPlacement : retrievedPlacements) {
                System.assertEquals(vendor.Id, retrievedPlacement.Vendor__c, 'Vendor should match');
            }
        }
    }

    @isTest
    static void testGetPlacementsByProfessionalId() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            // Create placements for the professional
            List<Placement__c> placements = new List<Placement__c>();
            for (Integer i = 0; i < 3; i++) {
                Placement__c placement = TestDataFactory.getCompleteNPlacement();
                placement.Vendor__c = vendor.Id;
                placement.Customer__c = customer.Id;
                placement.Professional__c = professional.Id;
                placement.Status__c = PlacementConstants.activeStatus;
                placements.add(placement);
            }
            insert placements;

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getPlacementsByProfessionalId(professional.Id);

            // Assertions
            System.assertEquals(3, retrievedPlacements.size(), 'Should retrieve 3 placements for the professional');
        }
    }

    @isTest
    static void testGetMaxInsuranceRequirementsByVendorIds() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            // Create placements with different insurance requirements
            List<Placement__c> placements = new List<Placement__c>();
            
            Placement__c placement1 = TestDataFactory.getCompleteNPlacement();
            placement1.Vendor__c = vendor.Id;
            placement1.Customer__c = customer.Id;
            placement1.Professional__c = professional.Id;
            placement1.Start_date__c = Date.today().addDays(-1);
            placement1.Expected_end_date__c = Date.today().addDays(30);
            placement1.Business_liability_min_incident_coverage__c = 100000;
            placement1.Business_liability_min_yearly_coverage__c = 1000000;
            placement1.Prof_liability_min_incident_coverage__c = 50000;
            placement1.Prof_liability_min_yearly_coverage__c = 500000;
            placements.add(placement1);

            Placement__c placement2 = TestDataFactory.getCompleteNPlacement();
            placement2.Vendor__c = vendor.Id;
            placement2.Customer__c = customer.Id;
            placement2.Professional__c = professional.Id;
            placement2.Start_date__c = Date.today().addDays(-1);
            placement2.Expected_end_date__c = Date.today().addDays(30);
            placement2.Business_liability_min_incident_coverage__c = 200000;
            placement2.Business_liability_min_yearly_coverage__c = 2000000;
            placement2.Prof_liability_min_incident_coverage__c = 100000;
            placement2.Prof_liability_min_yearly_coverage__c = 1000000;
            placements.add(placement2);

            insert placements;

            Set<Id> vendorIds = new Set<Id>{ vendor.Id };

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            Map<Id, Map<String, Object>> result = selector.getMaxInsuranceRequirementsByVendorIds(vendorIds);

            // Assertions
            System.assert(result.containsKey(vendor.Id), 'Result should contain vendor ID');
            Map<String, Object> requirements = result.get(vendor.Id);
            System.assertEquals(200000, requirements.get('maxBusIncident'), 'Max business incident coverage should be 200000');
            System.assertEquals(2000000, requirements.get('maxBusYearly'), 'Max business yearly coverage should be 2000000');
            System.assertEquals(100000, requirements.get('maxProfIncident'), 'Max professional incident coverage should be 100000');
            System.assertEquals(1000000, requirements.get('maxProfYearly'), 'Max professional yearly coverage should be 1000000');
        }
    }

    @isTest
    static void testGetActivePlacementsByEntityFieldMap() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            placement.Vendor__c = vendor.Id;
            placement.Customer__c = customer.Id;
            placement.Professional__c = professional.Id;
            placement.Status__c = PlacementConstants.activeStatus;
            placement.Start_date__c = Date.today().addDays(-1);
            placement.Expected_end_date__c = Date.today().addDays(30);
            insert placement;

            // Test with different entity field maps
            Map<String, Set<Id>> entityIdsByFieldName = new Map<String, Set<Id>>{
                'Vendor__c' => new Set<Id>{ vendor.Id },
                'Customer__c' => new Set<Id>{ customer.Id },
                'Professional__c' => new Set<Id>{ professional.Id }
            };

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getActivePlacementsByEntityFieldMap(entityIdsByFieldName);

            // Assertions
            System.assertEquals(1, retrievedPlacements.size(), 'Should retrieve 1 placement');
            System.assertEquals(placement.Id, retrievedPlacements[0].Id, 'Placement ID should match');
        }
    }

    @isTest
    static void testGetPlacementsByEntityFieldMap() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            // Create placements with different statuses
            List<Placement__c> placements = new List<Placement__c>();
            
            Placement__c activePlacement = TestDataFactory.getCompleteNPlacement();
            activePlacement.Vendor__c = vendor.Id;
            activePlacement.Customer__c = customer.Id;
            activePlacement.Professional__c = professional.Id;
            activePlacement.Status__c = PlacementConstants.activeStatus;
            activePlacement.Start_date__c = Date.today().addDays(-1);
            activePlacement.Expected_end_date__c = Date.today().addDays(30);
            placements.add(activePlacement);

            Placement__c newPlacement = TestDataFactory.getCompleteNPlacement();
            newPlacement.Vendor__c = vendor.Id;
            newPlacement.Customer__c = customer.Id;
            newPlacement.Professional__c = professional.Id;
            newPlacement.Status__c = PlacementConstants.newStatus;
            newPlacement.Start_date__c = Date.today().addDays(1);
            newPlacement.Expected_end_date__c = Date.today().addDays(30);
            placements.add(newPlacement);

            insert placements;

            Map<String, Set<Id>> entityIdsByFieldName = new Map<String, Set<Id>>{
                'Vendor__c' => new Set<Id>{ vendor.Id }
            };

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getPlacementsByEntityFieldMap(entityIdsByFieldName);

            // Assertions
            System.assertEquals(2, retrievedPlacements.size(), 'Should retrieve 2 placements (active and new)');
            for (Placement__c retrievedPlacement : retrievedPlacements) {
                System.assertEquals(vendor.Id, retrievedPlacement.Vendor__c, 'Vendor should match');
            }
        }
    }

    @isTest
    static void testGetPlacementsForActivation() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            // Create placement ready for activation
            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            placement.Vendor__c = vendor.Id;
            placement.Customer__c = customer.Id;
            placement.Professional__c = professional.Id;
            placement.Start_date__c = Date.today();
            placement.Expected_end_date__c = Date.today().addDays(30);
            insert placement;

            placement.Status__c = PlacementConstants.newStatus;
            update placement;

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getPlacementsForActivation();

            // Assertions
            System.assertEquals(1, retrievedPlacements.size(), 'Should retrieve 1 placement for activation');
            System.assertEquals(placement.Id, retrievedPlacements[0].Id, 'Placement ID should match');
            System.assertEquals(Date.today(), retrievedPlacements[0].Start_date__c, 'Start date should be today');
        }
    }

    @isTest
    static void testGetActivePlacementsWithStartDateTodayAndHeroPortalTimesheet() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            Contact approver = TestDataFactory.getContact();
            approver.AccountId = customer.Id;
            insert approver;

            // Create placement with Hero portal timesheet
            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            placement.Vendor__c = vendor.Id;
            placement.Customer__c = customer.Id;
            placement.Professional__c = professional.Id;
            placement.Start_date__c = Date.today();
            placement.Expected_end_date__c = Date.today().addDays(30);
            placement.Time_registration_via__c = 'Hero portal';
            placement.Status__c = PlacementConstants.activeStatus;
            placement.Approver_timesheets__c = approver.Id;
            placement.Secondary_approver_timesheets__c = approver.Id;
            insert placement;

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> retrievedPlacements = selector.getActivePlacementsWithStartDateTodayAndHeroPortalTimesheet();

            // Assertions
            System.assertEquals(1, retrievedPlacements.size(), 'Should retrieve 1 placement');
            System.assertEquals(placement.Id, retrievedPlacements[0].Id, 'Placement ID should match');
            System.assertEquals('Hero portal', placement.Time_registration_via__c, 'Time registration should be Hero portal');
        }
    }

    @isTest
    static void testGetPlacementsForAgreementGeneration() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Account vendor = TestDataFactory.getVendorAccount();
            Account customer = TestDataFactory.getCustomerAccount();
            insert customer;

            Contact professional = TestDataFactory.getContact();
            professional.AccountId = customer.Id;
            insert professional;

            Administration__c administration = new Administration__c();
            administration.Name = 'Test Admin';
            insert administration;

            // Create placement for agreement generation
            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            placement.Vendor__c = vendor.Id;
            placement.Customer__c = customer.Id;
            placement.Professional__c = professional.Id;
            placement.Start_date__c = Date.today();
            placement.Expected_end_date__c = Date.today().addDays(30);
            placement.Purchase_rate__c = 100;
            placement.Sales_rate__c = 120;
            placement.Hours__c = 40;
            placement.Hours_specification__c = 'Per week';
            placement.Function_professional__c = 'Developer';
            placement.Contract_manager__c = System.UserInfo.getUserId();
            placement.Administration__c = administration.Id;
            placement.Assignment_description__c = 'Test assignment';
            placement.Customer_signatory__c = professional.Id;
            placement.Customer_agreement_approver__c = professional.Id;
            placement.Vendor_signatory__c = professional.Id;
            placement.Vendor_agreement_approver__c = professional.Id;
            placement.Placement_vendor_relation__c = 'Vendor';
            insert placement;

            Set<Id> placementIds = new Set<Id>{ placement.Id };

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            Map<Id, Placement__c> retrievedPlacements = selector.getPlacementsForAgreementGeneration(placementIds);

            // Assertions
            System.assertEquals(1, retrievedPlacements.size(), 'Should retrieve 1 placement');
            System.assert(retrievedPlacements.containsKey(placement.Id), 'Should contain the placement ID');
            Placement__c retrievedPlacement = retrievedPlacements.get(placement.Id);
            System.assertEquals(placement.Start_date__c, retrievedPlacement.Start_date__c, 'Start date should match');
            System.assertEquals(placement.Expected_end_date__c, retrievedPlacement.Expected_end_date__c, 'Expected end date should match');
            System.assertEquals(placement.Purchase_rate__c, retrievedPlacement.Purchase_rate__c, 'Purchase rate should match');
            System.assertEquals(placement.Sales_rate__c, retrievedPlacement.Sales_rate__c, 'Sales rate should match');
        }
    }

    @isTest
    static void testUpdatePlacements() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            // Create test data
            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            insert placement;

            // Update the placement
            placement.Status__c = PlacementConstants.cancelledStatus;

            // Test the method
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            selector.updatePlacements(new List<Placement__c>{ placement });

            // Verify the update
            Placement__c updatedPlacement = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
            System.assertEquals(PlacementConstants.cancelledStatus, updatedPlacement.Status__c, 'Status should be updated');
        }
    }

    @isTest
    static void testGetPlacementByIdWithNullId() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            
            try {
                Placement__c result = selector.getPlacementById(null);
                System.assert(false, 'Should have thrown an exception for null ID');
            } catch (Exception e) {
                // Expected behavior - null ID should cause an exception
                System.assert(true, 'Exception thrown as expected for null ID');
            }
        }
    }

    @isTest
    static void testGetPlacementsByIdsWithEmptySet() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            List<Placement__c> result = selector.getPlacementsByIds(new Set<Id>());
            
            System.assertEquals(0, result.size(), 'Should return empty list for empty set');
        }
    }

    @isTest
    static void testGetMaxInsuranceRequirementsByVendorIdsWithNoActivePlacements() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            Account vendor = TestDataFactory.getVendorAccount();
            Set<Id> vendorIds = new Set<Id>{ vendor.Id };

            PlacementSelectorImpl selector = new PlacementSelectorImpl();
            Map<Id, Map<String, Object>> result = selector.getMaxInsuranceRequirementsByVendorIds(vendorIds);
            
            System.assertEquals(0, result.size(), 'Should return empty map when no active placements exist');
        }
    }
}