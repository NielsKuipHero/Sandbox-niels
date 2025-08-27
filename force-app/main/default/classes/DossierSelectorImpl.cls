public with sharing class DossierSelectorImpl implements DossierSelector {
	public Map<Id, Dossier__c> getDossiersByVendorId(Set<Id> vendorIds) {
		List<Dossier__c> dossiers = getDossiersFilterVendorIds(vendorIds);
		
		Map<Id, Dossier__c> dossiersByVendorId = new Map<Id, Dossier__c>();
		for (Dossier__c dossier : dossiers) {
			dossiersByVendorId.put(dossier.Account__c, dossier);
		}
		return dossiersByVendorId;
	}

	private List<Dossier__c> getDossiersFilterVendorIds(Set<Id> vendorIds) {
		return [
			SELECT Id, Account__c, 
			Prof_liability_insurance_required__c, 
			Business_liability_insurance_required__c, 
			Business_liability_min_incident_coverage__c, 
			Business_liability_min_yearly_coverage__c, 
			Prof_liability_min_incident_coverage__c, 
			Prof_liability_min_yearly_coverage__c
			FROM Dossier__c
			WHERE Account__c IN :vendorIds
		];
	}

	public void updateDossiers(List<Dossier__c> dossiers) {
		update dossiers;
	}

	public void updateDossierPhaseInfos(List<Dossier_phase_info__c> phaseInfos) {
		update phaseInfos;
	}

	public void insertDossiers(List<Dossier__c> dossiers) {
		insert dossiers;
	}

	public void insertDossierPhaseInfos(List<Dossier_phase_info__c> dossierPhaseInfos) {
		insert dossierPhaseInfos;
	}

	public void deleteDossiers(List<Dossier__c> dossiers) {
		delete dossiers;
	}

	public void deleteDossiers(Set<Id> dossierIds) {
		List<Dossier__c> dossiersToDelete = new List<Dossier__c>();
		for (Id dossierId : dossierIds) {
			dossiersToDelete.add(new Dossier__c(Id = dossierId));
		}
		delete dossiersToDelete;
	}

	public void createDossiersFromPlacements(Set<Id> placementIds) {
		List<Dossier__c> dossiersToCreate = new List<Dossier__c>();
		for (Id placementId : placementIds) {
			dossiersToCreate.add(new Dossier__c(NPlacement__c = placementId));
		}
		this.insertDossiers(dossiersToCreate);
	}

	public List<Dossier__c> getDossiersActiveOrFuturePlacementCount(Set<Id> relatedEntityIds) {
		List<Dossier__c> dossiers = [
			SELECT Id, Related_entity_id__c, Active_or_future_placements_customer__c, Active_or_future_placements_vendor__c, 
				   Active_or_future_placements_broker__c, Active_or_future_placements_professional__c, Active_or_future_placements_margin_only__c
			FROM Dossier__c 
			WHERE Related_entity_id__c IN :relatedEntityIds
		];

		return dossiers;
	}

	public Map<Id, Dossier__c> getDossiersActiveOrFuturePlacementCountByEntityId(Set<Id> relatedEntityIds) {
		List<Dossier__c> dossiers = this.getDossiersActiveOrFuturePlacementCount(relatedEntityIds);
		Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>();
		for (Dossier__c dossier : dossiers) {
			dossiersByEntityId.put(dossier.Related_entity_id__c, dossier);
		}
		return dossiersByEntityId;
	}

	public List<Dossier__c> getDossiersByRelatedEntityIds(Set<Id> relatedEntityIds) {
		return [
			SELECT Id, NPlacement__c, Account__c, Professional__c,
				Related_entity_id__c,
				Prof_liability_insurance_required__c, 
				Business_liability_insurance_required__c, 
				Business_liability_min_incident_coverage__c, 
				Business_liability_min_yearly_coverage__c, 
				Prof_liability_min_incident_coverage__c, 
				Prof_liability_min_yearly_coverage__c
			FROM Dossier__c
			WHERE Related_entity_id__c IN :relatedEntityIds
		];
	}

	public Map<Id, Id> getDossierIdsByRelatedEntityId(Set<Id> relatedEntityIds) {
		Map<Id, Id> dossierIdsByRelatedEntityId = new Map<Id, Id>();
		for (Dossier__c dossier : this.getDossiersByRelatedEntityIds(relatedEntityIds)) {
			dossierIdsByRelatedEntityId.put(dossier.Related_entity_id__c, dossier.Id);
		}
		return dossierIdsByRelatedEntityId;
	}

	// public DossierDomain.PhaseProgressResult getDossierPhaseProgressByDossierId(Set<Id> dossierIds) {
	//     List<Id> dossierIdList = new List<Id>(dossierIds);
	//     Integer batchSize = 1000;

	//     Map<Id, Dossier_item_definition__c> dossierItemDefinitions = new Map<Id, Dossier_item_definition__c>([
	//         SELECT Id, Prerequisite_for__c, Required_for_every__c
	//         FROM Dossier_item_definition__c
	//     ]);

	//     List<Map<String, Object>> aggregateResults = new List<Map<String, Object>>();
		
	//     for (Integer i = 0; i < dossierIdList.size(); i += batchSize) {
	//         Integer endIndex = Math.min(i + batchSize, dossierIdList.size());
	//         Set<Id> batchDossierIds = new Set<Id>();
	//         for (Integer j = i; j < Math.min(i + batchSize, dossierIdList.size()); j++) {
	//             batchDossierIds.add(dossierIdList[j]);
	//         }
			
	//         for (AggregateResult ar : [
	//             SELECT 
	//                 Dossier__c, 
	//                 Dossier_item_definition__c,
	//                 Status__c,
	//                 COUNT(Id) item_count
	//                 FROM Dossier_item__c 
	//                 WHERE Dossier__c IN :batchDossierIds
	//                 GROUP BY CUBE(Dossier__c, Dossier_item_definition__c, Status__c)
	//                 ORDER BY Dossier__c, Dossier_item_definition__c, Status__c
	//         ]) {
	//             Map<String, Object> result = new Map<String, Object>();
	//             result.put('Dossier__c', ar.get('Dossier__c'));
	//             result.put('Dossier_item_definition__c', ar.get('Dossier_item_definition__c'));
	//             result.put('Status__c', ar.get('Status__c'));
	//             result.put('item_count', ar.get('item_count'));
	//             aggregateResults.add(result);
	//         }
	//     }

	//     DossierDomain.PhaseProgressResult phaseProgressResult = new DossierDomain.PhaseProgressResult();
	//     phaseProgressResult.result = (List<Map<String, Object>>)(aggregateResults);
	//     phaseProgressResult.dossierItemDefinitions = dossierItemDefinitions;
  
	//     return phaseProgressResult;
	// }

	public Map<Id, Dossier__c> getDossiersById(Set<Id> dossierIds) {
		return new Map<Id, Dossier__c>([
			SELECT Id, Related_entity_id__c,
			Dossier_phase_info_broker__r.Completed_items_contracting__c,
			Dossier_phase_info_broker__r.Open_items_contracting__c,
			Dossier_phase_info_broker__r.Submitted_items_contracting__c,
			Dossier_phase_info_broker__r.Total_items_contracting__c,
			Dossier_phase_info_broker__r.Completed_items_invoicing__c,
			Dossier_phase_info_broker__r.Open_items_invoicing__c,
			Dossier_phase_info_broker__r.Submitted_items_invoicing__c,
			Dossier_phase_info_broker__r.Total_items_invoicing__c,
			Dossier_phase_info_broker__r.Completed_items_other__c,
			Dossier_phase_info_broker__r.Open_items_other__c,
			Dossier_phase_info_broker__r.Submitted_items_other__c,
			Dossier_phase_info_broker__r.Total_items_other__c,
			Dossier_phase_info_broker__r.Pending_specification_items_contracting__c,
			Dossier_phase_info_broker__r.Pending_specification_items_invoicing__c,
			Dossier_phase_info_broker__r.Pending_specification_items_other__c,
			
			Dossier_phase_info_customer__r.Completed_items_contracting__c,
			Dossier_phase_info_customer__r.Open_items_contracting__c,
			Dossier_phase_info_customer__r.Submitted_items_contracting__c,
			Dossier_phase_info_customer__r.Total_items_contracting__c,
			Dossier_phase_info_customer__r.Completed_items_invoicing__c,
			Dossier_phase_info_customer__r.Open_items_invoicing__c,
			Dossier_phase_info_customer__r.Submitted_items_invoicing__c,
			Dossier_phase_info_customer__r.Total_items_invoicing__c,
			Dossier_phase_info_customer__r.Completed_items_other__c,
			Dossier_phase_info_customer__r.Open_items_other__c,
			Dossier_phase_info_customer__r.Submitted_items_other__c,
			Dossier_phase_info_customer__r.Total_items_other__c,
			Dossier_phase_info_customer__r.Pending_specification_items_contracting__c,
			Dossier_phase_info_customer__r.Pending_specification_items_invoicing__c,
			Dossier_phase_info_customer__r.Pending_specification_items_other__c,
			
			Dossier_phase_info_vendor__r.Completed_items_contracting__c,
			Dossier_phase_info_vendor__r.Open_items_contracting__c,
			Dossier_phase_info_vendor__r.Submitted_items_contracting__c,
			Dossier_phase_info_vendor__r.Total_items_contracting__c,
			Dossier_phase_info_vendor__r.Completed_items_invoicing__c,
			Dossier_phase_info_vendor__r.Open_items_invoicing__c,
			Dossier_phase_info_vendor__r.Submitted_items_invoicing__c,
			Dossier_phase_info_vendor__r.Total_items_invoicing__c,
			Dossier_phase_info_vendor__r.Completed_items_other__c,
			Dossier_phase_info_vendor__r.Open_items_other__c,
			Dossier_phase_info_vendor__r.Submitted_items_other__c,
			Dossier_phase_info_vendor__r.Total_items_other__c,
			Dossier_phase_info_vendor__r.Pending_specification_items_contracting__c,
			Dossier_phase_info_vendor__r.Pending_specification_items_invoicing__c,
			Dossier_phase_info_vendor__r.Pending_specification_items_other__c,
			
			Dossier_phase_info_professional__r.Completed_items_contracting__c,
			Dossier_phase_info_professional__r.Open_items_contracting__c,
			Dossier_phase_info_professional__r.Submitted_items_contracting__c,
			Dossier_phase_info_professional__r.Total_items_contracting__c,
			Dossier_phase_info_professional__r.Completed_items_invoicing__c,
			Dossier_phase_info_professional__r.Open_items_invoicing__c,
			Dossier_phase_info_professional__r.Submitted_items_invoicing__c,
			Dossier_phase_info_professional__r.Total_items_invoicing__c,
			Dossier_phase_info_professional__r.Completed_items_other__c,
			Dossier_phase_info_professional__r.Open_items_other__c,
			Dossier_phase_info_professional__r.Submitted_items_other__c,
			Dossier_phase_info_professional__r.Total_items_other__c,
			Dossier_phase_info_professional__r.Pending_specification_items_contracting__c,
			Dossier_phase_info_professional__r.Pending_specification_items_invoicing__c,
			Dossier_phase_info_professional__r.Pending_specification_items_other__c,
			
			Dossier_phase_info_placement__r.Completed_items_contracting__c,
			Dossier_phase_info_placement__r.Open_items_contracting__c,
			Dossier_phase_info_placement__r.Submitted_items_contracting__c,
			Dossier_phase_info_placement__r.Total_items_contracting__c,
			Dossier_phase_info_placement__r.Completed_items_invoicing__c,
			Dossier_phase_info_placement__r.Open_items_invoicing__c,
			Dossier_phase_info_placement__r.Submitted_items_invoicing__c,
			Dossier_phase_info_placement__r.Total_items_invoicing__c,
			Dossier_phase_info_placement__r.Completed_items_other__c,
			Dossier_phase_info_placement__r.Open_items_other__c,
			Dossier_phase_info_placement__r.Submitted_items_other__c,
			Dossier_phase_info_placement__r.Total_items_other__c,
			Dossier_phase_info_placement__r.Pending_specification_items_contracting__c,
			Dossier_phase_info_placement__r.Pending_specification_items_invoicing__c,
			Dossier_phase_info_placement__r.Pending_specification_items_other__c
			FROM Dossier__c
			WHERE Id IN :dossierIds
		]);
	}
}