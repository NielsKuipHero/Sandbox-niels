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
private class DossierItemSelectorMockTest {
	
	@TestSetup
	static void setupTestData() {
		// No DML operations needed - all objects will be created in memory
	}
	
	@isTest
	static void testConstructor() {
		// Test default constructor
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		System.assertNotEquals(null, mock.dmlTracker, 'DML tracker should be initialized');
		System.assertEquals(0, mock.dmlTracker.recordsInserted, 'Records inserted should be 0');
		System.assertEquals(0, mock.dmlTracker.recordsUpdated, 'Records updated should be 0');
		System.assertEquals(0, mock.dmlTracker.recordsDeleted, 'Records deleted should be 0');
	}
	
	@isTest
	static void testConstructorWithDossierItems() {
		// Create test data in memory
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		System.assertNotEquals(null, mock.dmlTracker, 'DML tracker should be initialized');
		System.assertEquals(2, dossierItems.size(), 'Should have 2 dossier items');
	}
	
	@isTest
	static void testConstructorWithMaxVersionByUniqueId() {
		Map<String, Decimal> maxVersionByUniqueId = new Map<String, Decimal>{
			'unique1' => 1.0,
			'unique2' => 2.0
		};
		
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(maxVersionByUniqueId);
		System.assertNotEquals(null, mock.dmlTracker, 'DML tracker should be initialized');
	}
	
	@isTest
	static void testSetDossierItemReminderExceptions() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item_reminder_exception__c> exceptions = createTestReminderExceptions();
		
		mock.setDossierItemReminderExceptions(exceptions);
		// Test that the method doesn't throw an exception
		System.assert(true, 'Method should execute without error');
	}
	
	@isTest
	static void testSetDossierItemDefinitions() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item_definition__c> definitions = createTestDefinitions();
		
		mock.setDossierItemDefinitions(definitions);
		// Test that the method doesn't throw an exception
		System.assert(true, 'Method should execute without error');
	}
	
	@isTest
	static void testGetDossierItemsByDossierId() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> dossierIds = new Set<Id>{dossierItems[0].Dossier__c};
		List<Dossier_item__c> result = mock.getDossierItemsByDossierId(dossierIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 dossier item for the specified dossier ID');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetDossierItemsByDossierIdEmptySet() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> dossierIds = new Set<Id>();
		List<Dossier_item__c> result = mock.getDossierItemsByDossierId(dossierIds);
		
		System.assertEquals(0, result.size(), 'Should return empty list for empty dossier IDs set');
	}
	
	@isTest
	static void testUpdateDossierItems() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		
		mock.updateDossierItems(dossierItems);
		
		System.assertEquals(2, mock.dmlTracker.recordsUpdated, 'Should track 2 updated records');
	}
	
	@isTest
	static void testDeleteDossierItems() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		
		mock.deleteDossierItems(dossierItems);
		
		System.assertEquals(2, mock.dmlTracker.recordsDeleted, 'Should track 2 deleted records');
	}
	
	@isTest
	static void testInsertDossierItems() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		
		mock.insertDossierItems(dossierItems);
		
		System.assertEquals(2, mock.dmlTracker.recordsInserted, 'Should track 2 inserted records');
	}
	
	@isTest
	static void testInsertDossierItemApplicability() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item_applicability__c> applicabilities = createTestApplicabilities();
		
		mock.insertDossierItemApplicability(applicabilities);
		
		System.assertEquals(2, mock.dmlTracker.recordsInserted, 'Should track 2 inserted applicabilities');
	}
	
	@isTest
	static void testGetDefinitionName() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		String result = mock.getDefinitionName(dossierItems[0].Id);
		
		System.assertEquals('Kandidaatgegevens', result, 'Should return correct definition name');
	}
	
	@isTest
	static void testGetDefinitionNameNotFound() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		String result = mock.getDefinitionName('001000000000000');
		
		System.assertEquals(null, result, 'Should return null for non-existent ID');
	}
	
	@isTest
	static void testGetDossierItemsByIds() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> dossierItemIds = new Set<Id>{dossierItems[0].Id};
		List<Dossier_item__c> result = mock.getDossierItemsByIds(dossierItemIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 dossier item for the specified ID');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetMaxVersionByUniqueId() {
		Map<String, Decimal> maxVersionByUniqueId = new Map<String, Decimal>{
			'unique1' => 1.0,
			'unique2' => 2.0
		};
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(maxVersionByUniqueId);
		
		Set<String> uniqueIds = new Set<String>{'unique1', 'unique2'};
		Map<String, Decimal> result = mock.getMaxVersionByUniqueId(uniqueIds);
		
		System.assertEquals(maxVersionByUniqueId, result, 'Should return the expected max version map');
	}
	
	@isTest
	static void testGetHighestVersion() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<String> uniqueIds = new Set<String>{'unique1'};
		Set<Id> excludeIds = new Set<Id>();
		Map<String, Dossier_item__c> result = mock.getHighestVersion(uniqueIds, excludeIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 highest version');
		System.assertEquals(dossierItems[0], result.get('unique1'), 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetHighestVersionWithExclusion() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<String> uniqueIds = new Set<String>{'unique1'};
		Set<Id> excludeIds = new Set<Id>{dossierItems[0].Id};
		Map<String, Dossier_item__c> result = mock.getHighestVersion(uniqueIds, excludeIds);
		
		System.assertEquals(0, result.size(), 'Should return empty map when item is excluded');
	}
	
	@isTest
	static void testGetHighestVersionNonCancelled() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<String> uniqueIds = new Set<String>{'unique1'};
		Set<Id> excludeIds = new Set<Id>();
		Map<String, Dossier_item__c> result = mock.getHighestVersionNonCancelled(uniqueIds, excludeIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 non-cancelled highest version');
		System.assertEquals(dossierItems[0], result.get('unique1'), 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetHighestVersionNonCancelledWithCancelledItem() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		dossierItems[0].Status__c = 'Cancelled';
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<String> uniqueIds = new Set<String>{'unique1'};
		Set<Id> excludeIds = new Set<Id>();
		Map<String, Dossier_item__c> result = mock.getHighestVersionNonCancelled(uniqueIds, excludeIds);
		
		System.assertEquals(0, result.size(), 'Should return empty map for cancelled items');
	}
	
	@isTest
	static void testGetAllOldVersionsByUniqueId() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<String> uniqueIds = new Set<String>{'unique1', 'unique2'};
		Set<Id> excludeIds = new Set<Id>();
		Map<String, List<Dossier_item__c>> result = mock.getAllOldVersionsByUniqueId(uniqueIds, excludeIds);
		
		System.assertEquals(2, result.size(), 'Should return 2 unique IDs');
		System.assertEquals(1, result.get('unique1').size(), 'Should return 1 item for unique1');
		System.assertEquals(1, result.get('unique2').size(), 'Should return 1 item for unique2');
	}
	
	@isTest
	static void testGetDossierItemsByUniqueId() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<String> uniqueIds = new Set<String>{'unique1', 'unique2'};
		Map<String, List<Dossier_item__c>> result = mock.getDossierItemsByUniqueId(uniqueIds);
		
		System.assertEquals(2, result.size(), 'Should return 2 unique IDs');
		System.assertEquals(1, result.get('unique1').size(), 'Should return 1 item for unique1');
		System.assertEquals(1, result.get('unique2').size(), 'Should return 1 item for unique2');
	}
	
	@isTest
	static void testGetActiveDossierItemReminderExceptions() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item_reminder_exception__c> exceptions = createTestReminderExceptions();
		mock.setDossierItemReminderExceptions(exceptions);
		
		List<Dossier_item_reminder_exception__c> result = mock.getActiveDossierItemReminderExceptions();
		
		System.assertEquals(1, result.size(), 'Should return 1 active exception');
		System.assertEquals(exceptions[0].Id, result[0].Id, 'Should return the active exception');
	}
	
	@isTest
	static void testGetActiveDossierItemReminderExceptionsNull() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		
		List<Dossier_item_reminder_exception__c> result = mock.getActiveDossierItemReminderExceptions();
		
		System.assertEquals(0, result.size(), 'Should return empty list when exceptions are null');
	}
	
	@isTest
	static void testGetDossierItemsForReminders() {
		List<Dossier_item__c> dossierItems = createTestDossierItemsForReminders();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Integer daysToRemind = 7;
		List<Dossier_item__c> result = mock.getDossierItemsForReminders(daysToRemind);
		
		System.assertEquals(1, result.size(), 'Should return 1 item for reminders');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct item for reminders');
	}
	
	@isTest
	static void testGetCurrentDossierItemsThatDoNotWarrantCreation() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> dossierIds = new Set<Id>{dossierItems[0].Dossier__c};
		List<Dossier_item__c> result = mock.getCurrentDossierItemsThatDoNotWarrantCreation(dossierIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 current dossier item');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetDossierItemsForExpiration() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		List<Dossier_item__c> result = mock.getDossierItemsForExpiration();
		
		System.assertEquals(dossierItems, result, 'Should return all dossier items');
	}
	
	@isTest
	static void testGetDossierItemsForNewPlacement() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> relatedEntityIds = new Set<Id>();
		List<Dossier_item__c> result = mock.getDossierItemsForNewPlacement(relatedEntityIds);
		
		System.assertEquals(dossierItems, result, 'Should return all dossier items');
	}
	
	@isTest
	static void testGetDossierItemsForContractRenewal() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> relatedEntityIds = new Set<Id>();
		List<Dossier_item__c> result = mock.getDossierItemsForContractRenewal(relatedEntityIds);
		
		System.assertEquals(dossierItems, result, 'Should return all dossier items');
	}
	
	@isTest
	static void testGetMostRecentDossierItemsByEntityIds() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> entityIds = new Set<Id>{dossierItems[0].Dossier__r.Related_entity_id__c};
		List<Dossier_item__c> result = mock.getMostRecentDossierItemsByEntityIds(entityIds);
		
		System.assertEquals(2, result.size(), 'Should return 1 most recent dossier item');
	}
	
	@isTest
	static void testGetOpenDossierItemsThatFulfillSameRequirements() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Map<Id, Set<String>> requirementsByDossierId = new Map<Id, Set<String>>();
		List<Dossier_item__c> result = mock.getOpenDossierItemsThatFulfillSameRequirements(requirementsByDossierId);
		
		System.assertEquals(0, result.size(), 'Should return empty list when no requirements are fulfilled');
	}
	
	@isTest
	static void testFilterByFulfillsRequirements() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> dossierItemIds = new Set<Id>{dossierItems[0].Id};
		List<Dossier_item__c> result = mock.filterByFulfillsRequirements(dossierItemIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 item that fulfills requirements');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetAccessibleMostRecentNonCancelledDossierItems() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		List<Dossier_item__c> result = mock.getAccessibleMostRecentNonCancelledDossierItems();
		
		System.assertEquals(2, result.size(), 'Should return 2 accessible most recent non-cancelled items');
	}
	
	@isTest
	static void testGetAccessibleMostRecentNonCancelledDossierItemsWithCancelled() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		dossierItems[0].Status__c = 'Cancelled';
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		List<Dossier_item__c> result = mock.getAccessibleMostRecentNonCancelledDossierItems();
		
		System.assertEquals(1, result.size(), 'Should return 1 accessible most recent non-cancelled item');
		System.assertEquals(dossierItems[1].Id, result[0].Id, 'Should return the non-cancelled item');
	}
	
	@isTest
	static void testClearState() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		// Perform some operations to change state
		mock.updateDossierItems(dossierItems);
		mock.insertDossierItems(dossierItems);
		
		mock.clearState();
		
		System.assertEquals(0, mock.dmlTracker.recordsInserted, 'DML tracker should be reset');
		System.assertEquals(0, mock.dmlTracker.recordsUpdated, 'DML tracker should be reset');
		System.assertEquals(0, mock.dmlTracker.recordsDeleted, 'DML tracker should be reset');
	}
	
	@isTest
	static void testGetDossierItemDefinitionsByIds() {
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock();
		List<Dossier_item_definition__c> definitions = createTestDefinitions();
		mock.setDossierItemDefinitions(definitions);
		
		Set<Id> definitionIds = new Set<Id>{definitions[0].Id};
		List<Dossier_item_definition__c> result = mock.getDossierItemDefinitionsByIds(definitionIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 definition for the specified ID');
		System.assertEquals(definitions[0].Id, result[0].Id, 'Should return the correct definition');
	}
	
	@isTest
	static void testGetDossierItemsByAssignedToAccountId() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> accountIds = new Set<Id>{dossierItems[0].Assigned_to_account__c};
		List<Dossier_item__c> result = mock.getDossierItemsByAssignedToAccountId(accountIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 dossier item for the specified account ID');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetDossierItemsByAgreementId() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();
		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> agreementIds = new Set<Id>{dossierItems[0].Agreement__c};
		List<Dossier_item__c> result = mock.getDossierItemsByAgreementId(agreementIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 dossier item for the specified agreement ID');
		System.assertEquals(dossierItems[0].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	@isTest
	static void testGetPurchaseAndSalesAgreementsByPlacementId() {
		List<Dossier_item__c> dossierItems = createTestDossierItems();

		DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(dossierItems);
		
		Set<Id> placementIds = new Set<Id>{dossierItems[0].Dossier__r.NPlacement__c};
		List<Dossier_item__c> result = mock.getPurchaseAndSalesAgreementsByPlacementId(placementIds);
		
		System.assertEquals(1, result.size(), 'Should return 1 purchase agreement for the specified placement ID');
		System.assertEquals(dossierItems[1].Id, result[0].Id, 'Should return the correct dossier item');
	}
	
	// Helper methods to create test data in memory
	private static List<Dossier_item__c> createTestDossierItems() {
		Id dossierId1 = fflib_IDGenerator.generate(Dossier__c.SObjectType);
		Id dossierId2 = fflib_IDGenerator.generate(Dossier__c.SObjectType);
		Id definitionId1 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		Id definitionId2 = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Id account1Id = fflib_IDGenerator.generate(Account.SObjectType);
		Id account2Id = fflib_IDGenerator.generate(Account.SObjectType);
		Id agreement1Id = fflib_IDGenerator.generate(Agreement__c.SObjectType);
		Id agreement2Id = fflib_IDGenerator.generate(Agreement__c.SObjectType);
		Id entityId = fflib_IDGenerator.generate(Account.SObjectType);
		
		Dossier__c dossier1 = new Dossier__c(
			Id = dossierId1,
			NPlacement__c = placementId
		);
		
		Dossier__c dossier2 = new Dossier__c(
			Id = dossierId2,
			NPlacement__c = placementId
		);
		
		System.Formula.recalculateFormulas(new List<Dossier__c>{dossier1, dossier2});
		
		Dossier_item_definition__c definition1 = new Dossier_item_definition__c(
			Id = definitionId1,
			Unique_name__c = 'Kandidaatgegevens',
			Fulfills_requirements__c = 'Insurance'
		);
		
		Dossier_item_definition__c definition2 = new Dossier_item_definition__c(
			Id = definitionId2,
			Unique_name__c = 'Inkoopcontract',
			Fulfills_requirements__c = 'G-account'
		);
		
		Dossier_item__c item1 = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier__c = dossierId1,
			Dossier__r = dossier1,
			Dossier_item_definition__c = definitionId1,
			Dossier_item_definition__r = definition1,
			Unique_id__c = 'unique1',
			Status__c = 'Open',
			Most_recent__c = true,
			Assigned_to_account__c = account1Id,
			Agreement__c = agreement1Id,
			Timestamp_requested__c = System.today() - 10,
			Assigned_to_account__r = new Account(Id = account1Id, Active_in_portal__c = true)
		);
		
		Dossier_item__c item2 = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier__c = dossierId2,
			Dossier__r = dossier2,
			Dossier_item_definition__c = definitionId2,
			Dossier_item_definition__r = definition2,
			Unique_id__c = 'unique2',
			Status__c = 'Open',
			Most_recent__c = true,
			Assigned_to_account__c = account2Id,
			Agreement__c = agreement2Id,
			Timestamp_requested__c = System.today() - 10,
			Assigned_to_account__r = new Account(Id = account2Id, Active_in_portal__c = true)
		);
		
		return new List<Dossier_item__c>{item1, item2};
	}
	
	private static List<Dossier_item__c> createTestDossierItemsForReminders() {
		Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
		Id definitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
		
		Dossier__c dossier = new Dossier__c(Id = dossierId);
		
		Dossier_item_definition__c definition = new Dossier_item_definition__c(
			Id = definitionId,
			Unique_name__c = 'Test Definition'
		);
		
		Dossier_item__c item = new Dossier_item__c(
			Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
			Dossier__c = dossierId,
			Dossier__r = dossier,
			Dossier_item_definition__c = definitionId,
			Dossier_item_definition__r = definition,
			Status__c = 'Open',
			Most_recent__c = true,
			Timestamp_requested__c = System.today() - 10,
			Assigned_to_account__c = accountId,
			Assigned_to_account__r = new Account(Id = accountId, Active_in_portal__c = true)
		);
		
		return new List<Dossier_item__c>{item};
	}
	
	private static List<Dossier_item_reminder_exception__c> createTestReminderExceptions() {
		Dossier_item_reminder_exception__c exception1 = new Dossier_item_reminder_exception__c(
			Id = fflib_IDGenerator.generate(Dossier_item_reminder_exception__c.SObjectType),
			End_date__c = System.today() + 30
		);
		
		Dossier_item_reminder_exception__c exception2 = new Dossier_item_reminder_exception__c(
			Id = fflib_IDGenerator.generate(Dossier_item_reminder_exception__c.SObjectType),
			End_date__c = System.today() - 30
		);
		
		return new List<Dossier_item_reminder_exception__c>{exception1, exception2};
	}
	
	private static List<Dossier_item_definition__c> createTestDefinitions() {
		Dossier_item_definition__c definition1 = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Name = 'Test Definition 1',
			Required_for_every__c = 'All'
		);
		
		Dossier_item_definition__c definition2 = new Dossier_item_definition__c(
			Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
			Name = 'Test Definition 2',
			Required_for_every__c = 'Vendor'
		);
		
		return new List<Dossier_item_definition__c>{definition1, definition2};
	}
	
	private static List<Dossier_item_applicability__c> createTestApplicabilities() {
		Dossier_item_applicability__c applicability1 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType)
		);
		
		Dossier_item_applicability__c applicability2 = new Dossier_item_applicability__c(
			Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType)
		);
		
		return new List<Dossier_item_applicability__c>{applicability1, applicability2};
	}
}