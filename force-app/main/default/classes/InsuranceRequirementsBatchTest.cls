@isTest
private class InsuranceRequirementsBatchTest {
    
    @TestSetup
    static void setupTestData() {
        // Create test accounts (vendors)
        List<Account> vendors = new List<Account>();
        for (Integer i = 0; i < 3; i++) {
            vendors.add(new Account(
                Name = 'Test Vendor ' + i,
                Vendor_type__c = 'Vendor'
            ));
        }
        insert vendors;
        
        // Create multiple test placements per vendor to test aggregation
        List<Placement__c> placements = new List<Placement__c>();
        
        // Vendor 0: Multiple placements with different requirements
        placements.add(new Placement__c(
            Vendor__c = vendors[0].Id,
            Status__c = 'Active',
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(30),
            Prof_liability_insurance_required__c = 'No',
            Business_liability_insurance_required__c = 'No',
            Business_liability_min_incident_coverage__c = 0,
            Business_liability_min_yearly_coverage__c = 0,
            Prof_liability_min_incident_coverage__c = 0,
            Prof_liability_min_yearly_coverage__c = 0
        ));
        placements.add(new Placement__c(
            Vendor__c = vendors[0].Id,
            Status__c = 'Active',
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(30),
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_insurance_required__c = 'Yes (adequate)',
            Business_liability_min_incident_coverage__c = 1000000,
            Business_liability_min_yearly_coverage__c = 2000000,
            Prof_liability_min_incident_coverage__c = 500000,
            Prof_liability_min_yearly_coverage__c = 1000000
        ));
        
        // Vendor 1: Multiple placements with different requirements
        placements.add(new Placement__c(
            Vendor__c = vendors[1].Id,
            Status__c = 'Active',
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(30),
            Prof_liability_insurance_required__c = 'Yes (adequate)',
            Business_liability_insurance_required__c = 'Yes (adequate)',
            Business_liability_min_incident_coverage__c = 500000,
            Business_liability_min_yearly_coverage__c = 1000000,
            Prof_liability_min_incident_coverage__c = 250000,
            Prof_liability_min_yearly_coverage__c = 500000
        ));
        placements.add(new Placement__c(
            Vendor__c = vendors[1].Id,
            Status__c = 'Active',
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(30),
            Prof_liability_insurance_required__c = 'No',
            Business_liability_insurance_required__c = 'No',
            Business_liability_min_incident_coverage__c = 0,
            Business_liability_min_yearly_coverage__c = 0,
            Prof_liability_min_incident_coverage__c = 0,
            Prof_liability_min_yearly_coverage__c = 0
        ));
        
        // Vendor 2: Single placement
        placements.add(new Placement__c(
            Vendor__c = vendors[2].Id,
            Status__c = 'Active',
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(30),
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_min_incident_coverage__c = 2000000,
            Business_liability_min_yearly_coverage__c = 4000000,
            Prof_liability_min_incident_coverage__c = 1000000,
            Prof_liability_min_yearly_coverage__c = 2000000
        ));
        
        insert placements;
    }
    
    @isTest
    static void testBatchProcessing() {
        // Get test data
        List<Dossier__c> testDossiers = [SELECT Id, Account__c FROM Dossier__c WHERE Account__c != null];
        System.assertEquals(3, testDossiers.size(), 'Should have 3 test dossiers');
        
        Test.startTest();
        
        // Execute the batch with batch size equal to total records to ensure single execution
        InsuranceRequirementsBatch.executeBatch(3);
        
        Test.stopTest();
        
        // Verify results - should have highest requirements from each vendor's placements
        List<Dossier__c> updatedDossiers = [
            SELECT Id, Account__c,
                   Prof_liability_insurance_required__c,
                   Business_liability_insurance_required__c,
                   Business_liability_min_incident_coverage__c,
                   Business_liability_min_yearly_coverage__c,
                   Prof_liability_min_incident_coverage__c,
                   Prof_liability_min_yearly_coverage__c
            FROM Dossier__c 
            WHERE Account__c != null
            ORDER BY Account__c
        ];
        
        // Vendor 0: Should have highest requirements (Yes minimum coverage from second placement)
        System.assertEquals('Yes (minimum coverage)', updatedDossiers[0].Prof_liability_insurance_required__c, 
            'Vendor 0 should have highest professional liability requirement');
        System.assertEquals('Yes (adequate)', updatedDossiers[0].Business_liability_insurance_required__c, 
            'Vendor 0 should have adequate business liability requirement');
        System.assertEquals(1000000, updatedDossiers[0].Business_liability_min_incident_coverage__c, 
            'Vendor 0 should have highest business liability incident coverage');
        System.assertEquals(2000000, updatedDossiers[0].Business_liability_min_yearly_coverage__c, 
            'Vendor 0 should have highest business liability yearly coverage');
        System.assertEquals(500000, updatedDossiers[0].Prof_liability_min_incident_coverage__c, 
            'Vendor 0 should have highest professional liability incident coverage');
        System.assertEquals(1000000, updatedDossiers[0].Prof_liability_min_yearly_coverage__c, 
            'Vendor 0 should have highest professional liability yearly coverage');
        
        // Vendor 1: Should have highest requirements (Yes adequate from first placement)
        System.assertEquals('Yes (adequate)', updatedDossiers[1].Prof_liability_insurance_required__c, 
            'Vendor 1 should have adequate professional liability requirement');
        System.assertEquals('Yes (adequate)', updatedDossiers[1].Business_liability_insurance_required__c, 
            'Vendor 1 should have adequate business liability requirement');
        System.assertEquals(500000, updatedDossiers[1].Business_liability_min_incident_coverage__c, 
            'Vendor 1 should have highest business liability incident coverage');
        System.assertEquals(1000000, updatedDossiers[1].Business_liability_min_yearly_coverage__c, 
            'Vendor 1 should have highest business liability yearly coverage');
        System.assertEquals(250000, updatedDossiers[1].Prof_liability_min_incident_coverage__c, 
            'Vendor 1 should have highest professional liability incident coverage');
        System.assertEquals(500000, updatedDossiers[1].Prof_liability_min_yearly_coverage__c, 
            'Vendor 1 should have highest professional liability yearly coverage');
        
        // Vendor 2: Should have single placement requirements
        System.assertEquals('Yes (minimum coverage)', updatedDossiers[2].Prof_liability_insurance_required__c, 
            'Vendor 2 should have minimum coverage professional liability requirement');
        System.assertEquals('Yes (minimum coverage)', updatedDossiers[2].Business_liability_insurance_required__c, 
            'Vendor 2 should have minimum coverage business liability requirement');
        System.assertEquals(2000000, updatedDossiers[2].Business_liability_min_incident_coverage__c, 
            'Vendor 2 should have business liability incident coverage');
        System.assertEquals(4000000, updatedDossiers[2].Business_liability_min_yearly_coverage__c, 
            'Vendor 2 should have business liability yearly coverage');
        System.assertEquals(1000000, updatedDossiers[2].Prof_liability_min_incident_coverage__c, 
            'Vendor 2 should have professional liability incident coverage');
        System.assertEquals(2000000, updatedDossiers[2].Prof_liability_min_yearly_coverage__c, 
            'Vendor 2 should have professional liability yearly coverage');
    }
    
    @isTest
    static void testBatchWithNoVendors() {
        // Delete all dossiers to test empty scenario
        delete [SELECT Id FROM Dossier__c WHERE Account__c != null];
        
        Test.startTest();
        
        // Execute the batch - should process 0 records
        InsuranceRequirementsBatch.executeBatch(200);
        
        Test.stopTest();
        
        // Verify no errors occurred
        List<Dossier__c> remainingDossiers = [SELECT Id FROM Dossier__c WHERE Account__c != null];
        System.assertEquals(0, remainingDossiers.size(), 'Should have no dossiers');
    }
    
    @isTest
    static void testBatchWithNullValues() {
        // Update some placements with null values
        List<Placement__c> placements = [SELECT Id FROM Placement__c LIMIT 2];
        for (Placement__c placement : placements) {
            placement.Prof_liability_insurance_required__c = null;
            placement.Business_liability_insurance_required__c = null;
            placement.Business_liability_min_incident_coverage__c = null;
            placement.Business_liability_min_yearly_coverage__c = null;
            placement.Prof_liability_min_incident_coverage__c = null;
            placement.Prof_liability_min_yearly_coverage__c = null;
        }
        update placements;
        
        Test.startTest();
        
        // Execute the batch with batch size equal to total records
        InsuranceRequirementsBatch.executeBatch(3);
        
        Test.stopTest();
        
        // Verify that the batch handled null values gracefully
        List<Dossier__c> updatedDossiers = [
            SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c
            FROM Dossier__c 
            WHERE Account__c != null
        ];
        
        // Should still have some requirements from the other placements
        Boolean hasRequirements = false;
        for (Dossier__c dossier : updatedDossiers) {
            if (dossier.Prof_liability_insurance_required__c != 'No' || 
                dossier.Business_liability_insurance_required__c != 'No') {
                hasRequirements = true;
                break;
            }
        }
        System.assert(hasRequirements, 'Should have some insurance requirements from non-null placements');
    }
}