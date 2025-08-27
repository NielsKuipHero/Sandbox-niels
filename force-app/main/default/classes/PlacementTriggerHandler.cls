public class PlacementTriggerHandler
{
	private System.TriggerOperation triggerOperation;
	private List<cxsrec__Placement__c> newList;
	private List<cxsrec__Placement__c> oldList;
	private Map<Id, cxsrec__Placement__c> newMap;
	private Map<Id, cxsrec__Placement__c> oldMap;
	private static Integer ASYNC_REQUEST_BATCH_SIZE = 20;
 
	public PlacementTriggerHandler(System.TriggerOperation triggerOperation, List<cxsrec__Placement__c> newList, List<cxsrec__Placement__c> oldList, Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;
	}

	public PlacementTriggerHandler() {}
	
	public void execute(){
		switch on this.triggerOperation {
			when BEFORE_INSERT {
				// PlacementUtil.addHunterId(newList); //old
				// placementUtil.selectCorrectInfoFromRelaties(newList);
				// PlacementUtil.addWelcomeMailAddress(newList);
				fillBasicFields(newList);
				// getInsuranceRequirementsFromCustomer(newList);
			}
			when AFTER_INSERT {
				// PlacementUtil.updateCandidateStatus(newList); //old
				// //checkCreatePlatformEvent(newMap, oldMap);
				// createDossier();
				// addOrRemoveActivePlacementDossiers(newList, true);
				// updateVendorDossierInsuranceAdded(newList);
			}
			when BEFORE_UPDATE {
				fillBasicFields(newList);
				// placementUtil.updateActieAndStatus(newMap, oldMap);
				// PlacementUtil.updateWelcomeMailAddress(newMap, oldMap);
				// setTimestamps(newMap, oldMap);
			}
			when AFTER_UPDATE {
				// if(AntiRecursionCheck.firstRunPlacement == true){
				// 	checkSendToProfit(newMap, oldMap);
				// 	checkSendToBC(newMap, oldMap);
				// 	checkCreatePlatformEvent(newMap, oldMap);
				// 	if(!System.isBatch()){
				// 		checkContractCreation(newList, newMap, oldMap);
				// 	}

				// 	checkUpdateYoobiProject(newMap, oldMap);
				// 	checkContractCreation(newList, newMap, oldMap);
				// 	AntiRecursionCheck.firstRunPlacement = false;
				// }
 
				// checkSendEndDateMail(newMap, oldMap);
				// updateConceptContractOnPlacementUpdate(newMap, oldMap);
				// UpdatewithVerkooprelatieData(newList, oldMap);
				// checkSendContractingPhaseCompletedMail(newMap, oldMap);
				// updateDossierActivePlacementCount(newMap, oldMap);
				// updateVendorDossierInsurance(oldMap, newMap);
				// setYoobiDeactivateDate(newMap, oldMap);
			}
			when BEFORE_DELETE{
			}
			when AFTER_DELETE {
				// updateVendorDossierInsuranceRemoved(oldList);
				// addOrRemoveActivePlacementDossiers(oldList, false);
				// deleteDossiersWithoutRelatedEntities();
			}
		}
	}

	// @TestVisible
	// private void getInsuranceRequirementsFromCustomer(List<cxsrec__Placement__c> placements) {
	// 	Set<Id> customerIds = DeveloperUtils.getIdFieldSet(placements, 'Opdrachtgever__c');

	// 	Map<Id, Verkooprelatie__c> customers = new Map<Id, Verkooprelatie__c>([
	// 		SELECT 
	// 			Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 			Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c,
	// 			Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c
	// 		FROM Verkooprelatie__c 
	// 		WHERE Id IN :customerIds
	// 	]);

	// 	for (cxsrec__Placement__c placement : placements) {
	// 		Verkooprelatie__c customer = customers.get(placement.Opdrachtgever__c);

	// 		if (customer != null) {
	// 			placement.Prof_liability_insurance_required__c = 
    //                 placement.Prof_liability_insurance_required__c ?? 
    //                 customer.Prof_liability_insurance_required__c;
                
    //             placement.Business_liability_insurance_required__c = 
    //                 placement.Business_liability_insurance_required__c ?? 
    //                 customer.Business_liability_insurance_required__c;
                
    //             placement.Prof_liability_min_incident_coverage__c = 
    //                 placement.Prof_liability_min_incident_coverage__c ?? 
    //                 customer.Prof_liability_min_incident_coverage__c ??
	// 				0;

    //             placement.Prof_liability_min_yearly_coverage__c = 
    //                 placement.Prof_liability_min_yearly_coverage__c ?? 
    //                 customer.Prof_liability_min_yearly_coverage__c ??
	// 				0;

    //             placement.Business_liability_min_incident_coverage__c = 
    //                 placement.Business_liability_min_incident_coverage__c ?? 
    //                 customer.Business_liability_min_incident_coverage__c ??
	// 				0;
                
    //             placement.Business_liability_min_yearly_coverage__c = 
    //                 placement.Business_liability_min_yearly_coverage__c ?? 
    //                 customer.Business_liability_min_yearly_coverage__c ??
	// 				0;
	// 		}
	// 	}
	// }

	// @TestVisible
	// class InsuranceRequirements {
	// 	public String highestProfessionalInsuranceRequirement = 'No';
	// 	public String highestBusinessInsuranceRequirement = 'No';
	// 	public Decimal highestBusinessMinIncidentCoverage = 0;
	// 	public Decimal highestBusinessMinYearlyCoverage = 0;
	// 	public Decimal highestProfessionalMinIncidentCoverage = 0;
	// 	public Decimal highestProfessionalMinYearlyCoverage = 0;
	// }

	// private void updateVendorDossierInsurance(Map<Id, cxsrec__Placement__c> oldMap, Map<Id, cxsrec__Placement__c> newMap) {
	// 	List<cxsrec__Placement__c> cancelledOrDeleted = new List<cxsrec__Placement__c>();
	// 	List<cxsrec__Placement__c> uncancelledOrUndeleted = new List<cxsrec__Placement__c>();
	// 	List<cxsrec__Placement__c> insuranceRequirementsChanged = new List<cxsrec__Placement__c>();
	// 	List<cxsrec__Placement__c> vendorRelationChanged = new List<cxsrec__Placement__c>();

	// 	for (Id placementId : newMap.keySet()) {
	// 		cxsrec__Placement__c newPlacement = newMap.get(placementId);
	// 		cxsrec__Placement__c oldPlacement = oldMap.get(placementId);

	// 		if (isCancelledOrEndedPlacement(newPlacement, oldPlacement)) {
	// 			cancelledOrDeleted.add(newPlacement);
	// 		} else if (isUncancelledOrUnendedPlacement(newPlacement, oldPlacement)) {
	// 			uncancelledOrUndeleted.add(newPlacement);
	// 		}
	// 		else if (insuranceRequirementsChanged(newPlacement, oldPlacement)) {
	// 			insuranceRequirementsChanged.add(newPlacement);
	// 		}
	// 		else if (vendorRelationChanged(oldPlacement, newPlacement)) {
	// 			vendorRelationChanged.add(newPlacement);
	// 		}
	// 	}

	// 	updateVendorDossierInsuranceRemoved(cancelledOrDeleted);
	// 	updateVendorDossierInsuranceAdded(uncancelledOrUndeleted);
	// 	updateVendorDossierInsuranceChanged(insuranceRequirementsChanged);
	// 	updateVendorDossierRelationChanged(vendorRelationChanged);
	// }

	// private void updateVendorDossierRelationChanged(List<cxsrec__Placement__c> placements) {
	// 	List<cxsrec__Placement__c> newPlacements = new List<cxsrec__Placement__c>();
	// 	List<cxsrec__Placement__c> oldPlacements = new List<cxsrec__Placement__c>();

	// 	for (cxsrec__Placement__c placement : placements) {
	// 		newPlacements.add(this.newMap.get(placement.Id));
	// 		oldPlacements.add(this.oldMap.get(placement.Id));
	// 	}

	// 	updateVendorDossierInsuranceRemoved(oldPlacements);
	// 	updateVendorDossierInsuranceAdded(newPlacements);
	// }

	// private Boolean vendorRelationChanged(cxsrec__Placement__c oldPlacement, cxsrec__Placement__c newPlacement) {
	// 	return oldPlacement.Inkooprelatie__c != newPlacement.Inkooprelatie__c;
	// }

	// private Boolean insuranceRequirementsChanged(cxsrec__Placement__c newPlacement, cxsrec__Placement__c oldPlacement) {
	// 	return newPlacement.Prof_liability_insurance_required__c != oldPlacement.Prof_liability_insurance_required__c
	// 		|| newPlacement.Business_liability_insurance_required__c != oldPlacement.Business_liability_insurance_required__c
	// 		|| newPlacement.Prof_liability_min_incident_coverage__c != oldPlacement.Prof_liability_min_incident_coverage__c
	// 		|| newPlacement.Prof_liability_min_yearly_coverage__c != oldPlacement.Prof_liability_min_yearly_coverage__c
	// 		|| newPlacement.Business_liability_min_incident_coverage__c != oldPlacement.Business_liability_min_incident_coverage__c
	// 		|| newPlacement.Business_liability_min_yearly_coverage__c != oldPlacement.Business_liability_min_yearly_coverage__c;
	// }

	// private void updateVendorDossierInsuranceChanged(List<cxsrec__Placement__c> placements) {
	// 	List<cxsrec__Placement__c> newPlacements = new List<cxsrec__Placement__c>();
	// 	List<cxsrec__Placement__c> oldPlacements = new List<cxsrec__Placement__c>();

	// 	for (cxsrec__Placement__c placement : placements) {
	// 		newPlacements.add(this.newMap.get(placement.Id));
	// 		oldPlacements.add(this.oldMap.get(placement.Id));
	// 	}
		
	// 	updateVendorDossierInsuranceRemoved(placements);
	// 	updateVendorDossierInsuranceAdded(placements);
	// }

	// private void updateVendorDossierInsuranceRemoved(List<cxsrec__Placement__c> placements) {
	// 	Set<Id> inkooprelatieIds = new Set<Id>();
	// 	for (cxsrec__Placement__c placement : placements) {
	// 		inkooprelatieIds.add(placement.Inkooprelatie__c);
	// 		if (placement.Inkooprelatie__c != null) {
	// 			inkooprelatieIds.add(placement.Inkooprelatie__c);
	// 		}
	// 	}

	// 	Map<Id, Dossier__c> dossiersByDossierId = new Map<Id, Dossier__c>([
	// 		SELECT Id, Inkooprelatie__c,
	// 			Business_liability_insurance_required__c, Prof_liability_insurance_required__c,
	// 			Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 			Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 		FROM Dossier__c 
	// 		WHERE Inkooprelatie__c IN :inkooprelatieIds
	// 	]);

	// 	Map<Id, Dossier__c> dossiersByInkooprelatieId = new Map<Id, Dossier__c>();
	// 	for (Dossier__c dossier : dossiersByDossierId.values()) {
	// 		dossiersByInkooprelatieId.put(dossier.Inkooprelatie__c, dossier);
	// 	}

	// 	Map<Id, AggregateResult> aggregateResultsByInkooprelatie = new Map<Id, AggregateResult>();
	// 	for (AggregateResult agg : [
	// 		SELECT Inkooprelatie__c,
	// 			MAX(Numeric_max_prof_insurance_req__c) profInsuranceRequired,
	// 			MAX(Prof_liability_min_incident_coverage__c) profMinIncidentCoverage,
	// 			MAX(Prof_liability_min_yearly_coverage__c) profMinYearlyCoverage,
	// 			MAX(Numeric_max_business_insurance_req__c) businessInsuranceRequired,
	// 			MAX(Business_liability_min_incident_coverage__c) businessMinIncidentCoverage,
	// 			MAX(Business_liability_min_yearly_coverage__c) Business_liability_min_yearly_coverage__c
	// 		FROM cxsrec__Placement__c
	// 		WHERE Inkooprelatie__c IN :inkooprelatieIds
	// 		AND Status__c != 'Geannuleerd'
	// 		AND Status__c != 'Beëindigd'
	// 		GROUP BY Inkooprelatie__c
	// 	]) {
	// 		Id inkooprelatieId = (Id)agg.get('Inkooprelatie__c');
	// 		aggregateResultsByInkooprelatie.put(inkooprelatieId, agg);
	// 	}

	// 	List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();

	// 	for (Id inkooprelatieId : inkooprelatieIds) {
	// 		Dossier__c dossier = dossiersByInkooprelatieId.get(inkooprelatieId);
	// 		AggregateResult agg = aggregateResultsByInkooprelatie.get(inkooprelatieId);
	// 		InsuranceRequirements requirements = new InsuranceRequirements();
	// 		if (agg != null) {
	// 			requirements.highestProfessionalInsuranceRequirement = getPicklistValueInsuranceRequirement((Decimal)agg.get('profInsuranceRequired'));
	// 			requirements.highestBusinessInsuranceRequirement = getPicklistValueInsuranceRequirement((Decimal)agg.get('businessInsuranceRequired'));
	// 			requirements.highestBusinessMinIncidentCoverage = (Decimal)agg.get('businessMinIncidentCoverage');
	// 			requirements.highestBusinessMinYearlyCoverage = (Decimal)agg.get('Business_liability_min_yearly_coverage__c');
	// 			requirements.highestProfessionalMinIncidentCoverage = (Decimal)agg.get('profMinIncidentCoverage');
	// 			requirements.highestProfessionalMinYearlyCoverage = (Decimal)agg.get('profMinYearlyCoverage');
	// 		}

	// 		Dossier__c dossierToUpdate = new Dossier__c(
	// 			Id = dossier.Id,
	// 			Prof_liability_insurance_required__c = requirements.highestProfessionalInsuranceRequirement,
	// 			Business_liability_insurance_required__c = requirements.highestBusinessInsuranceRequirement,
	// 			Prof_liability_min_incident_coverage__c = requirements.highestProfessionalMinIncidentCoverage,
	// 			Prof_liability_min_yearly_coverage__c = requirements.highestProfessionalMinYearlyCoverage,
	// 			Business_liability_min_incident_coverage__c = requirements.highestBusinessMinIncidentCoverage,
	// 			Business_liability_min_yearly_coverage__c = requirements.highestBusinessMinYearlyCoverage
	// 		);

	// 		if (requiresUpdate(dossier, requirements)) {
	// 			dossiersToUpdate.add(dossierToUpdate);
	// 		}
	// 	}
		
	// 	if (!dossiersToUpdate.isEmpty()) {
	// 		update dossiersToUpdate;
	// 	}
	// }

	// private String getPicklistValueInsuranceRequirement(Decimal value) {
	// 	return value == 1 ? 'No' : value == 2 ? 'Yes (no minimum coverage)' : value == 3 ? 'Yes (adequate)' : value == 4 ? 'Yes (minimum coverage)' : 'No';
	// }

	// private void updateVendorDossierInsuranceAdded(List<cxsrec__Placement__c> placements) {
	// 	Set<Id> inkooprelatieIds = new Set<Id>();
	// 	for (cxsrec__Placement__c placement : placements) {
	// 		if (placement.Inkooprelatie__c != null) {
	// 			inkooprelatieIds.add(placement.Inkooprelatie__c);
	// 		}
	// 	}
		
	// 	Map<Id, Dossier__c> dossiersByDossierId = new Map<Id, Dossier__c>([
	// 		SELECT Id, Inkooprelatie__c,
	// 			Business_liability_insurance_required__c, Prof_liability_insurance_required__c,
	// 			Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 			Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 		FROM Dossier__c 
	// 		WHERE Inkooprelatie__c IN :inkooprelatieIds
	// 	]);

	// 	Map<Id, Id> dossierIdByInkooprelatieId = new Map<Id, Id>();
	// 	for (Dossier__c dossier : dossiersByDossierId.values()) {
	// 		dossierIdByInkooprelatieId.put(dossier.Inkooprelatie__c, dossier.Id);
	// 	}

	// 	Map<Id, List<cxsrec__Placement__c>> placementsByDossierId = new Map<Id, List<cxsrec__Placement__c>>();
	// 	for (Dossier__c dossier : dossiersByDossierId.values()) {
	// 		placementsByDossierId.put(dossier.Id, new List<cxsrec__Placement__c>());
	// 	}
	// 	for (cxsrec__Placement__c placement : placements) {
	// 		Id dossierId = dossierIdByInkooprelatieId.get(placement.Inkooprelatie__c);
	// 		if (dossierId != null) {
	// 			placementsByDossierId.get(dossierId).add(placement);
	// 		}
	// 	}
	
	// 	List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();
		
	// 	for (Id dossierId : placementsByDossierId.keySet()) {
	// 		Dossier__c dossier = dossiersByDossierId.get(dossierId);
	// 		InsuranceRequirements highestRequirements = calculateHighestRequirements(dossier, placementsByDossierId.get(dossierId));
			
	// 		if (requiresUpdate(dossier, highestRequirements)) {
	// 			dossiersToUpdate.add(new Dossier__c(
	// 				Id = dossierId,
	// 				Prof_liability_insurance_required__c = highestRequirements.highestProfessionalInsuranceRequirement,
	// 				Business_liability_insurance_required__c = highestRequirements.highestBusinessInsuranceRequirement,
	// 				Business_liability_min_incident_coverage__c = highestRequirements.highestBusinessMinIncidentCoverage,
	// 				Business_liability_min_yearly_coverage__c = highestRequirements.highestBusinessMinYearlyCoverage,
	// 				Prof_liability_min_incident_coverage__c = highestRequirements.highestProfessionalMinIncidentCoverage,
	// 				Prof_liability_min_yearly_coverage__c = highestRequirements.highestProfessionalMinYearlyCoverage
	// 			));
	// 		}
	// 	}
		
	// 	if (!dossiersToUpdate.isEmpty()) {
	// 		update dossiersToUpdate;
	// 	}
	// }
	
	// @TestVisible
	// private InsuranceRequirements calculateHighestRequirements(Dossier__c dossier, List<cxsrec__Placement__c> placements) {
	// 	InsuranceRequirements requirements = new InsuranceRequirements();
	// 	requirements.highestProfessionalInsuranceRequirement = dossier.Prof_liability_insurance_required__c ?? 'No';
	// 	requirements.highestBusinessInsuranceRequirement = dossier.Business_liability_insurance_required__c ?? 'No';
	// 	requirements.highestBusinessMinIncidentCoverage = dossier.Business_liability_min_incident_coverage__c ?? 0;
	// 	requirements.highestBusinessMinYearlyCoverage = dossier.Business_liability_min_yearly_coverage__c ?? 0;
	// 	requirements.highestProfessionalMinIncidentCoverage = dossier.Prof_liability_min_incident_coverage__c ?? 0;
	// 	requirements.highestProfessionalMinYearlyCoverage = dossier.Prof_liability_min_yearly_coverage__c ?? 0;

	// 	for (cxsrec__Placement__c placement : placements) {
	// 		requirements.highestProfessionalInsuranceRequirement = getHighestRequirement(
	// 			requirements.highestProfessionalInsuranceRequirement, placement, 'Professional');
	// 		requirements.highestBusinessInsuranceRequirement = getHighestRequirement(
	// 			requirements.highestBusinessInsuranceRequirement, placement, 'Business');
	// 		requirements.highestBusinessMinIncidentCoverage = Math.max(
	// 			requirements.highestBusinessMinIncidentCoverage, 
	// 			placement.Business_liability_min_incident_coverage__c ?? 0);
	// 		requirements.highestBusinessMinYearlyCoverage = Math.max(
	// 			requirements.highestBusinessMinYearlyCoverage, 
	// 			placement.Business_liability_min_yearly_coverage__c ?? 0);
	// 		requirements.highestProfessionalMinIncidentCoverage = Math.max(
	// 			requirements.highestProfessionalMinIncidentCoverage, 
	// 			placement.Prof_liability_min_incident_coverage__c ?? 0);
	// 		requirements.highestProfessionalMinYearlyCoverage = Math.max(
	// 			requirements.highestProfessionalMinYearlyCoverage, 
	// 			placement.Prof_liability_min_yearly_coverage__c ?? 0);
	// 	}
		
	// 	return requirements;
	// }
	
	// private Boolean requiresUpdate(Dossier__c dossier, InsuranceRequirements requirements) {
	// 	return dossier.Prof_liability_insurance_required__c != requirements.highestProfessionalInsuranceRequirement ||
	// 		dossier.Business_liability_insurance_required__c != requirements.highestBusinessInsuranceRequirement ||
	// 		dossier.Business_liability_min_incident_coverage__c != requirements.highestBusinessMinIncidentCoverage ||
	// 		dossier.Business_liability_min_yearly_coverage__c != requirements.highestBusinessMinYearlyCoverage ||
	// 		dossier.Prof_liability_min_incident_coverage__c != requirements.highestProfessionalMinIncidentCoverage ||
	// 		dossier.Prof_liability_min_yearly_coverage__c != requirements.highestProfessionalMinYearlyCoverage;
	// }

	// private String getHighestRequirement(String currentHighestRequirement, SObject obj, String type) {
	// 	Map<String, Decimal> coverageHierarchy = new Map<String, Decimal>{
	// 		'Yes (minimum coverage)' => 4,
	// 		'Yes (adequate)' => 3,
	// 		'Yes (no minimum coverage)' => 2,
	// 		'No' => 1
	// 	};

	// 	String insuranceRequirement = type == 'Business' ? (String) obj.get('Business_liability_insurance_required__c') : (String) obj.get('Prof_liability_insurance_required__c');

	// 	String highestRequirement = coverageHierarchy.get(insuranceRequirement) > coverageHierarchy.get(currentHighestRequirement) ? insuranceRequirement : currentHighestRequirement;
	// 	return highestRequirement;
	// }

	// private void updateDossierActivePlacementCount(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap) {
	// 	List<cxsrec__Placement__c> endedOrCancelledPlacements = new List<cxsrec__Placement__c>();
	// 	Map<Id, Id> relationChangedFromEntityToEntityId = new Map<Id, Id>();

	// 	Map<Id, Decimal> placementsDeltaByEntityId = new Map<Id, Decimal>();

	// 	for(Id placementId : newMap.keySet()) {
	// 		cxsrec__Placement__c newPlacement = newMap.get(placementId);
	// 		cxsrec__Placement__c oldPlacement = oldMap.get(placementId);

	// 		// End or cancel placement
	// 		if(isCancelledOrEndedPlacement(newPlacement, oldPlacement)) {
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.Inkooprelatie__c, -1);
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.Verkooprelatie__c, -1);
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.cxsrec__Candidate__c, -1);
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.Opdrachtgever__c, -1);
	// 		}
	// 		// Uncancel or unend placement
	// 		else if (isUncancelledOrUnendedPlacement(newPlacement, oldPlacement)) {
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.Inkooprelatie__c, 1);
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.Verkooprelatie__c, 1);
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.cxsrec__Candidate__c, 1);
	// 			updatePlacementDelta(placementsDeltaByEntityId, newPlacement.Opdrachtgever__c, 1);
	// 		}
	// 		// Placement linked to different entit(y/ies)
	// 		else if (relationChanged(oldPlacement, newPlacement)) {
	// 			Map<Id, Id> changeMap = getChangeMap(oldPlacement, newPlacement);
	// 			for (Id oldEntityId : changeMap.keySet()) {
	// 				Id newEntityId = changeMap.get(oldEntityId);
	// 				updatePlacementDelta(placementsDeltaByEntityId, oldEntityId, -1);
	// 				updatePlacementDelta(placementsDeltaByEntityId, newEntityId, 1);
	// 			}
	// 		}
	// 	}

	// 	for (Id entityId : placementsDeltaByEntityId.keySet()) {
	// 		if (placementsDeltaByEntityId.get(entityId) == 0) {
	// 			placementsDeltaByEntityId.remove(entityId);
	// 		}
	// 	}

	// 	updateDossierActivePlacementCount(placementsDeltaByEntityId);
	// }

	// private Boolean isCancelledOrEndedPlacement(cxsrec__Placement__c newPlacement, cxsrec__Placement__c oldPlacement) {
	// 	return 
	// 		(newPlacement.Status__c != oldPlacement.Status__c)
	// 		&& ((newPlacement.Status__c == 'Beëindigd' || newPlacement.Status__c == 'Geannuleerd') 
	// 		&& (oldPlacement.Status__c != 'Beëindigd' && oldPlacement.Status__c != 'Geannuleerd'));
	// }

	// private Boolean isUncancelledOrUnendedPlacement(cxsrec__Placement__c newPlacement, cxsrec__Placement__c oldPlacement) {
	// 	return 
	// 		(newPlacement.Status__c != oldPlacement.Status__c)
	// 		&& ((newPlacement.Status__c != 'Geannuleerd' && newPlacement.Status__c != 'Beëindigd') 
	// 		&& (oldPlacement.Status__c == 'Geannuleerd' || oldPlacement.Status__c == 'Beëindigd'));
	// }

	// private void updateDossierActivePlacementCount(Map<Id, Decimal> placementsDeltaByEntityId) {
	// 	List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();
	// 	for (Dossier__c dossier : [SELECT Id, Candidate__c, Inkooprelatie__c, Verkooprelatie__c, Opdrachtgever__c, Active_or_future_placements_count__c FROM Dossier__c WHERE Candidate__c IN :placementsDeltaByEntityId.keySet() OR Inkooprelatie__c IN :placementsDeltaByEntityId.keySet() OR Verkooprelatie__c IN :placementsDeltaByEntityId.keySet() OR Opdrachtgever__c IN :placementsDeltaByEntityId.keySet()]) {
	// 		Id relatedEntityId = getRelatedEntityId(dossier);
	// 		Decimal count = placementsDeltaByEntityId.get(relatedEntityId);
	// 		if (count == null) {
	// 			count = placementsDeltaByEntityId.get(relatedEntityId);
	// 		}
	// 		if (count == null) {
	// 			count = placementsDeltaByEntityId.get(dossier.Verkooprelatie__c);
	// 		}
	// 		Decimal previousCount = dossier.Active_or_future_placements_count__c ?? 0;
	// 		dossier.Active_or_future_placements_count__c = previousCount + count;
	// 		dossiersToUpdate.add(dossier);
	// 	}
	// 	if (!dossiersToUpdate.isEmpty()) {
	// 		update dossiersToUpdate;
	// 	}
	// }

	// private void updatePlacementDelta(Map<Id, Decimal> placementsDeltaByEntityId, Id oldEntityId, Decimal delta) {
	// 	if (placementsDeltaByEntityId.containsKey(oldEntityId)) {
	// 		placementsDeltaByEntityId.put(oldEntityId, placementsDeltaByEntityId.get(oldEntityId) + delta);
	// 	} else {
	// 		placementsDeltaByEntityId.put(oldEntityId, delta);
	// 	}
	// }

	// private Map<Id, Id> getChangeMap(cxsrec__Placement__c oldPlacement, cxsrec__Placement__c newPlacement) {
	// 	Map<Id, Id> changeMap = new Map<Id, Id>();
	// 	if (oldPlacement.Inkooprelatie__c != newPlacement.Inkooprelatie__c) {
	// 		changeMap.put(oldPlacement.Inkooprelatie__c, newPlacement.Inkooprelatie__c);
	// 	}
	// 	if (oldPlacement.Verkooprelatie__c != newPlacement.Verkooprelatie__c) {
	// 		changeMap.put(oldPlacement.Verkooprelatie__c, newPlacement.Verkooprelatie__c);
	// 	}
	// 	if (oldPlacement.cxsrec__Candidate__c != newPlacement.cxsrec__Candidate__c) {
	// 		changeMap.put(oldPlacement.cxsrec__Candidate__c, newPlacement.cxsrec__Candidate__c);
	// 	}
	// 	if (oldPlacement.Opdrachtgever__c != newPlacement.Opdrachtgever__c) {
	// 		changeMap.put(oldPlacement.Opdrachtgever__c, newPlacement.Opdrachtgever__c);
	// 	}
	// 	return changeMap;
	// }

	// private Boolean relationChanged(cxsrec__Placement__c oldPlacement, cxsrec__Placement__c newPlacement) {
	// 	return (oldPlacement.Inkooprelatie__c != newPlacement.Inkooprelatie__c
	// 	|| oldPlacement.Verkooprelatie__c != newPlacement.Verkooprelatie__c
	// 	|| oldPlacement.cxsrec__Candidate__c != newPlacement.cxsrec__Candidate__c
	// 	|| oldPlacement.Opdrachtgever__c != newPlacement.Opdrachtgever__c);
	// }

	// private void addOrRemoveActivePlacementDossiers(List<cxsrec__Placement__c> placements, Boolean isAdding) {
	// 	Map<Id, Decimal> numPlacementsByEntityId = getCountAddedOrRemovedPlacements(placements);

	// 	System.debug('numPlacementsByEntityId: ' + numPlacementsByEntityId);
	// 	List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();
	// 	for (Dossier__c dossier : [SELECT Id, Candidate__c, Inkooprelatie__c, Verkooprelatie__c, Opdrachtgever__c, Active_or_future_placements_count__c FROM Dossier__c WHERE Candidate__c IN :numPlacementsByEntityId.keySet() OR Inkooprelatie__c IN :numPlacementsByEntityId.keySet() OR Verkooprelatie__c IN :numPlacementsByEntityId.keySet() OR Opdrachtgever__c IN :numPlacementsByEntityId.keySet()]) {
	// 		Id relatedEntityId = getRelatedEntityId(dossier);
	// 		Decimal absoluteCount = numPlacementsByEntityId.get(relatedEntityId);
	// 		System.debug('absoluteCount: ' + absoluteCount);
	// 		Decimal previousCount = dossier.Active_or_future_placements_count__c ?? 0;
	// 		System.debug('previousCount: ' + previousCount);
	// 		Decimal count = isAdding ? previousCount + absoluteCount : previousCount - absoluteCount;
	// 		Dossier__c dossierToUpdate = new Dossier__c(Id = dossier.Id, Active_or_future_placements_count__c = count);
	// 		dossiersToUpdate.add(dossierToUpdate);
	// 	}

	// 	System.debug('dossiersToUpdate: ' + dossiersToUpdate);

	// 	if (!dossiersToUpdate.isEmpty()) {
	// 		DeveloperUtils.printList(dossiersToUpdate);
	// 		update dossiersToUpdate;
	// 	}
	// }

	// private Map<Id, Decimal> getCountAddedOrRemovedPlacements(List<cxsrec__Placement__c> placements) {
	// 	Map<Id, Decimal> numPlacementsByEntityId = new Map<Id, Decimal>();
	// 	for (cxsrec__Placement__c placement : placements) {
	// 		if (placement.cxsrec__Candidate__c != null) {
	// 			if (numPlacementsByEntityId.containsKey(placement.cxsrec__Candidate__c)) {
	// 				numPlacementsByEntityId.put(placement.cxsrec__Candidate__c, numPlacementsByEntityId.get(placement.cxsrec__Candidate__c) + 1);
	// 			} else {
	// 				numPlacementsByEntityId.put(placement.cxsrec__Candidate__c, 1);
	// 			}
	// 		}

	// 		if (placement.Inkooprelatie__c != null) {
	// 			if (numPlacementsByEntityId.containsKey(placement.Inkooprelatie__c)) {
	// 				numPlacementsByEntityId.put(placement.Inkooprelatie__c, numPlacementsByEntityId.get(placement.Inkooprelatie__c) + 1);
	// 			} else {
	// 				numPlacementsByEntityId.put(placement.Inkooprelatie__c, 1);
	// 			}
	// 		}

	// 		if (placement.Verkooprelatie__c != null) {
	// 			if (numPlacementsByEntityId.containsKey(placement.Verkooprelatie__c)) {
	// 				numPlacementsByEntityId.put(placement.Verkooprelatie__c, numPlacementsByEntityId.get(placement.Verkooprelatie__c) + 1);
	// 			} else {
	// 				numPlacementsByEntityId.put(placement.Verkooprelatie__c, 1);
	// 			}
	// 		}

	// 		if (placement.Opdrachtgever__c != null && placement.Opdrachtgever__c != placement.Verkooprelatie__c) {
	// 			if (numPlacementsByEntityId.containsKey(placement.Opdrachtgever__c)) {
	// 				numPlacementsByEntityId.put(placement.Opdrachtgever__c, numPlacementsByEntityId.get(placement.Opdrachtgever__c) + 1);
	// 			} else {
	// 				numPlacementsByEntityId.put(placement.Opdrachtgever__c, 1);
	// 			}
	// 		}
	// 	}

	// 	return numPlacementsByEntityId;
	// }

	// public static void checkSendContractingPhaseCompletedMail(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap) {
	// 	Set<Id> placementIds = new Set<Id>();
		
	// 	for(Id placementId : newMap.keySet()) {
	// 		if(newMap.get(placementId).Contracting_phase_complete__c && !oldMap.get(placementId).Contracting_phase_complete__c) {
	// 			placementIds.add(placementId);
	// 		}
	// 	}
		
	// 	if(!placementIds.isEmpty()) {
	// 		DossierItemsMailHandler mailHandler = new DossierItemsMailHandler();
	// 		mailHandler.sendPlacementContractingPhaseCompleteEmails(placementIds);
	// 	}
	// }

	// private void createDossier() {
	// 	List<Dossier__c> dossiersToCreate = new List<Dossier__c>();

	// 	for (cxsrec__Placement__c pl: newList) {
	// 		dossiersToCreate.add(new Dossier__c(
	// 			Placement__c = pl.Id
	// 		));
	// 	}

	// 	insert dossiersToCreate;
	// }

	// private void deleteDossiersWithoutRelatedEntities(){
	// 	List<Dossier__c> dossiersToDelete = [
	// 		SELECT Id FROM Dossier__c WHERE 
	// 		Placement__c = null
	// 		AND Candidate__c = null
	// 		AND Inkooprelatie__c = null
	// 		AND Verkooprelatie__c = null
	// 		AND Opdrachtgever__c = null
	// 	];
	// 	delete dossiersToDelete;
	// }
 
	public static void getCandidateSearchName(List<cxsrec__Placement__c> newList){
		Set<Id> candidateIds = new Set<Id>();
		for(cxsrec__Placement__c placement : newList){
			if(placement.Candidate_Search_Name__c == null && placement.cxsrec__Candidate__c != null){
				candidateIds.add(placement.cxsrec__Candidate__c);
			}
		}
 
		if(candidateIds.size() > 0){
			Map<Id, cxsrec__cxsCandidate__c> candidateById = new Map<Id, cxsrec__cxsCandidate__c>([SELECT id, Name FROM cxsrec__cxsCandidate__c WHERE id IN :candidateIds]);
			for(cxsrec__Placement__c placement : newList){
				if(candidateById.containsKey(placement.cxsrec__Candidate__c)){
					placement.Candidate_Search_Name__c = candidateById.get(placement.cxsrec__Candidate__c).Name;
				}
			}
		}
	}
	
	// public static void updatewithVerkooprelatieData(List<cxsrec__Placement__c> newPlacements, Map<Id, cxsrec__Placement__c> oldPlacementMap) {
	// 	Set<Id> verkooprelatieIds = new Set<Id>();
	
	// 	for (cxsrec__Placement__c placement : newPlacements) {
	// 		if (placement.Verkooprelatie__c != oldPlacementMap.get(placement.Id).Verkooprelatie__c) {
	// 			verkooprelatieIds.add(placement.Verkooprelatie__c);
	// 		}
	// 	}

	// 	Map<Id, Verkooprelatie__c> verkooprelatieMap = verkooprelatieIds.isEmpty() ? 
	// 		new Map<Id, Verkooprelatie__c>() : 
	// 		new Map<Id, Verkooprelatie__c>(
	// 			[SELECT Id, Facturatievereisten__c,Administratie__c
	// 			 FROM Verkooprelatie__c WHERE Id IN :verkooprelatieIds]
	// 		);
	
	// 	List<cxsrec__Placement__c> placementsToUpdate = new List<cxsrec__Placement__c>();
	// 	for (cxsrec__Placement__c placement : newPlacements) {
	// 		if (placement.Verkooprelatie__c != oldPlacementMap.get(placement.Id).Verkooprelatie__c) {
	// 			Verkooprelatie__c verkooprelatie = verkooprelatieMap.get(placement.Verkooprelatie__c);
	// 			if (verkooprelatie != null) {
	// 				placementsToUpdate.add(new cxsrec__Placement__c(
	// 					Administratie__c = verkooprelatie.Administratie__c,
	// 					Id = placement.Id,
	// 					Facturatievereisten__c = verkooprelatie.Facturatievereisten__c
	// 				));
	// 			}
	// 		}
	// 	}
	
	// 	if (!placementsToUpdate.isEmpty()) {
	// 		update placementsToUpdate;
	// 	}
	// }


	// public static void setTimestamps(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	for(Id placementId : newMap.keySet()){
	// 		newMap.get(placementId).Timestamp_in_behandeling__c = newMap.get(placementId).Verwerkingsstatus__c == 'In behandeling' && oldMap.get(placementId).Verwerkingsstatus__c != 'In behandeling' ? Datetime.now() : newMap.get(placementId).Timestamp_in_behandeling__c;
	// 		newMap.get(placementId).Timestamp_valideren__c = newMap.get(placementId).Verwerkingsstatus__c == 'Valideren' && oldMap.get(placementId).Verwerkingsstatus__c != 'Valideren' ? Datetime.now() : newMap.get(placementId).Timestamp_valideren__c;
	// 		newMap.get(placementId).Timestamp_ter_ondertekening__c = newMap.get(placementId).Verwerkingsstatus__c == 'Ter ondertekening' && oldMap.get(placementId).Verwerkingsstatus__c != 'Ter ondertekening' ? Datetime.now() : newMap.get(placementId).Timestamp_ter_ondertekening__c;
	// 		newMap.get(placementId).Timestamp_gereed__c = newMap.get(placementId).Verwerkingsstatus__c == 'Gereed' && oldMap.get(placementId).Verwerkingsstatus__c != 'Gereed' ? Datetime.now() : newMap.get(placementId).Timestamp_gereed__c;
	// 	}
	// }

	
	public static void fillBasicFields(List<cxsrec__Placement__c> newList){
		getCandidateSearchName(newList);
		
		for(cxsrec__Placement__c p : newList){
			p.Verwachte_Einddatum__c = p.Verwachte_Einddatum__c == null ? p.HERO_End_date_placement__c : p.Verwachte_Einddatum__c;
			p.HERO_End_date_placement__c = p.HERO_End_date_placement__c == null ? p.Verwachte_Einddatum__c : p.HERO_End_date_placement__c;
			p.Uren_per_week_tekstueel__c = p.Uren_per_week_tekstueel__c == null && p.HERO_Hours_per_week_placement__c != null ? p.HERO_Hours_per_week_placement__c.intValue() + ' uur per week' : p.Uren_per_week_tekstueel__c;
			p.Functie_Deskundige__c = p.Functie_Deskundige__c == null ? p.HERO_Project_name_placement__c : p.Functie_Deskundige__c;
			p.Werkzaamheden_deskundige__c = p.Werkzaamheden_deskundige__c == null ? p.HERO_Project_description_placement__c : p.Werkzaamheden_deskundige__c;
			p.Inhurende_manager__c = p.Inhurende_manager__c == null ? p.HERO_Contact_person_account_placement__c : p.Inhurende_Manager__c;
			p.Contactpersoon_inhuur__c = p.Contactpersoon_inhuur__c == null ? p.HERO_Supplier_contact_placement__c : p.Contactpersoon_inhuur__c;
 
			p.Werkzaamheden_deskundige__c = Utility.richTextToArial14(p.Werkzaamheden_deskundige__c);
			p.Overige_bepalingen_Inkoop__c = Utility.richTextToArial14(p.Overige_bepalingen_Inkoop__c);
			p.Overige_bepalingen_Verkoop__c = Utility.richTextToArial14(p.Overige_bepalingen_Verkoop__c);
 
			p.Initial_billed_rate__c = p.Initial_billed_rate__c == null ? p.HERO_Billed_rate_per_hour_placement__c : p.Initial_billed_rate__c;
			p.Initial_hired_rate__c = p.Initial_hired_rate__c == null ? p.HERO_Hired_rate_per_hour_placement__c : p.Initial_hired_rate__c;
			p.Initial_hours_per_week__c = p.Initial_hours_per_week__c == null ? p.HERO_Hours_per_week_placement__c : p.Initial_hours_per_week__c;
			
			if((p.Status__c == 'Nieuw' && p.Actie__c == 'Gereed maken' && p.Verwerkingsstatus__c == 'Gereed') || (p.Contracted_hours_per_week__c == null && p.Status__c == 'Open')){
				p.Contracted_billed_rate__c = p.Contracted_billed_rate__c == null ? p.HERO_Billed_rate_per_hour_placement__c : p.Contracted_billed_rate__c;
				p.Contracted_hired_rate__c = p.Contracted_hired_rate__c == null ? p.HERO_Hired_rate_per_hour_placement__c : p.Contracted_hired_rate__c;
				p.Contracted_hours_per_week__c = p.Contracted_hours_per_week__c == null ? p.HERO_Hours_per_week_placement__c : p.Contracted_hours_per_week__c;
			}
 
			// //Profit is leading
			// p.HERO_End_date_placement__c = p.Profit_Planning_End_Date__c != null ? p.Profit_Planning_End_Date__c : p.HERO_End_date_placement__c;
			// p.HERO_Start_date_placement__c = p.Profit_Start_date__c != null ? p.Profit_Start_date__c : p.HERO_Start_date_placement__c;
		}
	}
 
	// @future
	// private static void updateConceptContractOnIds(List<Id> affectedPlacementIds) {
	// 	/* Separate from updateConceptContractOnPlacementUpdate because it needs to be a future and
	// 	futures can only take primitive data types. */
 
	// 	// Get a list of all contracts that are associated with one of the placements in this update */
	// 	List<Conga_Contract__c> contractsToUpdate = [
	// 		SELECT Id
	// 		FROM Conga_Contract__c
	// 		WHERE (
	// 		Type__c = 'Inkoop'
	// 		AND Status__c = 'Concept'
	// 		AND Plaatsing__c IN :affectedPlacementIds)
	// 	];
 
	// 	// Create map with contractId as key and Clause Bundle as value
	// 	if (contractsToUpdate.size() > 0) {
	// 		Map<Id, Set<Id>> clauseBundleByCongaContractId = new Map<Id, Set<Id>>();
	// 		Set<Id> clauseBundleId = new Set<Id>{LABEL.Hero_premium_clause_bundle_id};
 
	// 		for (Conga_Contract__c c: contractsToUpdate) {
	// 			clauseBundleByCongaContractId.put(c.id, clauseBundleId);
	// 		}
	// 		CongaContractTriggerHandler.insertManagedClausesContract(clauseBundleByCongaContractId);
	// 	}
	// }
 
	// public static void updateConceptContractOnPlacementUpdate(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	/* If a placement is updated and a Hero Premium fee is added, we need to make sure that change is
	// 	reflected in any contract concept(s) (if it exists). This means adding the hero premium Clause bundle.
 
	// 	NOT IMPLEMENTED: If the premium fee is removed, we do NOT remove the clause bundle (yet?)
 
	// 	// TODO: Throw error if contract(s) with different status?
	// 	*/
 
	// 	/* We only need Id's of placements where they premium fee used to be zero and isn't anymore in the new set */
 
		
	// 	List<Id> affectedPlacementIds = new List<Id>();
	// 	for (Id placementId: newMap.keySet()) {
	// 		if (oldMap.get(placementId).Hero_premium_fee__c == 0 && newMap.get(placementId).Hero_premium_fee__c > 0) {
	// 			// If a premium fee is added where there wasn't one before
	// 			affectedPlacementIds.add(placementId);
	// 		}
	// 	}
 
	// 	if (affectedPlacementIds.size() > 0) {
	// 		updateConceptContractOnIds(affectedPlacementIds);
	// 	}
	// }
 
	// public static void checkSendEndDateMail(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	if(checkEndDateMailEnabled() || Test.isRunningTest()){
	// 		Set<Id> idsToSend = new Set<Id>();
	// 		for(Id recordId : newMap.keySet()){
	// 			if((newMap.get(recordId).Profit_End_Date__c != null
	// 			&& oldMap.get(recordId).Profit_End_Date__c == null)
	// 			|| (newMap.get(recordId).Profit_End_Date__c != oldMap.get(recordId).Profit_End_Date__c)){
	// 				idsToSend.add(recordId);
	// 			}
	// 		}
	
	// 		if(idsToSend.size() > 0){
	// 			PlacementUtil.sendEndDateMail(idsToSend);
	// 		}
	// 	}
 
	// }
 
	// public static void checkSendToProfit(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	Set<Id> idsToCreate = new Set<Id>();
	// 	Set<Id> idsToUpdate = new Set<Id>();
 
	// 	ProfitUtil util = new ProfitUtil();
 
	// 	List<cxsrec__Placement__c> placementsToCreate = util.getPlacements(new List<Id>(newMap.keySet()));
 
	// 	for(cxsrec__Placement__c placement : placementsToCreate){
	// 		if(placement.Profit_Id__c == null
	// 		&& placement.Verkooprelatie__c != null
	// 		&& placement.Inkooprelatie__c != null
	// 		&& placement.cxsrec__Candidate__c != null
	// 		&& placement.cxsrec__Candidate__r.cxsrec__Nice_name__c != null
	// 		&& placement.cxsrec__Candidate__r.cxsrec__E_mail_address__c != null
	// 		&& placement.Verkooprelatie__r.Adres__CountryCode__s != null
	// 		&& placement.Verkooprelatie__r.Adres__Street__s != null
	// 		&& placement.Verkooprelatie__r.Adres__PostalCode__s != null
	// 		&& placement.Verkooprelatie__r.Adres__City__s != null
	// 		&& placement.Inkooprelatie__r.Adres__CountryCode__s != null
	// 		&& placement.Inkooprelatie__r.Adres__Street__s != null
	// 		&& placement.Inkooprelatie__r.Adres__PostalCode__s != null
	// 		&& placement.Inkooprelatie__r.Adres__City__s != null
	// 		&& placement.HERO_Start_date_placement__c != null
	// 		&& placement.HERO_End_date_placement__c != null
	// 		&& placement.HERO_Hired_rate_per_hour_placement__c != null
	// 		&& placement.HERO_Billed_rate_per_hour_placement__c != null
	// 		&& placement.HERO_Hours_per_week_placement__c != null
	// 		&& placement.Verwachte_Einddatum__c != null){
	// 			idsToCreate.add(placement.Id);
	// 		}
	// 	}
 
	// 	for(Id recordId : newMap.keySet()){
	// 		if(newMap.get(recordId).Profit_Id__c != null &&
	// 			(newMap.get(recordId).HERO_End_date_placement__c != oldMap.get(recordId).HERO_End_date_placement__c
	// 			|| newMap.get(recordId).Verkooprelatie__c != oldMap.get(recordId).Verkooprelatie__c
	// 			|| newMap.get(recordId).HERO_Team__c != oldMap.get(recordId).HERO_Team__c
	// 			|| newMap.get(recordId).Vestiging__c != oldMap.get(recordId).Vestiging__c
	// 			|| newMap.get(recordId).Opdrachtgever__c != oldMap.get(recordId).Opdrachtgever__c
	// 			|| newMap.get(recordId).Administratie__c != oldMap.get(recordId).Administratie__c
	// 			|| newMap.get(recordId).HERO_Hired_rate_per_hour_placement__c != oldMap.get(recordId).HERO_Hired_rate_per_hour_placement__c
	// 			|| newMap.get(recordId).HERO_Billed_rate_per_hour_placement__c != oldMap.get(recordId).HERO_Billed_rate_per_hour_placement__c
	// 			|| newMap.get(recordId).HERO_Hours_per_week_placement__c != oldMap.get(recordId).HERO_Hours_per_week_placement__c
	// 			|| newMap.get(recordId).Inkooprelatie__c != oldMap.get(recordId).Inkooprelatie__c
	// 			|| newMap.get(recordId).cxsrec__Candidate__c != oldMap.get(recordId).cxsrec__Candidate__c
	// 			|| newMap.get(recordId).Functie_Deskundige__c != oldMap.get(recordId).Functie_Deskundige__c
	// 			|| newMap.get(recordId).HERO_Place_location_of_the_job_placement__c != oldMap.get(recordId).HERO_Place_location_of_the_job_placement__c
	// 			//|| newMap.get(recordId).Werkzaamheden_deskundige__c != oldMap.get(recordId).Werkzaamheden_deskundige__c
	// 			|| newMap.get(recordId).RecordTypeId != oldMap.get(recordId).RecordTypeId
	// 			|| newMap.get(recordId).Inhurende_Manager__c != oldMap.get(recordId).Inhurende_Manager__c
	// 			|| newMap.get(recordId).Goedkeurder_contract_opdrachtgever__c != oldMap.get(recordId).Goedkeurder_contract_opdrachtgever__c
	// 			|| newMap.get(recordId).Tekenbevoegde_opdrachtgever__c != oldMap.get(recordId).Tekenbevoegde_opdrachtgever__c
	// 			|| newMap.get(recordId).Goedkeurder_contract_inhuur__c != oldMap.get(recordId).Goedkeurder_contract_inhuur__c
	// 			|| newMap.get(recordId).Tekenbevoegde_inhuur__c != oldMap.get(recordId).Tekenbevoegde_inhuur__c
	// 			|| newMap.get(recordId).Tariefsbijzonderheden__c != oldMap.get(recordId).Tariefsbijzonderheden__c
	// 			|| newMap.get(recordId).Verwachte_Einddatum__c != oldMap.get(recordId).Verwachte_Einddatum__c
	// 		)){
	// 			idsToUpdate.add(recordId);
	// 		}
	// 	}
 
	// 	List<Async_Request__c> asyncRequestList = new List<Async_Request__c>();
 
	// 	if(idsToCreate.size() > 0){
	// 		AsyncUtil.runAsyncScript(idsToCreate, 'ProfitNewProjectRequest');
	// 	}
		
	// 	if(idsToUpdate.size() > 0){
	// 		AsyncUtil.runAsyncScript(idsToUpdate, 'ProfitUpdateProjectRequest');
	// 	}
	// }
 
	// public static void checkSendToBC(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	Set<Id> idsToCreate = new Set<Id>();
	// 	Set<Id> idsToUpdate = new Set<Id>();
	// 	Set<Id> idsToUpdateJobPrices = new Set<Id>();
  
	// 	for(cxsrec__Placement__c placement : newMap.values()){
	// 		if(placement.Business_Central_Id__c == null
	// 		&& placement.Profit_Id__c != null){
	// 			idsToCreate.add(placement.Id);
	// 		}
	// 	}
 
	// 	Set<String> changedFields = new Set<String>();
	// 	for(Id recordId : newMap.keySet()){
	// 		changedFields.addAll(placementHasChanged(newMap.get(recordId), oldMap.get(recordId)));
	// 		if (newMap.get(recordId).Business_Central_Id__c != null && changedFields.size() > 0){

	// 			idsToUpdate.add(recordId);

	// 			if(changedFields.contains('HERO_Hired_rate_per_hour_placement__c') 
	// 			|| changedFields.contains('HERO_Billed_rate_per_hour_placement__c')
	// 			|| changedFields.contains('Datum_start_nieuwe_tarieven__c')
	// 			|| changedFields.contains('Nieuw_tarief_inkoop__c')
	// 			|| changedFields.contains('Nieuw_tarief_verkoop__c')
	// 			){
	// 				idsToUpdateJobPrices.add(recordId);
	// 			} 
	// 		}
	// 	}
 
	// 	if(idsToCreate.size() > 0){
	// 		AsyncUtil.runAsyncScript(idsToCreate, 'BCNewProjectRequest', 'Aangemaakt');
	// 	}
		
	// 	if(idsToUpdate.size() > 0){
	// 		AsyncUtil.runAsyncScript(idsToUpdate, 'BCUpsertProject', String.join(new List<String>(changedFields), ', '));
	// 	}

	// 	if(idsToUpdateJobPrices.size() > 0){
	// 		AsyncUtil.runAsyncScript(idsToUpdateJobPrices, 'BCUpsertJobPrices', String.join(new List<String>(changedFields), ', '));
	// 	}
	// }

	// private static Set<String> placementHasChanged(cxsrec__Placement__c newPlacement, cxsrec__Placement__c oldPlacement){
	// 	Set<String> changedFields = new Set<String>();
	// 	Set<String> fieldsToCompare = new Set<String>{
	// 		'HERO_End_date_placement__c', 'Verkooprelatie__c', 'HERO_Team__c', 'Vestiging__c', 'Opdrachtgever__c',
	// 		'Administratie__c', 'HERO_Hired_rate_per_hour_placement__c', 'Drempelwaarde_uren__c',
	// 		'HERO_Billed_rate_per_hour_placement__c', 'HERO_Hours_per_week_placement__c', 'Inkooprelatie__c', 'cxsrec__Candidate__c',
	// 		'Functie_Deskundige__c', 'HERO_Place_location_of_the_job_placement__c', 'Werkzaamheden_deskundige__c', 'RecordTypeId', 'Inhurende_Manager__c',
	// 		'Goedkeurder_contract_opdrachtgever__c', 'Tekenbevoegde_opdrachtgever__c', 'Goedkeurder_contract_inhuur__c',
	// 		'Tekenbevoegde_inhuur__c', 'Tariefsbijzonderheden__c', 'Verwachte_Einddatum__c', 'HERO_Start_date_placement__c',
	// 		'Contract_manager__c', 'Urenregistratie_via__c', 'Inkoopmarge_fee__c', 'InkMarFeeLeverancier__c', 'Fee_leverancier__c',
	// 		'InkMarFee2Leverancier__c', 'Fee_tweede_leverancier__c', 'Geen_BTW_op_uren__c', 'Alleen_verkoopmarge_fee__c',
	// 		'Nieuw_tarief_verkoop__c', 'SOW__c', 'Hero_premium_fee__c', 'Hero_Premium_items__c',
	// 		'Werkelijke_einddatum__c', 'Facturatievereisten__c', 'Reiskosten__c', 'Reiskosten_bedrag__c',
	// 		'Overige_vergoedingen__c', 'Grootboekrekening__c', 'Kostenplaats__c', 'Nieuw_tarief_inkoop__c',
	// 		'Datum_start_nieuwe_tarieven__c'
	// 		};

	// 	for(String field : fieldsToCompare) {
	// 		if(newPlacement.get(field) != oldPlacement.get(field)) {
	// 			if(((field != 'HERO_Hired_rate_per_hour_placement__c' && field != 'HERO_Billed_rate_per_hour_placement__c') || newPlacement.Status__c == 'Nieuwe plaatsing')
	// 			&& ((field != 'Datum_start_nieuwe_tarieven__c' && field != 'Nieuw_tarief_inkoop__c' && field != 'Nieuw_tarief_verkoop__c') || (newPlacement.get(field) != null))) {
	// 				changedFields.add(field);
	// 			}
	// 		}
	// 	}

	// 	return changedFields;
	// }
 
	// public static void checkContractCreation(List<cxsrec__Placement__c> newPlacements, Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	List<cxsrec__Placement__c> relevantPlacementsToCreateNew = new List<cxsrec__Placement__c>();
	// 	Set<Id> placementIdsToCreateNew = new Set<Id>();
	// 	Set<Id> verkooprelatieIds = new Set<Id>();
 
	// 	Map<Id, cxsrec__Placement__c> relevantPlacementsVerlengingById = new Map<Id, cxsrec__Placement__c>();
 
	// 	for (cxsrec__Placement__c placement : newPlacements) {
	// 		if(placement.Nieuwe_Startdatum__c != oldMap.get(placement.Id).Nieuwe_Startdatum__c && placement.Nieuwe_Startdatum__c != null){
	// 			relevantPlacementsVerlengingById.put(placement.Id, placement);
	// 		}else if (placement.Gevalideerd_door_contracts_op__c != null) {
	// 			relevantPlacementsToCreateNew.add(placement);
	// 			verkooprelatieIds.add(placement.Verkooprelatie__c);
	// 			placementIdsToCreateNew.add(placement.Id);
	// 		}
	// 	}
 
	// 	if(relevantPlacementsToCreateNew.size() > 0){
	// 		PlacementUtil.generateFirstContracts(relevantPlacementsToCreateNew, placementIdsToCreateNew, false);
	// 	}
	// 	if(relevantPlacementsVerlengingById.size() > 0){
	// 		PlacementUtil.generateVerlengingsContracten(relevantPlacementsVerlengingById);
	// 	}
	// }
 
	// public static void checkCreatePlatformEvent(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	List<Placement_Event__e> placementsEventsToCreate = new List<Placement_Event__e>();
	// 	List<cxsrec__Placement__c> placementsToUpdate = new List<cxsrec__Placement__c>();
	// 	List<Id> idsToProcess = new List<Id>();
 
	// 	for(Id recordId : newMap.keySet()){
	// 		cxsrec__Placement__c newPlacement = newMap.get(recordId);
	// 		cxsrec__Placement__c oldPlacement = oldMap != null ? oldMap.get(recordId) : new cxsrec__Placement__c();
 
	// 		if(newPlacement.Platform_event_type__c != null
	// 		&& newPlacement.cxsrec__Account__c != null
	// 		&& newPlacement.HERO_Extra_portal_information__c != null){
	// 			idsToProcess.add(recordId);
	// 		}
	// 	}
		

	// 	// Giant piece of code to map ContentVersion.VersionData with Placement ID
	// 	Map<Id, Id> contentVersionIdPerPlacementId = new Map<Id, Id>();

	// 	// Get contracts
	// 	Map<Id, Conga_Contract__c> contracts = new Map<Id, Conga_Contract__c>([SELECT Id FROM Conga_Contract__c WHERE Plaatsing__c IN :idsToProcess AND Type__c = 'Verkoop']);

	// 	if(!contracts.isEmpty()){
	// 		// Get signed transactions
	// 		List<APXT_CongaSign__Transaction__c> signedTransactions = [SELECT Id, Parent_a2S__r.Plaatsing__c FROM APXT_CongaSign__Transaction__c WHERE Parent_a2S__c IN :contracts.keyset() AND APXT_CongaSign__Status__c = 'COMPLETE'];

	// 		if(!signedTransactions.isEmpty()){
	// 			// Map placement ids to transaction ids
	// 			Map<Id, Id> placementIdPerTransactionId = new Map<Id, Id>();
				
	// 			for(APXT_CongaSign__Transaction__c trans :signedTransactions){
	// 				placementIdPerTransactionId.put(trans.Id, trans.Parent_a2S__r.Plaatsing__c);
	// 			}

	// 			if(!placementIdPerTransactionId.isEmpty()){
	// 				// Get document links
	// 				List<ContentDocumentLink> documentLinks = [SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId IN :placementIdPerTransactionId.keyset() AND ContentDocument.Title LIKE 'Deelovereenkomst Verhuur%'];

	// 				if(!documentLinks.isEmpty()){
	// 					// In beetween map. Here we combine placement id with contentdocument id
	// 					// To later combine placement id with versiondata based on contentdocument id
	// 					Map<Id, Id> placementIdPerContentDocumentId = new Map<Id, Id>();

	// 					for(ContentDocumentLink documentLink : documentLinks){
	// 						placementIdPerContentDocumentId.put(documentLink.ContentDocumentId, placementIdPerTransactionId.get(documentLink.LinkedEntityId));
	// 					}

	// 					// Get latest documents
	// 					List<ContentVersion> contentVersions = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN :placementIdPerContentDocumentId.keySet() ORDER BY ContentModifiedDate DESC];

	// 					if(!contentVersions.isEmpty()){
	// 						for(ContentVersion contentVersion : contentVersions){
	// 							// Fill map with placement ID from placementIdPerContentDocumentId and contentVersion.Id
	// 							// But only if it doesn't exist in the map. Otherwise you'll overwrite the latest contentVersion with an older one
	// 							if(contentVersionIdPerPlacementId.get(placementIdPerContentDocumentId.get(contentVersion.ContentDocumentId)) == null){
	// 								contentVersionIdPerPlacementId.put(placementIdPerContentDocumentId.get(contentVersion.ContentDocumentId), contentVersion.Id);
	// 							}
	// 						}
	// 					}
	// 				}
	// 			}
	// 		}
	// 	}
 
	// 	if(!idsToProcess.isEmpty()){
	// 		for(cxsrec__Placement__c placement : getPlacements(idsToProcess, false)){
	// 			/*if(placement.cxsrec__Account__c != null
	// 			&& placement.cxsrec__Account__r.Name != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Address_line_1__c != null
	// 			&& placement.HERO_Billed_rate_per_hour_placement__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__First_name__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Last_name__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Last_name_prefix__c != null
	// 			&& placement.cxsrec__Candidate__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Town_city__c != null
	// 			&& placement.Kostenplaats__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Country__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Date_of_birth__c != null
	// 			&& placement.Werkelijke_einddatum__c != null
	// 			&& placement.Verwachte_einddatum__c != null
	// 			&& placement.HERO_End_date_placement__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Gender__c != null
	// 			&& placement.Grootboekrekening__c != null
	// 			&& placement.HERO_Hired_rate_per_hour_placement__c != null
	// 			&& placement.HERO_Hours_per_week_placement__c != null
	// 			&& placement.HERO_Place_location_of_the_job_placement__c != null
	// 			&& placement.HERO_Margin_Placement__c != null
	// 			&& placement.HERO_Notice_period_placement__c != null
	// 			&& placement.Overige_vergoedingen__c != null
	// 			&& placement.HERO_Other_relevant_details_placement__c != null
	// 			&& placement.Betaaltermijn_Tekst__c != null
	// 			&& placement.cxsrec__Candidate__r.cxsrec__Postcode__c != null
	// 			&& placement.Functie_Deskundige__c != null
	// 			&& placement.Werkzaamheden_deskundige__c != null
	// 			&& placement.Tariefsbijzonderheden__c != null
	// 			&& placement.HERO_Start_date_placement__c != null
	// 			&& placement.Status__c != null
	// 			&& placement.Reiskosten_bedrag__c != null
	// 			&& placement.Reiskosten__c != null){*/
	// 				Placement_Event__e placementEvent = new Placement_Event__e(
	// 					Account_Id__c = placement.cxsrec__Account__c,
	// 					Account_String__c = placement.cxsrec__Account__r.Name,
	// 					Address__c = placement.cxsrec__Candidate__r.cxsrec__Address_line_1__c,
	// 					Billed_Rate_Per_Hour__c = placement.HERO_Billed_rate_per_hour_placement__c,
	// 					Candidate_First_Name__c = placement.cxsrec__Candidate__r.cxsrec__First_name__c,
	// 					Candidate_Last_Name__c = placement.cxsrec__Candidate__r.cxsrec__Last_name__c,
	// 					Candidate_Preposition__c = placement.cxsrec__Candidate__r.cxsrec__Last_name_prefix__c,
	// 					Candidate__c = placement.cxsrec__Candidate__c,
	// 					City__c = placement.cxsrec__Candidate__r.cxsrec__Town_city__c,
	// 					Cost_Center__c = placement.Kostenplaats__c,
	// 					Country__c = placement.cxsrec__Candidate__r.cxsrec__Country__c,
	// 					Date_Of_Birth__c = placement.cxsrec__Candidate__r.cxsrec__Date_of_birth__c,
	// 					End_Date_Actual__c = placement.Werkelijke_einddatum__c,
	// 					End_Date_Expected__c = placement.Verwachte_einddatum__c,
	// 					End_Date_Planned__c = placement.HERO_End_date_placement__c,
	// 					Event_Type__c = newMap.get(placement.Id).Platform_event_type__c,
	// 					Extra_Portal_Information__c = placement.HERO_Extra_portal_information__c,
	// 					Gender__c = placement.cxsrec__Candidate__r.cxsrec__Gender__c,
	// 					General_Ledger__c = placement.Grootboekrekening__c,
	// 					Hired_Rate_Per_Hour__c = placement.HERO_Hired_rate_per_hour_placement__c,
	// 					Hour_Registration_Tool__c = placement.Urenregistratie_via__c,
	// 					Hours_Per_Week__c = placement.HERO_Hours_per_week_placement__c,
	// 					Initials__c = placement.cxsrec__Candidate__r.cxsrec__Initials__c,
	// 					Job_Application_Source__c = placement.Inschrijving__r.Source__c,
	// 					Job_Location__c = placement.HERO_Place_location_of_the_job_placement__c,
	// 					Job_Name__c = placement.HERO_Job_placement__r.Name,
	// 					Margin__c = placement.HERO_Margin_Placement__c,
	// 					Notice_Period__c = placement.HERO_Notice_period_placement__c,
	// 					Other_Fees__c = placement.Overige_vergoedingen__c,
	// 					Other_Relevant_Details__c = placement.HERO_Other_relevant_details_placement__c,
	// 					Payment_Period_Text__c = placement.Betaaltermijn_Tekst__c,
	// 					Placement_Id__c = placement.Id,
	// 					Postal_Code__c = placement.cxsrec__Candidate__r.cxsrec__Postcode__c,
	// 					Professional_Function__c = placement.HERO_Job_placement__r.HERO_Customer_Job_Name__c,
	// 					Professional_Responsibilities__c = placement.Werkzaamheden_deskundige__c,
	// 					Rate_Details__c = placement.Tariefsbijzonderheden__c,
	// 					Signed_Contract__c = contentVersionIdPerPlacementId.get(placement.Id) ?? null,
	// 					Start_Date__c = placement.HERO_Start_date_placement__c,
	// 					Status__c = placement.Status__c,
	// 					Travel_Costs_Amount__c = placement.Reiskosten_bedrag__c,
	// 					Travel_Costs__c = placement.Reiskosten__c,
	// 					Vendor_name__c = placement.Inkooprelatie__r.Name
	// 				);
 
	// 				cxsrec__Placement__c updatedPlacement = new cxsrec__Placement__c(
	// 					Id = placement.Id,
	// 					Platform_Event_First_Publish_DateTime__c = placement.Platform_Event_First_Publish_DateTime__c ?? System.now(),
	// 					Platform_Event_Last_Publish_DateTime__c = System.now(),
	// 					Platform_event_type__c = null
	// 				);
					
	// 				placementsToUpdate.add(updatedPlacement);
	// 				placementsEventsToCreate.add(placementEvent);
	// 			//}
	// 		}
 
	// 		if(!placementsEventsToCreate.isEmpty()){
	// 			// Call method to publish events
	// 			List<Database.SaveResult> srList = EventBus.publish(placementsEventsToCreate);
	// 			// Inspect publishing result
	// 			for(Database.SaveResult sr : srList){
	// 				if (sr.isSuccess()) {
	// 					System.debug('Successfully published event.');
 
	// 					System.debug('sr');
	// 					System.debug(sr.getId());
	// 				} else {
	// 					for(Database.Error err : sr.getErrors()) {
	// 						System.debug('Error returned: ' + err.getStatusCode() + ' - ' + err.getMessage());
	// 					}
	// 				}
	// 			}
				
	// 			if(!placementsToUpdate.isEmpty()){
	// 				update placementsToUpdate;
	// 			}
	// 		}
	// 	}
	// }
 
	// private static Boolean checkEndDateMailEnabled(){
	// 	List<Apex_Switch__mdt> BCConnectorSwitch = [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'MailDefinitieveEinddatum'];
	// 	return BCConnectorSwitch[0].Enabled__c;
	// }

	// public static void checkUpdateYoobiProject(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	Set<Id> idsToUpsert = new Set<Id>();
 
	// 	List<cxsrec__Placement__c> placementsToCreate = [
	// 		SELECT Id, 
	// 			Urenregistratie_via__c, 
	// 			cxsrec__Candidate__r.Yoobi_deactivate_date__c, 
	// 			Werkelijke_Einddatum__c, 
	// 			Verwachte_EindDatum__c, 
	// 			HERO_Start_date_placement__c, 
	// 			Niet_deactiveren_in_Yoobi__c,
	// 			cxsrec__Candidate__r.Profit_Id__c, 
	// 			cxsrec__Candidate__r.cxsrec__E_mail_address__c, 
	// 			Uren_accorderen_door__c, 
	// 			Uren_accorderen_door__r.Email,
	// 			Profit_Id__c
	// 		FROM cxsrec__Placement__c 
	// 		WHERE Id IN :newMap.keySet()
	// 	];
 
	// 	Set<String> fieldsToCompare = new Set<String>{
	// 		'Verwachte_Einddatum__c', 'Werkelijke_Einddatum__c', 'HERO_Start_date_placement__c', 'Niet_deactiveren_in_Yoobi__c', 'Urenregistratie_via__c'
	// 	};
		
	// 	for(cxsrec__Placement__c placement : placementsToCreate){
	// 		if(YoobiCall.placementIsReadyToBeUpsertedInYoobi(placement)
	// 		&& (placement.cxsrec__Candidate__r.Yoobi_deactivate_date__c >= Date.today().addDays(-30) || placement.cxsrec__Candidate__r.Yoobi_deactivate_date__c == null)
	// 		&& Utility.hasChanged(fieldsToCompare, placement, oldMap.get(placement.Id))){	
	// 			idsToUpsert.add(placement.Id);
	// 		}
	// 	}
 
	// 	List<Async_Request__c> asyncRequestList = new List<Async_Request__c>();
 
	// 	if(idsToUpsert.size() > 0){
	// 		AsyncUtil.runAsyncScript(idsToUpsert, 'YoobiProjectRequest');
	// 	}
	// }

	// public static void setYoobiDeactivateDate(Map<Id, cxsrec__Placement__c> newMap, Map<Id, cxsrec__Placement__c> oldMap){
	// 	List<cxsrec__cxsCandidate__c> candidatesToUpdate = new List<cxsrec__cxsCandidate__c>();
	// 	for(Id placementId : newMap.keySet()){
	// 		cxsrec__Placement__c placement = newMap.get(placementId);
	// 		cxsrec__Placement__c oldPlacement = oldMap.get(placementId);

	// 		if(placement.Werkelijke_einddatum__c != oldPlacement.Werkelijke_einddatum__c && placement.Urenregistratie_via__c == 'Yoobi' && placement.Werkelijke_einddatum__c != null){
	// 			cxsrec__cxsCandidate__c candidate = new cxsrec__cxsCandidate__c(
	// 				Id = placement.cxsrec__Candidate__c,
	// 				Yoobi_deactivate_date__c = placement.Werkelijke_einddatum__c.addDays(30)
	// 			);
	// 			candidatesToUpdate.add(candidate);
	// 		}
	// 	}

	// 	if(!candidatesToUpdate.isEmpty()){
	// 		update candidatesToUpdate;
	// 	}
	// }
 
	// public static List<cxsrec__Placement__c> getPlacements(List<Id> placementIds, Boolean checkBC){
	// 	String queryString = 'SELECT '
	// 			+ 'Id, cxsrec__Candidate__r.cxsrec__Nice_name__c, RecordTypeId,'
	// 			+ 'HERO_Start_date_placement__c, HERO_End_date_placement__c, HERO_Team__c, Vestiging__c, Name, Tariefsbijzonderheden__c,'
	// 			+ 'HERO_Billed_rate_per_hour_placement__c, HERO_Hired_rate_per_hour_placement__c, Functie_Deskundige__c,'
	// 			+ 'HERO_Hours_per_week_placement__c, HERO_Place_location_of_the_job_placement__c, Werkzaamheden_deskundige__c,'
	// 			+ 'Verkooprelatie__r.Adres__CountryCode__s, Grootboekrekening__c, Kostenplaats__c,'
	// 			+ 'Verkooprelatie__r.Adres__Street__s,Verkooprelatie__r.Adres__PostalCode__s,Verkooprelatie__r.Maximale_aansprakelijkheid__c,'
	// 			+ 'Verkooprelatie__r.Adres__City__s, Verkooprelatie__r.Name, Inkooprelatie__r.Adres__CountryCode__s, Inkooprelatie__r.NEN_Code__c,'
	// 			+ 'Inkooprelatie__r.Adres__Street__s, Inkooprelatie__r.Adres__PostalCode__s, Inkooprelatie__r.Adres__City__s,'
	// 			+ 'Inkooprelatie__r.Name, Opdrachtgever__r.Name, cxsrec__Candidate__r.cxsrec__First_name__c, cxsrec__Candidate__r.cxsrec__Last_name__c,'
	// 			+ 'cxsrec__Candidate__r.cxsrec__Last_name_prefix__c, Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c, Verkooprelatie__r.Hoogte_Bedrijfsaansprakelijkheidsverz__c,'
	// 			+ 'Inkooprelatie__r.G_rekening__c, Inkooprelatie__r.G_rekening_percentage__c, Inhurende_Manager__c, Inhurende_manager__r.FirstName,'
	// 			+ 'Inhurende_manager__r.Lastname, Inhurende_manager__r.Tel__c, Inhurende_manager__r.Email,'
	// 			+ 'cxsrec__Candidate__r.cxsrec__mobilePhone__c, cxsrec__Candidate__r.cxsrec__E_mail_address__c, Verkooprelatie__r.Afhandeling_contract__c,'
	// 			+ 'Goedkeurder_contract_opdrachtgever__c, Goedkeurder_contract_opdrachtgever__r.FirstName, Goedkeurder_contract_opdrachtgever__r.Lastname,'
	// 			+ 'Goedkeurder_contract_opdrachtgever__r.Tel__c, Goedkeurder_contract_opdrachtgever__r.Email, Goedkeurder_contract_inhuur__r.FirstName,'
	// 			+ 'Goedkeurder_contract_inhuur__r.LastName, Goedkeurder_contract_inhuur__r.Tel__c, Goedkeurder_contract_inhuur__r.Email,'
	// 			+ 'Tekenbevoegde_opdrachtgever__c, Goedkeurder_contract_inhuur__c, Tekenbevoegde_opdrachtgever__r.FirstName, Tekenbevoegde_opdrachtgever__r.Lastname,'
	// 			+ 'Tekenbevoegde_opdrachtgever__r.Tel__c, Tekenbevoegde_opdrachtgever__r.Email, Tekenbevoegde_inhuur__c, Tekenbevoegde_inhuur__r.FirstName, '
	// 			+ 'Tekenbevoegde_inhuur__r.Lastname, Tekenbevoegde_inhuur__r.Tel__c, Tekenbevoegde_inhuur__r.Email,'
	// 			+ 'Inkooprelatie__r.KVK_Nummer__c, Verwachte_Einddatum__c, Business_Central_Id__c, Verkooprelatie__r.Business_Central_Id__c,'
	// 			+ 'cxsrec__Candidate__r.Business_Central_Id__c, Inkooprelatie__r.Business_Central_Id__c,'
	// 			+ 'Opdrachtgever__r.Business_Central_Id__c, Profit_Id__c, Verwerkingsstatus__c, Actie__c, Status__c, Werkelijke_einddatum__c,'
	// 			+ 'HERO_Margin_Placement__c, HERO_Notice_period_placement__c, Overige_vergoedingen__c, HERO_Other_relevant_details_placement__c, Betaaltermijn_Tekst__c,'
	// 			+ 'cxsrec__Start_date__c, Reiskosten__c, Reiskosten_bedrag__c, Platform_Event_First_Publish_DateTime__c, Platform_Event_Last_Publish_DateTime__c,'
	// 			+ 'cxsrec__Account__c, cxsrec__Account__r.Name, cxsrec__Candidate__r.cxsrec__Gender__c, cxsrec__Candidate__r.cxsrec__Date_of_birth__c,'
	// 			+ 'cxsrec__Candidate__r.cxsrec__Country__c, cxsrec__Candidate__r.cxsrec__Address_line_1__c, cxsrec__Candidate__r.cxsrec__Postcode__c, cxsrec__Candidate__r.cxsrec__Town_city__c,'
	// 			+ 'HERO_Job_placement__r.Name, HERO_Job_placement__r.HERO_Customer_Job_Name__c, HERO_Extra_portal_information__c, cxsrec__Candidate__r.cxsrec__Initials__c, Inschrijving__r.Source__c, Urenregistratie_via__c'
	// 		+ ' FROM '
	// 			+ 'cxsrec__Placement__c'
	// 		+ ' WHERE '
	// 			+ 'Id IN :placementIds';
 
	// 	if(checkBC == true){
	// 		queryString += ' AND Business_Central_Id__c = null';
	// 	}
 
	// 	List<cxsrec__Placement__c> placements;
 
	// 	try {
	// 		placements = Database.query(queryString);
	// 	} catch (Exception e) {
	// 		// Handle the exception
	// 		System.debug('An error occurred: ' + e.getMessage());
	// 	}
 
	// 	return placements;
	// }

	// private Id getRelatedEntityId(Dossier__c dossier) {
	// 	if (dossier.Candidate__c != null) {
	// 		return dossier.Candidate__c;
	// 	}
	// 	if (dossier.Inkooprelatie__c != null) {
	// 		return dossier.Inkooprelatie__c;
	// 	}
	// 	if (dossier.Verkooprelatie__c != null) {
	// 		return dossier.Verkooprelatie__c;
	// 	}
	// 	if (dossier.Opdrachtgever__c != null) {
	// 		return dossier.Opdrachtgever__c;
	// 	}
	// 	return null;
	// }
}