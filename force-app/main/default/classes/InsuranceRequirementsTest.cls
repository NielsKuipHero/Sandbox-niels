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
private class InsuranceRequirementsTest {
	@isTest
	static void testGetCurrentValuesByVendorId() {
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

		Dossier__c dossier = new Dossier__c(
			Account__c = vendorId,
			Prof_liability_insurance_required__c = 'Yes (adequate)',
			Business_liability_insurance_required__c = 'Yes (minimum coverage)',
			Business_liability_min_incident_coverage__c = 1,
			Prof_liability_min_incident_coverage__c = 2,
			Prof_liability_min_yearly_coverage__c = 3
		);

		InsuranceRequirementsService service = new InsuranceRequirementsService();
		Map<Id, InsuranceRequirementsService.InsuranceRequirementsResult> result = service.getCurrentValuesByVendorId(new Map<Id, Dossier__c>{vendorId => dossier});

		System.assertEquals('Yes (adequate)', result.get(vendorId).professionalRequirement);
		System.assertEquals('Yes (minimum coverage)', result.get(vendorId).businessRequirement);
		System.assertEquals(1, result.get(vendorId).businessIncidentCoverage);
		System.assertEquals(0, result.get(vendorId).businessYearlyCoverage);
		System.assertEquals(2, result.get(vendorId).professionalIncidentCoverage);
		System.assertEquals(3, result.get(vendorId).professionalYearlyCoverage);
	}

	@isTest
	static void testCreateDossierUpdate() {
		Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);

		InsuranceRequirementsService.InsuranceRequirementsResult result = new InsuranceRequirementsService.InsuranceRequirementsResult(
			'Yes (adequate)',
			'Yes (minimum coverage)',
			1,
			0,
			2,
			3,
			false
		);

		InsuranceRequirementsService service = new InsuranceRequirementsService();
		Dossier__c dossier = service.createDossierUpdate(dossierId, result);

		System.assertEquals(dossierId, dossier.Id);
		System.assertEquals('Yes (adequate)', dossier.Prof_liability_insurance_required__c);
		System.assertEquals('Yes (minimum coverage)', dossier.Business_liability_insurance_required__c);
		System.assertEquals(1, dossier.Business_liability_min_incident_coverage__c);
		System.assertEquals(0, dossier.Business_liability_min_yearly_coverage__c);
		System.assertEquals(2, dossier.Prof_liability_min_incident_coverage__c);
		System.assertEquals(3, dossier.Prof_liability_min_yearly_coverage__c);
	}

	@isTest
	private static void testFromAccount() {
		Account vendor = new Account(
			Prof_liability_insurance_required__c = 'Yes (adequate)',
			Business_liability_insurance_required__c = 'Yes (minimum coverage)',
			Business_liability_min_incident_coverage__c = 1,
			Prof_liability_min_incident_coverage__c = 2,
			Prof_liability_min_yearly_coverage__c = 3
		);

		InsuranceRequirementsService.InsuranceRequirementsResult result = InsuranceRequirementsService.fromAccount(vendor);

		System.assertEquals('Yes (adequate)', result.professionalRequirement);
		System.assertEquals('Yes (minimum coverage)', result.businessRequirement);
		System.assertEquals(1, result.businessIncidentCoverage);
		System.assertEquals(0, result.businessYearlyCoverage);
		System.assertEquals(2, result.professionalIncidentCoverage);
		System.assertEquals(3, result.professionalYearlyCoverage);
	}

	@isTest
	private static void testGetDossiersWithCalculatedRequirements() {
		// Create test data
		Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);

		Dossier__c dossier1 = new Dossier__c(
			Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
			Account__c = vendorId,
			Prof_liability_insurance_required__c = 'Yes (adequate)',
			Business_liability_insurance_required__c = 'Yes (adequate)',
			Prof_liability_min_incident_coverage__c = 10,
			Business_liability_min_incident_coverage__c = 12,
			Prof_liability_min_yearly_coverage__c = 14,
			Business_liability_min_yearly_coverage__c = 16
		);

		Map<Id, Dossier__c> dossiersByVendorId = new Map<Id, Dossier__c>{
			vendorId => dossier1
		};

		Map<Id, Map<String, Object>> maxPlacementRequirementsByVendorId = new Map<Id, Map<String, Object>>{
			vendorId => new Map<String, Object>{
				'highestProfessionalInsuranceReq' => 'Yes (adequate)',
				'highestBusinessInsuranceReq' => 'Yes (adequate)',
				'maxBusIncident' => 32,
				'maxBusYearly' => 34,
				'maxProfIncident' => 36,
				'maxProfYearly' => 38,
				'numericMaxBusinessInsuranceReq' => InsuranceRequirementsService.REQUIREMENT_ORDER.get('Yes (adequate)'),
				'numericMaxProfessionalInsuranceReq' => InsuranceRequirementsService.REQUIREMENT_ORDER.get('Yes (adequate)')
			}
		};
		InsuranceRequirementsService service = new InsuranceRequirementsService();
		List<Dossier__c> dossiersToUpdate = service.getDossiersWithCalculatedRequirements(dossiersByVendorId, maxPlacementRequirementsByVendorId);

		System.assertEquals(1, dossiersToUpdate.size());

		Dossier__c updatedDossier1 = dossiersToUpdate[0];
		System.assertEquals(dossier1.Id, updatedDossier1.Id);
		System.assertEquals('Yes (adequate)', updatedDossier1.Prof_liability_insurance_required__c);
		System.assertEquals('Yes (adequate)', updatedDossier1.Business_liability_insurance_required__c);
		System.assertEquals(36, updatedDossier1.Prof_liability_min_incident_coverage__c);
		System.assertEquals(32, updatedDossier1.Business_liability_min_incident_coverage__c);
		System.assertEquals(38, updatedDossier1.Prof_liability_min_yearly_coverage__c);
		System.assertEquals(34, updatedDossier1.Business_liability_min_yearly_coverage__c);
	}

	@isTest
	private static void testFromMaxPlacementRequirements() {
		InsuranceRequirementsService service = new InsuranceRequirementsService();
		Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
		Map<String, Object> placementAggregation = new Map<String, Object>{
			'numericMaxProfessionalInsuranceReq' => 1,
			'numericMaxBusinessInsuranceReq' => 2,
			'maxBusIncident' => 3,
			'maxBusYearly' => 4,
			'maxProfIncident' => 5,
			'maxProfYearly' => 6
		};

		InsuranceRequirementsService.InsuranceRequirementsResult result = service.fromMaxPlacementRequirements(placementId, placementAggregation);

		System.assertEquals(InsuranceRequirementsService.REQUIREMENT_TEXT.get(1), result.professionalRequirement);
		System.assertEquals(InsuranceRequirementsService.REQUIREMENT_TEXT.get(2), result.businessRequirement);
		System.assertEquals(3, result.businessIncidentCoverage);
		System.assertEquals(4, result.businessYearlyCoverage);
		System.assertEquals(5, result.professionalIncidentCoverage);
		System.assertEquals(6, result.professionalYearlyCoverage);
	}

	@isTest
	static void testGetRequirementText() {
		String requirementText = InsuranceRequirementsService.REQUIREMENT_TEXT.get(1);
		System.assertEquals('No', requirementText);

		requirementText = InsuranceRequirementsService.REQUIREMENT_TEXT.get(2);
		System.assertEquals('Yes (no minimum coverage)', requirementText);

		requirementText = InsuranceRequirementsService.REQUIREMENT_TEXT.get(3);
		System.assertEquals('Yes (adequate)', requirementText);

		requirementText = InsuranceRequirementsService.REQUIREMENT_TEXT.get(4);
		System.assertEquals('Yes (minimum coverage)', requirementText);
	}
}