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
private class PlacementDomainTest {
	@isTest
	static void testDocumentationFieldsSet() {
		Placement__c placement = new Placement__c();
		System.assertEquals(false, PlacementDomain.documentationFieldsSet(placement));

		placement.Time_registration_via__c = 'Hero portal';
		System.assertEquals(true, PlacementDomain.documentationFieldsSet(placement));

		placement.Time_registration_via__c = null;
		placement.Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType);
		System.assertEquals(true, PlacementDomain.documentationFieldsSet(placement));

		placement.Administration__c = null;
		placement.Customer__c = fflib_IDGenerator.generate(Account.SObjectType);
		System.assertEquals(true, PlacementDomain.documentationFieldsSet(placement));
	}

	@isTest
	static void testDocumentationRelatedFieldsChanged() {
		Id administrationId = fflib_IDGenerator.generate(Administration__c.SObjectType);
		Id customerId = fflib_IDGenerator.generate(Account.SObjectType);
		String timeRegistrationVia = 'Hero portal';

		Placement__c oldPlacement = new Placement__c(
			Time_registration_via__c = timeRegistrationVia,
			Administration__c = administrationId,
			Customer__c = customerId
		);
		Placement__c newPlacement = new Placement__c(
			Time_registration_via__c = timeRegistrationVia,
			Administration__c = administrationId,
			Customer__c = customerId
		);

		Boolean isChanged = PlacementDomain.documentationRelatedFieldsChanged(oldPlacement, newPlacement);
		System.assertEquals(false, isChanged);

		newPlacement.Time_registration_via__c = 'Hero portal two';
		isChanged = PlacementDomain.documentationRelatedFieldsChanged(oldPlacement, newPlacement);
		System.assertEquals(true, isChanged);

		newPlacement.Time_registration_via__c = timeRegistrationVia;
		newPlacement.Administration__c = null;
		isChanged = PlacementDomain.documentationRelatedFieldsChanged(oldPlacement, newPlacement);
		System.assertEquals(true, isChanged);

		newPlacement.Administration__c = administrationId;
		newPlacement.Customer__c = null;
		isChanged = PlacementDomain.documentationRelatedFieldsChanged(oldPlacement, newPlacement);
		System.assertEquals(true, isChanged);
	}
    
	@isTest
	static void testGetEntityIds() {
		Placement__c placement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
			Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
			Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
			Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);

		Test.startTest();
		Set<Id> entityIds = PlacementDomain.getEntityIds(new List<Placement__c>{ placement });
		Test.stopTest();

		System.assertEquals(5, entityIds.size(), 'Expected 5 entity ids');
		System.assert(entityIds.contains(placement.Id), 'Expected placement id to be in the set');
		System.assert(entityIds.contains(placement.Vendor__c), 'Expected vendor id to be in the set');
		System.assert(entityIds.contains(placement.Customer__c), 'Expected customer id to be in the set');
		System.assert(entityIds.contains(placement.Broker__c), 'Expected broker id to be in the set');
		System.assert(entityIds.contains(placement.Professional__c), 'Expected professional id to be in the set');
	}

	@isTest 
	static void testIsPlacementInsuranceRequirementsChanged() {
		InsuranceRequirementsService service = new InsuranceRequirementsService();
		Placement__c placement = new Placement__c(
			Prof_liability_insurance_required__c = 'Yes (adequate)',
			Business_liability_insurance_required__c = 'Yes (adequate)',
			Prof_liability_min_incident_coverage__c = 10,
			Business_liability_min_incident_coverage__c = 12,
			Prof_liability_min_yearly_coverage__c = 14,
			Business_liability_min_yearly_coverage__c = 16
		);

		Placement__c placement2 = new Placement__c(
			Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
			Business_liability_insurance_required__c = 'Yes (adequate)',
			Prof_liability_min_incident_coverage__c = 10,
			Business_liability_min_incident_coverage__c = 12,
			Prof_liability_min_yearly_coverage__c = 14,
			Business_liability_min_yearly_coverage__c = 16
		);

		Boolean isChanged = PlacementDomain.isPlacementInsuranceRequirementsChanged(placement, placement2);
		System.assertEquals(true, isChanged);
	}

	@isTest
    static void testIsActiveOrFuturePlacement() {
        Placement__c placement = new Placement__c(
            Status__c = PlacementConstants.activeStatus
        );
        System.assertEquals(true, PlacementDomain.isActiveOrFuturePlacement(placement));

        placement.Status__c = PlacementConstants.endedStatus;
        System.assertEquals(false, PlacementDomain.isActiveOrFuturePlacement(placement));
    }

    @isTest
    static void testIsActivatedPlacement() {
        Placement__c oldPlacement = new Placement__c(
            Status__c = PlacementConstants.endedStatus
        );
        Placement__c newPlacement = new Placement__c(
            Status__c = PlacementConstants.activeStatus
        );
        System.assertEquals(true, PlacementDomain.isActivated(oldPlacement, newPlacement));
    
        oldPlacement.Status__c = PlacementConstants.activeStatus;
        System.assertEquals(false, PlacementDomain.isActivated(oldPlacement, newPlacement));    
    }

    @isTest
    static void testIsDeactivatedPlacement() {
        Placement__c oldPlacement = new Placement__c(
            Status__c = PlacementConstants.activeStatus
        );
        Placement__c newPlacement = new Placement__c(
            Status__c = PlacementConstants.endedStatus
        );
        System.assertEquals(true, PlacementDomain.isDeactivated(oldPlacement, newPlacement));

        oldPlacement.Status__c = PlacementConstants.endedStatus;
        System.assertEquals(false, PlacementDomain.isDeactivated(oldPlacement, newPlacement));
    }

	@isTest
	static void testGetTimesheetApprovers() {
		Placement__c placement = new Placement__c(
			Approver_timesheets__c = fflib_IDGenerator.generate(Contact.SObjectType),
			Secondary_approver_timesheets__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);
		Placement__c placement2 = new Placement__c(
			Approver_timesheets__c = fflib_IDGenerator.generate(Contact.SObjectType),
			Secondary_approver_timesheets__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);

		Set<Id> hiringManagers = PlacementDomain.getTimesheetApprovers(new List<Placement__c>{ placement, placement2 });
		System.assertEquals(4, hiringManagers.size());
		System.assert(hiringManagers.contains(placement.Approver_timesheets__c));
		System.assert(hiringManagers.contains(placement.Secondary_approver_timesheets__c));
		System.assert(hiringManagers.contains(placement2.Approver_timesheets__c));
		System.assert(hiringManagers.contains(placement2.Secondary_approver_timesheets__c));
	}

	@isTest
	static void testGetRelationMap() {
		Placement__c placement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
			Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
			Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
			Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);

		Test.startTest();
		Map<String, Id> relationMap = PlacementDomain.getPlacementRelationMap(placement);
		Test.stopTest();

		System.assertEquals(placement.Customer__c, relationMap.get('Customer'), 'Customer id not correctly set');
		System.assertEquals(placement.Vendor__c, relationMap.get('Vendor'), 'Vendor id not correctly set');
		System.assertEquals(placement.Broker__c, relationMap.get('Broker'), 'Broker id not correctly set');
		System.assertEquals(placement.Professional__c, relationMap.get('Professional'), 'Professional id not correctly set');
		System.assertEquals(placement.Id, relationMap.get('Placement'), 'Placement id not correctly set');
	}

	@isTest
	static void testSetStatusOnPlacementFromDates() {

		// Test for new status
		Placement__c placement = new Placement__c(
			Start_date__c = Date.today().addDays(1),
			Expected_end_date__c = Date.today().addDays(2)
		);

		String status = PlacementDomain.getStatusFromDates(placement);

		System.assertEquals(PlacementConstants.newStatus, status);

		// Test for active status
		placement.Start_date__c = Date.today().addDays(-1);
		placement.Expected_end_date__c = Date.today().addDays(1);
		status = PlacementDomain.getStatusFromDates(placement);

		System.assertEquals(PlacementConstants.activeStatus, status);

		// Test for ended status
		placement.Start_date__c = Date.today().addDays(-1);
		placement.Expected_end_date__c = Date.today().addDays(-1);
		status = PlacementDomain.getStatusFromDates(placement);

		// Test for ended status with end date
		placement.Start_date__c = Date.today().addDays(-6);
		placement.Expected_end_date__c = Date.today().addDays(5);
		placement.End_date__c = Date.today().addDays(-1);
		status = PlacementDomain.getStatusFromDates(placement);

		System.assertEquals(PlacementConstants.endedStatus, status);

		// Test for cancelled status
		placement.Status__c = PlacementConstants.cancelledStatus;
		status = PlacementDomain.getStatusFromDates(placement);

		System.assertEquals(PlacementConstants.cancelledStatus, status);
	}

	@isTest
	static void testProcessPlacementsBeforeInsert() {
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);

		Placement__c placement = new Placement__c(
			Id = placementId,
			Start_date__c = Date.today().addDays(1),
			Expected_end_date__c = Date.today().addDays(2),
			Status__c = PlacementConstants.endedStatus,
			Placement_vendor_relation__c = PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR
		);

		List<Placement__c> oldList = new List<Placement__c>();
		List<Placement__c> newList = new List<Placement__c>{placement};
		Map<Id, Placement__c> oldMap = new Map<Id, Placement__c>();
		Map<Id, Placement__c> newMap = new Map<Id, Placement__c>{placementId => placement};

		PlacementDomain domain = new PlacementDomain(oldList, oldMap, newList, newMap);
		PlacementDomain.ProcessingResult result = domain.processPlacementsBeforeInsert();

		System.assertEquals(1, result.placementsToUpdateStatus.size(), 'Expected 1 placement to be updated');
		System.assertEquals(1, result.independentContractorPlacements.size(), 'Expected 1 independent contractor placement');
	}
}