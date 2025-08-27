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
public class CombinedDossierProgressServiceTest {
    private static List<Dossier_item__c> createTestDossierItems() {
        List<Dossier_item__c> items = new List<Dossier_item__c>();
        
        for(Integer i = 0; i < 2; i++) {
            items.add(createDossierItem('Completed', 'Contracting'));
        }
        items.add(createDossierItem('Open', 'Contracting'));
        
        for(Integer i = 0; i < 3; i++) {
            items.add(createDossierItem('Approved', 'Invoicing'));
        }
        items.add(createDossierItem('Submitted', 'Invoicing'));
        
        items.add(createDossierItem('Open', 'Other'));
        items.add(createDossierItem('Submitted', 'Other'));
        items.add(createDossierItem('Pending specification', 'Other'));
        
        return items;
    }
    
    private static Dossier_item__c createDossierItem(String status, String prerequisiteFor) {
        Dossier_item_definition__c definition = new Dossier_item_definition__c(
            Prerequisite_for__c = prerequisiteFor
        );
        
        return new Dossier_item__c(
            Status__c = status,
            Dossier_item_definition__r = definition
        );
    }

    @isTest
    static void testGetEntityIdsByFieldNameOnPlacement() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();

        Map<Id, Set<String>> requiredForByEntityId = new Map<Id, Set<String>>();
        requiredForByEntityId.put(fflib_IDGenerator.generate(Placement__c.SObjectType), new Set<String>{'Professional', 'Broker', 'Margin only vendor'});
        requiredForByEntityId.put(fflib_IDGenerator.generate(Placement__c.SObjectType), new Set<String>{'Placement', 'Vendor', 'Customer', 'Vendor'});
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = service.getEntityIdsByFieldNameOnPlacement(requiredForByEntityId);

        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Id').size());
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Professional__c').size());
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Vendor__c').size());
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Customer__c').size());
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Broker__c').size());
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Margin_only_vendor__c').size());
    }

    @isTest
    static void testCalculateDossierProgress() {
        List<Dossier_item__c> dossierItems = createTestDossierItems();
        
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Test.startTest();
        CombinedDossierProgressService.PlacementDossierProgress result = service.calculateDossierProgress(dossierItems);
        Test.stopTest();
        
        System.assertEquals(3, result.totalItemsPerPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have 3 items in CONTRACTING phase');
        System.assertEquals(4, result.totalItemsPerPhase.get(DossierConstants.PHASE.INVOICING), 'Should have 4 items in INVOICING phase');
        System.assertEquals(3, result.totalItemsPerPhase.get(DossierConstants.PHASE.OTHER), 'Should have 2 items in OTHER phase');
        
        System.assertEquals(2, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Completed'), 'Should have 2 completed items in CONTRACTING phase');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Open'), 'Should have 1 open item in CONTRACTING phase');
        
        System.assertEquals(3, result.statusCountByPhase.get(DossierConstants.PHASE.INVOICING).get('Approved'), 'Should have 3 approved items in INVOICING phase');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.INVOICING).get('Submitted'), 'Should have 1 submitted item in INVOICING phase');
        
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.OTHER).get('Open'), 'Should have 1 open item in OTHER phase');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.OTHER).get('Submitted'), 'Should have 1 submitted item in OTHER phase');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.OTHER).get('Pending specification'), 'Should have 1 pending specification item in OTHER phase');
    }
    
    @isTest
    static void testCalculateDossierProgressExcludesCancelledAndNonApplicable() {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        
        dossierItems.add(createDossierItem('Completed', 'Contracting'));
        dossierItems.add(createDossierItem('Open', 'Contracting'));
        dossierItems.add(createDossierItem('Submitted', 'Contracting'));
        
        dossierItems.add(createDossierItem('Cancelled', 'Contracting'));
        dossierItems.add(createDossierItem('Not applicable', 'Contracting'));
        
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Test.startTest();
        CombinedDossierProgressService.PlacementDossierProgress result = service.calculateDossierProgress(dossierItems);
        Test.stopTest();
        
        System.assertEquals(3, result.totalItemsPerPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have 3 active items in CONTRACTING phase (excluding cancelled and non-applicable)');
        
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Completed'), 'Should have 1 completed item in CONTRACTING phase');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Open'), 'Should have 1 open item in CONTRACTING phase');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Submitted'), 'Should have 1 submitted item in CONTRACTING phase');
        
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Cancelled'), 'Cancelled items should not be counted in status counts');
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Not applicable'), 'Not applicable items should not be counted in status counts');
    }
    
    @isTest
    static void testCalculateDossierProgressOnlyActiveStatusesInTotals() {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        
        dossierItems.add(createDossierItem('Completed', 'Contracting'));
        dossierItems.add(createDossierItem('Open', 'Contracting'));
        dossierItems.add(createDossierItem('Submitted', 'Contracting'));
        dossierItems.add(createDossierItem('Approved', 'Contracting'));
        dossierItems.add(createDossierItem('Rejected', 'Contracting'));
        dossierItems.add(createDossierItem('Pending specification', 'Contracting'));
        
        dossierItems.add(createDossierItem('Cancelled', 'Contracting'));
        dossierItems.add(createDossierItem('Not applicable', 'Contracting'));
        
        dossierItems.add(createDossierItem('Completed', 'Invoicing'));
        dossierItems.add(createDossierItem('Open', 'Invoicing'));
        
        dossierItems.add(createDossierItem('Cancelled', 'Invoicing'));
        
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Test.startTest();
        CombinedDossierProgressService.PlacementDossierProgress result = service.calculateDossierProgress(dossierItems);
        Test.stopTest();
        
        System.assertEquals(6, result.totalItemsPerPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have 6 active items in CONTRACTING phase (excluding 2 inactive)');
        System.assertEquals(2, result.totalItemsPerPhase.get(DossierConstants.PHASE.INVOICING), 'Should have 2 active items in INVOICING phase (excluding 1 inactive)');
        System.assertEquals(null, result.totalItemsPerPhase.get(DossierConstants.PHASE.OTHER), 'Should have no items in OTHER phase');
        
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Completed'), 'Should count Completed status');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Open'), 'Should count Open status');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Submitted'), 'Should count Submitted status');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Approved'), 'Should count Approved status');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Rejected'), 'Should count Rejected status');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Pending specification'), 'Should count Pending specification status');
        
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Cancelled'), 'Should NOT count Cancelled status');
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Not applicable'), 'Should NOT count Not applicable status');
    }

    @isTest
    static void testCalculateDossierProgressAllInactiveStatuses() {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        
        dossierItems.add(createDossierItem('Cancelled', 'Contracting'));
        dossierItems.add(createDossierItem('Not applicable', 'Contracting'));
        dossierItems.add(createDossierItem('Cancelled', 'Invoicing'));
        dossierItems.add(createDossierItem('Not applicable', 'Invoicing'));
        
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Test.startTest();
        CombinedDossierProgressService.PlacementDossierProgress result = service.calculateDossierProgress(dossierItems);
        Test.stopTest();
        
        System.assertEquals(null, result.totalItemsPerPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have no total items in CONTRACTING phase (all inactive)');
        System.assertEquals(null, result.totalItemsPerPhase.get(DossierConstants.PHASE.INVOICING), 'Should have no total items in INVOICING phase (all inactive)');
        System.assertEquals(null, result.totalItemsPerPhase.get(DossierConstants.PHASE.OTHER), 'Should have no total items in OTHER phase');
        
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have no status counts for CONTRACTING phase (all inactive)');
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.INVOICING), 'Should have no status counts for INVOICING phase (all inactive)');
    }

    @isTest
    static void testCalculateDossierProgressMixedPhasesWithInactiveStatuses() {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        
        dossierItems.add(createDossierItem('Completed', 'Contracting'));
        dossierItems.add(createDossierItem('Open', 'Contracting'));
        dossierItems.add(createDossierItem('Submitted', 'Contracting'));
        dossierItems.add(createDossierItem('Cancelled', 'Contracting'));
        dossierItems.add(createDossierItem('Not applicable', 'Contracting'));
        
        dossierItems.add(createDossierItem('Approved', 'Invoicing'));
        dossierItems.add(createDossierItem('Pending specification', 'Invoicing'));
        dossierItems.add(createDossierItem('Cancelled', 'Invoicing'));
        
        dossierItems.add(createDossierItem('Rejected', 'Other'));
        
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Test.startTest();
        CombinedDossierProgressService.PlacementDossierProgress result = service.calculateDossierProgress(dossierItems);
        Test.stopTest();
        
        System.assertEquals(3, result.totalItemsPerPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have 3 active items in CONTRACTING phase');
        System.assertEquals(2, result.totalItemsPerPhase.get(DossierConstants.PHASE.INVOICING), 'Should have 2 active items in INVOICING phase');
        System.assertEquals(1, result.totalItemsPerPhase.get(DossierConstants.PHASE.OTHER), 'Should have 1 active item in OTHER phase');
        
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Completed'), 'Should count Completed in CONTRACTING');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Open'), 'Should count Open in CONTRACTING');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Submitted'), 'Should count Submitted in CONTRACTING');
        
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.INVOICING).get('Approved'), 'Should count Approved in INVOICING');
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.INVOICING).get('Pending specification'), 'Should count Pending specification in INVOICING');
        
        System.assertEquals(1, result.statusCountByPhase.get(DossierConstants.PHASE.OTHER).get('Rejected'), 'Should count Rejected in OTHER');
        
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Cancelled'), 'Should NOT count Cancelled in CONTRACTING');
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Not applicable'), 'Should NOT count Not applicable in CONTRACTING');
        System.assertEquals(null, result.statusCountByPhase.get(DossierConstants.PHASE.INVOICING).get('Cancelled'), 'Should NOT count Cancelled in INVOICING');
    }

    @isTest
    static void testUpdateStatusFieldsHandlesInactiveStatuses() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Placement__c placement = new Placement__c();
        String fieldPrefix = 'Contracting_';
        Map<String, Decimal> countByStatus = new Map<String, Decimal>{
            'Completed' => 2,
            'Open' => 1,
            'Submitted' => 3,
            'Cancelled' => 4,  // Inactive status
            'Not applicable' => 5  // Inactive status
        };
        
        Test.startTest();
        service.updateStatusFields(placement, fieldPrefix, countByStatus);
        Test.stopTest();
        
        System.assertEquals(2, placement.Contracting_completed_items__c, 'Should update Completed items');
        System.assertEquals(1, placement.Contracting_open_items__c, 'Should update Open items');
        System.assertEquals(3, placement.Contracting_submitted_items__c, 'Should update Submitted items');
        System.assertEquals(null, placement.Contracting_pending_specification_items__c, 'Should have 0 Pending specification items (none in input)');
    }
    
    @isTest
    static void testUpdateTotalItemsCount() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        CombinedDossierProgressService.PlacementDossierProgress progress = new CombinedDossierProgressService.PlacementDossierProgress();
        
        Test.startTest();
        service.updateTotalItemsCount(progress, DossierConstants.PHASE.CONTRACTING);
        service.updateTotalItemsCount(progress, DossierConstants.PHASE.CONTRACTING);
        service.updateTotalItemsCount(progress, DossierConstants.PHASE.INVOICING);
        Test.stopTest();
        
        System.assertEquals(2, progress.totalItemsPerPhase.get(DossierConstants.PHASE.CONTRACTING), 'Should have 2 items in CONTRACTING phase');
        System.assertEquals(1, progress.totalItemsPerPhase.get(DossierConstants.PHASE.INVOICING), 'Should have 1 item in INVOICING phase');
        System.assertEquals(false, progress.totalItemsPerPhase.containsKey(DossierConstants.PHASE.OTHER), 'Should not have items in OTHER phase');
    }
    
    @isTest
    static void testUpdateStatusCount() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        CombinedDossierProgressService.PlacementDossierProgress progress = new CombinedDossierProgressService.PlacementDossierProgress();
        
        Test.startTest();
        service.updateStatusCount(progress, DossierConstants.PHASE.CONTRACTING, 'Completed');
        service.updateStatusCount(progress, DossierConstants.PHASE.CONTRACTING, 'Completed');
        service.updateStatusCount(progress, DossierConstants.PHASE.CONTRACTING, 'Open');
        service.updateStatusCount(progress, DossierConstants.PHASE.INVOICING, 'Submitted');
        service.updateStatusCount(progress, DossierConstants.PHASE.OTHER, 'Pending specification');
        Test.stopTest();
        
        System.assertEquals(2, progress.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Completed'), 'Should have 2 completed items in CONTRACTING phase');
        System.assertEquals(1, progress.statusCountByPhase.get(DossierConstants.PHASE.CONTRACTING).get('Open'), 'Should have 1 open item in CONTRACTING phase');
        System.assertEquals(1, progress.statusCountByPhase.get(DossierConstants.PHASE.INVOICING).get('Submitted'), 'Should have 1 submitted item in INVOICING phase');
        System.assertEquals(1, progress.statusCountByPhase.get(DossierConstants.PHASE.OTHER).get('Pending specification'), 'Should have 1 pending specification item in OTHER phase');
    }
    
    @isTest
    static void testCreatePlacementToUpdate() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        CombinedDossierProgressService.PlacementDossierProgress progressData = new CombinedDossierProgressService.PlacementDossierProgress();
        
        Test.startTest();
        Placement__c result = service.createPlacementToUpdate(placementId, progressData);
        Test.stopTest();
        
        System.assertEquals(placementId, result.Id, 'Placement Id should match');
    }
    
    @isTest
    static void testUpdatePlacementWithProgressData() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Placement__c placement = new Placement__c();
        CombinedDossierProgressService.PlacementDossierProgress progressData = new CombinedDossierProgressService.PlacementDossierProgress();
        
        Map<String, Decimal> contractingStatusCounts = new Map<String, Decimal>{
            'Completed' => 3,
            'Open' => 1,
            'Submitted' => 2
        };
        
        progressData.statusCountByPhase.put(DossierConstants.PHASE.CONTRACTING, contractingStatusCounts);
        progressData.totalItemsPerPhase.put(DossierConstants.PHASE.CONTRACTING, 6);
        
        Map<String, Decimal> invoicingStatusCounts = new Map<String, Decimal>{
            'Approved' => 4,
            'Open' => 2,
            'Pending specification' => 1
        };
        
        progressData.statusCountByPhase.put(DossierConstants.PHASE.INVOICING, invoicingStatusCounts);
        progressData.totalItemsPerPhase.put(DossierConstants.PHASE.INVOICING, 7);
        
        Test.startTest();
        service.updatePlacementWithProgressData(placement, progressData);
        Test.stopTest();
        
        System.assertEquals(3, placement.Contracting_completed_items__c, 'Should have 3 completed contracting items');
        System.assertEquals(1, placement.Contracting_open_items__c, 'Should have 1 open contracting item');
        System.assertEquals(2, placement.Contracting_submitted_items__c, 'Should have 2 submitted contracting items');
        System.assertEquals(6, placement.Contracting_total_items__c, 'Should have 6 total contracting items');
        
        System.assertEquals(4, placement.Invoicing_completed_items__c);
        System.assertEquals(2, placement.Invoicing_open_items__c);
        System.assertEquals(0, placement.Invoicing_submitted_items__c);
        System.assertEquals(1, placement.Invoicing_pending_specification_items__c);
        System.assertEquals(7, placement.Invoicing_total_items__c);
    }
    
    @isTest
    static void testUpdatePhaseProgress() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Placement__c placement = new Placement__c();
        String fieldPrefix = 'Contracting_';
        Decimal totalItems = 6;
        Map<String, Decimal> countByStatus = new Map<String, Decimal>{
            'Completed' => 2,
            'Open' => 1,
            'Submitted' => 2,
            'Pending specification' => 1
        };
        
        Test.startTest();
        service.updatePhaseProgress(placement, fieldPrefix, totalItems, countByStatus);
        Test.stopTest();
        
        System.assertEquals(2, placement.Contracting_completed_items__c, 'Should have 2 completed items');
        System.assertEquals(1, placement.Contracting_open_items__c, 'Should have 1 open item');
        System.assertEquals(2, placement.Contracting_submitted_items__c, 'Should have 2 submitted items');
        System.assertEquals(1, placement.Contracting_pending_specification_items__c, 'Should have 1 pending specification item');
        System.assertEquals(6, placement.Contracting_total_items__c, 'Should have 5 total items');
    }
    
    @isTest
    static void testInitializeProgressFields() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Placement__c placement = new Placement__c();
        String fieldPrefix = 'Invoicing_';
        
        Test.startTest();
        service.initializeProgressFields(placement, fieldPrefix);
        Test.stopTest();
        
        System.assertEquals(0, placement.Invoicing_completed_items__c, 'Should have 0 completed items');
        System.assertEquals(0, placement.Invoicing_open_items__c, 'Should have 0 open items');
        System.assertEquals(0, placement.Invoicing_submitted_items__c, 'Should have 0 submitted items');
        System.assertEquals(0, placement.Invoicing_total_items__c, 'Should have 0 total items');
    }
    
    @isTest
    static void testUpdateStatusFields() {
        CombinedDossierProgressService service = new CombinedDossierProgressService();
        
        Placement__c placement = new Placement__c();
        placement.Other_completed_items__c = 1;
        placement.Other_open_items__c = 2;
        placement.Other_submitted_items__c = 3;
        placement.Other_pending_specification_items__c = 4;
        
        String fieldPrefix = 'Other_';
        Map<String, Decimal> countByStatus = new Map<String, Decimal>{
            'Completed' => 2,
            'Approved' => 1,
            'Open' => 3,
            'Submitted' => 4,
            'Pending specification' => 7
        };
        
        Test.startTest();
        service.updateStatusFields(placement, fieldPrefix, countByStatus);
        Test.stopTest();
        
        System.assertEquals(4, placement.Other_completed_items__c, 'Should have 4 completed items (1+2+1)');
        System.assertEquals(5, placement.Other_open_items__c, 'Should have 5 open items (2+3)');
        System.assertEquals(7, placement.Other_submitted_items__c, 'Should have 7 submitted items (3+4)');
        System.assertEquals(11, placement.Other_pending_specification_items__c, 'Should have 11 pending specification item (4+7)');
    }
}