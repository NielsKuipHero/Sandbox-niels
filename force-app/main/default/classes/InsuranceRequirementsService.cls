public class InsuranceRequirementsService {
	public class InsuranceRequirementsServiceException extends Exception {}
	@TestVisible
	private static final Map<String, Integer> REQUIREMENT_ORDER = new Map<String, Integer>{
		'No' => 1,
		'Yes (no minimum coverage)' => 2,
		'Yes (adequate)' => 3,
		'Yes (minimum coverage)' => 4
	};

	@TestVisible
	private static final Map<Decimal, String> REQUIREMENT_TEXT = new Map<Decimal, String>{
		1 => 'No',
		2 => 'Yes (no minimum coverage)',
		3 => 'Yes (adequate)',
		4 => 'Yes (minimum coverage)'
	};

	@TestVisible
	private static final String DEFAULT_REQUIREMENT = 'No';

	public enum OperationType {
		ADD,
		REMOVE
	}

	public class InsuranceRequirementsResult {
		public String professionalRequirement { get; private set; }
		public String businessRequirement { get; private set; }
		public Decimal businessIncidentCoverage { get; private set; }
		public Decimal businessYearlyCoverage { get; private set; }
		public Decimal professionalIncidentCoverage { get; private set; }
		public Decimal professionalYearlyCoverage { get; private set; }
		public Boolean wasUpdated { get; private set; }
		
		public InsuranceRequirementsResult(
			String professionalRequirement,
			String businessRequirement,
			Decimal businessIncidentCoverage,
			Decimal businessYearlyCoverage,
			Decimal professionalIncidentCoverage,
			Decimal professionalYearlyCoverage,
			Boolean wasUpdated
		) {
			this.professionalRequirement = professionalRequirement;
			this.businessRequirement = businessRequirement;
			this.businessIncidentCoverage = businessIncidentCoverage;
			this.businessYearlyCoverage = businessYearlyCoverage;
			this.professionalIncidentCoverage = professionalIncidentCoverage;
			this.professionalYearlyCoverage = professionalYearlyCoverage;
			this.wasUpdated = wasUpdated;
		}

		public InsuranceRequirementsResult() {
			this.professionalRequirement = 'No';
			this.businessRequirement = 'No';
			this.businessIncidentCoverage = 0;
			this.businessYearlyCoverage = 0;
			this.professionalIncidentCoverage = 0;
			this.professionalYearlyCoverage = 0;
			this.wasUpdated = false;
		}
	}

	private DossierSelector dossierSelector;
	private PlacementSelector placementSelector;

	@TestVisible
	private InsuranceRequirementsService() {}

	public InsuranceRequirementsService(DossierSelector dossierSelector, 
	PlacementSelector placementSelector) {
		this.dossierSelector = dossierSelector;
		this.placementSelector = placementSelector;
	}

	public void calculateVendorDossierInsuranceRequirements(Set<Id> vendorIds) {
		if (!(vendorIds == null || vendorIds.isEmpty())) {
			List<Dossier__c> dossiersByVendorId = dossierSelector.getDossiersByRelatedEntityIds(vendorIds);
			Map<Id, Dossier__c> dossiersByVendorIdMap = new Map<Id, Dossier__c>();
			for (Dossier__c dossier : dossiersByVendorId) {
				dossiersByVendorIdMap.put(dossier.Account__c, dossier);
			}
			calculateVendorDossierInsuranceRequirements(dossiersByVendorIdMap);
		}
	}

	public void calculateVendorDossierInsuranceRequirements(Map<Id, Dossier__c> dossiersByVendorId) {
		Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorId = placementSelector.getMaxInsuranceRequirementsByVendorIds(dossiersByVendorId.keySet());
		
		if (!(dossiersByVendorId == null || dossiersByVendorId.isEmpty())) {
			List<Dossier__c> dossiersToUpdate = getDossiersWithCalculatedRequirements(dossiersByVendorId, maxInsuranceRequirementsByVendorId);
			dossierSelector.updateDossiers(dossiersToUpdate);
		}
	}

	@TestVisible
	private List<Dossier__c> getDossiersWithCalculatedRequirements(Map<Id, Dossier__c> dossiersByVendorId, Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorId) {
		List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();
		Map<Id, InsuranceRequirementsResult> currentValuesByVendorId = getCurrentValuesByVendorId(dossiersByVendorId);
		
		for (Id vendorId : dossiersByVendorId.keySet()) {
			Dossier__c dossier = dossiersByVendorId.get(vendorId);
			InsuranceRequirementsResult maxPlacementRequirements = fromMaxPlacementRequirements(vendorId, maxInsuranceRequirementsByVendorId.get(vendorId));

			dossiersToUpdate.add(createDossierUpdate(dossier.Id, maxPlacementRequirements));
		}

		return dossiersToUpdate;
	}
	// /*
	// * Instance creation methods
	// */

	public static InsuranceRequirementsResult fromAccount(Account account) {
		return new InsuranceRequirementsResult(
			account.Prof_liability_insurance_required__c ?? DEFAULT_REQUIREMENT,
			account.Business_liability_insurance_required__c ?? DEFAULT_REQUIREMENT,
			account.Business_liability_min_incident_coverage__c ?? 0,
			account.Business_liability_min_yearly_coverage__c ?? 0,
			account.Prof_liability_min_incident_coverage__c ?? 0,
			account.Prof_liability_min_yearly_coverage__c ?? 0,
			false
		);
	}

	public InsuranceRequirementsResult fromDossier(Dossier__c dossier) {
		String professionalReq = dossier.Prof_liability_insurance_required__c ?? DEFAULT_REQUIREMENT;
		String businessReq = dossier.Business_liability_insurance_required__c ?? DEFAULT_REQUIREMENT;
		Decimal businessIncidentCoverage = dossier.Business_liability_min_incident_coverage__c ?? 0;
		Decimal businessYearlyCoverage = dossier.Business_liability_min_yearly_coverage__c ?? 0;
		Decimal professionalIncidentCoverage = dossier.Prof_liability_min_incident_coverage__c ?? 0;
		Decimal professionalYearlyCoverage = dossier.Prof_liability_min_yearly_coverage__c ?? 0;
		
		return new InsuranceRequirementsResult(
			professionalReq,
			businessReq,
			businessIncidentCoverage,
			businessYearlyCoverage,
			professionalIncidentCoverage,
			professionalYearlyCoverage,
			false
		);
	}

	public InsuranceRequirementsResult fromMaxPlacementRequirements(Id entityId, Map<String, Object> placementAggregation) {
		if (placementAggregation == null || placementAggregation.isEmpty()) {
			return new InsuranceRequirementsResult();
		}

		Decimal numericHighestProfessionalInsuranceReq = (Decimal) placementAggregation.get('numericMaxProfessionalInsuranceReq');
		Decimal numericHighestBusinessInsuranceReq = (Decimal) placementAggregation.get('numericMaxBusinessInsuranceReq');

		if (numericHighestProfessionalInsuranceReq == 0) {
			numericHighestProfessionalInsuranceReq = 1;
		}

		if (numericHighestBusinessInsuranceReq == 0) {
			numericHighestBusinessInsuranceReq = 1;
		}
		
		String highestProfessionalInsuranceReq = REQUIREMENT_TEXT.get((Integer)numericHighestProfessionalInsuranceReq);
		String highestBusinessInsuranceReq = REQUIREMENT_TEXT.get((Integer)numericHighestBusinessInsuranceReq);
		Decimal highestBusIncident = (Decimal) placementAggregation.get('maxBusIncident');
		Decimal highestBusYearly = (Decimal) placementAggregation.get('maxBusYearly');
		Decimal highestProfIncident = (Decimal) placementAggregation.get('maxProfIncident');
		Decimal highestProfYearly = (Decimal) placementAggregation.get('maxProfYearly');

		return new InsuranceRequirementsResult(
			highestProfessionalInsuranceReq,
			highestBusinessInsuranceReq,
			highestBusIncident,
			highestBusYearly,
			highestProfIncident,
			highestProfYearly,
			false
		);
	}
	
	// /* 
	// * Update creation methods
	// */

	public Dossier__c createDossierUpdate(Id dossierId, InsuranceRequirementsResult result) {
		return new Dossier__c(
			Id = dossierId,
			Prof_liability_insurance_required__c = result.professionalRequirement,
			Business_liability_insurance_required__c = result.businessRequirement,
			Business_liability_min_incident_coverage__c = result.businessIncidentCoverage,
			Business_liability_min_yearly_coverage__c = result.businessYearlyCoverage,
			Prof_liability_min_incident_coverage__c = result.professionalIncidentCoverage,
			Prof_liability_min_yearly_coverage__c = result.professionalYearlyCoverage,
			Recalculate_insurance_requirements__c = false
		);
	}

	@TestVisible
	private Map<Id, InsuranceRequirementsResult> getCurrentValuesByVendorId(Map<Id, Dossier__c> dossiersByVendorId) {
		Map<Id, InsuranceRequirementsResult> currentValuesByVendorId = new Map<Id, InsuranceRequirementsResult>();
		for (Id vendorId : dossiersByVendorId.keySet()) {
			Dossier__c dossier = dossiersByVendorId.get(vendorId);
			currentValuesByVendorId.put(vendorId, fromDossier(dossier));
		}

		return currentValuesByVendorId;
	}
}