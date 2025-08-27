public without sharing class AgreementTriggerHandler {
	private System.TriggerOperation triggerOperation;
	private List<Agreement__c> newList;
	private List<Agreement__c> oldList;
	private Map<Id, Agreement__c> newMap;
	private Map<Id, Agreement__c> oldMap;

	private PlacementAgreementService placementAgreementService;
	private DossierItemAgreementService dossierItemAgreementService;

	public AgreementTriggerHandler(System.TriggerOperation triggerOperation, List<Agreement__c> newList, List<Agreement__c> oldList, Map<Id, Agreement__c> newMap, Map<Id, Agreement__c> oldMap) {
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;

		this.placementAgreementService = new PlacementAgreementService();
		this.dossierItemAgreementService = DossierItemServiceManager.getInstance().getDossierItemAgreementService();
	}

	public void execute() {
		switch on this.triggerOperation {
			when BEFORE_INSERT {
			}
			when AFTER_INSERT {
				handleAfterInsert();
			}
			when BEFORE_UPDATE {
			}
			when AFTER_UPDATE {
				handleAfterUpdate();
			}
		}
	}

	private void handleAfterInsert() {
		AgreementDomain agreementDomain = new AgreementDomain(this.newList);
		AgreementDomain.ProcessingResult result = agreementDomain.processAfterInsert();

		placementAgreementService.updatePlacementAgreementStatusOnAgreementStatusChange(result.placementRelatedAgreementsWithStatusChange);
		placementAgreementService.updatePlacementsOnExtension(result.extensionsByPlacementId);
		dossierItemAgreementService.setAgreementLookup(result.agreementIdByAgreementTypeByPlacementId);
	}

	private void handleAfterUpdate() {
		AgreementDomain agreementDomain = new AgreementDomain(this.oldMap, this.newMap);
		AgreementDomain.ProcessingResult result = agreementDomain.processAfterUpdate();

		dossierItemAgreementService.updateStatusOnArchiveItemOnAgreementSigned(new Map<Id, Agreement__c>(result.signedAgreements).keySet());
		placementAgreementService.updatePlacementAgreementStatusOnAgreementStatusChange(result.placementRelatedAgreementsWithStatusChange);
		placementAgreementService.updatePlacementAgreementExpiryDatesOnSigned(result.signedAgreements);
	}
}