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
private class AgreementDomainTest {
    @isTest
    static void testUpdateAgreementStatus() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        String status = AgreementConstants.STATUS_SIGNED;
        
        Agreement__c agreement = AgreementDomain.updateAgreementStatus(agreementId, status);

        System.assertEquals(status, agreement.Status__c);
        System.assertNotEquals(null, agreement.Timestamp_signed__c);

        status = AgreementConstants.STATUS_DECLINED;
        agreement = AgreementDomain.updateAgreementStatus(agreementId, status);

        System.assertEquals(status, agreement.Status__c);
        System.assertNotEquals(null, agreement.Timestamp_declined__c);

        status = AgreementConstants.STATUS_CANCELLED;
        agreement = AgreementDomain.updateAgreementStatus(agreementId, status);

        System.assertEquals(status, agreement.Status__c);
        System.assertNotEquals(null, agreement.Timestamp_cancelled__c);

        status = AgreementConstants.STATUS_SENT;
        agreement = AgreementDomain.updateAgreementStatus(agreementId, status);

        System.assertEquals(status, agreement.Status__c);
        System.assertNotEquals(null, agreement.Timestamp_sent__c);
    }

    @isTest
    static void testUpdateLatestCongaSignTransactions() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        Id transactionId = fflib_IDGenerator.generate(APXT_CongaSign__Transaction__c.SObjectType);
        
        Map<Id, Id> transactionIdByAgreementId = new Map<Id, Id>{agreementId => transactionId};

        List<Agreement__c> agreementsToUpdate = AgreementDomain.updateLatestCongaSignTransactions(transactionIdByAgreementId);

        System.assertEquals(1, agreementsToUpdate.size());
        System.assertEquals(transactionId, agreementsToUpdate[0].Latest_Conga_Sign_transaction__c);
    }

    @isTest
    static void testUpdateLatestCongaSignTransaction() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        Id transactionId = fflib_IDGenerator.generate(APXT_CongaSign__Transaction__c.SObjectType);
        
        Agreement__c agreement = AgreementDomain.updateLatestCongaSignTransaction(agreementId, transactionId);

        System.assertEquals(transactionId, agreement.Latest_Conga_Sign_transaction__c);
    }

    @isTest
    static void testSetStatusTimestamps() {
        // Test for signed status
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Status__c = AgreementConstants.STATUS_SIGNED
        );

        AgreementDomain.setStatusTimestamps(agreement);
        System.assertNotEquals(null, agreement.Timestamp_signed__c);

        // Test for declined status
        agreement.Status__c = AgreementConstants.STATUS_DECLINED;

        AgreementDomain.setStatusTimestamps(agreement);

        System.assertNotEquals(null, agreement.Timestamp_declined__c);

        // Test for cancelled status
        agreement.Status__c = AgreementConstants.STATUS_CANCELLED;
        AgreementDomain.setStatusTimestamps(agreement);
        System.assertNotEquals(null, agreement.Timestamp_cancelled__c);

        // Test for sent status
        agreement.Status__c = AgreementConstants.STATUS_SENT;
        AgreementDomain.setStatusTimestamps(agreement);
        System.assertNotEquals(null, agreement.Timestamp_sent__c);
    }

    @isTest
    static void testGetAgreementIdByAgreementTypeByPlacementId() {
        Agreement__c purchaseAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c salesAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.SALES_AGREEMENT,
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c marginOnlyAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.MARGIN_ONLY_AGREEMENT,
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c threePartyAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.THREE_PARTY_AGREEMENT,
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c fourPartyAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.FOUR_PARTY_AGREEMENT,
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        AgreementDomain domain = new AgreementDomain(new List<Agreement__c>{
            purchaseAgreement, 
            salesAgreement, 
            marginOnlyAgreement, 
            threePartyAgreement, 
            fourPartyAgreement
        });

        AgreementDomain.ProcessingResult result = domain.processAfterInsert();

        System.assertEquals(5, result.agreementIdByAgreementTypeByPlacementId.size());
        System.assertEquals(purchaseAgreement.Id, result.agreementIdByAgreementTypeByPlacementId.get(purchaseAgreement.Placement__c).get(AgreementConstants.AgreementType.PURCHASE), 'Purchase agreement should be found');
        System.assertEquals(salesAgreement.Id, result.agreementIdByAgreementTypeByPlacementId.get(salesAgreement.Placement__c).get(AgreementConstants.AgreementType.SALES), 'Sales agreement should be found');
        System.assertEquals(marginOnlyAgreement.Id, result.agreementIdByAgreementTypeByPlacementId.get(marginOnlyAgreement.Placement__c).get(AgreementConstants.AgreementType.MARGIN_ONLY), 'Margin only agreement should be found');
        System.assertEquals(threePartyAgreement.Id, result.agreementIdByAgreementTypeByPlacementId.get(threePartyAgreement.Placement__c).get(AgreementConstants.AgreementType.THREE_PARTY), 'Three party agreement should be found');
        System.assertEquals(fourPartyAgreement.Id, result.agreementIdByAgreementTypeByPlacementId.get(fourPartyAgreement.Placement__c).get(AgreementConstants.AgreementType.FOUR_PARTY), 'Four party agreement should be found');
    }

    @isTest
    static void testProcessExtensionInfoPurchase() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Rate__c = 98,
            Rate_before_offsets__c = 100,
            Hero_premium_fee__c = 2,
            Start_date__c = Date.today().addMonths(-1)
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement, AgreementConstants.AgreementType.PURCHASE, extensionInfo);

        System.assertEquals(agreement.Rate__c, extensionInfo.newPurchaseRate - extensionInfo.newHeroPremiumFee, 'New purchase rate should be found');
        System.assertEquals(agreement.Start_date__c, extensionInfo.startDateNewRates, 'Start date new rates should be found');
        System.assertEquals(agreement.Rate_before_offsets__c, extensionInfo.newPurchaseRate, 'New purchase rate before offsets should be found');
        System.assertEquals(true, extensionInfo.newPurchaseRateSet, 'New purchase rate set should be true');
        System.assertEquals(false, extensionInfo.newSalesRateSet, 'New sales rate set should be false');
        System.assertEquals(agreement.End_date__c, extensionInfo.newExpectedEndDate, 'New expected end date should be found');
        System.assertEquals(true, extensionInfo.autoFillRates, 'Auto fill rates should be true');
        System.assertEquals(agreement.Hero_premium_fee__c, extensionInfo.newHeroPremiumFee, 'New hero premium fee should be found');       
    }

    @isTest
    static void testProcessExtensionInfoSales() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.SALES_AGREEMENT,
            Rate__c = 100,
            Rate_before_offsets__c = 100,
            Start_date__c = Date.today().addMonths(-1)
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement, AgreementConstants.AgreementType.SALES, extensionInfo);

        System.assertEquals(agreement.Rate__c, extensionInfo.newSalesRate);
        System.assertEquals(agreement.Start_date__c, extensionInfo.startDateNewRates);
        System.assertEquals(false, extensionInfo.newPurchaseRateSet);
        System.assertEquals(true, extensionInfo.newSalesRateSet);
        System.assertEquals(agreement.End_date__c, extensionInfo.newExpectedEndDate);
        System.assertEquals(true, extensionInfo.autoFillRates);        
    }

    @isTest
    static void testProcessExtensionInfoPurchaseWithHeroPremiumFee() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Rate__c = 98,
            Rate_before_offsets__c = 100,
            Start_date__c = Date.today().addMonths(-1)
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement, AgreementConstants.AgreementType.PURCHASE, extensionInfo);

        System.assertEquals(agreement.Rate_before_offsets__c, extensionInfo.newPurchaseRate);
        System.assertEquals(agreement.Start_date__c, extensionInfo.startDateNewRates);
        System.assertEquals(true, extensionInfo.newPurchaseRateSet);
        System.assertEquals(false, extensionInfo.newSalesRateSet);
        System.assertEquals(agreement.End_date__c, extensionInfo.newExpectedEndDate);
        System.assertEquals(true, extensionInfo.autoFillRates);        
    }

    @isTest
    static void testProcessExtensionInfoThreeParty() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.THREE_PARTY_AGREEMENT,
            Rate__c = 100,
            Start_date__c = Date.today().addMonths(-1)
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement, AgreementConstants.AgreementType.THREE_PARTY, extensionInfo);

        System.assertEquals(agreement.Start_date__c, extensionInfo.startDateNewRates);
        System.assertEquals(agreement.End_date__c, extensionInfo.newExpectedEndDate);
        System.assertEquals(false, extensionInfo.autoFillRates);        
    }


    @isTest
    static void testProcessAfterInsert() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Extension_of__c = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Rate__c = 100,
            Rate_before_offsets__c = 100,
            Start_date__c = Date.today().addMonths(-1), 
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );
        
        AgreementDomain domain = new AgreementDomain(new List<Agreement__c>{agreement});
        AgreementDomain.ProcessingResult result = domain.processAfterInsert();

        System.assertEquals(1, result.extensionsByPlacementId.size());
        System.assertEquals(agreement.Placement__c, result.extensionsByPlacementId.keySet().iterator().next(), 'Extension should be found');
        System.assertEquals(agreement.Rate_before_offsets__c, result.extensionsByPlacementId.get(agreement.Placement__c).newPurchaseRate, 'New purchase rate should be found');
        System.assertEquals(agreement.Start_date__c, result.extensionsByPlacementId.get(agreement.Placement__c).startDateNewRates, 'Start date new rates should be found');
    }

    @isTest
    static void testProcessAfterUpdate() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        Agreement__c oldAgreement = new Agreement__c(
            Id = agreementId,
            Status__c = AgreementConstants.STATUS_SENT
        );

        Agreement__c newAgreement = new Agreement__c(
            Id = agreementId,
            Status__c = AgreementConstants.STATUS_SIGNED
        );

        AgreementDomain domain = new AgreementDomain(new Map<Id, Agreement__c>{agreementId => oldAgreement}, new Map<Id, Agreement__c>{agreementId => newAgreement});

        AgreementDomain.ProcessingResult result = domain.processAfterUpdate();
        System.assertEquals(1, result.signedAgreements.size());
        System.assertEquals(agreementId, result.signedAgreements[0].Id);
    }

    @isTest
    static void testGetMostRecentAgreementsByTypeByPlacementId() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Placement__c = placement.Id,
            End_date__c = Date.today().addMonths(1)
        );

        Agreement__c agreement2 = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Placement__c = placement.Id,
            End_date__c = Date.today().addMonths(2)
        );

        AgreementSelectorImplMock agreementSelector = new AgreementSelectorImplMock(new List<Agreement__c>{agreement, agreement2});
        SelectorManager.getInstance().setAgreementSelector(agreementSelector);

        Map<Id, Map<AgreementConstants.AgreementType, Id>> result = AgreementDomain.getMostRecentAgreementsByTypeByPlacementId(new Set<Id>{placement.Id});

        System.assertEquals(1, result.size());
        System.assertEquals(agreement2.Id, result.get(placement.Id).get(AgreementConstants.AgreementType.PURCHASE));
    }

    @isTest
    static void testIsPurchaseAgreement() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT
        );

        System.assertEquals(true, AgreementDomain.isPurchaseAgreement(agreement));

        agreement.Type__c = AgreementConstants.SALES_AGREEMENT;
        System.assertEquals(false, AgreementDomain.isPurchaseAgreement(agreement));

        agreement.Type__c = AgreementConstants.THREE_PARTY_AGREEMENT;
        System.assertEquals(true, AgreementDomain.isPurchaseAgreement(agreement));

        agreement.Type__c = AgreementConstants.FOUR_PARTY_AGREEMENT;
        System.assertEquals(true, AgreementDomain.isPurchaseAgreement(agreement));

        agreement.Type__c = AgreementConstants.MARGIN_ONLY_AGREEMENT;
        System.assertEquals(false, AgreementDomain.isPurchaseAgreement(agreement));
    }

    @isTest
    static void testIsSalesAgreement() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.SALES_AGREEMENT
        );

        System.assertEquals(true, AgreementDomain.isSalesAgreement(agreement));

        agreement.Type__c = AgreementConstants.PURCHASE_AGREEMENT;
        System.assertEquals(false, AgreementDomain.isSalesAgreement(agreement));
        
        agreement.Type__c = AgreementConstants.THREE_PARTY_AGREEMENT;
        System.assertEquals(true, AgreementDomain.isSalesAgreement(agreement));

        agreement.Type__c = AgreementConstants.FOUR_PARTY_AGREEMENT;
        System.assertEquals(true, AgreementDomain.isSalesAgreement(agreement));

        agreement.Type__c = AgreementConstants.MARGIN_ONLY_AGREEMENT;
        System.assertEquals(false, AgreementDomain.isSalesAgreement(agreement));
    }
}