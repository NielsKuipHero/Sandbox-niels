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
private class DossierItemCreationServiceTest {
	@isTest
	static void testReassignDossierItemsToPointOfContact() {
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
		Id vendorContactId = fflib_IDGenerator.generate(Contact.SObjectType);

		Contact vendorContact = new Contact(
			Id = vendorContactId,
			AccountId = vendorId
		);

		Account vendor = new Account(
			Id = vendorId,
			Point_of_contact_contracting__c = vendorContactId
		);

		Dossier_item__c dossierItem = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Assigned_to_account__c = vendorId
		);
		
		DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{dossierItem});
		DossierItemCreationService service = new DossierItemCreationService(dossierItemSelector);
		List<Dossier_item__c> dossierItems = service.getDossierItemsToReassign(new Map<Id, Id>{vendor.Id => vendorContact.Id});

		System.assertEquals(1, dossierItems.size(), 'Should reassign 1 dossier item');
		System.assertEquals(vendorContact.Id, dossierItems[0].Assigned_to__c, 'Assigned to should be point of contact contracting');
	}

	@isTest
	static void testCreateDossierItemsForVendorOnboarding() {
		Dossier_item_definition__c vendorDossierItemDefinition1 = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Vendor'
		);

		Dossier_item_definition__c vendorDossierItemDefinition2 = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Vendor'
		);

		Dossier_item_applicability__c appliesToVendor = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = vendorDossierItemDefinition1.Id,
			Dossier_item_definition__r = vendorDossierItemDefinition1,
			Is_active__c = true
		);

		Dossier_item_applicability__c appliesToVendor2 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = vendorDossierItemDefinition2.Id,
			Dossier_item_definition__r = vendorDossierItemDefinition2,
			Is_active__c = true
		);

		Account vendor = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Point_of_contact_contracting__c = fflib_IDGenerator.generate(Contact.SObjectType),
			Vendor_type__c = 'Vendor'
		);

		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = new Map<Id, Set<Dossier_item_applicability__c>>{
			vendor.Id => new Set<Dossier_item_applicability__c>{appliesToVendor, appliesToVendor2}
		};

		Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper> existingDefinitionsByEntityId = new Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper>{
			vendor.Id => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{}, new Set<String>{})
		};

		Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>{
			vendor.Id => new Dossier__c(
				Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
				Account__c = vendor.Id
			)
		};

		DossierItemCreationService service = new DossierItemCreationService();

		Test.startTest();
		List<Dossier_item__c> result = service.getDossierItemsToCreateForVendorOnboarding(
			applicableDefinitionsByEntityId,
			existingDefinitionsByEntityId,
			dossiersByEntityId,
			new Map<Id, Id>{vendor.Id => vendor.Point_of_contact_contracting__c}
		);

		Test.stopTest();

		System.assertEquals(2, result.size(), 'Should create 2 dossier items');

		Map<Id, List<Dossier_item__c>> resultByDossierId = new Map<Id, List<Dossier_item__c>>();
		for (Dossier_item__c item : result) {
			if (!resultByDossierId.containsKey(item.Dossier__c)) {
				resultByDossierId.put(item.Dossier__c, new List<Dossier_item__c>());
			}
			resultByDossierId.get(item.Dossier__c).add(item);
		}

		List<Dossier_item__c> vendorDossierItems = resultByDossierId.get(dossiersByEntityId.get(vendor.Id).Id);
		System.assertEquals(2, vendorDossierItems.size(), 'Should create 2 dossier items');
		for (Dossier_item__c item : vendorDossierItems) {
			System.assert(new Set<Id>{vendorDossierItemDefinition1.Id, vendorDossierItemDefinition2.Id}.contains(item.Dossier_item_definition__c), 'Dossier item definition should be one of the vendor definitions');
			System.assertEquals(dossiersByEntityId.get(vendor.Id).Id, item.Dossier__c, 'Dossier should match vendor dossier');
			System.assertEquals(vendor.Point_of_contact_contracting__c, item.Assigned_to__c, 'Assigned to should be point of contact contracting');
		}
	}

	@IsTest
	static void testGetDossierItemsToCreateForPlacements() {
		// ARRANGE
		DossierItemCreationService service = new DossierItemCreationService();
		
		// Create test data
		Id customerId = fflib_IDGenerator.generate(Account.SObjectType);
		Id professionalId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id vendorContactId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Id placementId2 = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
		Id vendorId2 = fflib_IDGenerator.generate(Account.SObjectType);

		Placement__c placement1 = new Placement__c(
			Id = placementId,
			Customer__c = customerId,
			Vendor__c = vendorId,
			Professional__c = professionalId,
			Vendor_contact__c = vendorContactId
		);

		Placement__c placement2 = new Placement__c(
			Id = placementId2,
			Customer__c = customerId,
			Vendor__c = vendorId2,
			Professional__c = professionalId,
			Vendor_contact__c = vendorContactId
		);
		
		// Create test dossiers
		Dossier__c customerDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Account__c = customerId
		);

		Dossier__c vendorDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Account__c = vendorId
		);

		Dossier__c vendorDossier2 = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Account__c = vendorId2
		);

		Dossier__c professionalDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Professional__c = professionalId
		);

		Dossier__c placementDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			NPlacement__c = placementId
		);

		Dossier__c placementDossier2 = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			NPlacement__c = placementId2
		);

		System.Formula.recalculateFormulas(new List<SObject>{ 
			customerDossier, vendorDossier, professionalDossier, placementDossier, placementDossier2 });

		Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>{
			customerId => customerDossier,
			vendorId => vendorDossier,
			vendorId2 => vendorDossier2,
			professionalId => professionalDossier,
			placementId => placementDossier,
			placementId2 => placementDossier2
		};
		
		// Create test definitions and applicabilities
		Dossier_item_definition__c vendorDossierItemDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Vendor',
			Assign_to__c = 'Vendor'
		);
		Dossier_item_definition__c placementDossierItemDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Placement',
			Assign_to__c = 'Vendor'
		);
		Dossier_item_definition__c professionalDossierItemDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Professional',
			Assign_to__c = 'Professional'
		);
		Dossier_item_definition__c customerDossierItemDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Customer'
		);
		
		Dossier_item_applicability__c appliesToVendor = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = vendorDossierItemDefinition.Id,
			Dossier_item_definition__r = vendorDossierItemDefinition,
			Is_active__c = true
		);
		
		Dossier_item_applicability__c appliesToPlacement = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = placementDossierItemDefinition.Id,
			Dossier_item_definition__r = placementDossierItemDefinition,
			Is_active__c = true
		);
		
		Dossier_item_applicability__c appliesToProfessional = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = professionalDossierItemDefinition.Id,
			Dossier_item_definition__r = professionalDossierItemDefinition,
			Is_active__c = true
		);

		Dossier_item_applicability__c appliesToCustomer = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = customerDossierItemDefinition.Id,
			Dossier_item_definition__r = customerDossierItemDefinition,
			Is_active__c = true
		);
		
		// Setup applicable definitions by entity ID
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByPlacementId = new Map<Id, Set<Dossier_item_applicability__c>>{
			placementId => new Set<Dossier_item_applicability__c>{appliesToVendor, appliesToPlacement, appliesToProfessional, appliesToCustomer},
			placementId2 => new Set<Dossier_item_applicability__c>{appliesToVendor, appliesToPlacement, appliesToProfessional, appliesToCustomer}
		};
		
		// Setup existing definitions by entity ID (definition1 already exists for account)
		Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper> existingDefinitionsByEntityId = new Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper>{
			customerId => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{customerDossierItemDefinition.Id}, new Set<String>{}),
			vendorId => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{}, new Set<String>{}),
			professionalId => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{}, new Set<String>{}),
			placementId => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{}, new Set<String>{})
		};
		
			
		Test.startTest();
		List<Dossier_item__c> result = service.getDossierItemsToCreateForPlacements(
			applicableDefinitionsByPlacementId,
			existingDefinitionsByEntityId,
			dossiersByEntityId,
			new Map<Id, Placement__c>(new List<Placement__c>{placement1, placement2})
		);
		Test.stopTest();

		// Should create 3 items (app2 for entity1, app3 for entity2, app1 for placement)
		System.assertEquals(5, result.size(), 'Should create 5 dossier items');
		
		// Verify each item was created correctly
		Map<Id, Dossier_item__c> resultByDossierId = new Map<Id, Dossier_item__c>();
		for (Dossier_item__c item : result) {
			resultByDossierId.put(item.Dossier__c, item);
		}
		
		Dossier_item__c vendor1DossierItem = resultByDossierId.get(vendorDossier.Id);
		System.assertEquals(vendorDossierItemDefinition.Id, vendor1DossierItem.Dossier_item_definition__c);
		System.assertEquals(vendorDossier.Id, vendor1DossierItem.Dossier__c, 'Dossier should match vendor dossier 1');
		System.assertEquals(vendorContactId, vendor1DossierItem.Assigned_to__c, 'Assigned to should be vendor contact 1');

		Dossier_item__c vendor2DossierItem = resultByDossierId.get(vendorDossier2.Id);
		System.assertEquals(vendorDossierItemDefinition.Id, vendor2DossierItem.Dossier_item_definition__c);
		System.assertEquals(vendorDossier2.Id, vendor2DossierItem.Dossier__c, 'Dossier should match vendor dossier 2');
		System.assertEquals(vendorContactId, vendor2DossierItem.Assigned_to__c, 'Assigned to should be vendor contact 2');

		Dossier_item__c placementDossierItem = resultByDossierId.get(placementDossier.Id);
		System.assertEquals(placementDossierItemDefinition.Id, placementDossierItem.Dossier_item_definition__c);
		System.assertEquals(placementDossier.Id, placementDossierItem.Dossier__c, 'Dossier should match placement dossier 1');
		System.assertEquals(vendorContactId, placementDossierItem.Assigned_to__c, 'Assigned to should be vendor contact');

		Dossier_item__c placement2DossierItem = resultByDossierId.get(placementDossier2.Id);
		System.assertEquals(placementDossierItemDefinition.Id, placement2DossierItem.Dossier_item_definition__c);
		System.assertEquals(placementDossier2.Id, placement2DossierItem.Dossier__c, 'Dossier should match placement dossier 2');
		System.assertEquals(vendorContactId, placement2DossierItem.Assigned_to__c, 'Assigned to should be vendor contact');

		Dossier_item__c professionalDossierItem = resultByDossierId.get(professionalDossier.Id);
		System.assertEquals(professionalDossierItemDefinition.Id, professionalDossierItem.Dossier_item_definition__c);
		System.assertEquals(professionalDossier.Id, professionalDossierItem.Dossier__c, 'Dossier should match professional dossier');
		System.assertEquals(professionalId, professionalDossierItem.Assigned_to__c, 'Assigned to should be professional');

		Dossier_item__c customerDossierItem = resultByDossierId.get(customerDossier.Id);
		System.assertEquals(null, customerDossierItem);
	}

	@isTest
	static void testNonApplicableDefinitions() {
		Account CWD = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Name = 'CWD'
		);

		Dossier__c dossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Account__c = CWD.Id
		);

		Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Customer'
		);

		Dossier_item_applicability__c applicability = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'Customer',
			Customer__c = CWD.Id,
			Dossier_item_definition__c = dossierItemDefinition.Id,
			Dossier_item_definition__r = dossierItemDefinition,
			Is_active__c = true
		);

		Account vendor = new Account(
			Id = fflib_IDGenerator.generate(Account.SObjectType),
			Vendor_type__c = 'Vendor'
		);

		Placement__c placement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = CWD.Id,
			Vendor__c = vendor.Id
		);

		System.Formula.recalculateFormulas(new List<SObject>{dossier});

		DossierSelector dossierSelector = new DossierSelectorImplMock(new List<Dossier__c>{dossier});
		DossierItemSelectorImplMock dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>());
		DossierItemApplicabilitySelector applicabilitySelector = new DossierItemApplicabilitySelectorImplMock(new List<Dossier_item_applicability__c>{applicability});
		FormulaEvaluator formulaEvaluator = new FormulaEvaluator(new SObjectSelectorImplMock(new List<SObject>{placement, CWD}));
		PlacementSelector placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{placement});
		DossierItemEligibilityService eligibilityService = new DossierItemEligibilityService(applicabilitySelector, placementSelector, formulaEvaluator, DossierItemEligibilityService.EVALUATION_MODE.CREATION);
		DossierItemCreationService dossierItemCreationService = new DossierItemCreationService(dossierSelector, dossierItemSelector, placementSelector, eligibilityService);

		dossierItemCreationService.createDossierItemsForPlacements(new Set<Id>{placement.Id});

		System.assertEquals(1, dossierItemSelector.dmlTracker.recordsInserted, 'Should not create any dossier items');
	
		
		Dossier_item__c nonApplicableDossierItem = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier_item_definition__c = dossierItemDefinition.Id,
			Dossier_item_applicability__c = applicability.Id,
			Most_recent__c = true,
			Dossier__c = dossier.Id
		);

		dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{nonApplicableDossierItem});
		dossierItemCreationService = new DossierItemCreationService(dossierSelector, dossierItemSelector, placementSelector, eligibilityService);

		Test.startTest();
		dossierItemCreationService.createDossierItemsForPlacements(new Set<Id>{placement.Id});
		Test.stopTest();

		System.assertEquals(0, dossierItemSelector.dmlTracker.recordsInserted, 'Should not create any dossier items');
	}

	@isTest
	static void testGetDossierItemDefinitionIdsByDossierIds() {
		Dossier__c dossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Name = 'Test Dossier',
			Account__c = fflib_IDGenerator.generate(Account.SObjectType)
		);

		Dossier__c dossier2 = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Name = 'Test Dossier 2',
			Account__c = fflib_IDGenerator.generate(Account.SObjectType)
		);

		System.Formula.recalculateFormulas(new List<SObject>{ dossier, dossier2 });

		Id dossierItemDefinitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		Id dossierItemDefinitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		
		Dossier_item__c dossierItem = new Dossier_item__c(
			Dossier__c = dossier.Id,
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = dossierItemDefinitionId1,
				Fulfills_requirements__c = 'Requirement 1;Requirement 2'
			), 
			Dossier_item_definition__c = dossierItemDefinitionId1, 
			Most_recent__c = true
		);

		Dossier_item__c dossierItem2 = new Dossier_item__c(
			Dossier__c = dossier2.Id,
			Dossier_item_definition__r = new Dossier_item_definition__c(
				Id = dossierItemDefinitionId2,
				Fulfills_requirements__c = 'Requirement 3;Requirement 4'
			),
			Dossier_item_definition__c = dossierItemDefinitionId2,
			Most_recent__c = true
		);

		DossierSelector dossierSelector = new DossierSelectorImplMock(new List<Dossier__c>{ dossier, dossier2 });
		DossierItemSelector dossierItemSelector = new DossierItemSelectorImplMock(new List<Dossier_item__c>{ dossierItem, dossierItem2 });

		Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>{
			dossier.Account__c => dossier,
			dossier2.Account__c => dossier2
		};

		DossierItemCreationService dossierItemCreationService = new DossierItemCreationService(dossierSelector, dossierItemSelector, new PlacementSelectorImplMock(), new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION));
		
		Test.startTest();
		Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper> result = dossierItemCreationService.getExistingDefinitionsByEntityIds(dossiersByEntityId);
		Test.stopTest();

		System.assertEquals(2, result.size());
		System.assertEquals(dossierItem.Dossier_item_definition__c, result.get(dossier.Account__c).definitionIds.iterator().next());
		System.assertEquals(dossierItem2.Dossier_item_definition__c, result.get(dossier2.Account__c).definitionIds.iterator().next());
	}

	@isTest
	static void testGetDossiersByRelatedEntityIds() {
		Account account = new Account(Id = fflib_IDGenerator.generate(Account.SObjectType), Name = 'Test Account');

		Dossier__c dossier = new Dossier__c(
			Name = 'Test Dossier',
			Account__c = account.Id
		);

		System.Formula.recalculateFormulas(new List<SObject>{ dossier });

		DossierSelector dossierSelector = new DossierSelectorImplMock(new List<Dossier__c>{ dossier });

		DossierItemCreationService dossierItemCreationService = new DossierItemCreationService(dossierSelector, new DossierItemSelectorImplMock(), new PlacementSelectorImplMock(), new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION));
		
		Test.startTest();
		Map<Id, Dossier__c> dossiersByEntityId = dossierItemCreationService.getDossiersByRelatedEntityIds(new Set<Id>{ account.Id });
		Test.stopTest();

		System.assertEquals(1, dossiersByEntityId.size());
		System.assertEquals(dossier.Id, dossiersByEntityId.get(account.Id).Id);
	}

	@isTest
	static void testGetVendorByPlacementId() {
		Placement__c placement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Vendor__c = fflib_IDGenerator.generate(Account.SObjectType)
		);

		DossierItemCreationService dossierItemCreationService = new DossierItemCreationService(new DossierSelectorImplMock(), new DossierItemSelectorImplMock(), new PlacementSelectorImplMock(), new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION));

		Test.startTest();
		Map<Id, Id> vendorByPlacementId = dossierItemCreationService.getVendorByPlacementId(new List<Placement__c>{ placement });
		Test.stopTest();
		
		System.assertEquals(placement.Vendor__c, vendorByPlacementId.get(placement.Id));
	}

	@IsTest
	static void testGetExistingDefinitionsByEntityId() {
		// Create mock IDs for test data
		Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
		Id contactId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		
		// Create mock placement
		Placement__c placement = new Placement__c(
			Id = placementId,
			Customer__c = accountId,
			Vendor__c = vendorId,
			Professional__c = contactId
		);
		
		// Create mock dossiers
		Dossier__c accountDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Account__c = accountId
		);
		
		Dossier__c vendorDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Account__c = vendorId
		);

		Dossier__c professionalDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Professional__c = contactId
		);

		Dossier__c placementDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			NPlacement__c = placementId
		);
		
		System.Formula.recalculateFormulas(new List<SObject>{ accountDossier, vendorDossier, professionalDossier, placementDossier });
		
		// Create mock dossier item definitions
		Id def1Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		Id def2Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		
		// Create mock dossier items
		Dossier_item__c accountDossierItem = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier__c = accountDossier.Id,
			Dossier_item_definition__c = def1Id,
			Most_recent__c = true
		);
		
		Dossier_item__c vendorDossierItem1 = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier__c = vendorDossier.Id,
			Dossier_item_definition__c = def1Id,
			Most_recent__c = true
		);
		
		Dossier_item__c vendorDossierItem2 = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier__c = vendorDossier.Id,
			Dossier_item_definition__c = def2Id,
			Most_recent__c = true
		);
		
		// Create mock dossier selector
		DossierSelector dossierSelector = new DossierSelectorImplMock(
			new List<Dossier__c>{ accountDossier, vendorDossier, professionalDossier, placementDossier }
		);
		
		// Create mock dossier item selector
		DossierItemSelector dossierItemSelector = new DossierItemSelectorImplMock(
			new List<Dossier_item__c>{ accountDossierItem, vendorDossierItem1, vendorDossierItem2 }
		);
		
		// Create service with mock selectors
		DossierItemCreationService service = new DossierItemCreationService(
			dossierSelector, 
			dossierItemSelector, 
			new PlacementSelectorImplMock(),
			new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.CREATION)
		);
		
		// Create input map for the method
		Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>{
			accountId => accountDossier,
			vendorId => vendorDossier,
			contactId => professionalDossier,
			placementId => placementDossier
		};
		
		// Call the method
		Test.startTest();
		Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper> result = service.getExistingDefinitionsByEntityId(
			new List<Placement__c>{ placement }, 
			dossiersByEntityId
		);
		Test.stopTest();
		
		// Verify results
		System.assert(result != null, 'Result should not be null');
		
		// Should have entries for placement, customer, vendor, and professional
		System.assertEquals(4, result.size(), 'Should have 4 entity IDs in the result');
		
		// Account should have def1
		System.assert(result.containsKey(accountId), 'Result should contain account ID');
		DossierItemCreationService.ExistingDefinitionsWrapper accountDefs = result.get(accountId);
		System.assertEquals(1, accountDefs.definitionIds.size(), 'Account should have 1 definition');
		System.assert(accountDefs.definitionIds.contains(def1Id), 'Account should have def1');
		
		// Vendor should have def1 and def2
		System.assert(result.containsKey(vendorId), 'Result should contain vendor ID');
		DossierItemCreationService.ExistingDefinitionsWrapper vendorDefs = result.get(vendorId);
		System.assertEquals(2, vendorDefs.definitionIds.size(), 'Vendor should have 2 definitions');
		System.assert(vendorDefs.definitionIds.contains(def1Id), 'Vendor should have def1');
		System.assert(vendorDefs.definitionIds.contains(def2Id), 'Vendor should have def2');
		
		// Placement and contact should have empty sets
		System.assert(result.containsKey(placementId), 'Result should contain placement ID');
		DossierItemCreationService.ExistingDefinitionsWrapper placementDefs = result.get(placementId);
		System.assertEquals(0, placementDefs.definitionIds.size(), 'Placement should have no definitions');
		
		System.assert(result.containsKey(contactId), 'Result should contain contact ID');
		System.assertEquals(0, result.get(contactId).definitionIds.size(), 'Professional should have no definitions');
	}

	@isTest
	static void testSkipCreationWhenRequirementsAlreadyFulfilled() {
		// ARRANGE
		DossierItemCreationService service = new DossierItemCreationService();
		
		// Create test data
		Id customerId = fflib_IDGenerator.generate(Account.SObjectType);
		Id professionalId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id vendorContactId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

		Placement__c placement1 = new Placement__c(
			Id = placementId,
			Customer__c = customerId,
			Vendor__c = vendorId,
			Professional__c = professionalId,
			Vendor_contact__c = vendorContactId
		);
		
		// Create test dossiers
		Dossier__c customerDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Account__c = customerId
		);

		Dossier__c vendorDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Account__c = vendorId
		);

		Dossier__c professionalDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			Professional__c = professionalId
		);

		Dossier__c placementDossier = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), 
			NPlacement__c = placementId
		);

		System.Formula.recalculateFormulas(new List<SObject>{ 
			customerDossier, vendorDossier, professionalDossier, placementDossier });

		Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>{
			customerId => customerDossier,
			vendorId => vendorDossier,
			professionalId => professionalDossier,
			placementId => placementDossier
		};
		
		// Create test definitions and applicabilities
		Dossier_item_definition__c vendorDossierItemDefinition1 = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Vendor',
			Fulfills_requirements__c = 'KvK'
		);

		Dossier_item_definition__c vendorDossierItemDefinition2 = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Required_for_every__c = 'Vendor',
			Fulfills_requirements__c = 'KvK'
		);
		
		Dossier_item_applicability__c appliesToVendor1 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = vendorDossierItemDefinition1.Id,
			Dossier_item_definition__r = vendorDossierItemDefinition1,
			Is_active__c = true
		);
		
		Dossier_item_applicability__c appliesToVendor2 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
			Applies_to__c = 'All',
			Dossier_item_definition__c = vendorDossierItemDefinition2.Id,
			Dossier_item_definition__r = vendorDossierItemDefinition2,
			Is_active__c = true
		);
		
		// Setup applicable definitions by entity ID
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByPlacementId = new Map<Id, Set<Dossier_item_applicability__c>>{
			placementId => new Set<Dossier_item_applicability__c>{appliesToVendor1, appliesToVendor2}
		};
		
		// Setup existing definitions by entity ID (definition1 already exists for account)
		Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper> existingDefinitionsByEntityId = new Map<Id, DossierItemCreationService.ExistingDefinitionsWrapper>{
			vendorId => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{vendorDossierItemDefinition1.Id, vendorDossierItemDefinition2.Id}, new Set<String>{}),
			placementId => new DossierItemCreationService.ExistingDefinitionsWrapper(new Set<Id>{}, new Set<String>{})
		};
		
			
		Test.startTest();
		List<Dossier_item__c> result = service.getDossierItemsToCreateForPlacements(
			applicableDefinitionsByPlacementId,
			existingDefinitionsByEntityId,
			dossiersByEntityId,
			new Map<Id, Placement__c>(new List<Placement__c>{placement1})
		);
		Test.stopTest();

		System.assertEquals(0, result.size(), 'Should not create any dossier items when requirements are already fulfilled');
	}
}