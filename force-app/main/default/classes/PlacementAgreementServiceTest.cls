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
private class PlacementAgreementServiceTest {
    @isTest
    static void testGetStatusByAgreementStatus() {
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_DRAFTED, PlacementAgreementService.placementAgreementStatusByAgreementStatus.get(AgreementConstants.STATUS_DRAFT));
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_SENT, PlacementAgreementService.placementAgreementStatusByAgreementStatus.get(AgreementConstants.STATUS_SENT));
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_SIGNED, PlacementAgreementService.placementAgreementStatusByAgreementStatus.get(AgreementConstants.STATUS_SIGNED));
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_DECLINED, PlacementAgreementService.placementAgreementStatusByAgreementStatus.get(AgreementConstants.STATUS_DECLINED));
        System.assertEquals(PlacementConstants.AGREEMENT_STATUS_NOT_STARTED, PlacementAgreementService.placementAgreementStatusByAgreementStatus.get(AgreementConstants.STATUS_CANCELLED));
    }
    
    @isTest
    static void testGetAgreementsByPlacementId() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT
        );

        PlacementAgreementService service = new PlacementAgreementService();
        Map<Id, List<Agreement__c>> agreementsByPlacementId = service.getAgreementsByPlacementId(new List<Agreement__c>{agreement});

        System.assertEquals(1, agreementsByPlacementId.size());
        System.assertEquals(1, agreementsByPlacementId.get(placement.Id).size());
        System.assertEquals(agreement.Id, agreementsByPlacementId.get(placement.Id)[0].Id);
    }

    @isTest
    static void testUpdatePlacementAgreementStatus() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_DRAFT,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT
        );

        AgreementSelectorImplMock agreementSelector = new AgreementSelectorImplMock(new List<Agreement__c>{agreement});
        SelectorManager.getInstance().setAgreementSelector(agreementSelector);

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        SelectorManager.getInstance().setPlacementSelector(placementSelector);

        PlacementAgreementService service = new PlacementAgreementService();
        Test.startTest();
        service.updatePlacementAgreementStatusOnAgreementStatusChange(new List<Agreement__c>{agreement});
        Test.stopTest();

        System.assertEquals(1, placementSelector.dmlTracker.recordsUpdated);
    }

    @isTest
    static void testGetPlacementRelatedMostRecentAgreementsWithStatusUpdates() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            End_date__c = Date.today().addDays(1)
        );

        Agreement__c agreement2 = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            End_date__c = Date.today().addDays(2)
        );
        
        AgreementSelectorImplMock agreementSelector = new AgreementSelectorImplMock(new List<Agreement__c>{agreement, agreement2});
        SelectorManager.getInstance().setAgreementSelector(agreementSelector);

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        SelectorManager.getInstance().setPlacementSelector(placementSelector);

        PlacementAgreementService service = new PlacementAgreementService();
        Test.startTest();
        Map<Id, List<Agreement__c>> placementRelatedMostRecentAgreementsWithStatusUpdates = service.getPlacementRelatedMostRecentAgreementsWithStatusUpdates(new Map<Id, List<Agreement__c>>{
            placement.Id => new List<Agreement__c>{agreement, agreement2}
        });
        Test.stopTest();

        System.assertEquals(1, placementRelatedMostRecentAgreementsWithStatusUpdates.size());
    }

    @isTest
    static void testUpdatePlacementAgreementStatusOnAgreementStatusChangeSimple() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = placement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT, 
            End_date__c = Date.today().addDays(1)
        );

        AgreementSelectorImplMock agreementSelector = new AgreementSelectorImplMock(new List<Agreement__c>{agreement});
        SelectorManager.getInstance().setAgreementSelector(agreementSelector);

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        SelectorManager.getInstance().setPlacementSelector(placementSelector);

        PlacementAgreementService service = new PlacementAgreementService();

        Test.startTest();
        service.updatePlacementAgreementStatusOnAgreementStatusChange(new List<Agreement__c>{agreement});
        Test.stopTest();

        System.assertEquals(1, placementSelector.dmlTracker.recordsUpdated);
    }

    @isTest
    static void testGetPlacementsToUpdateExtensionInfoUpdate2() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(30),
            Intent_to_extend__c = PlacementConstants.INTENT_TO_EXTEND_YES,
            Date_start_new_rates__c = Date.today().addDays(100),
            New_purchase_rate__c = 50,
            New_sale_rate__c = 50
        );

        Test.startTest();
        PlacementAgreementService service = new PlacementAgreementService();
        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        extensionInfo.newExpectedEndDate = Date.today().addDays(60);
        extensionInfo.startDateNewRates = Date.today().addDays(60);
        extensionInfo.newPurchaseRate = 100;
        extensionInfo.newSalesRate = 100;
        extensionInfo.newPurchaseRateSet = true;
        extensionInfo.newSalesRateSet = true;
        extensionInfo.autoFillRates = true;
        List<Placement__c> placementsToUpdate = service.getPlacementsToUpdateExtensionInfo(new Map<Id, AgreementDomain.ExtensionInfo>{placement.Id => extensionInfo}, 
        new Map<Id, Placement__c>{placement.Id => placement});
        Test.stopTest();

        System.assertEquals(1, placementsToUpdate.size());
        System.assertEquals(PlacementConstants.INTENT_TO_EXTEND_UNKNOWN, placementsToUpdate[0].Intent_to_extend__c);
        System.assertEquals(Date.today().addDays(60), placementsToUpdate[0].Expected_end_date__c, 'Expected end date should match extension info');
        System.assertEquals(Date.today().addDays(60), placementsToUpdate[0].Date_start_new_rates__c, 'Date start new rates should match extension info');
        System.assertEquals(100, placementsToUpdate[0].New_purchase_rate__c, 'New purchase rate should match extension info');
        System.assertEquals(100, placementsToUpdate[0].New_sale_rate__c, 'New sale rate should match extension info');
        
    }

    @isTest
    static void testGetPlacementsToUpdateExtensionInfo2() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(30),
            Intent_to_extend__c = PlacementConstants.INTENT_TO_EXTEND_YES,
            Date_start_new_rates__c = Date.today().addDays(-1),
            New_purchase_rate__c = 50,
            New_sale_rate__c = 50
        );

        Test.startTest();
        PlacementAgreementService service = new PlacementAgreementService();
        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        extensionInfo.newExpectedEndDate = Date.today().addDays(60);
        extensionInfo.startDateNewRates = Date.today().addDays(60);
        extensionInfo.newPurchaseRate = 100;
        extensionInfo.newSalesRate = 100;
        extensionInfo.newPurchaseRateSet = true;
        extensionInfo.newSalesRateSet = true;
        List<Placement__c> placementsToUpdate = service.getPlacementsToUpdateExtensionInfo(new Map<Id, AgreementDomain.ExtensionInfo>{placement.Id => extensionInfo}, 
        new Map<Id, Placement__c>{placement.Id => placement});
        Test.stopTest();

        System.assertEquals(1, placementsToUpdate.size());
        System.assertEquals(PlacementConstants.INTENT_TO_EXTEND_UNKNOWN, placementsToUpdate[0].Intent_to_extend__c);
        System.assertEquals(Date.today().addDays(60), placementsToUpdate[0].Expected_end_date__c, 'Expected end date should match extension info');
        System.assertEquals(Date.today().addDays(-1), placementsToUpdate[0].Date_start_new_rates__c, 'Date start new rates should match extension info');
        System.assertEquals(50, placementsToUpdate[0].New_purchase_rate__c, 'New purchase rate should match extension info');
        System.assertEquals(50, placementsToUpdate[0].New_sale_rate__c, 'New sale rate should match extension info');
    }

    @isTest
    static void testUpdatePlacementsOnExtension() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(30),
            Intent_to_extend__c = PlacementConstants.INTENT_TO_EXTEND_YES,
            Date_start_new_rates__c = Date.today().addDays(-1),
            New_purchase_rate__c = 50,
            New_sale_rate__c = 50
        );

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{placement});

        Test.startTest();
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        PlacementAgreementService service = new PlacementAgreementService();
        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        extensionInfo.newExpectedEndDate = Date.today().addDays(60);
        extensionInfo.startDateNewRates = Date.today().addDays(60);
        extensionInfo.newPurchaseRate = 100;
        extensionInfo.newSalesRate = 100;
        extensionInfo.newPurchaseRateSet = true;
        extensionInfo.newSalesRateSet = true;
        service.updatePlacementsOnExtension(new Map<Id, AgreementDomain.ExtensionInfo>{placement.Id => extensionInfo});
        Test.stopTest();

        System.assertEquals(1, placementSelector.dmlTracker.recordsUpdated);
    }
    
    @isTest
    static void testProcessExtensionInfoSimple() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Start_date__c = Date.today().addDays(1),
            End_date__c = Date.today().addDays(10),
            Rate__c = 120,
            Hero_premium_fee__c = 2,
            Rate_before_offsets__c = 122
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement, AgreementConstants.AgreementType.PURCHASE, extensionInfo);

        System.assertEquals(120, extensionInfo.newPurchaseRate - extensionInfo.newHeroPremiumFee);
        System.assertEquals(122, extensionInfo.newPurchaseRate);
        System.assertEquals(agreement.Start_date__c, extensionInfo.startDateNewRates);
        System.assertEquals(agreement.End_date__c, extensionInfo.newExpectedEndDate);
        System.assertEquals(true, extensionInfo.newPurchaseRateSet);
        System.assertEquals(false, extensionInfo.newSalesRateSet);
        System.assertEquals(true, extensionInfo.autoFillRates);
    }

    @isTest
    static void testProcessExtensionInfoDoNotAutoFillRates() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.THREE_PARTY_AGREEMENT,
            Start_date__c = Date.today().addDays(1),
            End_date__c = Date.today().addDays(10),
            Rate_before_offsets__c = 120,
            Rate__c = 120
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement, AgreementConstants.AgreementType.THREE_PARTY, extensionInfo);

        System.assertEquals(120, extensionInfo.newPurchaseRate, 'New purchase rate should be found');
        System.assertEquals(agreement.Start_date__c, extensionInfo.startDateNewRates, 'Start date new rates should be found');
        System.assertEquals(agreement.End_date__c, extensionInfo.newExpectedEndDate, 'New expected end date should be found');
        System.assertEquals(true, extensionInfo.newPurchaseRateSet, 'New purchase rate set should be true');
        System.assertEquals(true, extensionInfo.newSalesRateSet, 'New sales rate set should be true');
        System.assertEquals(false, extensionInfo.autoFillRates, 'Auto fill rates should be false');
    }

    @isTest
    static void testProcessExtensionInfoMultipleAgreements() {
        Agreement__c agreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.SALES_AGREEMENT,   
            Start_date__c = Date.today().addDays(1),
            End_date__c = Date.today().addDays(10),
            Rate__c = 120,
            Rate_before_offsets__c = 120
        );

        Agreement__c agreement2 = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = AgreementConstants.STATUS_SIGNED,
            Type__c = AgreementConstants.SALES_AGREEMENT,
            Start_date__c = Date.today().addDays(10),
            End_date__c = Date.today().addDays(20),
            Rate__c = 100,
            Rate_before_offsets__c = 100
        );

        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        AgreementDomain.processExtensionInfo(agreement2, AgreementConstants.AgreementType.SALES, extensionInfo);

        System.assertEquals(100, extensionInfo.newSalesRate, 'New sales rate should be found');
        System.assertEquals(agreement2.Start_date__c, extensionInfo.startDateNewRates, 'Start date new rates should be found');
        System.assertEquals(agreement2.End_date__c, extensionInfo.newExpectedEndDate, 'New expected end date should be found');
        System.assertEquals(true, extensionInfo.newSalesRateSet, 'New sales rate set should be true');
        System.assertEquals(false, extensionInfo.newPurchaseRateSet, 'New purchase rate set should be false');
        System.assertEquals(true, extensionInfo.autoFillRates, 'Auto fill rates should be true');
    }
}