@IsTest
public class PlacementExtensionSchedulerTest {
    
    @TestSetup
    static void setupTestData() {
        Placement__c placement = new Placement__c(
            Start_date__c = Date.today().addMonths(-6),
            Expected_end_date__c = Date.today().addMonths(6),
            Purchase_rate__c = 100,
            Sales_rate__c = 100,
            Start_date_extension__c = Date.today()
        );
        insert placement;
        
        Agreement__c originalAgreement = new Agreement__c(
            Placement__c = placement.Id,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Rate__c = 100,
            Rate_before_offsets__c = 100,
            Start_date__c = Date.today().addMonths(-6),
            End_date__c = Date.today().addDays(-1),
            Status__c = AgreementConstants.STATUS_SIGNED
        );
        insert originalAgreement;
        
        Agreement__c extensionAgreement = new Agreement__c(
            Placement__c = placement.Id,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Hero_premium_fee__c = 2,
            Rate__c = 120,
            Rate_before_offsets__c = 120,
            Start_date__c = Date.today(),
            End_date__c = Date.today().addMonths(6),
            Extension_of__c = originalAgreement.Id,
            Status__c = AgreementConstants.STATUS_SIGNED
        );
        insert extensionAgreement;
    }
    
    @IsTest
    static void testUpdatePlacementWithOneExtension() {
        Placement__c placement = [SELECT Id, Expected_end_date__c, New_purchase_rate__c, New_hero_premium_fee__c 
                                 FROM Placement__c WHERE Status__c = :PlacementConstants.activeStatus
                                 LIMIT 1];
        
        System.assertEquals(Date.today().addMonths(6), placement.Expected_end_date__c, 'Expected end date should be 6 months from today');
        System.assertEquals(120, placement.New_purchase_rate__c, 'New purchase rate should be 120');
        
        Test.startTest();
        
        PlacementExtensionScheduler scheduler = new PlacementExtensionScheduler();
        Database.executeBatch(scheduler, 200);
        
        Test.stopTest();
        
        Placement__c updatedPlacement = [
            SELECT 
                Id, Expected_end_date__c, New_purchase_rate__c, 
                New_sale_rate__c, Date_start_new_rates__c, 
                Purchase_rate__c, Sales_rate__c,
                Hero_premium_fee__c, New_hero_premium_fee__c
            FROM Placement__c 
            WHERE Id = :placement.Id
        ];
        
        System.assertEquals(null, updatedPlacement.New_purchase_rate__c, 'New purchase rate should be empty');
        System.assertEquals(null, updatedPlacement.New_sale_rate__c, 'New sale rate should be empty');
        System.assertEquals(null, updatedPlacement.Date_start_new_rates__c, 'Date start new rates should be empty');
        System.assertEquals(null, updatedPlacement.New_hero_premium_fee__c, 'New hero premium fee should be empty');
        System.assertEquals(120, updatedPlacement.Purchase_rate__c, 'Purchase rate should be 120');
        System.assertEquals(2, updatedPlacement.Hero_premium_fee__c, 'Hero premium fee should be 2');
        System.assertEquals(100, updatedPlacement.Sales_rate__c, 'Sales rate should remain the same');
    }

    @IsTest
    static void testUpdatePlacementWithTwoExtensions() {
        Placement__c placement = [SELECT Id, Expected_end_date__c, New_purchase_rate__c, New_hero_premium_fee__c 
                                 FROM Placement__c WHERE Status__c = :PlacementConstants.activeStatus
                                 LIMIT 1];
        
        Agreement__c currentExtension = [
            SELECT Id, Rate__c, Start_date__c, End_date__c 
            FROM Agreement__c 
            WHERE Placement__c = :placement.Id 
            AND Start_date__c = TODAY 
            LIMIT 1
        ];
        
        Agreement__c futureExtension = new Agreement__c(
            Placement__c = placement.Id,
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Rate__c = 137,
            Rate_before_offsets__c = 140,
            Hero_premium_fee__c = 3,
            Start_date__c = Date.today().addMonths(3), // 3 months from now
            End_date__c = Date.today().addMonths(9),
            Extension_of__c = currentExtension.Id,
            Status__c = AgreementConstants.STATUS_SIGNED
        );
        insert futureExtension;
        
        System.assertEquals(120, placement.New_purchase_rate__c, 'New purchase rate should be 120 (from current extension)');
        
        Placement__c placementBeforeScheduler = [SELECT Id, Expected_end_date__c, New_purchase_rate__c, Start_date_extension__c
                         FROM Placement__c WHERE Status__c = :PlacementConstants.activeStatus
                         LIMIT 1];

        Test.startTest();
        
        PlacementExtensionScheduler scheduler = new PlacementExtensionScheduler();
        Database.executeBatch(scheduler, 200);
        
        Test.stopTest();
        
        Placement__c updatedPlacement = [
            SELECT 
                Id, Expected_end_date__c, New_purchase_rate__c, 
                New_sale_rate__c, Date_start_new_rates__c, 
                Purchase_rate__c, Sales_rate__c,
                Start_date_extension__c, Hero_premium_fee__c, New_hero_premium_fee__c
            FROM Placement__c 
            WHERE Id = :placement.Id
        ];
        
        System.assertEquals(120, updatedPlacement.Purchase_rate__c, 'Purchase rate should be 120 (from today\'s extension)');
        System.assertEquals(2, updatedPlacement.Hero_premium_fee__c, 'Hero premium fee should be 2 (from today\'s extension)');
        System.assertEquals(100, updatedPlacement.Sales_rate__c, 'Sales rate should remain the same');
        
        System.assertEquals(140, updatedPlacement.New_purchase_rate__c, 'New purchase rate should be 140 (from future extension)');
        System.assertEquals(3, updatedPlacement.New_hero_premium_fee__c, 'New hero premium fee should be 3 (from future extension)');
        System.assertEquals(null, updatedPlacement.New_sale_rate__c, 'New sale rate should be empty (no sales extension)');
        System.assertEquals(Date.today().addMonths(3), updatedPlacement.Date_start_new_rates__c, 'Date start new rates should be set to future extension start date');
        System.assertEquals(Date.today().addMonths(3), updatedPlacement.Start_date_extension__c, 'Start date extension should be set to future extension start date');
    }

    @IsTest
    static void testSchedulerWithNoExtensions() {
        Placement__c placement = new Placement__c(
            Status__c = PlacementConstants.activeStatus,
            Expected_end_date__c = Date.today().addMonths(6)
        );
        insert placement;
        
        Test.startTest();
        
        PlacementExtensionScheduler scheduler = new PlacementExtensionScheduler();
        Database.executeBatch(scheduler, 200);
        
        Test.stopTest();
        
        Placement__c updatedPlacement = [SELECT Id, Expected_end_date__c, New_purchase_rate__c, New_hero_premium_fee__c
                                        FROM Placement__c 
                                        WHERE Id = :placement.Id];
        
        System.assertEquals(null, updatedPlacement.New_purchase_rate__c, 'New purchase rate should be null');
        System.assertEquals(null, updatedPlacement.New_hero_premium_fee__c, 'New hero premium fee should be null');
    }
    
    @IsTest
    static void testSchedulerWithEndedPlacement() {
        Placement__c placement = new Placement__c(
            Status__c = PlacementConstants.endedStatus,
            Expected_end_date__c = Date.today().addMonths(6)
        );
        insert placement;
        
        Test.startTest();
        
        PlacementExtensionScheduler scheduler = new PlacementExtensionScheduler();
        Database.executeBatch(scheduler, 200);
        
        Test.stopTest();
        
        Placement__c updatedPlacement = [SELECT Id, Expected_end_date__c, New_purchase_rate__c, New_hero_premium_fee__c
                                        FROM Placement__c 
                                        WHERE Id = :placement.Id];
        
        System.assertEquals(null, updatedPlacement.New_purchase_rate__c, 'New purchase rate should be null');
        System.assertEquals(null, updatedPlacement.New_hero_premium_fee__c, 'New hero premium fee should be null');
    }
}