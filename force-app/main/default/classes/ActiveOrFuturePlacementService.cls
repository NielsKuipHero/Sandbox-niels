public with sharing class ActiveOrFuturePlacementService {
	@TestVisible
	private DossierSelector dossierSelector;

	@TestVisible
	private ActiveOrFuturePlacementService() {
	}

	public ActiveOrFuturePlacementService(DossierSelector dossierSelector) {
		this.dossierSelector = dossierSelector;
	}

	public class ActiveOrFuturePlacementServiceException extends Exception {}

	public void updateActivePlacementCountOnDossiers(Map<Id, Map<PlacementConstants.RelationType, Decimal>> deltaByRoleByRelatedEntityId) {
		if (!(deltaByRoleByRelatedEntityId == null || deltaByRoleByRelatedEntityId.isEmpty())) {
			Map<Id, Dossier__c> dossierByRelatedEntityId = dossierSelector.getDossiersActiveOrFuturePlacementCountByEntityId(deltaByRoleByRelatedEntityId.keySet());
			List<Dossier__c> dossiersToUpdate = getDossiersToUpdate(deltaByRoleByRelatedEntityId, dossierByRelatedEntityId);

			dossierSelector.updateDossiers(dossiersToUpdate);
		}
	}

	@TestVisible
	private List<Dossier__c> getDossiersToUpdate(Map<Id, Map<PlacementConstants.RelationType, Decimal>> deltaByRoleByRelatedEntityId, Map<Id, Dossier__c> dossierByRelatedEntityId) {
		List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();

		for (Id relatedEntityId : deltaByRoleByRelatedEntityId.keySet()) {
			Set<PlacementConstants.RelationType> roles = deltaByRoleByRelatedEntityId.get(relatedEntityId).keySet();
			Dossier__c dossier = dossierByRelatedEntityId.get(relatedEntityId);

			for (PlacementConstants.RelationType role : roles) {
				Decimal delta = deltaByRoleByRelatedEntityId.get(relatedEntityId).get(role);

				if (role == PlacementConstants.RelationType.VENDOR) {
					dossier.Active_or_future_placements_vendor__c = (dossier.Active_or_future_placements_vendor__c ?? 0) + delta;
				}
				else if (role == PlacementConstants.RelationType.MARGIN_ONLY_VENDOR) {
					dossier.Active_or_future_placements_margin_only__c = (dossier.Active_or_future_placements_margin_only__c ?? 0) + delta;
				}
				else if (role == PlacementConstants.RelationType.CUSTOMER) {
					dossier.Active_or_future_placements_customer__c = (dossier.Active_or_future_placements_customer__c ?? 0) + delta;
				}
				else if (role == PlacementConstants.RelationType.BROKER) {
					dossier.Active_or_future_placements_broker__c = (dossier.Active_or_future_placements_broker__c ?? 0) + delta;
				}
				else if (role == PlacementConstants.RelationType.PROFESSIONAL) {
					dossier.Active_or_future_placements_professional__c = (dossier.Active_or_future_placements_professional__c ?? 0) + delta;
				}
			}

			dossier.Recalculate_insurance_requirements__c = true;
			dossiersToUpdate.add(dossier);
		}

		return dossiersToUpdate;
	}
}