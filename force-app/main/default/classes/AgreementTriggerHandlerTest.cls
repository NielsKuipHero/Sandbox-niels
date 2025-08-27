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
private class AgreementTriggerHandlerTest {
    @TestSetup
    static void setup() {
        Placement__c placement = TestDataFactory.getCompleteNPlacement();
        insert placement;

        
        Dossier_item_definition__c purchaseAgreementDossierItemDefinition = new Dossier_item_definition__c(
            Unique_name__c = 'Inkoopcontract'
        );

        insert purchaseAgreementDossierItemDefinition;

        Dossier_item_definition__c salesAgreementDossierItemDefinition = new Dossier_item_definition__c(
            Unique_name__c = 'Verkoopcontract'
        );

        insert salesAgreementDossierItemDefinition;
    }

    @isTest
    static void testUpdatePlacementOnExtensionDoNotAutoFillRates() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        placement.Intent_to_extend__c = 'Yes';
        update placement;

        Agreement__c agreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.THREE_PARTY),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Rate__c = 80,
            End_date__c = Date.today().addDays(1)
        );

        insert agreement;

        Agreement__c extension = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.THREE_PARTY),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Start_date__c = Date.today().addDays(1),
            End_date__c = Date.today().addDays(10),
            Rate__c = 100,
            Extension_of__c = agreement.Id
        );

        Agreement__c extension2 = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.THREE_PARTY),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Start_date__c = Date.today().addDays(10),
            End_date__c = Date.today().addDays(20),
            Rate__c = 120,
            Extension_of__c = extension.Id
        );

        Test.startTest();
        insert extension;
        extension2.Extension_of__c = extension.Id;
        insert extension2;
        Test.stopTest();

        placement = [SELECT Expected_end_date__c, Intent_to_extend__c, Start_date_extension__c, Date_start_new_rates__c,
        New_purchase_rate__c, New_sale_rate__c FROM Placement__c WHERE Id = :placement.Id LIMIT 1];
        System.assertEquals(extension2.End_date__c, placement.Expected_end_date__c, 'Expected end date should be set on placement');
        System.assertEquals('Unknown', placement.Intent_to_extend__c, 'Intent to extend should be reset on placement');
        System.assertEquals(null, placement.New_purchase_rate__c, 'New purchase rate should not be set on placement');
        System.assertEquals(extension.Start_date__c, placement.Start_date_extension__c, 'Start date extension should be set on placement');
        System.assertEquals(extension.Start_date__c, placement.Date_start_new_rates__c, 'Start date new rates should be set on placement');
    }

    @isTest
    static void testUpdatePlacementOnExtension() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        placement.Intent_to_extend__c = 'Yes';
        update placement;

        Agreement__c agreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Rate__c = 80,
            Rate_before_offsets__c = 80,
            Hero_premium_fee__c = 2,
            End_date__c = Date.today().addDays(1)
        );

        insert agreement;

        Agreement__c extension = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Start_date__c = Date.today().addDays(1),
            End_date__c = Date.today().addDays(10),
            Rate__c = 100,
            Rate_before_offsets__c = 100,
            Hero_premium_fee__c = 3,
            Extension_of__c = agreement.Id
        );

        Agreement__c extension2 = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Start_date__c = Date.today().addDays(10),
            End_date__c = Date.today().addDays(20),
            Rate__c = 120,
            Rate_before_offsets__c = 120,
            Hero_premium_fee__c = 4,
            Extension_of__c = extension.Id
        );

        Test.startTest();
        insert extension;
        extension2.Extension_of__c = extension.Id;
        insert extension2;
        Test.stopTest();

        placement = [SELECT Expected_end_date__c, Intent_to_extend__c, Start_date_extension__c, Date_start_new_rates__c,
        New_purchase_rate__c, New_sale_rate__c, New_hero_premium_fee__c FROM Placement__c WHERE Id = :placement.Id LIMIT 1];
        System.assertEquals(extension2.End_date__c, placement.Expected_end_date__c, 'Expected end date should be set on placement');
        System.assertEquals('Unknown', placement.Intent_to_extend__c, 'Intent to extend should be reset on placement');
        System.assertEquals(100, placement.New_purchase_rate__c, 'Purchase rate should be set on placement');
        System.assertEquals(extension.Start_date__c, placement.Start_date_extension__c, 'Start date extension should be set on placement');
        System.assertEquals(extension.Start_date__c, placement.Date_start_new_rates__c, 'Start date new rates should be set on placement');
        System.assertEquals(extension.Rate_before_offsets__c, placement.New_purchase_rate__c, 'Purchase rate should be set on placement');
        System.assertEquals(extension.Hero_premium_fee__c, placement.New_hero_premium_fee__c, 'Hero premium fee should be set on placement');
    }


    @isTest
    static void testSetAgreementOnDossierItemExistingDossierItems() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];

        Id placementDossierId = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id LIMIT 1].Id;

        Dossier_item_definition__c purchaseAgreementDossierItemDefinition = [SELECT Id FROM Dossier_item_definition__c WHERE Unique_name__c = 'Inkoopcontract' LIMIT 1];
        Dossier_item_definition__c salesAgreementDossierItemDefinition = [SELECT Id FROM Dossier_item_definition__c WHERE Unique_name__c = 'Verkoopcontract' LIMIT 1];

        Dossier_item__c purchaseAgreementDossierItem = new Dossier_item__c(
            Dossier_item_definition__c = purchaseAgreementDossierItemDefinition.Id,
            Dossier__c = placementDossierId
        );

        Dossier_item__c salesAgreementDossierItem = new Dossier_item__c(
            Dossier_item_definition__c = salesAgreementDossierItemDefinition.Id,
            Dossier__c = placementDossierId
        );
        
        Agreement__c purchaseAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id
        );

        Agreement__c salesAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES),
            Placement__c = placement.Id
        );

        Agreement__c marginOnlyAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.MARGIN_ONLY),
            Placement__c = placement.Id
        );

        Test.startTest();
        insert new List<Agreement__c>{purchaseAgreement, salesAgreement, marginOnlyAgreement};
        Test.stopTest();

        List<Dossier_item__c> dossierItems = [SELECT Id, Dossier_item_definition__r.Unique_name__c, Agreement__c FROM Dossier_item__c WHERE Dossier__c = :placementDossierId];
        
        for (Dossier_item__c dossierItem : dossierItems) {
            if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Inkoopcontract') {
                System.assertEquals(purchaseAgreement.Id, dossierItem.Agreement__c, 'Purchase agreement should be set on dossier item');
            }
            else if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Verkoopcontract') {
                System.assertEquals(salesAgreement.Id, dossierItem.Agreement__c, 'Sales agreement should be set on dossier item');
            }
        }
    }

    @isTest
    static void testSetAgreementOnDossierItemNewDossierItems() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];

        Id placementDossierId = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id LIMIT 1].Id;

        Dossier_item_definition__c purchaseAgreementDossierItemDefinition = [SELECT Id FROM Dossier_item_definition__c WHERE Unique_name__c = 'Inkoopcontract' LIMIT 1];
        Dossier_item_definition__c salesAgreementDossierItemDefinition = [SELECT Id FROM Dossier_item_definition__c WHERE Unique_name__c = 'Verkoopcontract' LIMIT 1];

        Agreement__c purchaseAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id
        );

        Agreement__c salesAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES),
            Placement__c = placement.Id
        );

        insert new List<Agreement__c>{purchaseAgreement, salesAgreement};

        Dossier_item__c purchaseAgreementDossierItem = new Dossier_item__c(
            Dossier_item_definition__c = purchaseAgreementDossierItemDefinition.Id,
            Dossier__c = placementDossierId,
            Agreement__c = purchaseAgreement.Id
        );

        Dossier_item__c salesAgreementDossierItem = new Dossier_item__c(
            Dossier_item_definition__c = salesAgreementDossierItemDefinition.Id,
            Dossier__c = placementDossierId,
            Agreement__c = salesAgreement.Id
        );

        insert new List<Dossier_item__c>{purchaseAgreementDossierItem, salesAgreementDossierItem};
    
        Agreement__c newPurchaseAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id
        );

        Agreement__c newSalesAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES),
            Placement__c = placement.Id
        );

        Test.startTest();
        insert new List<Agreement__c>{newPurchaseAgreement, newSalesAgreement};
        Test.stopTest();

        List<Dossier_item__c> dossierItems = [SELECT Id, Dossier_item_definition__r.Unique_name__c, Agreement__c, Version__c FROM Dossier_item__c WHERE Dossier__c = :placementDossierId
        AND Agreement__c IN (:newPurchaseAgreement.Id, :newSalesAgreement.Id)];
        
        for (Dossier_item__c dossierItem : dossierItems) {
            if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Inkoopcontract') {
                System.assertEquals(newPurchaseAgreement.Id, dossierItem.Agreement__c, 'Purchase agreement should be set on dossier item');
                System.assertNotEquals(purchaseAgreementDossierItem.Id, dossierItem.Id, 'New dossier item should be created');
                System.assertEquals(2, dossierItem.Version__c, 'Version should be 2');
            }
            else if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Verkoopcontract') {
                System.assertEquals(newSalesAgreement.Id, dossierItem.Agreement__c, 'Sales agreement should be set on dossier item');
                System.assertNotEquals(salesAgreementDossierItem.Id, dossierItem.Id, 'New dossier item should be created');
                System.assertEquals(2, dossierItem.Version__c, 'Version should be 2');
            }
        }
    }

    @isTest
    static void testUpdatePlacementAgreementExpiryDatesOnSignedPurchase() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];

        Agreement__c agreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_DRAFT,
            End_date__c = Date.today().addDays(1)
        );

        insert agreement;

        agreement.Status__c = AgreementConstants.STATUS_SIGNED;

        Test.startTest();
        update agreement;
        Test.stopTest();

        placement = [SELECT Purchase_agreement_expires_on__c FROM Placement__c WHERE Id = :placement.Id LIMIT 1];
        System.assertEquals(agreement.End_date__c, placement.Purchase_agreement_expires_on__c, 'Purchase agreement expiry date should be set on placement');
    }

    @isTest
    static void testUpdatePlacementAgreementExpiryDatesOnSignedFourParty() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];

        Agreement__c agreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.FOUR_PARTY),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_DRAFT,
            End_date__c = Date.today().addDays(1)
        );

        insert agreement;

        agreement.Status__c = AgreementConstants.STATUS_SIGNED;

        Test.startTest();
        update agreement;
        Test.stopTest();

        placement = [SELECT Purchase_agreement_expires_on__c, Sales_agreement_expires_on__c FROM Placement__c WHERE Id = :placement.Id LIMIT 1];
        System.assertEquals(agreement.End_date__c, placement.Purchase_agreement_expires_on__c, 'Purchase agreement expiry date should be set on placement');
        System.assertEquals(agreement.End_date__c, placement.Sales_agreement_expires_on__c, 'Sales agreement expiry date should be set on placement');
    }

    @isTest
    static void testUpdatePlacementWhenAgreementsCreated() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        
        Agreement__c purchaseAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_DRAFT,
            End_date__c = Date.today().addDays(1)
        );

        Agreement__c salesAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_DRAFT,
            End_date__c = Date.today().addDays(1)
        );

        Test.startTest();
        insert new List<Agreement__c>{purchaseAgreement, salesAgreement};
        Test.stopTest();

        placement = [SELECT Purchase_agreement_status__c, Sales_agreement_status__c FROM Placement__c WHERE Id = :placement.Id LIMIT 1];
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_DRAFTED, placement.Purchase_agreement_status__c, 'Purchase agreement status should be set to draft');
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_DRAFTED, placement.Sales_agreement_status__c, 'Sales agreement status should be set to draft');
    }

    @isTest
    static void testUpdatePlacementAgreementStatusOnAgreementStatusChangeBulk() {
        // Create multiple placements
        List<Placement__c> placements = new List<Placement__c>();
        for (Integer i = 0; i < 3; i++) {
            Placement__c placement = TestDataFactory.getCompleteNPlacement();
            placements.add(placement);
        }
        insert placements;

        // Create multiple agreements per placement with different types and statuses
        List<Agreement__c> agreements = new List<Agreement__c>();
        
        for (Placement__c placement : placements) {
            // Purchase agreement - Draft
            agreements.add(new Agreement__c(
                Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
                Placement__c = placement.Id,
                Status__c = AgreementConstants.STATUS_DRAFT,
                End_date__c = Date.today().addDays(30)
            ));
            
            // Sales agreement - Sent
            agreements.add(new Agreement__c(
                Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES),
                Placement__c = placement.Id,
                Status__c = AgreementConstants.STATUS_SENT,
                End_date__c = Date.today().addDays(60)
            ));
            
            // Three-party agreement - Signed (most recent)
            agreements.add(new Agreement__c(
                Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.THREE_PARTY),
                Placement__c = placement.Id,
                Status__c = AgreementConstants.STATUS_SIGNED,
                End_date__c = Date.today().addDays(90)
            ));
        }
        
        insert agreements;

        // Update statuses to trigger placement status updates
        List<Agreement__c> agreementsToUpdate = new List<Agreement__c>();
        
        for (Agreement__c agreement : agreements) {
            if (agreement.Type__c == AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE)) {
                agreement.Status__c = AgreementConstants.STATUS_SIGNED;
                agreementsToUpdate.add(agreement);
            } else if (agreement.Type__c == AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES)) {
                agreement.Status__c = AgreementConstants.STATUS_DECLINED;
                agreementsToUpdate.add(agreement);
            } else if (agreement.Type__c == AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.THREE_PARTY)) {
                agreement.Status__c = AgreementConstants.STATUS_CANCELLED;
                agreementsToUpdate.add(agreement);
            }
        }

        Test.startTest();
        update agreementsToUpdate;
        Test.stopTest();

        // Verify placement status updates
        List<Placement__c> updatedPlacements = [
            SELECT Id, Purchase_agreement_status__c, Sales_agreement_status__c 
            FROM Placement__c 
            WHERE Id IN :DeveloperUtils.getIdFieldSet(placements, 'Id')
        ];

        for (Placement__c placement : updatedPlacements) {
            // Three-party agreement should update both purchase and sales status
            // Since it's the most recent (latest end date), it should override the others
            System.assertEquals(
                PlacementConstants.AGREEMENT_STATUS_NOT_STARTED, 
                placement.Purchase_agreement_status__c, 
                'Purchase agreement status should be updated to Not Started (cancelled)'
            );
            System.assertEquals(
                PlacementConstants.AGREEMENT_STATUS_NOT_STARTED, 
                placement.Sales_agreement_status__c, 
                'Sales agreement status should be updated to Not Started (cancelled)'
            );
        }
    }

    @isTest
    static void testUpdatePlacementAgreementStatusOnlyMostRecent() {
        Placement__c placement = TestDataFactory.getCompleteNPlacement();
        insert placement;

        // Create multiple purchase agreements with different end dates
        List<Agreement__c> agreements = new List<Agreement__c>();
        
        // Older agreement - Signed
        agreements.add(new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            End_date__c = Date.today().addDays(30)
        ));
        
        // Newer agreement - Draft (most recent due to later end date)
        agreements.add(new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_DRAFT,
            End_date__c = Date.today().addDays(90)
        ));

        insert agreements;

        // Update both agreements' statuses
        List<Agreement__c> agreementsToUpdate = new List<Agreement__c>();
        
        for (Agreement__c agreement : agreements) {
            if (agreement.End_date__c == Date.today().addDays(30)) {
                agreement.Status__c = AgreementConstants.STATUS_CANCELLED; // Old agreement
            } else {
                agreement.Status__c = AgreementConstants.STATUS_SENT; // New agreement
            }
            agreementsToUpdate.add(agreement);
        }

        Test.startTest();
        update agreementsToUpdate;
        Test.stopTest();

        // Verify only the most recent agreement's status is reflected
        Placement__c updatedPlacement = [
            SELECT Purchase_agreement_status__c 
            FROM Placement__c 
            WHERE Id = :placement.Id
        ];

        // Should show "Sent" (from the newer agreement), not "Not Started" (from the older cancelled one)
        System.assertEquals(
            PlacementConstants.AGREEMENT_STATUS_SENT, 
            updatedPlacement.Purchase_agreement_status__c, 
            'Placement should show status from most recent agreement only'
        );
    }

    @isTest
    static void testGetAgreementsByPlacementId() {
        Placement__c placement = TestDataFactory.getCompleteNPlacement();
        insert placement;

        Agreement__c salesAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.SALES),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            End_date__c = Date.today().addDays(1)
        );

        Agreement__c purchaseAgreement = new Agreement__c(
            Type__c = AgreementConstants.TYPE_MAP_REVERSE.get(AgreementConstants.AgreementType.PURCHASE),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            End_date__c = Date.today().addDays(1)
        );

        insert new List<Agreement__c>{salesAgreement, purchaseAgreement};

        Map<Id, List<Agreement__c>> agreementsByPlacementId = new PlacementAgreementService().getAgreementsByPlacementId(new List<Agreement__c>{salesAgreement, purchaseAgreement});
        System.assertEquals(1, agreementsByPlacementId.size());
        System.assertEquals(2, agreementsByPlacementId.get(placement.Id).size());
        // Check that both agreements are present in the list (order doesn't matter)
        List<Agreement__c> placementAgreements = agreementsByPlacementId.get(placement.Id);
        System.assertEquals(2, placementAgreements.size(), 'Should have 2 agreements for the placement');
        
        Set<Id> agreementIds = new Set<Id>();
        for (Agreement__c agreement : placementAgreements) {
            agreementIds.add(agreement.Id);
        }
        
        System.assert(agreementIds.contains(salesAgreement.Id), 'Sales agreement should be in the list');
        System.assert(agreementIds.contains(purchaseAgreement.Id), 'Purchase agreement should be in the list');
    }
}