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
private class DossierItemServiceUtilsTest {

    @isTest
	static void testGetAssigneeType() {
		Id contactId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		
		Test.startTest();
		String contactType = DossierItemServiceUtils.getAssigneeType(contactId);
		String accountType = DossierItemServiceUtils.getAssigneeType(accountId);
		String placementType = DossierItemServiceUtils.getAssigneeType(placementId);
		Test.stopTest();
		
		System.assertEquals('Contact', contactType, 'Expected Contact type for Contact ID');
		System.assertEquals('Account', accountType, 'Expected Account type for Account ID');
		System.assertEquals(null, placementType, 'Expected null for Placement ID');
	}

    @isTest
	static void testGetAssigneeId() {
		Id contactId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
		
		Map<Id, Id> vendorByPlacementId = new Map<Id, Id>{
			placementId => vendorId
		};
		
		Test.startTest();
		Id contactAssigneeId = DossierItemServiceUtils.getAssigneeId(contactId, vendorByPlacementId);
		Id accountAssigneeId = DossierItemServiceUtils.getAssigneeId(accountId, vendorByPlacementId);
		Id placementAssigneeId = DossierItemServiceUtils.getAssigneeId(placementId, vendorByPlacementId);
		Test.stopTest();
		
		System.assertEquals(contactId, contactAssigneeId, 'Expected Contact ID to be returned as is');
		System.assertEquals(accountId, accountAssigneeId, 'Expected Account ID to be returned as is');
		System.assertEquals(vendorId, placementAssigneeId, 'Expected Vendor ID for Placement ID');
	}

    @isTest
	static void testAssignDossierItem() {
		// Setup test data
		Id contactId = fflib_IDGenerator.generate(Contact.SObjectType);
		Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
		Id dossierItemDefinitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
		Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
		Id dossierItemApplicabilityId = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType);
		
		// Create dossier item
		Dossier_item__c dossierItem = new Dossier_item__c(
			Dossier_item_definition__c = dossierItemDefinitionId,
			Dossier_item_applicability__c = dossierItemApplicabilityId,
			Dossier__c = dossierId
		);
		
		// Create vendor by placement map
		Map<Id, Id> vendorByPlacementId = new Map<Id, Id>{
			placementId => vendorId
		};
		
		Test.startTest();
		
		// Test with Contact entity
		Dossier_item__c contactDossierItem = dossierItem.clone(true, true, true, true);
		DossierItemServiceUtils.assignDossierItem(contactDossierItem, contactId, vendorByPlacementId);
		System.assertEquals(contactId, contactDossierItem.Assigned_to__c, 'Contact should be assigned to Assigned_to__c field');
		System.assertEquals(null, contactDossierItem.Assigned_to_account__c, 'Assigned_to_account__c should be null for Contact');
		
		// Test with Account entity
		Dossier_item__c accountDossierItem = dossierItem.clone(true, true, true, true);
		DossierItemServiceUtils.assignDossierItem(accountDossierItem, accountId, vendorByPlacementId);
		System.assertEquals(accountId, accountDossierItem.Assigned_to_account__c, 'Account should be assigned to Assigned_to_account__c field');
		System.assertEquals(null, accountDossierItem.Assigned_to__c, 'Assigned_to__c should be null for Account');
		
		// Test with Placement entity (should assign to vendor)
		Dossier_item__c placementDossierItem = dossierItem.clone(true, true, true, true);
		DossierItemServiceUtils.assignDossierItem(placementDossierItem, placementId, vendorByPlacementId);
		System.assertEquals(vendorId, placementDossierItem.Assigned_to_account__c, 'Vendor should be assigned to Assigned_to_account__c field for Placement');
		System.assertEquals(null, placementDossierItem.Assigned_to__c, 'Assigned_to__c should be null for Placement');
		
		// Test with null entity ID
		Dossier_item__c nullEntityDossierItem = dossierItem.clone(true, true, true, true);
		DossierItemServiceUtils.assignDossierItem(nullEntityDossierItem, null, vendorByPlacementId);
		System.assertEquals(null, nullEntityDossierItem.Assigned_to__c, 'Assigned_to__c should be null for null entity ID');
		System.assertEquals(null, nullEntityDossierItem.Assigned_to_account__c, 'Assigned_to_account__c should be null for null entity ID');
		
		Test.stopTest();
	}

    @isTest
	static void testGetVendorByPlacementId() {
		Placement__c placement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Vendor__c = fflib_IDGenerator.generate(Account.SObjectType)
		);

		Test.startTest();
		Map<Id, Id> vendorByPlacementId = DossierItemServiceUtils.getVendorByPlacementId(new List<Placement__c>{ placement });
		Test.stopTest();
		
		System.assertEquals(placement.Vendor__c, vendorByPlacementId.get(placement.Id));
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
        
		Test.startTest();
		Map<Id, Dossier__c> dossiersByEntityId = DossierItemServiceUtils.getDossiersByRelatedEntityIds(new Set<Id>{ account.Id }, dossierSelector);
		Test.stopTest();

		System.assertEquals(1, dossiersByEntityId.size());
		System.assertEquals(dossier.Id, dossiersByEntityId.get(account.Id).Id);
	}
}