public with sharing class PlacementDomain {
	public enum OperationType {
		ADD,
		REMOVE
	}

	List<Placement__c> placements;
	List<Placement__c> newList;
	List<Placement__c> oldList;
	Map<Id, Placement__c> oldMap;
	Map<Id, Placement__c> newMap;

	public class PlacementDomainException extends Exception {}

	@TestVisible
	private PlacementDomain() {}
	
	public PlacementDomain(List<Placement__c> placements) {
		this.placements = placements;
	}

	public PlacementDomain(List<Placement__c> oldList, Map<Id, Placement__c> oldMap, List<Placement__c> newList, Map<Id, Placement__c> newMap) {
		this.oldList = oldList;
		this.newList = newList;
		this.oldMap = oldMap;
		this.newMap = newMap;
	}

	public static Set<Id> getEntityIds(List<Placement__c> placements) {
		try {
			Set<Id> entityIds = new Set<Id>();
			for (Placement__c placement : placements) {
				entityIds.add(placement.Id);
				for (String relationField : PlacementConstants.relationFields) {
					if (placement.get(relationField) != null) {
						entityIds.add((Id)placement.get(relationField));
					}
				}
			}

			return entityIds;
		}
		catch (Exception e) {
			return new Set<Id>();
		}
	}

	/* ------------- BATCH PROCESSING CLASSES ------------- */
	
	public class ProcessingResult {
		public Set<Id> vendorsForInsuranceRecalculation = new Set<Id>();
		public Map<Id, Map<PlacementConstants.RelationType, Decimal>> activePlacementsDelta = 
			new Map<Id, Map<PlacementConstants.RelationType, Decimal>>();
		public List<Placement__c> placementsForDossierItems = new List<Placement__c>();
		public List<Placement__c> placementsForWelcomeEmail = new List<Placement__c>();
		public Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChanges = 
			new Map<Id, Map<DossierConstants.PHASE, Boolean>>();
		public Set<Id> vendorContactsToActivate = new Set<Id>();
		public Set<Id> professionalsToActivate = new Set<Id>();
		public Set<Id> contactsWithTimesheetAccess = new Set<Id>();
		public List<Placement__c> placementsToUpdateStatus = new List<Placement__c>();
		public List<Placement__c> independentContractorPlacements = new List<Placement__c>();
		public List<Placement__c> placementsToUpdatePremiumFee = new List<Placement__c>();
		public List<DocumentationGenerationService.DocumentationRequest> documentationRequests = new List<DocumentationGenerationService.DocumentationRequest>();
		public Set<Id> placementIdsForDocumentationDeletion = new Set<Id>();
	}
	
	/* ------------- BATCH PROCESSING METHODS ------------- */
	public ProcessingResult processPlacementsBeforeInsert() {
		ProcessingResult result = new ProcessingResult();
		
		for (Placement__c placement : this.newList) {
			if (placement.Placement_vendor_relation__c == PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR) {
				result.independentContractorPlacements.add(placement);
			}

			if (PlacementDomain.placementDatesWarrantUpdate(placement)) {
				result.placementsToUpdateStatus.add(placement);
			}
		}

		return result;
	}

	public ProcessingResult processPlacementsAfterInsert() {
		ProcessingResult result = new ProcessingResult();
		
		for (Placement__c placement : this.newList) {
			updateActivePlacementsCount(placement, result.activePlacementsDelta, OperationType.ADD);

			if (PlacementDomain.documentationFieldsSet(placement)) {
				result.documentationRequests.add(new DocumentationGenerationService.DocumentationRequest(placement.Id, placement.Customer__c, placement.Administration__c));
			}

			if (placement.Dossier_items_generated__c == false && placement.Ready_for_dossier_item_generation__c) {
				result.placementsForDossierItems.add(placement);
			}
			
			if (PlacementDomain.shouldSendWelcomeEmail(placement)) {
				result.placementsForWelcomeEmail.add(placement);
			}

			if (PlacementDomain.professionalShouldBeActivated(placement)) {
				if (placement.Placement_vendor_relation__c != PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR) {
					result.professionalsToActivate.add(placement.Professional__c);
				}
			}

			if (PlacementDomain.vendorContactShouldBeActivated(placement)) {
				result.vendorContactsToActivate.add(placement.Vendor_contact__c);
			}

			if (PlacementDomain.contactShouldHaveTimesheetAccess(placement)) {
				result.contactsWithTimesheetAccess.add(placement.Professional__c);
			}

			if (placement.Status__c == PlacementConstants.activeStatus
			|| placement.Status__c == PlacementConstants.newStatus
			&& placement.Vendor__c != null) {
				result.vendorsForInsuranceRecalculation.add(placement.Vendor__c);
			}
		}
		
		return result;
	}

	public ProcessingResult processPlacementsBeforeUpdate() {
		ProcessingResult result = new ProcessingResult();

		for (Placement__c placement : this.newList) {
			if (PlacementDomain.premiumFeeChanged(this.oldMap.get(placement.Id), placement)) {
				result.placementsToUpdatePremiumFee.add(placement);
			}
		}

		return result;
	}

	public ProcessingResult processPlacementsAfterUpdate(PlacementDossierPhaseService phaseService) {
		ProcessingResult result = new ProcessingResult();
		
		for (Id placementId : this.newMap.keySet()) {
			Placement__c newPlacement = this.newMap.get(placementId);
			Placement__c oldPlacement = this.oldMap.get(placementId);

			// Status and activation checks
			Boolean isActive = isActiveOrFuturePlacement(newPlacement);
			Boolean wasActive = isActiveOrFuturePlacement(oldPlacement);
			Boolean wasActivated = !wasActive && isActive;
			Boolean wasDeactivated = wasActive && !isActive;
			Boolean activeBeforeAndAfter = isActive && wasActive;
			Boolean relationChanged = hasRelationshipChanged(oldPlacement, newPlacement);
			Boolean documentationFieldsChanged = documentationRelatedFieldsChanged(oldPlacement, newPlacement);

			System.debug('documentationFieldsChanged: ' + documentationFieldsChanged);

			// Phase completion changes
			phaseService.updateDossierPhaseCompletionChanged(oldPlacement, newPlacement, result.phaseCompletionChanges);

			// Active placement count delta
			if (wasActivated) {
				updateActivePlacementsCount(newPlacement, result.activePlacementsDelta, OperationType.ADD);
			}
			else if (wasDeactivated) {
				updateActivePlacementsCount(oldPlacement, result.activePlacementsDelta, OperationType.REMOVE);
			}
			else if (activeBeforeAndAfter && relationChanged) {
				updateActivePlacementsCount(oldPlacement, result.activePlacementsDelta, OperationType.REMOVE);
				updateActivePlacementsCount(newPlacement, result.activePlacementsDelta, OperationType.ADD);
			}

			// Insurance requirements
			if (activeBeforeAndAfter && !relationChanged) {
				if (PlacementDomain.isPlacementInsuranceRequirementsChanged(oldPlacement, newPlacement)) {
					result.vendorsForInsuranceRecalculation.add(newPlacement.Vendor__c);
				}
			}

			// Timesheet access
			if (PlacementDomain.contactShouldHaveTimesheetAccess(oldPlacement, newPlacement)) {
				result.contactsWithTimesheetAccess.add(newPlacement.Professional__c);
			}

			// Dossier items generation
			if (newPlacement.Dossier_items_generated__c == false
			&& newPlacement.Ready_for_dossier_item_generation__c == true) {
				result.placementsForDossierItems.add(newPlacement);
			}

			// Professional activation
			if (PlacementDomain.professionalShouldBeActivated(oldPlacement, newPlacement)) {
				if (newPlacement.Placement_vendor_relation__c != PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR) {
					result.professionalsToActivate.add(newPlacement.Professional__c);
				}
			}

			// Vendor contact activation	
			if (PlacementDomain.vendorContactShouldBeActivated(oldPlacement, newPlacement)) {
				result.vendorContactsToActivate.add(newPlacement.Vendor_contact__c);
			}

			// Welcome email
			if (PlacementDomain.shouldSendWelcomeEmail(oldPlacement, newPlacement)) {
				result.placementsForWelcomeEmail.add(newPlacement);
			}

			// Status update
			if (PlacementDomain.placementDatesWarrantUpdate(oldPlacement, newPlacement)) {
				result.placementsToUpdateStatus.add(newPlacement);
			}

			// Documentation generation
			if (documentationFieldsChanged) {
				result.documentationRequests.add(new DocumentationGenerationService.DocumentationRequest(newPlacement.Id, newPlacement.Customer__c, newPlacement.Administration__c));
				result.placementIdsForDocumentationDeletion.add(newPlacement.Id);
			}
		}
		
		return result;
	}
	
	public ProcessingResult processPlacementsAfterDelete() {
		ProcessingResult result = new ProcessingResult();
		
		for (Placement__c placement : this.oldList) {
			updateActivePlacementsCount(placement, result.activePlacementsDelta, OperationType.REMOVE);
		}
		
		return result;
	}
	
	public static Boolean premiumFeeChanged(Placement__c oldPlacement, Placement__c newPlacement) {
		return oldPlacement.Premium_services_total__c != newPlacement.Premium_services_total__c;
	}
	
	/* ------------- HELPER METHODS ------------- */

	public static Boolean timeRegistrationViaSet(Placement__c placement) {
		return placement.Time_registration_via__c != null;
	}

	@TestVisible
	private void updateActivePlacementsCount(
		Placement__c placement, 
		Map<Id, Map<PlacementConstants.RelationType, Decimal>> deltaByRoleByRelatedEntityId, 
		OperationType operationType) {

		Decimal deltaModifier = operationType == PlacementDomain.OperationType.ADD ? 1 : -1;	
		
		// Update vendor delta if vendor exists
		if (placement.Vendor__c != null) {
			Map<PlacementConstants.RelationType, Decimal> vendorRoleDelta = deltaByRoleByRelatedEntityId.get(placement.Vendor__c);
			if (vendorRoleDelta == null) {
				vendorRoleDelta = new Map<PlacementConstants.RelationType, Decimal>();
				deltaByRoleByRelatedEntityId.put(placement.Vendor__c, vendorRoleDelta);
			}
			Decimal currentDelta = vendorRoleDelta.get(PlacementConstants.RelationType.VENDOR) != null ? 
				vendorRoleDelta.get(PlacementConstants.RelationType.VENDOR) : 0;
			vendorRoleDelta.put(PlacementConstants.RelationType.VENDOR, currentDelta + deltaModifier);
		}

		// Update margin only vendor delta if margin only vendor exists
		if (placement.Margin_only_vendor__c != null) {
			Map<PlacementConstants.RelationType, Decimal> marginOnlyVendorRoleDelta = deltaByRoleByRelatedEntityId.get(placement.Margin_only_vendor__c);
			if (marginOnlyVendorRoleDelta == null) {
				marginOnlyVendorRoleDelta = new Map<PlacementConstants.RelationType, Decimal>();
				deltaByRoleByRelatedEntityId.put(placement.Margin_only_vendor__c, marginOnlyVendorRoleDelta);
			}

			Decimal currentDelta = marginOnlyVendorRoleDelta.get(PlacementConstants.RelationType.MARGIN_ONLY_VENDOR) != null ? 
				marginOnlyVendorRoleDelta.get(PlacementConstants.RelationType.MARGIN_ONLY_VENDOR) : 0;
			marginOnlyVendorRoleDelta.put(PlacementConstants.RelationType.MARGIN_ONLY_VENDOR, currentDelta + deltaModifier);
		}
		
		// Update margin only vendor second delta if margin only vendor second exists
		if (placement.Margin_only_vendor_second__c != null) {
			Map<PlacementConstants.RelationType, Decimal> marginOnlyVendorSecondRoleDelta = deltaByRoleByRelatedEntityId.get(placement.Margin_only_vendor_second__c);
			if (marginOnlyVendorSecondRoleDelta == null) {
				marginOnlyVendorSecondRoleDelta = new Map<PlacementConstants.RelationType, Decimal>();
				deltaByRoleByRelatedEntityId.put(placement.Margin_only_vendor_second__c, marginOnlyVendorSecondRoleDelta);
			}

			Decimal currentDelta = marginOnlyVendorSecondRoleDelta.get(PlacementConstants.RelationType.MARGIN_ONLY_VENDOR) != null ? 
				marginOnlyVendorSecondRoleDelta.get(PlacementConstants.RelationType.MARGIN_ONLY_VENDOR) : 0;
			marginOnlyVendorSecondRoleDelta.put(PlacementConstants.RelationType.MARGIN_ONLY_VENDOR, currentDelta + deltaModifier);
		}
		
		// Update customer delta if customer exists
		if (placement.Customer__c != null) {
			Map<PlacementConstants.RelationType, Decimal> customerRoleDelta = deltaByRoleByRelatedEntityId.get(placement.Customer__c);
			if (customerRoleDelta == null) {
				customerRoleDelta = new Map<PlacementConstants.RelationType, Decimal>();
				deltaByRoleByRelatedEntityId.put(placement.Customer__c, customerRoleDelta);
			}
			Decimal currentDelta = customerRoleDelta.get(PlacementConstants.RelationType.CUSTOMER) != null ? 
				customerRoleDelta.get(PlacementConstants.RelationType.CUSTOMER) : 0;
			customerRoleDelta.put(PlacementConstants.RelationType.CUSTOMER, currentDelta + deltaModifier);
		}
		
		// Update broker delta if broker exists
		if (placement.Broker__c != null) {
			Map<PlacementConstants.RelationType, Decimal> brokerRoleDelta = deltaByRoleByRelatedEntityId.get(placement.Broker__c);
			if (brokerRoleDelta == null) {
				brokerRoleDelta = new Map<PlacementConstants.RelationType, Decimal>();
				deltaByRoleByRelatedEntityId.put(placement.Broker__c, brokerRoleDelta);
			}
			Decimal currentDelta = brokerRoleDelta.get(PlacementConstants.RelationType.BROKER) != null ? 
				brokerRoleDelta.get(PlacementConstants.RelationType.BROKER) : 0;
			brokerRoleDelta.put(PlacementConstants.RelationType.BROKER, currentDelta + deltaModifier);
		}
		
		// Update professional delta if professional exists
		if (placement.Professional__c != null) {
			Map<PlacementConstants.RelationType, Decimal> professionalRoleDelta = deltaByRoleByRelatedEntityId.get(placement.Professional__c);
			if (professionalRoleDelta == null) {
				professionalRoleDelta = new Map<PlacementConstants.RelationType, Decimal>();
				deltaByRoleByRelatedEntityId.put(placement.Professional__c, professionalRoleDelta);
			}
			Decimal currentDelta = professionalRoleDelta.get(PlacementConstants.RelationType.PROFESSIONAL) != null ? 
				professionalRoleDelta.get(PlacementConstants.RelationType.PROFESSIONAL) : 0;
			professionalRoleDelta.put(PlacementConstants.RelationType.PROFESSIONAL, currentDelta + deltaModifier);
		}
	}
	
	/* ------------- CHANGE DETECTION ------------- */

	public static Boolean documentationFieldsSet(Placement__c placement) {
		return placement.Time_registration_via__c != null
		|| placement.Administration__c != null
		|| placement.Customer__c != null;
	}

	public static Boolean documentationRelatedFieldsChanged(Placement__c oldPlacement, Placement__c newPlacement) {
		return oldPlacement.Time_registration_via__c != newPlacement.Time_registration_via__c
		|| oldPlacement.Administration__c != newPlacement.Administration__c
		|| oldPlacement.Customer__c != newPlacement.Customer__c;
	}

	public static Boolean placementDatesWarrantUpdate(Placement__c placement) {
		String status = getStatusFromDates(placement);
		return status != placement.Status__c;
	}

	public static Boolean placementDatesWarrantUpdate(Placement__c oldPlacement, Placement__c newPlacement) {
		String oldStatus = getStatusFromDates(oldPlacement);
		String newStatus = getStatusFromDates(newPlacement);
		return oldStatus != newStatus;
	}

	public static Boolean contactShouldHaveTimesheetAccess(Placement__c placement) {
		return placement.Professional__c != null && placement.Time_registration_via__c == 'Hero portal';
	}

	public static Boolean contactShouldHaveTimesheetAccess(Placement__c oldPlacement, Placement__c newPlacement) {
		return (newPlacement.Professional__c != oldPlacement.Professional__c 
		&& newPlacement.Professional__c != null
		&& newPlacement.Time_registration_via__c == 'Hero portal')
		|| (newPlacement.Time_registration_via__c == 'Hero portal'
		&& oldPlacement.Time_registration_via__c != 'Hero portal');
	}
		
	public Boolean hasRelationshipChanged(Placement__c oldPlacement, Placement__c newPlacement) {
		return (
			newPlacement.Vendor__c != oldPlacement.Vendor__c || 
			newPlacement.Customer__c != oldPlacement.Customer__c || 
			newPlacement.Broker__c != oldPlacement.Broker__c || 
			newPlacement.Professional__c != oldPlacement.Professional__c ||
			newPlacement.Margin_only_vendor__c != oldPlacement.Margin_only_vendor__c ||
			newPlacement.Margin_only_vendor_second__c != oldPlacement.Margin_only_vendor_second__c
		);
	}

	public static Boolean timesheetApproversShouldBeActivated(Placement__c placement) {
		//TODO: Some kind of status check as well?
		return placement.Timesheet_approvers_need_portal_access__c == true;
	}

	public static Boolean timesheetApproversShouldBeActivated(Placement__c oldPlacement, Placement__c newPlacement) {
		//TODO: Some kind of status check as well?
		return newPlacement.Timesheet_approvers_need_portal_access__c == true
		&& oldPlacement.Timesheet_approvers_need_portal_access__c == false;
	}

	public static Boolean professionalShouldBeActivated(Placement__c oldPlacement, Placement__c newPlacement) {
		// TODO: some status to check as well?
		return (newPlacement.Professional__c != oldPlacement.Professional__c
		&& newPlacement.Professional__c != null
		&& newPlacement.Professional_needs_portal_access__c == true);
	}

	public static Boolean professionalShouldBeActivated(Placement__c placement) {
		// TODO: some status to check as well?
		return placement.Professional__c != null && placement.Professional_needs_portal_access__c == true;
	}

	public static Boolean vendorContactShouldBeActivated(Placement__c placement) {
		// TODO: some status to check as well?
		return placement.Vendor_contact__c != null && placement.Vendor_active_in_portal__c == true;
	}

	public static Boolean vendorContactShouldBeActivated(Placement__c oldPlacement, Placement__c newPlacement) {
		// TODO: some status to check as well?
		return newPlacement.Vendor_contact__c != oldPlacement.Vendor_contact__c 
		&& newPlacement.Vendor_active_in_portal__c == true
		&& newPlacement.Vendor_contact__c != null;
	}

	public static Boolean isPlacementInsuranceRequirementsChanged(Placement__c oldPlacement, Placement__c newPlacement) {
		return oldPlacement.Prof_liability_insurance_required__c != newPlacement.Prof_liability_insurance_required__c ||
			oldPlacement.Business_liability_insurance_required__c != newPlacement.Business_liability_insurance_required__c ||
			oldPlacement.Business_liability_min_incident_coverage__c != newPlacement.Business_liability_min_incident_coverage__c ||
			oldPlacement.Business_liability_min_yearly_coverage__c != newPlacement.Business_liability_min_yearly_coverage__c ||
			oldPlacement.Prof_liability_min_incident_coverage__c != newPlacement.Prof_liability_min_incident_coverage__c ||
			oldPlacement.Prof_liability_min_yearly_coverage__c != newPlacement.Prof_liability_min_yearly_coverage__c;
	}

	@TestVisible
	private static Boolean isActivated(Placement__c oldPlacement, Placement__c newPlacement) {
		return !isActiveOrFutureStatus(oldPlacement.Status__c) && isActiveOrFutureStatus(newPlacement.Status__c);
	}
	
	@TestVisible
	private static Boolean isDeactivated(Placement__c oldPlacement, Placement__c newPlacement) {
		return isActiveOrFutureStatus(oldPlacement.Status__c) && !isActiveOrFutureStatus(newPlacement.Status__c);
	}
	
	@TestVisible
	private static Boolean isActiveOrFutureStatus(String status) {
		return !PlacementConstants.INACTIVE_STATUSES.contains(status);
	}

	public static Boolean isActiveOrFuturePlacement(Placement__c placement) {
		return isActiveOrFutureStatus(placement.Status__c);
	}

	public static Boolean shouldSendWelcomeEmail(Placement__c placement) {
		return placement.Timestamp_welcome_email_sent__c == null && placement.Ready_for_welcome_email__c;
	}

	public static Boolean shouldSendWelcomeEmail(Placement__c oldPlacement, Placement__c newPlacement) {
		return newPlacement.Timestamp_welcome_email_sent__c == null && newPlacement.Ready_for_welcome_email__c;
	}

	/* ------------- FILTER METHODS ------------- */
	
	// These methods can be used directly or through the batch processing result
	
	public List<Placement__c> getPlacementsForDossierItemGeneration() {
		List<Placement__c> result = new List<Placement__c>();
		for (Placement__c placement : this.newList) {
			if (placement.Dossier_items_generated__c == false && placement.Ready_for_dossier_item_generation__c) {
				result.add(placement);
			}
		}
		return result;
	}
	
	public List<Placement__c> getPlacementsForWelcomeEmail() {
		List<Placement__c> result = new List<Placement__c>();
		if (this.oldMap == null) {
			// Insert context
			for (Placement__c placement : this.newList) {
				if (PlacementDomain.shouldSendWelcomeEmail(placement)) {
					result.add(placement);
				}
			}
		} else {
			// Update context
			for (Id placementId : this.newMap.keySet()) {
				Placement__c newPlacement = this.newMap.get(placementId);
				Placement__c oldPlacement = this.oldMap.get(placementId);
				if (PlacementDomain.shouldSendWelcomeEmail(oldPlacement, newPlacement)) {
					result.add(newPlacement);
				}
			}
		}
		return result;
	}

	public static Set<Id> getTimesheetApprovers(List<Placement__c> placements) {
		Set<Id> hiringManagers = new Set<Id>();
		for (Placement__c placement : placements) {
			if (!String.isBlank(placement.Approver_timesheets__c)) {
				hiringManagers.add(placement.Approver_timesheets__c);
			}
			if (placement.Timesheet_approval_type__c != 'Basic') {
				if (String.isBlank(placement.Secondary_approver_timesheets__c)) {
					throw new PlacementDomainException('Secondary approver timesheets not set when approval type requires it');
				}
				hiringManagers.add(placement.Secondary_approver_timesheets__c);
			}
		}
		return hiringManagers;
	}

	public static String getStatusFromDates(Placement__c placement) {
		String status = placement.Status__c;
		if (placement.Status__c != PlacementConstants.cancelledStatus) { // Never override cancelled status
			if (placement.Start_date__c > System.today()) { // start date is in the future
				status = PlacementConstants.newStatus;
			}
			else { // start date is in the past
				if (placement.Expected_end_date__c >= System.today() 
				&& (placement.End_date__c == null || placement.End_date__c > System.today())) {
					status = PlacementConstants.activeStatus;
				}
				else {
					status = PlacementConstants.endedStatus;
				}
			}
		}

		return status;
	}

	/* ------------- RELATIONSHIP MAP METHODS ------------- */

	public static Map<String, Id> getPlacementRelationMap(Placement__c placement) {
        Map<String, Id> placementRelationMap = new Map<String, Id>();

        if (placement.Customer__c != null) {
            placementRelationMap.put(DossierDomain.getRoleString(DossierConstants.ROLE.CUSTOMER), placement.Customer__c);
        }
        if (placement.Vendor__c != null) {
            placementRelationMap.put(DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR), placement.Vendor__c);
        }
        if (placement.Broker__c != null) {
            placementRelationMap.put(DossierDomain.getRoleString(DossierConstants.ROLE.BROKER), placement.Broker__c);
        }
        if (placement.Professional__c != null) {
            placementRelationMap.put(DossierDomain.getRoleString(DossierConstants.ROLE.PROFESSIONAL), placement.Professional__c);
        }
        if (placement.Margin_only_vendor__c != null) {
            placementRelationMap.put(DossierDomain.getRoleString(DossierConstants.ROLE.MARGIN_ONLY_VENDOR), placement.Margin_only_vendor__c);
        }
        if (placement.Id != null) {
            placementRelationMap.put(DossierDomain.getRoleString(DossierConstants.ROLE.PLACEMENT), placement.Id);
        }

        return placementRelationMap;
    }

	public static PlacementConstants.VendorTypeForAgreement getVendorType(Placement__c placement) {
		if (placement.Placement_vendor_relation__c == null) {
			return null;
		}
		return placement.Placement_vendor_relation__c.equals('Independent contractor') ? 
		PlacementConstants.VendorTypeForAgreement.INDEPENDENT_CONTRACTOR : PlacementConstants.VendorTypeForAgreement.VENDOR;
	}
}