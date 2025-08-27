public with sharing class DossierItemEligibilityService {
	// ============================================
	// Constants and Enums
	// ============================================

	public enum EVALUATION_MODE {
		CREATION,
		RENEWAL
	}

	// ============================================
	// Fields and Constructors
	// ============================================
	private DossierItemApplicabilitySelector dossierItemApplicabilitySelector;
	private FormulaEvaluator formulaEvaluator;
	private EVALUATION_MODE mode;

	public class DossierItemEligibilityServiceException extends Exception {}

	public DossierItemEligibilityService(
		DossierItemApplicabilitySelector dossierItemApplicabilitySelector,
		PlacementSelector placementSelector, 
		FormulaEvaluator formulaEvaluator,
		EVALUATION_MODE mode
	) {
		this.dossierItemApplicabilitySelector = dossierItemApplicabilitySelector;
		this.formulaEvaluator = formulaEvaluator;
		this.mode = mode;
	}
	
	@TestVisible
	private DossierItemEligibilityService(EVALUATION_MODE mode) {
		this.mode = mode;
	}

	public Map<Id, Set<Dossier_item_applicability__c>> getVendorOnboardingApplicableDefinitions(List<Account> vendors) {
		String requiredForEveryString = DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.VENDOR);
		List<Dossier_item_applicability__c> applicabilities = dossierItemApplicabilitySelector.getOnboardingDossierItemApplicabilities(requiredForEveryString);
		Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilitiesByAppliesTo = groupApplicabilitiesByType(applicabilities);
		
		Map<Id, Map<String, Id>> vendorRelationMap = new Map<Id, Map<String, Id>>();
		
		for (Account vendor : vendors) {
			vendorRelationMap.put(vendor.Id, new Map<String, Id>{
				DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR) => vendor.Id
			});
		}

		Map<Id, String> formulaByApplicabilityId = getFormulaByApplicabilityId(applicabilities);
		Map<Id, Set<Id>> formulaAppliesToByVendorId = formulaEvaluator.evaluateFormulasForRecordSets(
			formulaByApplicabilityId, vendorRelationMap);

		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = new Map<Id, Set<Dossier_item_applicability__c>>();

		for (Account vendor : vendors) {
			Id vendorId = vendor.Id;
			
			processApplicabilitiesVendor(
				applicabilitiesByAppliesTo,
				applicableDefinitionsByEntityId,
				formulaAppliesToByVendorId,
				vendor
			);
		}

		return applicableDefinitionsByEntityId;
	}

	public Map<Id, Set<Dossier_item_applicability__c>> getApplicableDefinitionsByPlacementIds(List<Placement__c> placements) {
		if (placements == null || placements.isEmpty()) {
			return new Map<Id, Set<Dossier_item_applicability__c>>();
		}

		List<Dossier_item_applicability__c> applicabilities = dossierItemApplicabilitySelector.getAllDossierItemApplicabilities();
		return evaluateApplicabilities(applicabilities, placements, true);
	}

	public Map<Id, Set<Dossier_item_applicability__c>> getApplicableDefinitionsByEntityIds(List<Placement__c> placements) {
		if (placements == null || placements.isEmpty()) {
			return new Map<Id, Set<Dossier_item_applicability__c>>();
		}

		List<Dossier_item_applicability__c> applicabilities = dossierItemApplicabilitySelector.getAllDossierItemApplicabilities();
		return evaluateApplicabilities(applicabilities, placements, false);
	}

	/**
	 * Core method to evaluate applicabilities for placements
	 * @param applicabilities List of applicabilities to evaluate
	 * @param placements List of placements to evaluate for
	 * @param groupByPlacement Whether to group results by placement ID (true) or by entity ID (false)
	 * @return Map of ID to set of applicable definitions
	 */
	private Map<Id, Set<Dossier_item_applicability__c>> evaluateApplicabilities(
		List<Dossier_item_applicability__c> applicabilities,
		List<Placement__c> placements,
		Boolean groupByPlacement
	) {
		Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilitiesByAppliesTo = groupApplicabilitiesByType(applicabilities);
		
		// Initialize relation maps
		Map<Id, Map<String, Id>> placementRelationMap = new Map<Id, Map<String, Id>>();

		for (Placement__c placement : placements) {
			placementRelationMap.put(placement.Id, PlacementDomain.getPlacementRelationMap(placement));
		}

		// Process formula-based applicabilities
		Map<Id, String> formulaByApplicabilityId = getFormulaByApplicabilityId(applicabilities);
		Map<Id, Set<Id>> formulaAppliesToByPlacementId = formulaEvaluator.evaluateFormulasForRecordSets(
			formulaByApplicabilityId, placementRelationMap);

		Map<Id, Set<Dossier_item_applicability__c>> resultMap = new Map<Id, Set<Dossier_item_applicability__c>>();

		// Process each placement
		for (Placement__c placement : placements) {
			if (groupByPlacement) {
				// Initialize collection for this placement
				if (!resultMap.containsKey(placement.Id)) {
					resultMap.put(placement.Id, new Set<Dossier_item_applicability__c>());
				}
				
				// Process applicabilities for this placement
				processApplicabilitiesForPlacement(
					applicabilitiesByAppliesTo,
					resultMap,
					formulaAppliesToByPlacementId,
					placement
				);
			} else {
				// Traditional processing by entity ID
				processApplicabilitiesByEntityId(
					applicabilitiesByAppliesTo,
					resultMap,
					formulaAppliesToByPlacementId,
					placement
				);
			}
		}

		return resultMap;
	}

	/**
	 * Process applicabilities and group them by placement ID
	 */
	private void processApplicabilitiesForPlacement(
		Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilitiesByAppliesTo,
		Map<Id, Set<Dossier_item_applicability__c>> resultMap,
		Map<Id, Set<Id>> formulaAppliesToByPlacementId,
		Placement__c placement
	) {
		Id placementId = placement.Id;
		
		for (DossierConstants.APPLIES_TO appliesTo : applicabilitiesByAppliesTo.keySet()) {
			List<Dossier_item_applicability__c> applicabilityList = applicabilitiesByAppliesTo.get(appliesTo);
			if (applicabilityList == null) {
				continue;
			}
			for (Dossier_item_applicability__c applicability : applicabilityList) {
				Boolean isApplicableOther = isApplicableStandardCriteria(appliesTo, applicability, null, placement);
				Boolean isApplicableFormula = isFormulaApplicable(applicability, placementId, formulaAppliesToByPlacementId);

				if (isApplicableOther && isApplicableFormula) {
					resultMap.get(placementId).add(applicability);
				}
			}
		}
	}

	private void processApplicabilitiesVendor(Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilitiesByAppliesTo,
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId,
		Map<Id, Set<Id>> formulaAppliesToByVendorId,
		Account vendor) {
		
		Id vendorId = vendor.Id;

		for (DossierConstants.APPLIES_TO appliesTo : applicabilitiesByAppliesTo.keySet()) {
			List<Dossier_item_applicability__c> applicabilityList = applicabilitiesByAppliesTo.get(appliesTo);
			for (Dossier_item_applicability__c applicability : applicabilityList) {
				String requiredFor = applicability.Dossier_item_definition__r.Required_for_every__c;
				
				Boolean isApplicableOther = isApplicableStandardCriteria(appliesTo, applicability, vendor, null);
				Boolean isApplicableFormula = isFormulaApplicable(applicability, vendorId, formulaAppliesToByVendorId);

				if (isApplicableOther && isApplicableFormula) {
					addApplicableDefinition(applicableDefinitionsByEntityId, vendorId, applicability);
				}
			}
		}
	}
	
	private void processApplicabilitiesByEntityId(Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilitiesByAppliesTo,
		Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId,
		Map<Id, Set<Id>> formulaAppliesToByPlacementId,
		Placement__c placement) {
		
		Id placementId = placement.Id;

		for (DossierConstants.APPLIES_TO appliesTo : applicabilitiesByAppliesTo.keySet()) {
			List<Dossier_item_applicability__c> applicabilityList = applicabilitiesByAppliesTo.get(appliesTo);
			
			for (Dossier_item_applicability__c applicability: applicabilityList) {
				String requiredFor = applicability.Dossier_item_definition__r.Required_for_every__c;
				
				Boolean isApplicableOther = isApplicableStandardCriteria(appliesTo, applicability, null, placement);
				Boolean isApplicableFormula = isFormulaApplicable(applicability, placementId, formulaAppliesToByPlacementId);

				if (isApplicableOther && isApplicableFormula) {
					Set<Id> relationIds = DossierDomain.getRequiredForIds(placement, DossierDomain.getRequiredFor(requiredFor));
					for (Id relationId : relationIds) {
						addApplicableDefinition(applicableDefinitionsByEntityId, relationId, applicability);
					}
				}
			}
		}
	}
	
	private Boolean isApplicableStandardCriteria(DossierConstants.APPLIES_TO appliesTo, 
	                                          Dossier_item_applicability__c applicability, 
	                                          Account vendor, 
	                                          Placement__c placement) {
		switch on appliesTo {
			when ALL {
				return true;
			}
			when PLACEMENT {
				return placement != null && placement.Id == applicability.Placement__c;
			}
			when CUSTOMER {
				return placement != null && placement.Customer__c == applicability.Customer__c;
			}
			when VENDOR_TYPE {
				if (vendor != null) {
					return vendor.Vendor_type__c == applicability.Vendor_type__c;
				} else if (placement != null) {
					return placement.Vendor__r.Vendor_type__c == applicability.Vendor_type__c;
				}
				return false;
			}
			when BROKER {
				return placement != null && placement.Broker__c == applicability.Broker__c;
			}
			when else {
				throw new DossierItemEligibilityServiceException('Invalid applies to: ' + appliesTo);
			}
		}
	}
	
	private Boolean isFormulaApplicable(Dossier_item_applicability__c applicability, 
	                                    Id entityId, 
	                                    Map<Id, Set<Id>> formulaAppliesToByEntityId) {
		Boolean checkFormula = hasFormula(applicability);
		if (!checkFormula) {
			return true;
		}
		
		return formulaAppliesToByEntityId.containsKey(entityId) &&
			formulaAppliesToByEntityId.get(entityId).contains(applicability.Id);
	}
	
	private void addApplicableDefinition(Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId, 
	Id relationId, Dossier_item_applicability__c applicability) {
		if (!(relationId == null)) {
			if (!applicableDefinitionsByEntityId.containsKey(relationId)) {
				applicableDefinitionsByEntityId.put(relationId, new Set<Dossier_item_applicability__c>());
			}
			applicableDefinitionsByEntityId.get(relationId).add(applicability);
		}
	}

	@TestVisible
	private Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> groupApplicabilitiesByType(List<Dossier_item_applicability__c> applicabilities) {
		Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>> applicabilitiesByAppliesTo = new Map<DossierConstants.APPLIES_TO, List<Dossier_item_applicability__c>>();

		for (Dossier_item_applicability__c applicability : applicabilities) {
			DossierConstants.APPLIES_TO appliesTo = DossierConstants.APPLIES_TO.valueOf(applicability.Applies_to__c.replace(' ', '_'));
			if (!applicabilitiesByAppliesTo.containsKey(appliesTo)) {
				applicabilitiesByAppliesTo.put(appliesTo, new List<Dossier_item_applicability__c>());
			}
			applicabilitiesByAppliesTo.get(appliesTo).add(applicability);
		}
		
		return applicabilitiesByAppliesTo;
	}

	@TestVisible
	private Boolean hasFormula(Dossier_item_applicability__c applicability) {
		if (this.mode == EVALUATION_MODE.CREATION) {
			return !String.isBlank(applicability.Creation_criteria__c);
		}
		else {
			return applicability.Renewal_is_conditional__c;
		}
	}

	@TestVisible
	private Map<Id, String> getFormulaByApplicabilityId(List<Dossier_item_applicability__c> applicabilities) {
		Map<Id, String> formulaByApplicabilityId = new Map<Id, String>();

		for (Dossier_item_applicability__c applicability : applicabilities) {
			String criteria = getCriteriaForMode(applicability);
			if (!String.isBlank(criteria)) {
				formulaByApplicabilityId.put(applicability.Id, criteria);
			}
		}

		return formulaByApplicabilityId;
	}

	@TestVisible
	private String getCriteriaForMode(Dossier_item_applicability__c applicability) {
		switch on mode {
			when CREATION {
				return applicability.Creation_criteria__c;
			}
			when RENEWAL {
				return applicability.Renewal_is_conditional__c ? applicability.Renewal_criteria__c : null;
			}
		}
		return null;
	}
	
	private Map<String, Id> getEntityRelationshipMap(Id entityId, Set<DossierConstants.REQUIRED_FOR> requiredForEverys) {
		Map<String, Id> relationshipMap = new Map<String, Id>();
		
		for (DossierConstants.REQUIRED_FOR requiredForEvery : requiredForEverys) {
			String roleString = DossierDomain.getRoleString(DossierDomain.getCorrespondingRole(requiredForEvery));
			relationshipMap.put(roleString, entityId);
		}
		
		return relationshipMap;
	}

	private Set<String> getRequiredForEveryStrings(Map<Id, Set<DossierConstants.REQUIRED_FOR>> requiredForEveryByEntityId) {
		Set<String> requiredForEveryStrings = new Set<String>();
		for (Set<DossierConstants.REQUIRED_FOR> requiredForEverys : requiredForEveryByEntityId.values()) {
			for (DossierConstants.REQUIRED_FOR requiredForEvery : requiredForEverys) {
				requiredForEveryStrings.add(DossierDomain.getRequiredForString(requiredForEvery));
			}
		}

		return requiredForEveryStrings;
	}
}