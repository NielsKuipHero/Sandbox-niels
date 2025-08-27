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
private class PlacementStatusServiceTest {

    @isTest
    static void testGetPlacementsForStatusUpdate() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today().addDays(1),
            Expected_end_date__c = Date.today().addDays(2)
        );

        PlacementStatusService placementStatusServiceInstance = new PlacementStatusService();

        List<Placement__c> placementsToUpdate = placementStatusServiceInstance.getPlacementsForStatusUpdate(new List<Placement__c>{placement});

        System.assertEquals(1, placementsToUpdate.size());
        System.assertEquals(PlacementConstants.newStatus, placementsToUpdate[0].Status__c);

        placement.Start_date__c = Date.today().addDays(-2);
        placement.Expected_end_date__c = Date.today().addDays(3);

        placementsToUpdate = placementStatusServiceInstance.getPlacementsForStatusUpdate(new List<Placement__c>{placement});

        System.assertEquals(1, placementsToUpdate.size());
        System.assertEquals(PlacementConstants.activeStatus, placementsToUpdate[0].Status__c);

        placement.Start_date__c = Date.today().addDays(-2);
        placement.Expected_end_date__c = Date.today().addDays(-1);

        placementsToUpdate = placementStatusServiceInstance.getPlacementsForStatusUpdate(new List<Placement__c>{placement});

        System.assertEquals(1, placementsToUpdate.size());
        System.assertEquals(PlacementConstants.endedStatus, placementsToUpdate[0].Status__c);

        placement.Status__c = PlacementConstants.cancelledStatus;

        placementsToUpdate = placementStatusServiceInstance.getPlacementsForStatusUpdate(new List<Placement__c>{placement});

        System.assertEquals(1, placementsToUpdate.size());
        System.assertEquals(PlacementConstants.cancelledStatus, placementsToUpdate[0].Status__c);
    }

    @isTest
    static void testActivatePlacements() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addDays(2),
            Status__c = PlacementConstants.newStatus
        );

        PlacementSelectorImplMock placementSelectorInstance = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        PlacementStatusService placementStatusServiceInstance = new PlacementStatusService(placementSelectorInstance);

        Test.startTest();
        placementStatusServiceInstance.activatePlacements();
        Test.stopTest();

        System.assertEquals(1, placementSelectorInstance.dmlTracker.recordsUpdated);
        System.assertEquals(PlacementConstants.activeStatus, placement.Status__c);
    }

    @isTest
    static void testEndPlacements() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            End_date__c = Date.today(),
            Status__c = PlacementConstants.activeStatus
        );

        PlacementSelectorImplMock placementSelectorInstance = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        PlacementStatusService placementStatusServiceInstance = new PlacementStatusService(placementSelectorInstance);

        Test.startTest();
        placementStatusServiceInstance.endPlacements();
        Test.stopTest();

        System.assertEquals(1, placementSelectorInstance.dmlTracker.recordsUpdated);
        System.assertEquals(PlacementConstants.endedStatus, placement.Status__c);
        System.assertEquals(Date.today(), placement.End_date__c);
    }
}