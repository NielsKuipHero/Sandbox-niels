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
private class PlacementDossierPhaseServiceTest {

    @isTest
    static void testUpdateDossierPhaseCompletionChanged() {
        // Create test data
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        
        // Create a placement with one phase complete and one incomplete
        Placement__c oldPlacement = new Placement__c(
            Id = placementId,
            Contracting_completed_items__c = 10,
            Contracting_total_items__c = 10,    // Complete
            Invoicing_completed_items__c = 5,
            Invoicing_total_items__c = 10,      // Incomplete
            Other_completed_items__c = 0,
            Other_total_items__c = 0            // Not applicable (zero total)
        );
        
        // New placement with contracting phase now incomplete and invoicing phase now complete
        Placement__c newPlacement = new Placement__c(
            Id = placementId,
            Contracting_completed_items__c = 9,
            Contracting_total_items__c = 10,    // Now incomplete
            Invoicing_completed_items__c = 10,
            Invoicing_total_items__c = 10,      // Now complete
            Other_completed_items__c = 0,
            Other_total_items__c = 0            // Still not applicable
        );
        
        // Create map to receive updates
        Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId = 
            new Map<Id, Map<DossierConstants.PHASE, Boolean>>();
        
        // Initialize service with mock selector
        PlacementDossierPhaseService service = new PlacementDossierPhaseService();
        
        // Call the method to test
        Test.startTest();
        service.updateDossierPhaseCompletionChanged(oldPlacement, newPlacement, phaseCompletionChangesByPlacementId);
        Test.stopTest();
        
        // Verify map was updated correctly
        System.assert(phaseCompletionChangesByPlacementId.containsKey(placementId), 
            'Should contain an entry for the placement ID');
            
        Map<DossierConstants.PHASE, Boolean> phaseChanges = phaseCompletionChangesByPlacementId.get(placementId);
        
        // Verify contracting phase changed to incomplete
        System.assert(phaseChanges.containsKey(DossierConstants.PHASE.CONTRACTING), 
            'Should detect change in contracting phase');
        System.assertEquals(false, phaseChanges.get(DossierConstants.PHASE.CONTRACTING), 
            'Contracting phase should be marked as incomplete');
            
        // Verify invoicing phase changed to complete
        System.assert(phaseChanges.containsKey(DossierConstants.PHASE.INVOICING), 
            'Should detect change in invoicing phase');
        System.assertEquals(true, phaseChanges.get(DossierConstants.PHASE.INVOICING), 
            'Invoicing phase should be marked as complete');
            
        // Verify other phase was not included (no change in completion status)
        System.assert(!phaseChanges.containsKey(DossierConstants.PHASE.OTHER), 
            'Should not detect change in other phase');
    }
    
    @isTest
    static void testNoPhaseCompletionChange() {
        // Create test data
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        
        // Create a placement with specific phase states
        Placement__c oldPlacement = new Placement__c(
            Id = placementId,
            Contracting_completed_items__c = 10,
            Contracting_total_items__c = 10,    // Complete
            Invoicing_completed_items__c = 5,
            Invoicing_total_items__c = 10       // Incomplete
        );
        
        // New placement with progress but no completion status change
        Placement__c newPlacement = new Placement__c(
            Id = placementId,
            Contracting_completed_items__c = 10,
            Contracting_total_items__c = 10,    // Still complete
            Invoicing_completed_items__c = 6,   // More progress
            Invoicing_total_items__c = 10       // Still incomplete
        );
        
        // Create map to receive updates
        Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId = 
            new Map<Id, Map<DossierConstants.PHASE, Boolean>>();
        
        // Initialize service with mock selector
        PlacementDossierPhaseService service = new PlacementDossierPhaseService();
        
        // Call the method to test
        Test.startTest();
        service.updateDossierPhaseCompletionChanged(oldPlacement, newPlacement, phaseCompletionChangesByPlacementId);
        Test.stopTest();
        
        // Verify map was not updated
        if (phaseCompletionChangesByPlacementId.containsKey(placementId)) {
            Map<DossierConstants.PHASE, Boolean> phaseChanges = phaseCompletionChangesByPlacementId.get(placementId);
            System.assert(phaseChanges == null || phaseChanges.isEmpty(), 
                'Should not detect any phase completion changes');
        } else {
            // This is also valid - no entry was created at all
            System.assert(true, 'No entry was created for the placement as expected');
        }
    }
    
    @isTest
    static void testAddNewPhase() {
        // Create test data
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);

        // Create a placement with no phases
        Placement__c oldPlacement = new Placement__c(
            Id = placementId,
            Contracting_completed_items__c = 0,
            Contracting_total_items__c = 0,    // Not applicable
            Invoicing_completed_items__c = 0,
            Invoicing_total_items__c = 0       // Not applicable
        );
        
        // New placement with a new phase added
        Placement__c newPlacement = new Placement__c(
            Id = placementId,
            Contracting_completed_items__c = 5,
            Contracting_total_items__c = 10,    // New phase, incomplete
            Invoicing_completed_items__c = 3,
            Invoicing_total_items__c = 3        // New phase, complete
        );
        
        // Create map to receive updates
        Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId = 
            new Map<Id, Map<DossierConstants.PHASE, Boolean>>();

        // Initialize service with mock selector
        PlacementDossierPhaseService service = new PlacementDossierPhaseService();
        
        // Call the method to test
        Test.startTest();
        service.updateDossierPhaseCompletionChanged(oldPlacement, newPlacement, phaseCompletionChangesByPlacementId);
        Test.stopTest();
        
        // Verify map was updated correctly
        System.assert(phaseCompletionChangesByPlacementId.containsKey(placementId), 
            'Should contain an entry for the placement ID');
            
        Map<DossierConstants.PHASE, Boolean> phaseChanges = phaseCompletionChangesByPlacementId.get(placementId);
        
        // Only the invoicing phase should be detected as a completion change (from not applicable to complete)
        System.assert(phaseChanges.containsKey(DossierConstants.PHASE.INVOICING), 
            'Should detect change in invoicing phase from not applicable to complete');
        System.assertEquals(true, phaseChanges.get(DossierConstants.PHASE.INVOICING), 
            'Invoicing phase should be marked as complete');
    }
    
    @isTest
    static void testGetUpdatedPlacements() {
        // Create test data
        Id placement1Id = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Id placement2Id = fflib_IDGenerator.generate(Placement__c.SObjectType);
        
        // Create a map of phase completion changes
        Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId = 
            new Map<Id, Map<DossierConstants.PHASE, Boolean>>();
            
        // Add changes for placement 1 (multiple phases)
        Map<DossierConstants.PHASE, Boolean> phases1 = new Map<DossierConstants.PHASE, Boolean>();
        phases1.put(DossierConstants.PHASE.CONTRACTING, true);
        phases1.put(DossierConstants.PHASE.INVOICING, false);
        phaseCompletionChangesByPlacementId.put(placement1Id, phases1);
        
        // Add changes for placement 2 (single phase)
        Map<DossierConstants.PHASE, Boolean> phases2 = new Map<DossierConstants.PHASE, Boolean>();
        phases2.put(DossierConstants.PHASE.OTHER, true);
        phaseCompletionChangesByPlacementId.put(placement2Id, phases2);
        
        // Initialize service
        PlacementDossierPhaseService service = new PlacementDossierPhaseService();
        
        // Call the method to test
        Test.startTest();
        List<Placement__c> placementsToUpdate = service.getUpdatedPlacements(phaseCompletionChangesByPlacementId);
        Test.stopTest();
        
        // Verify the result
        System.assertEquals(2, placementsToUpdate.size(), 'Should have two placements to update');
        
        // Create maps for easy verification
        Map<Id, Placement__c> placementsById = new Map<Id, Placement__c>();
        for (Placement__c p : placementsToUpdate) {
            placementsById.put(p.Id, p);
        }
        
        // Verify placement 1
        System.assert(placementsById.containsKey(placement1Id), 'Should contain placement 1');
        Placement__c updatedPlacement1 = placementsById.get(placement1Id);
        
        // Verify contracting field value (should be true/completed)
        String fieldName = PlacementDossierConstants.progressCompletedFieldNames.get(DossierConstants.PHASE.CONTRACTING);
        System.assertEquals(true, updatedPlacement1.get(fieldName), 
            'Contracting phase should be set to completed');
        System.assert(updatedPlacement1.get('Timestamp_' + fieldName) != null, 
            'Timestamp field should be set');
            
        // Verify invoicing field value (should be false/not completed)
        fieldName = PlacementDossierConstants.progressCompletedFieldNames.get(DossierConstants.PHASE.INVOICING);
        System.assertEquals(false, updatedPlacement1.get(fieldName), 
            'Invoicing phase should be set to not completed');
        
        // Verify placement 2
        System.assert(placementsById.containsKey(placement2Id), 'Should contain placement 2');
        Placement__c updatedPlacement2 = placementsById.get(placement2Id);
        
        // Verify other field value (should be true/completed)
        fieldName = PlacementDossierConstants.progressCompletedFieldNames.get(DossierConstants.PHASE.OTHER);
        System.assertEquals(true, updatedPlacement2.get(fieldName), 
            'Other phase should be set to completed');
        System.assert(updatedPlacement2.get('Timestamp_' + fieldName) != null, 
            'Timestamp field should be set');
    }
}