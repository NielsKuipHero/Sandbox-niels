public class NPlacementTriggerHandler {
	private TriggerContext triggerContext;
	private System.TriggerOperation triggerOperation;
	private List<Placement__c> newList;
	private List<Placement__c> oldList;
	private Map<Id, Placement__c> newMap;
	private Map<Id, Placement__c> oldMap;

	private DossierSelector dossierSelectorInstance;
	private PlacementSelector placementSelectorInstance;
	private ContactSelector contactSelectorInstance;

	private ActiveOrFuturePlacementService activeOrFuturePlacementServiceInstance;
	private PlacementFieldService placementFieldServiceInstance;
	private InsuranceRequirementsService insuranceRequirementsServiceInstance;
	private DossierCreationService dossierCreationServiceInstance;
	private DossierItemCreationService dossierItemCreationServiceInstance;
	private PlacementDossierPhaseService placementDossierPhaseServiceInstance;
	private PlacementEmailService placementEmailServiceInstance;
	private PortalActivationService portalActivationServiceInstance;
	private PlacementStatusService placementStatusServiceInstance;
	private CombinedDossierProgressService combinedDossierProgressServiceInstance;
	private PlacementPremiumServicesService placementPremiumServicesServiceInstance;

	private PlacementDomain placementDomainInstance;

	public NPlacementTriggerHandler(TriggerContext triggerContext){
		this.triggerContext = triggerContext;
		this.triggerOperation = triggerContext.triggerOperation;
		this.newList = (List<Placement__c>)triggerContext.newList;
		this.newMap = (Map<Id, Placement__c>)triggerContext.newMap;
		this.oldMap = (Map<Id, Placement__c>)triggerContext.oldMap;
		this.oldList = (List<Placement__c>)triggerContext.oldList;

		PlacementServiceManager placementServiceManager = PlacementServiceManager.getInstance();
		DossierServiceManager dossierServiceManager = DossierServiceManager.getInstance();
		DossierItemServiceManager dossierItemServiceManager = DossierItemServiceManager.getInstance();
		
		this.activeOrFuturePlacementServiceInstance = placementServiceManager.getActiveOrFuturePlacementService();
		this.placementFieldServiceInstance = placementServiceManager.getPlacementFieldService();
		this.insuranceRequirementsServiceInstance = placementServiceManager.getInsuranceRequirementsService();
		this.dossierCreationServiceInstance = dossierServiceManager.getDossierCreationService();
		this.dossierItemCreationServiceInstance = dossierItemServiceManager.getDossierItemCreationService();
		this.placementDossierPhaseServiceInstance = placementServiceManager.getPlacementDossierPhaseService();
		this.placementEmailServiceInstance = placementServiceManager.getPlacementEmailService();
		this.portalActivationServiceInstance = placementServiceManager.getPortalActivationService();
		this.placementStatusServiceInstance = placementServiceManager.getPlacementStatusService();
		this.combinedDossierProgressServiceInstance = placementServiceManager.getCombinedDossierProgressService();
		this.placementPremiumServicesServiceInstance = placementServiceManager.getPlacementPremiumServicesService();
		
		this.dossierSelectorInstance = SelectorManager.getInstance().getDossierSelector();
		this.contactSelectorInstance = SelectorManager.getInstance().getContactSelector();
		this.placementSelectorInstance = SelectorManager.getInstance().getPlacementSelector();
		this.placementDomainInstance = new PlacementDomain(this.oldList, this.oldMap, this.newList, this.newMap);
	}

	public NPlacementTriggerHandler(){}
	
	public void execute() {
		// Activate professionals in portal when welcome email trigger fires
		// Activate vendor contacts in portal when active placement created or vendor contact changed 
		// on active placement
		switch on this.triggerOperation {
			when BEFORE_INSERT {
				handleBeforeInsert();
			}
			when AFTER_INSERT {
				handleAfterInsert();
			}
			when BEFORE_UPDATE {
				handleBeforeUpdate();
			}
			when AFTER_UPDATE {
				handleAfterUpdate();
				checkSendToBC(newMap, oldMap);
			}
			when BEFORE_DELETE {
				handleBeforeDelete();
			}
			when AFTER_DELETE {
				handleAfterDelete();
			}
		}
	}

	private void handleBeforeInsert() {
		List<Placement__c> placementsToUpdate = new List<Placement__c>();

		PlacementDomain.ProcessingResult result = placementDomainInstance.processPlacementsBeforeInsert();
		this.placementStatusServiceInstance.setStatusOnNewPlacements(result.placementsToUpdateStatus);
		this.placementFieldServiceInstance.setRelationsIndependentContractor(result.independentContractorPlacements);
	}

	private void handleAfterInsert() {
		this.placementFieldServiceInstance.setupFields(this.newList);

		dossierCreationServiceInstance.createDossiersAndUpdateDossierFields(
			this.newMap, DossierConstants.LookupType.PLACEMENT);
		
		// Initialize dossier progress fields for all new placements
		this.combinedDossierProgressServiceInstance.updateDossierProgress(this.newList);
		
		PlacementDomain.ProcessingResult result = placementDomainInstance.processPlacementsAfterInsert();
		
		// Execute services that don't cause recursion (update other objects)
		this.activeOrFuturePlacementServiceInstance.updateActivePlacementCountOnDossiers(result.activePlacementsDelta);
		this.portalActivationServiceInstance.activateProfessionals(result.professionalsToActivate);
		this.portalActivationServiceInstance.activateVendorContacts(result.vendorContactsToActivate);
		this.insuranceRequirementsServiceInstance.calculateVendorDossierInsuranceRequirements(
			result.vendorsForInsuranceRecalculation);
		
		// Publish platform events for services that cause recursion (update Placement__c fields)
		PlacementEventService.publishWelcomeEmailEvents(result.placementsForWelcomeEmail);
		PlacementEventService.publishDossierItemCreationEvents(result.placementsForDossierItems);
		
		Set<Id> contactsWithTimesheetAccess = result.contactsWithTimesheetAccess;
		if (!contactsWithTimesheetAccess.isEmpty()) {
			List<Contact> contactsToUpdate = ContactDomain.setTimesheetAccess(contactsWithTimesheetAccess);
			this.contactSelectorInstance.updateContacts(contactsToUpdate);
		}
	}
	

	private void handleBeforeUpdate() {
		PlacementDomain.ProcessingResult result = placementDomainInstance.processPlacementsBeforeUpdate();

		for (Placement__c placement : result.placementsToUpdatePremiumFee) {
			placement.Hero_premium_fee__c = placement.Premium_services_total__c;
		}
	}

	private void handleAfterUpdate() {
		PlacementDomain.ProcessingResult result = placementDomainInstance.processPlacementsAfterUpdate(
			this.placementDossierPhaseServiceInstance);
		
		// Execute services that don't cause recursion (update other objects)
		this.insuranceRequirementsServiceInstance.calculateVendorDossierInsuranceRequirements(
			result.vendorsForInsuranceRecalculation);
		this.activeOrFuturePlacementServiceInstance.updateActivePlacementCountOnDossiers(
			result.activePlacementsDelta);
		this.placementDossierPhaseServiceInstance.updateDossierPhaseCompletionChanged(
			result.phaseCompletionChanges);
		this.portalActivationServiceInstance.activateProfessionals(result.professionalsToActivate);
		this.portalActivationServiceInstance.activateVendorContacts(result.vendorContactsToActivate);
		this.placementStatusServiceInstance.updateStatusOnPlacements(result.placementsToUpdateStatus);
		
		// Publish platform events for services that cause recursion (update Placement__c fields)
		PlacementEventService.publishWelcomeEmailEvents(result.placementsForWelcomeEmail);
		PlacementEventService.publishDossierItemCreationEvents(result.placementsForDossierItems);
		
		Set<Id> contactsWithTimesheetAccess = result.contactsWithTimesheetAccess;
		if (!contactsWithTimesheetAccess.isEmpty()) {
			List<Contact> contactsToUpdate = ContactDomain.setTimesheetAccess(contactsWithTimesheetAccess);
			this.contactSelectorInstance.updateContacts(contactsToUpdate);
		}
	}
	
	private void handleBeforeDelete() {
		Set<Id> placementIds = DeveloperUtils.getIdFieldSet(this.oldList, 'Id');
		List<Dossier__c> dossiersToDelete = this.dossierSelectorInstance.getDossiersByRelatedEntityIds(placementIds);
		this.dossierSelectorInstance.deleteDossiers(dossiersToDelete);
	}
	
	private void handleAfterDelete() {
		PlacementDomain.ProcessingResult result = placementDomainInstance.processPlacementsAfterDelete();
		this.activeOrFuturePlacementServiceInstance.updateActivePlacementCountOnDossiers(result.activePlacementsDelta);
	}
 
	public void checkSendToBC(Map<Id, Placement__c> newMap, Map<Id, Placement__c> oldMap){
		Set<Id> idsToCreate = new Set<Id>();
		Set<Id> idsToUpdate = new Set<Id>();
		Set<Id> idsToUpdateJobPrices = new Set<Id>();
  
		for(Placement__c placement : newMap.values()){
			if(placement.Sync_to_BC__c == true && placement.Business_Central_Id__c == null){
				idsToCreate.add(placement.Id);
			}
		}
 
		Set<String> changedFields = new Set<String>();
		for(Id recordId : newMap.keySet()){
			changedFields.addAll(placementHasChanged(newMap.get(recordId), oldMap.get(recordId)));
			if (newMap.get(recordId).Sync_to_BC__c != null && newMap.get(recordId).Business_Central_Id__c != null && changedFields.size() > 0){

				idsToUpdate.add(recordId);

				if(changedFields.contains('Purchase_rate__c') 
				|| changedFields.contains('Sales_rate__c')
				|| changedFields.contains('Date_start_new_rates__c')
				|| changedFields.contains('New_purchase_rate__c')
				|| changedFields.contains('New_sale_rate__c')
				){
					idsToUpdateJobPrices.add(recordId);
				} 
			}
		}
 
		if(idsToCreate.size() > 0){
			AsyncUtil.runAsyncScript(idsToCreate, 'BCNewProjectRequest', 'Aangemaakt');
		}
		
		if(idsToUpdate.size() > 0){
			AsyncUtil.runAsyncScript(idsToUpdate, 'BCUpsertProject', String.join(new List<String>(changedFields), ', '));
		}

		if(idsToUpdateJobPrices.size() > 0){
			AsyncUtil.runAsyncScript(idsToUpdateJobPrices, 'BCUpsertJobPrices', String.join(new List<String>(changedFields), ', '));
		}
	}

	private Set<String> placementHasChanged(Placement__c newPlacement, Placement__c oldPlacement){
		Set<String> changedFields = new Set<String>();
		Set<String> fieldsToCompare = new Set<String>{
			'End_date__c', 'Customer__c', 'Office__c',
			'Administration__c', 'Purchase_rate__c', 'Max_hours__c',
			'Sales_rate__c', 'Hours__c', 'Vendor__c', 'Professional__c',
			'Function_professional__c', 'Location_of_the_job__c', 'Hiring_manager__c',
			'Customer_agreement_approver__c', 'Customer_signatory__c', 'Vendor_agreement_approver__c',
			'Vendor_signatory__c', 'Expected_end_date__c', 'Start_date__c',
			'Contract_manager__c', 'Time_registration_via__c', 'Purchase_margin_fee__c', 'Margin_only_vendor__c', 'Fee_Vendor__c',
			'Margin_only_vendor_second__c', 'Fee_second_vendor__c', 'No_VAT_on_hours__c', 'Only_use_salesmargin_fee__c',
			'New_sale_rate__c', 'SOW__c', 'Hero_premium_fee__c', 'Hero_Premium_services__c',
			'Expected_end_date__c', 'Invoicing_requirements__c', 'Travel_expenses__c', 'Travel_expenses_amount__c',
			'Miscellaneous_compensation__c', 'General_ledger_account__c', 'Cost_center__c', 'New_purchase_rate__c',
			'Date_start_new_rates__c', 'Status__c', 'Internal_settlement__c', 'Administration_internal_settlement__c', 'Margin_internal_settlement__c'
			};

		for(String field : fieldsToCompare) {
			if(newPlacement.get(field) != oldPlacement.get(field)) {
							if(((field != 'Purchase_rate__c' && field != 'Sales_rate__c') || newPlacement.Status__c == 'New' || newPlacement.Status__c == 'Not started')
			&& ((field != 'Date_start_new_rates__c' && field != 'New_purchase_rate__c' && field != 'New_sale_rate__c') || (newPlacement.get(field) != null))) {
				changedFields.add(field);
			}
			}
		}

		return changedFields;
	}
}