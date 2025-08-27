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
private class PlacementActivationScheduledTest {
    @isTest
    static void testExecuteCallsBothActivateAndEndPlacements() {
        Placement__c activationPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(2),
            Status__c = PlacementConstants.newStatus
        );

        Placement__c endingPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(-3),
            Expected_end_date__c = Date.today().addDays(3),
            End_date__c = Date.today(),
            Status__c = PlacementConstants.activeStatus
        );

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{activationPlacement, endingPlacement});
        
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        
        Test.startTest();
        PlacementActivationScheduled scheduled = new PlacementActivationScheduled();
        scheduled.execute(null);
        Test.stopTest();
        
        System.assertEquals(2, placementSelector.dmlTracker.recordsUpdated, 'Should call both activate and end placements');
    }

    @isTest
    static void testExecuteWithActivationPlacements() {
        Placement__c activationPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(2),
            Status__c = PlacementConstants.newStatus
        );

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{activationPlacement});
        
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        
        Test.startTest();
        PlacementActivationScheduled scheduled = new PlacementActivationScheduled();
        scheduled.execute(null);
        Test.stopTest();
        
        System.assertEquals(PlacementConstants.activeStatus, activationPlacement.Status__c, 'Placement should be activated');
    }

    @isTest
    static void testExecuteWithEndingPlacements() {
        Placement__c endingPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(-3),
            Expected_end_date__c = Date.today().addDays(3),
            End_date__c = Date.today(),
            Status__c = PlacementConstants.activeStatus
        );

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{endingPlacement});
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        
        Test.startTest();
        PlacementActivationScheduled scheduled = new PlacementActivationScheduled();
        scheduled.execute(null);
        Test.stopTest();
        
        System.assertEquals(PlacementConstants.endedStatus, endingPlacement.Status__c, 'Placement should be ended');
        System.assertEquals(Date.today(), endingPlacement.End_date__c, 'End date should be set');
    }

    @isTest
    static void testExecuteWithBothActivationAndEndingPlacements() {
        Placement__c activationPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(2),
            Status__c = PlacementConstants.newStatus
        );

        Placement__c endingPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(-3),
            Expected_end_date__c = Date.today().addDays(3),
            End_date__c = Date.today(),
            Status__c = PlacementConstants.activeStatus
        );

        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{activationPlacement, endingPlacement});
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        
        Test.startTest();
        PlacementActivationScheduled scheduled = new PlacementActivationScheduled();
        scheduled.execute(null);
        Test.stopTest();
        
        System.assertEquals(PlacementConstants.activeStatus, activationPlacement.Status__c, 'Activation placement should be activated');
        System.assertEquals(PlacementConstants.endedStatus, endingPlacement.Status__c, 'Ending placement should be ended');
        System.assertEquals(Date.today(), endingPlacement.End_date__c, 'End date should be set');
    }

    @isTest
    static void testExecuteWithNoPlacements() {
        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>());
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        
        Test.startTest();
        PlacementActivationScheduled scheduled = new PlacementActivationScheduled();
        scheduled.execute(null);
        Test.stopTest();
        
        System.assertEquals(0, placementSelector.dmlTracker.recordsUpdated, 'No placements should be updated');
    }

    @isTest
    static void testExecuteWithNullContext() {
        PlacementSelectorImplMock placementSelector = new PlacementSelectorImplMock(new List<Placement__c>());
        SelectorManager.getInstance().setPlacementSelector(placementSelector);
        
        Test.startTest();
        PlacementActivationScheduled scheduled = new PlacementActivationScheduled();
        scheduled.execute(null);
        Test.stopTest();
        
        System.assertEquals(0, placementSelector.dmlTracker.recordsUpdated, 'Should handle null context gracefully');
    }
}