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
private class ActiveOrFuturePlacementTest {
    @isTest
    static void testGetDossiersToUpdate() {
        // Prepare test data
        Id dossierId1 = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierId2 = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id relatedEntityId1 = fflib_IDGenerator.generate(Account.SObjectType);
        Id relatedEntityId2 = fflib_IDGenerator.generate(Account.SObjectType);

        Map<Id, Map<PlacementConstants.RelationType, Decimal>> deltaByRoleByRelatedEntityId = new Map<Id, Map<PlacementConstants.RelationType, Decimal>>();
        deltaByRoleByRelatedEntityId.put(relatedEntityId1, new Map<PlacementConstants.RelationType, Decimal>{
            PlacementConstants.RelationType.VENDOR => 1,
            PlacementConstants.RelationType.CUSTOMER => 2, 
            PlacementConstants.RelationType.MARGIN_ONLY_VENDOR => 3
        });
        deltaByRoleByRelatedEntityId.put(relatedEntityId2, new Map<PlacementConstants.RelationType, Decimal>{
            PlacementConstants.RelationType.BROKER => 3,
            PlacementConstants.RelationType.PROFESSIONAL => 4,
            PlacementConstants.RelationType.MARGIN_ONLY_VENDOR => 5
        });

        List<Dossier__c> dossiers = new List<Dossier__c>{
            new Dossier__c(
                Id = dossierId1, 
                Account__c = relatedEntityId1, 
                Active_or_future_placements_vendor__c = 1, 
                Active_or_future_placements_customer__c = 2, 
                Active_or_future_placements_broker__c = 3,
                Active_or_future_placements_professional__c = 4,
                Active_or_future_placements_margin_only__c = 0),
            new Dossier__c(
                Id = dossierId2, 
                Account__c = relatedEntityId2, 
                Active_or_future_placements_vendor__c = 5, 
                Active_or_future_placements_customer__c = 6, 
                Active_or_future_placements_broker__c = 7, 
                Active_or_future_placements_professional__c = 8,
                Active_or_future_placements_margin_only__c = 4)
        };

        System.Formula.recalculateFormulas(dossiers);

        DossierSelectorImplMock dossierSelector = new DossierSelectorImplMock(dossiers);

        Map<Id, Dossier__c> dossiersByRelatedEntityId = new Map<Id, Dossier__c>{
            relatedEntityId1 => dossiers[0],
            relatedEntityId2 => dossiers[1]
        };

        ActiveOrFuturePlacementService service = new ActiveOrFuturePlacementService();

        List<Dossier__c> dossiersToUpdate = service.getDossiersToUpdate(deltaByRoleByRelatedEntityId, dossiersByRelatedEntityId);

        System.assertEquals(2, dossiersToUpdate.size());

        Dossier__c dossier1 = dossiersToUpdate[0];
        System.assertEquals(dossierId1, dossier1.Id);
        System.assertEquals(2, dossier1.Active_or_future_placements_vendor__c);
        System.assertEquals(4, dossier1.Active_or_future_placements_customer__c);
        System.assertEquals(3, dossier1.Active_or_future_placements_margin_only__c);
        System.assertEquals(true, dossier1.Recalculate_insurance_requirements__c);

        Dossier__c dossier2 = dossiersToUpdate[1];
        System.assertEquals(dossierId2, dossier2.Id);
        System.assertEquals(10, dossier2.Active_or_future_placements_broker__c);
        System.assertEquals(12, dossier2.Active_or_future_placements_professional__c);
        System.assertEquals(9, dossier2.Active_or_future_placements_margin_only__c);
        System.assertEquals(true, dossier2.Recalculate_insurance_requirements__c);
    }

    @isTest
    static void testUpdateActivePlacementCountOnDossiers() {
        // Create test data
        Id accountId1 = fflib_IDGenerator.generate(Account.SObjectType);
        Id accountId2 = fflib_IDGenerator.generate(Account.SObjectType);

        Dossier__c dossier1 = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = accountId1,
            Active_or_future_placements_vendor__c = 1,
            Active_or_future_placements_customer__c = 2,
            Active_or_future_placements_broker__c = 3,
            Active_or_future_placements_professional__c = 4,
            Active_or_future_placements_margin_only__c = 2
        );

        Dossier__c dossier2 = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = accountId2,
            Active_or_future_placements_vendor__c = 1,
            Active_or_future_placements_customer__c = 2,
            Active_or_future_placements_broker__c = 3,
            Active_or_future_placements_professional__c = 4,
            Active_or_future_placements_margin_only__c = 1
        );

        List<Dossier__c> dossiers = new List<Dossier__c>{dossier1, dossier2};

        System.Formula.recalculateFormulas(dossiers);
        Map<Id, Dossier__c> dossiersByRelatedEntityId = new Map<Id, Dossier__c>{
            accountId1 => dossier1,
            accountId2 => dossier2
        };

        // Create the service instance
        ActiveOrFuturePlacementService service = new ActiveOrFuturePlacementService();

        // Create delta map
        Map<Id, Map<PlacementConstants.RelationType, Decimal>> deltaByRoleByRelatedEntityId = new Map<Id, Map<PlacementConstants.RelationType, Decimal>>();
        deltaByRoleByRelatedEntityId.put(accountId1, new Map<PlacementConstants.RelationType, Decimal>{
            PlacementConstants.RelationType.VENDOR => 1,
            PlacementConstants.RelationType.CUSTOMER => 1,
            PlacementConstants.RelationType.BROKER => 1,
            PlacementConstants.RelationType.PROFESSIONAL => 1,
            PlacementConstants.RelationType.MARGIN_ONLY_VENDOR => 1
        });
        deltaByRoleByRelatedEntityId.put(accountId2, new Map<PlacementConstants.RelationType, Decimal>{
            PlacementConstants.RelationType.VENDOR => -1,
            PlacementConstants.RelationType.CUSTOMER => -1,
            PlacementConstants.RelationType.BROKER => -1,
            PlacementConstants.RelationType.PROFESSIONAL => -1,
            PlacementConstants.RelationType.MARGIN_ONLY_VENDOR => -1
        });

        // Call the method to test
        List<Dossier__c> dossiersToUpdate = service.getDossiersToUpdate(deltaByRoleByRelatedEntityId, dossiersByRelatedEntityId);

        // Verify the results
        for (Dossier__c dossier : dossiersToUpdate) {
            if (dossier.Id == dossier1.Id) {
                System.assertEquals(2, dossier.Active_or_future_placements_vendor__c); // Initial: 1, Delta: +1
                System.assertEquals(3, dossier.Active_or_future_placements_customer__c); // Initial: 2, Delta: +1
                System.assertEquals(4, dossier.Active_or_future_placements_broker__c); // Initial: 3, Delta: +1
                System.assertEquals(5, dossier.Active_or_future_placements_professional__c); // Initial: 4, Delta: +1
                System.assertEquals(3, dossier.Active_or_future_placements_margin_only__c); // Initial: 2, Delta: +1
                System.assertEquals(true, dossier.Recalculate_insurance_requirements__c);
            }
            else if (dossier.Id == dossier2.Id) {
                System.assertEquals(2, dossier.Active_or_future_placements_broker__c); // Initial: 3, Delta: -1
                System.assertEquals(3, dossier.Active_or_future_placements_professional__c); // Initial: 4, Delta: -1
                System.assertEquals(1, dossier.Active_or_future_placements_customer__c);
                System.assertEquals(0, dossier.Active_or_future_placements_vendor__c);
                System.assertEquals(0, dossier.Active_or_future_placements_margin_only__c);
                System.assertEquals(true, dossier.Recalculate_insurance_requirements__c);
            }
        }
    }
}