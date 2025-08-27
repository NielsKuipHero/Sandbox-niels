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
private class DossierItemEligibilityServiceTest {
	@IsTest
	static void testAppliesToPlacement() {
		Account CWD = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'CWD'
		);
		// Expect applicability 1 by placement id
		Placement__c placement1 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Status__c = 'Active',
			Vendor__r = new Account(
				Id = fflib_IDGenerator.generate(Account.SObjectType)
			)
		);

		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c( // Created if customer is CWD and placement is active
		Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
		Applies_to__c = 'Placement',
		Placement__c = placement1.Id,
		Dossier_item_definition__r = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Vendor'
		),
		Is_active__c = true
	);


		List<Placement__c> placements = new List<Placement__c>{placement1};
		PlacementSelector placementSelector = new PlacementSelectorImplMock(placements);

		SObjectSelector objectSelector = new SObjectSelectorImplMock(placements);

		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{applicability1};
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);

		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);

		DossierItemEligibilityService service = new DossierItemEligibilityService(applicabilitySelector, placementSelector, formulaEvaluator, DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = service.getApplicableDefinitionsByPlacementIds(placements);
		Test.stopTest();

		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement1.Id).size());
		System.assertEquals(applicability1, applicableDefinitionsByEntityId.get(placement1.Id).iterator().next());
	}

	@isTest
	static void testGetPlacementApplicabilitiesByPlacements() {
		Account ICVendor = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'IC Vendor',
			Vendor_type__c = 'Independent contractor'
		);

		Account AgencyVendor = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'Agency Vendor',
			Vendor_type__c = 'Vendor'
		);
		
		Placement__c agencyPlacement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Vendor__c = AgencyVendor.Id,
			Vendor__r = AgencyVendor
		);

		Placement__c icPlacement = new Placement__c(	
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Vendor__c = ICVendor.Id,
			Vendor__r = ICVendor
		);

		Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Name = 'Test Dossier Item',
			Required_for_every__c = 'Vendor'
		);

		Dossier_item_applicability__c applicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Creation_criteria__c = '{!Placement.Vendor__r.Name} == "Agency Vendor"',
			Dossier_item_definition__c = dossierItemDefinition.Id,
			Dossier_item_definition__r = dossierItemDefinition,
			Is_active__c = true
		);

		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{applicability};
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);

		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(new SObjectSelectorImplMock(new List<SObject>{agencyPlacement, icPlacement, icVendor, agencyVendor}));

		DossierItemEligibilityService service = new DossierItemEligibilityService(applicabilitySelector, null, formulaEvaluator, DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByPlacementId = service.getApplicableDefinitionsByPlacementIds(new List<Placement__c>{agencyPlacement, icPlacement});
		Test.stopTest();

		System.assertEquals(1, applicableDefinitionsByPlacementId.get(agencyPlacement.Id).size());
		System.assertEquals(applicability, applicableDefinitionsByPlacementId.get(agencyPlacement.Id).iterator().next());

		System.assertEquals(0, applicableDefinitionsByPlacementId.get(icPlacement.Id).size());
	}

	@isTest
	static void testGetVendorOnboardingApplicableDefinitions() {
		// Create test vendors with different types
		Account vendorIC = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'IC Vendor',
			Vendor_type__c = 'Independent contractor',
			Type = 'Vendor'
		);
		
		Account vendorAgency = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'Agency Vendor',
			Vendor_type__c = 'Agency',
			Type = 'Vendor'
		);
		
		List<Account> vendors = new List<Account>{vendorIC, vendorAgency};
		
		// Create applicabilities for vendor onboarding - some with active relation required, some without
		Dossier_item_applicability__c vendorTypeICApplicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Vendor type',
			Vendor_type__c = 'Independent contractor',
			Creation_criteria__c = '{!Vendor.Vendor_type__c} == "Independent contractor"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Vendor',
				Create_only_if_active_relation__c = false  // Should be included
			),
			Is_active__c = true
		);
		
		Dossier_item_applicability__c vendorTypeAgencyApplicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Vendor type',
			Vendor_type__c = 'Agency',
			Creation_criteria__c = '{!Vendor.Vendor_type__c} == "Agency"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Vendor',
				Create_only_if_active_relation__c = true  // Should be excluded
			),
			Is_active__c = true
		);
		
		// Use a creation criteria to target specific vendor
		Dossier_item_applicability__c specificVendorApplicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',  // Using 'All' applicability type
			Creation_criteria__c = '{!Vendor.Name} == "IC Vendor" AND {!Vendor.Vendor_type__c} == "Independent contractor"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Vendor',
				Create_only_if_active_relation__c = false  // Should be included
			),
			Is_active__c = true
		);
		
		Dossier_item_applicability__c allVendorsApplicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Creation_criteria__c = '{!Vendor.Vendor_type__c} != null',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Vendor',
				Create_only_if_active_relation__c = true  // Should be excluded
			),
			Is_active__c = true
		);
		
		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{
			vendorTypeICApplicability, vendorTypeAgencyApplicability, specificVendorApplicability, allVendorsApplicability
		};
		
		// Setup mocks
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);
		SObjectSelector objectSelector = new SObjectSelectorImplMock(vendors);
		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);
		
		// Create service with creation mode
		DossierItemEligibilityService service = new DossierItemEligibilityService(
			applicabilitySelector,
			null, // PlacementSelector not needed for this test
			formulaEvaluator,
			DossierItemEligibilityService.EVALUATION_MODE.CREATION
		);
		
		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByVendorId = 
			service.getVendorOnboardingApplicableDefinitions(vendors);
		Test.stopTest();
		
		// Verify IC vendor has the correct applicabilities (only those with Create_only_if_active_relation__c = false)
		System.assertEquals(2, applicableDefinitionsByVendorId.get(vendorIC.Id).size(), 
							'IC vendor should have 2 applicable definitions (those without active relation requirement)');
		
		Set<Dossier_item_applicability__c> icVendorApplicabilities = applicableDefinitionsByVendorId.get(vendorIC.Id);
		System.assert(icVendorApplicabilities.contains(vendorTypeICApplicability), 
					'IC vendor should have vendor type IC applicability');
		System.assert(icVendorApplicabilities.contains(specificVendorApplicability), 
					'IC vendor should have specific vendor applicability');
		System.assert(!icVendorApplicabilities.contains(allVendorsApplicability), 
					'IC vendor should not have all vendors applicability (requires active relation)');
		
		// Verify Agency vendor has no applicable definitions since it only has ones requiring active relation
		System.assertEquals(null, applicableDefinitionsByVendorId.get(vendorAgency.Id), 
						'Agency vendor should have 0 applicable definitions (all require active relation)');
	}

	@isTest
	static void testCreationCriteriaWithUnavailableTag() {
		// Create an Account (vendor) with no related Placement
		Account vendor = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'Test Vendor',
			Vendor_type__c = 'Independent contractor',
			Type = 'Vendor'
		);
		
		List<Account> vendors = new List<Account>{vendor};
		
		// Create an applicability that references a Placement field in its creation criteria
		// This tag won't be available when evaluating for a vendor with no Placement
		Dossier_item_applicability__c applicabilityWithUnavailableTag = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Vendor type',
			Vendor_type__c = 'Independent contractor',
			Creation_criteria__c = '{!Placement.Status__c} == "Active"', // References Placement which doesn't exist
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Vendor',
				Create_only_if_active_relation__c = false
			),
			Is_active__c = true
		);
		
		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{
			applicabilityWithUnavailableTag
		};
		
		// Setup mocks
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);
		SObjectSelector objectSelector = new SObjectSelectorImplMock(vendors);
		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);
		
		// Create service with creation mode
		DossierItemEligibilityService service = new DossierItemEligibilityService(
			applicabilitySelector,
			null, // PlacementSelector not needed for this test
			formulaEvaluator,
			DossierItemEligibilityService.EVALUATION_MODE.CREATION
		);
		
		Test.startTest();
		Boolean exceptionThrown = false;
		try {
			Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByVendorId = 
				service.getVendorOnboardingApplicableDefinitions(vendors);
		} catch (Exception e) {
			exceptionThrown = true;
			System.assert(e.getMessage().contains('placement'), 
						'Exception should mention the unavailable "Placement" tag');
		}
		Test.stopTest();
		
		// Verify that an exception was thrown
		System.assert(exceptionThrown, 'An exception should be thrown when an unavailable tag is referenced');
	}

	@isTest
	static void testProcessApplicabilitiesSimple() {
		Account CWD = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'CWD'
		);

		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c( // Created if customer is CWD and placement is active
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Customer',
			Customer__c = CWD.Id,
			Creation_criteria__c = '{!Placement.Status__c} == "Active"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Placement'
			),
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability2 = new Dossier_item_applicability__c( // Created if vendor type independent contractor
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Vendor type',
			Vendor_type__c = 'Independent contractor',
			Renewal_is_conditional__c = true,
			Renewal_criteria__c = '{!Placement.Status__c} == "Active"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Customer'
			),
			Is_active__c = true
		);

		// Expect applicability 1 by placement id
		Placement__c placement1 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Status__c = 'Active',
			Vendor__r = new Account(
				Id = fflib_IDGenerator.generate(Account.SObjectType),
				Vendor_type__c = 'Vendor'
			)
		);

		// Expect no applicability 2 by customer id
		Placement__c placement2 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Status__c = 'Cancelled',
			Vendor__r = new Account(
				Id = fflib_IDGenerator.generate(Account.SObjectType),
				Vendor_type__c = 'Independent contractor'
			)
		);

		List<Placement__c> placements = new List<Placement__c>{placement1, placement2};
		PlacementSelector placementSelector = new PlacementSelectorImplMock(placements);

		SObjectSelector objectSelector = new SObjectSelectorImplMock(placements);

		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{applicability1, applicability2};
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);

		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);

		DossierItemEligibilityService service = new DossierItemEligibilityService(applicabilitySelector, placementSelector, formulaEvaluator, DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = service.getApplicableDefinitionsByEntityIds(placements);
		Test.stopTest();

		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement1.Id).size());
		System.assertEquals(applicability1, applicableDefinitionsByEntityId.get(placement1.Id).iterator().next());

		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement2.Customer__c).size());
		System.assertEquals(applicability2, applicableDefinitionsByEntityId.get(placement2.Customer__c).iterator().next());
	}

	@isTest
	static void testProcessApplicabilitiesDuplicateApplicability() {
		Account CWD = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'CWD'
		);

		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c( // Created if customer is CWD and placement is active
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Customer',
			Customer__c = CWD.Id,
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Customer'
			),
			Is_active__c = true
		);

		// Expect applicability 1 by placement id
		Placement__c placement1 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Vendor__r = new Account(
				Id = fflib_IDGenerator.generate(Account.SObjectType),
				Vendor_type__c = 'Vendor'
			)
		);

		// Expect no applicability 2 by customer id
		Placement__c placement2 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Vendor__r = new Account(
				Id = fflib_IDGenerator.generate(Account.SObjectType),
				Vendor_type__c = 'Independent contractor'
			)
		);

		List<Placement__c> placements = new List<Placement__c>{placement1, placement2};
		PlacementSelector placementSelector = new PlacementSelectorImplMock(placements);

		SObjectSelector objectSelector = new SObjectSelectorImplMock(placements);

		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{applicability1};
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);

		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);

		DossierItemEligibilityService service = new DossierItemEligibilityService(applicabilitySelector, placementSelector, formulaEvaluator, DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = service.getApplicableDefinitionsByEntityIds(placements);
		Test.stopTest();

		System.assertEquals(1, applicableDefinitionsByEntityId.get(cwd.Id).size(), 'Duplicate applicability or not found');
	}

	
	@isTest
	static void testProcessApplicabilitiesComplex() {
		// Create test accounts with different vendor types
		Account CWD = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'CWD',
			Type = 'Customer'
		);

		Account vendorIC = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'IC Vendor',
			Vendor_type__c = 'Independent contractor',
			Type = 'Vendor'
		);

		Account vendorAgency = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'Agency Vendor',
			Vendor_type__c = 'Agency',
			Type = 'Vendor'
		);

		Account broker1 = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'Broker 1',
			Type = 'Broker'
		);

		Account broker2 = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'Broker 2',
			Type = 'Broker'
		);

		// Create complex applicabilities with nested conditions
		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Customer',
			Customer__c = CWD.Id,
			Creation_criteria__c = '({!Placement.Status__c} == "Active" AND {!Placement.Vendor__r.Vendor_type__c} == "Independent contractor") OR ({!Placement.Status__c} == "Pending" AND {!Placement.Vendor__r.Vendor_type__c} == "Agency")',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Placement'
			),
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability2 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Vendor type',
			Vendor_type__c = 'Independent contractor',
			Renewal_is_conditional__c = true,
			Renewal_criteria__c = '{!Placement.Status__c} == "Active" AND {!Placement.Broker__r.Name} == "Broker 1"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Customer'
			),
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability3 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Broker',
			Broker__c = broker1.Id,
			Creation_criteria__c = '{!Placement.Vendor__r.Vendor_type__c} == "Agency" OR {!Placement.Status__c} == "Pending"',
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
				Required_for_every__c = 'Professional'
			),
			Is_active__c = true
		);

		// Create placements with various combinations of conditions
		Placement__c placement1 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Status__c = 'Active',
			Vendor__c = vendorIC.Id,
			Vendor__r = vendorIC,
			Broker__c = broker1.Id,
			Broker__r = broker1,
			Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);

		Placement__c placement2 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Status__c = 'Pending',
			Vendor__c = vendorAgency.Id,
			Vendor__r = vendorAgency,
			Broker__c = broker1.Id,
			Broker__r = broker1,
			Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);

		Placement__c placement3 = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Status__c = 'Active',
			Vendor__c = vendorIC.Id,
			Vendor__r = vendorIC,
			Broker__c = broker1.Id,
			Broker__r = broker1,
			Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
		);

		List<Placement__c> placements = new List<Placement__c>{placement1, placement2, placement3};
		PlacementSelector placementSelector = new PlacementSelectorImplMock(placements);

		SObjectSelector objectSelector = new SObjectSelectorImplMock(placements);

		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{
			applicability1, applicability2, applicability3
		};
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);

		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);

		DossierItemEligibilityService service = new DossierItemEligibilityService(
			applicabilitySelector, 
			placementSelector, 
			formulaEvaluator, 
			DossierItemEligibilityService.EVALUATION_MODE.CREATION
		);

		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = 
			service.getApplicableDefinitionsByEntityIds(placements);
		Test.stopTest();

		// Verify placement1 has applicability1 (Active + IC)
		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement1.Id).size(), 'Active + IC applicability not found for placement');
		System.assertEquals(applicability1, applicableDefinitionsByEntityId.get(placement1.Id).iterator().next());

		// Verify placement2 has applicability1 (Pending + Agency)
		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement2.Id).size(), 'Pending + Agency applicability not found for placement');
		System.assertEquals(applicability1, applicableDefinitionsByEntityId.get(placement2.Id).iterator().next());

		// Verify placement3 has applicability1 (Active + IC)
		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement3.Id).size(), 'Active + IC applicability not found for placement');
		System.assertEquals(applicability1, applicableDefinitionsByEntityId.get(placement3.Id).iterator().next());

		// Verify CWD has applicability2 (IC vendor with Broker1)
		System.assertEquals(1, applicableDefinitionsByEntityId.get(CWD.Id).size(), 'IC vendor with Broker1 applicability not found for customer');
		System.assertEquals(applicability2, applicableDefinitionsByEntityId.get(CWD.Id).iterator().next());

		// Verify placement2's professional has applicability3 (Agency vendor)
		System.assertEquals(1, applicableDefinitionsByEntityId.get(placement2.Professional__c).size(), 'Agency vendor applicability not found for professional');
		System.assertEquals(applicability3, applicableDefinitionsByEntityId.get(placement2.Professional__c).iterator().next());
	}

	@isTest
	static void testGetFormulaByApplicabilityId() {
		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Creation_criteria__c = 'Test',
			Renewal_is_conditional__c = false,
			Renewal_criteria__c = 'Test renewal',
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability2 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Creation_criteria__c = 'Test1',
			Renewal_is_conditional__c = true,
			Renewal_criteria__c = 'Test renewal 1',
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability3 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Renewal_is_conditional__c = true,
			Renewal_criteria__c = 'Test renewal 2',
			Is_active__c = true
		);

		DossierItemEligibilityService service = new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		Map<Id, String> formulaMap = service.getFormulaByApplicabilityId(new List<Dossier_item_applicability__c>{applicability1, applicability2, applicability3});

		System.assertEquals('Test', formulaMap.get(applicability1.Id));
		System.assertEquals('Test1', formulaMap.get(applicability2.Id));
		System.assert(!formulaMap.containsKey(applicability3.Id));

		service = new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.RENEWAL);
		formulaMap = service.getFormulaByApplicabilityId(new List<Dossier_item_applicability__c>{applicability1, applicability2, applicability3});

		System.assert(!formulaMap.containsKey(applicability1.Id));
		System.assertEquals('Test renewal 1', formulaMap.get(applicability2.Id));
		System.assertEquals('Test renewal 2', formulaMap.get(applicability3.Id));
	}
	
	@isTest
	static void testHasFormula() {
		Dossier_item_applicability__c applicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Creation_criteria__c = 'Test',
			Renewal_is_conditional__c = false,
			Renewal_criteria__c = 'Test renewal',
			Is_active__c = true
		);

		DossierItemEligibilityService service = new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		System.assert(service.hasFormula(applicability));

		applicability.Creation_criteria__c = null;
		System.assert(!service.hasFormula(applicability));

		applicability.Renewal_is_conditional__c = true;
		System.assert(!service.hasFormula(applicability));

		service = new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.RENEWAL);
		applicability.Renewal_is_conditional__c = true;
		System.assert(service.hasFormula(applicability));

		applicability.Renewal_is_conditional__c = false;
		System.assert(!service.hasFormula(applicability));
	}
	
	@isTest
	static void testGroupApplicabilitiesByType() {
		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Customer',
			Creation_criteria__c = 'Test',
			Renewal_is_conditional__c = false,
			Renewal_criteria__c = 'Test renewal'
		);

		Dossier_item_applicability__c applicability2 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Vendor type',
			Creation_criteria__c = 'Test1',
			Renewal_is_conditional__c = false,
			Renewal_criteria__c = 'Test renewal 1',
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability3 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Broker',
			Creation_criteria__c = 'Test2',
			Renewal_is_conditional__c = false,
			Renewal_criteria__c = 'Test renewal 2',
			Is_active__c = true
		);

		Dossier_item_applicability__c applicability4 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Creation_criteria__c = 'Test3',
			Renewal_is_conditional__c = false,
			Renewal_criteria__c = 'Test renewal 3',
			Is_active__c = true
		);

		DossierItemEligibilityService service = new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION);

		Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilityMap = service.groupApplicabilitiesByType(new List<Dossier_item_applicability__c>{applicability1, applicability2, applicability3, applicability4});

		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.CUSTOMER).size(), 'Customer applicability not found');
		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.VENDOR_TYPE).size(), 'Vendor type applicability not found');
		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.BROKER).size(), 'Broker applicability not found');
		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.ALL).size(), 'All applicability not found');

		service = new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.RENEWAL);
		applicabilityMap = service.groupApplicabilitiesByType(new List<Dossier_item_applicability__c>{applicability1, applicability2, applicability3, applicability4});

		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.CUSTOMER).size(), 'Customer applicability not found');
		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.VENDOR_TYPE).size(), 'Vendor type applicability not found');
		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.BROKER).size(), 'Broker applicability not found');
		System.assertEquals(1, applicabilityMap.get(DossierConstants.APPLIES_TO.ALL).size(), 'All applicability not found');
	}

	@isTest
	static void testNullKeysPrevention() {
		// Create a placement with no vendor
		Placement__c placementWithNoVendor = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
			Vendor__c = null, // Explicitly set to null to simulate missing vendor
			Broker__c = fflib_IDGenerator.generate(Account.SObjectType)
		);
		
		// Create a definition that requires a vendor
		Dossier_item_definition__c vendorRequiredDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Name = 'Vendor Required Definition',
			Required_for_every__c = 'Vendor' // Definition requires a vendor
		);
		
		// Create an applicability that uses the vendor-required definition
		Dossier_item_applicability__c applicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All', // Applies to all placements
			Dossier_item_definition__c = vendorRequiredDefinition.Id,
			Dossier_item_definition__r = vendorRequiredDefinition,
			Is_active__c = true
		);
		
		// Setup mocks
		List<Placement__c> placements = new List<Placement__c>{ placementWithNoVendor };
		PlacementSelector placementSelector = new PlacementSelectorImplMock(placements);
		
		SObjectSelector objectSelector = new SObjectSelectorImplMock(placements);
		
		List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>{ applicability };
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(applicabilities);
		
		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(objectSelector);
		
		// Create service
		DossierItemEligibilityService service = new DossierItemEligibilityService(
			applicabilitySelector, 
			placementSelector, 
			formulaEvaluator, 
			DossierItemEligibilityService.EVALUATION_MODE.CREATION
		);
		
		Test.startTest();
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = 
			service.getApplicableDefinitionsByEntityIds(placements);
		Test.stopTest();

		System.assert(!applicableDefinitionsByEntityId.containsKey(null));
	}
}