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
private class DossierTriggerTest {
	@isTest
	static void testRecalculateInsuranceRequirements() {
		Account vendor = new Account(Name = 'Test Account');
		insert vendor;

		Placement__c placement1 = new Placement__c(
			Vendor__c = vendor.Id,
			Start_date__c = Date.today().addDays(-1),
			Expected_end_date__c = Date.today().addDays(1),
			Prof_liability_insurance_required__c = 'Yes (adequate)',
			Business_liability_insurance_required__c = 'Yes (adequate)',
			Prof_liability_min_incident_coverage__c = 10,
			Prof_liability_min_yearly_coverage__c = 100,
			Business_liability_min_incident_coverage__c = 10,
			Business_liability_min_yearly_coverage__c = 100,
			Status__c = 'Active'
		);

		Placement__c placement2 = new Placement__c(
			Vendor__c = vendor.Id,
			Start_date__c = Date.today().addDays(-1),
			Expected_end_date__c = Date.today().addDays(1),
			Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
			Business_liability_insurance_required__c = 'Yes (minimum coverage)',
			Prof_liability_min_incident_coverage__c = 25,
			Prof_liability_min_yearly_coverage__c = 50,
			Business_liability_min_incident_coverage__c = 25,
			Business_liability_min_yearly_coverage__c = 50,
			Status__c = 'Active'
		);

		insert new List<Placement__c>{ placement1, placement2 };

		Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];
		
		dossier.Recalculate_insurance_requirements__c = true;

		Test.startTest();
		update dossier;
		Test.stopTest();

		Dossier__c updatedDossier = [
			SELECT Id, Recalculate_insurance_requirements__c,
			Business_liability_insurance_required__c, Business_liability_min_incident_coverage__c,
			Business_liability_min_yearly_coverage__c,
			Prof_liability_insurance_required__c, Prof_liability_min_incident_coverage__c,
			Prof_liability_min_yearly_coverage__c
			FROM Dossier__c
			WHERE Id = :dossier.Id
		];

		System.debug(updatedDossier);

		System.assertEquals(false, updatedDossier.Recalculate_insurance_requirements__c);
		System.assertEquals('Yes (minimum coverage)', updatedDossier.Prof_liability_insurance_required__c);
		System.assertEquals('Yes (minimum coverage)', updatedDossier.Business_liability_insurance_required__c);
		System.assertEquals(25, updatedDossier.Prof_liability_min_incident_coverage__c);
		System.assertEquals(100, updatedDossier.Prof_liability_min_yearly_coverage__c);
		System.assertEquals(25, updatedDossier.Business_liability_min_incident_coverage__c);
		System.assertEquals(100, updatedDossier.Business_liability_min_yearly_coverage__c);
	}

	@isTest
	static void testRecalculateInsuranceRequirementsNoActivePlacements() {
		Account vendor = new Account(Name = 'Test Account');
		insert vendor;

		Placement__c placement1 = new Placement__c(
			Vendor__c = vendor.Id,
			Start_date__c = Date.today().addDays(-1),
			Expected_end_date__c = Date.today().addDays(1),
			Prof_liability_insurance_required__c = 'Yes (adequate)',
			Business_liability_insurance_required__c = 'Yes (adequate)',
			Prof_liability_min_incident_coverage__c = 10,
			Prof_liability_min_yearly_coverage__c = 100,
			Business_liability_min_incident_coverage__c = 10,
			Business_liability_min_yearly_coverage__c = 100,
			Status__c = 'Cancelled'
		);

		Placement__c placement2 = new Placement__c(
			Vendor__c = vendor.Id,
			Start_date__c = Date.today().addDays(-1),
			Expected_end_date__c = Date.today().addDays(1),
			Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
			Business_liability_insurance_required__c = 'Yes (minimum coverage)',
			Prof_liability_min_incident_coverage__c = 25,
			Prof_liability_min_yearly_coverage__c = 50,
			Business_liability_min_incident_coverage__c = 25,
			Business_liability_min_yearly_coverage__c = 50,
			Status__c = 'Cancelled'
		);

		insert new List<Placement__c>{ placement1, placement2 };

		Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];
		dossier.Business_liability_insurance_required__c = 'Yes (adequate)';
		dossier.Prof_liability_insurance_required__c = 'Yes (adequate)';
		dossier.Business_liability_min_incident_coverage__c = 10;
		dossier.Prof_liability_min_incident_coverage__c = 10;
		dossier.Business_liability_min_yearly_coverage__c = 100;
		dossier.Prof_liability_min_yearly_coverage__c = 100;
		
		dossier.Recalculate_insurance_requirements__c = true;

		Test.startTest();
		update dossier;
		Test.stopTest();

		Dossier__c updatedDossier = [
			SELECT Id, Recalculate_insurance_requirements__c,
			Business_liability_insurance_required__c, Business_liability_min_incident_coverage__c,
			Business_liability_min_yearly_coverage__c,
			Prof_liability_insurance_required__c, Prof_liability_min_incident_coverage__c,
			Prof_liability_min_yearly_coverage__c
			FROM Dossier__c
			WHERE Id = :dossier.Id
		];

		System.debug(updatedDossier);

		System.assertEquals(false, updatedDossier.Recalculate_insurance_requirements__c);
		System.assertEquals('No', updatedDossier.Prof_liability_insurance_required__c);
		System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c);
		System.assertEquals(0, updatedDossier.Prof_liability_min_incident_coverage__c);
		System.assertEquals(0, updatedDossier.Prof_liability_min_yearly_coverage__c);
		System.assertEquals(0, updatedDossier.Business_liability_min_incident_coverage__c);
		System.assertEquals(0, updatedDossier.Business_liability_min_yearly_coverage__c);
	}

	@isTest
	static void testDeleteDossierItems() {
		Account vendor = new Account(Name = 'Test Account');
		insert vendor;

		Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];
		Dossier_item_definition__c dossierItemDefinition1 = new Dossier_item_definition__c(
			Name = 'Test Dossier Item Definition 1'
		);

		Dossier_item_definition__c dossierItemDefinition2 = new Dossier_item_definition__c(
			Name = 'Test Dossier Item Definition 2'
		);
		
		insert new List<Dossier_item_definition__c>{ dossierItemDefinition1, dossierItemDefinition2 };

		Dossier_item__c dossierItem = new Dossier_item__c(
			Dossier__c = dossier.Id,
			Dossier_item_definition__c = dossierItemDefinition1.Id,
			Name = 'Test Dossier Item'
		);

		Dossier_item__c dossierItem2 = new Dossier_item__c(
			Dossier__c = dossier.Id,
			Dossier_item_definition__c = dossierItemDefinition2.Id,
			Name = 'Test Dossier Item 2'
		);

		insert new List<Dossier_item__c>{ dossierItem, dossierItem2 };
		
		Test.startTest();
		delete dossier;
		Test.stopTest();

		List<Dossier_item__c> dossierItems = [SELECT Id FROM Dossier_item__c WHERE Dossier__c = :dossier.Id];
		System.assertEquals(0, dossierItems.size());
	}
}