public with sharing class DossierOverViewController {
	
	public class DossierItemListWrapper {
		@AuraEnabled public List<PhasebarSetting> phasebarSettings;
		@AuraEnabled public Integer totalItems;
		@AuraEnabled public List<DossierItemWrapper> dossierItems;
	}
	
	public class DossierItemWrapper {
		@AuraEnabled public String Id;
		@AuraEnabled public String name;
		@AuraEnabled public String status;
		@AuraEnabled public String itemType;
		@AuraEnabled public String requiredFor;
		@AuraEnabled public String acceptedFileTypes;
		@AuraEnabled public String reasonCancelled;
		@AuraEnabled public String reasonNotApplicable;
		@AuraEnabled public String phase;

		@AuraEnabled public Boolean archiveItemNeedsStartDateAndEndDate;
		@AuraEnabled public Boolean requiresApproval;
	}
	
	public class PhasebarSetting {
		@AuraEnabled public String value;
		@AuraEnabled public String label;
		@AuraEnabled public Integer current;
		@AuraEnabled public Integer total;
		@AuraEnabled public Boolean isComplete;

		public PhasebarSetting(String value, String label) {
			this.value = value;
			this.label = label;
			this.current = 0;
			this.total = 0;
			this.isComplete = false;
		}
	}

	@AuraEnabled
	public static void regenerateDossierItems(Id placementId) {
		DossierItemCreationService dossierItemCreationService = DossierItemServiceManager.getInstance().getDossierItemCreationService();
		dossierItemCreationService.createDossierItemsForPlacements(new Set<Id>{placementId});
	}

	@AuraEnabled(cacheable=true)
	public static DossierItemListWrapper getDossierItems(Id entityId) {
		if (String.isBlank(entityId)) {
			return null;
		}

		DossierItemListWrapper wrapper = new DossierItemListWrapper();

		DossierItemUiCollectionService dossierItemUiCollectionService = DossierItemServiceManager.getInstance().getDossierItemUiCollectionService();
		List<Dossier_item__c> dossierItems = dossierItemUiCollectionService.getMostRecentDossierItems(entityId);
		dossierItems.sort(new DossierItemPhaseStatusComparator(DossierConstants.PHASE_ORDER, DossierConstants.STATUS_ORDER));

		return getWrapper(dossierItems);
	}

	@TestVisible
	private static DossierItemListWrapper getWrapper(List<Dossier_item__c> dossierItems) {
		DossierItemListWrapper wrapper = new DossierItemListWrapper();
		
		// Initialize phasebar settings
		wrapper.phasebarSettings = new List<PhasebarSetting>();
		for (Schema.PicklistEntry entry : SchemaUtils.getPicklistEntries(Dossier_item_definition__c.Prerequisite_for__c)) {
			wrapper.phasebarSettings.add(new PhasebarSetting(entry.getValue(), entry.getLabel()));
		}

		// Process dossier items into wrapper
		wrapper.dossierItems = new List<DossierItemWrapper>();
		wrapper.totalItems = dossierItems.size();

		for(Dossier_item__c item : dossierItems) {
			DossierItemWrapper itemWrapper = new DossierItemWrapper();
			itemWrapper.name = item.Name;
			itemWrapper.Id = item.Id;
			itemWrapper.status = item.Status__c;
			itemWrapper.itemType = item.Dossier_item_definition__r.Type__c;
			itemWrapper.requiredFor = getLabelFromRequiredFor(item);
			itemWrapper.acceptedFileTypes = item.Dossier_item_definition__r.Accepted_file_types__c;
			itemWrapper.archiveItemNeedsStartDateAndEndDate = item.Dossier_item_definition__r.Archive_item_needs_start_end_date__c;
			itemWrapper.requiresApproval = item.Dossier_item_definition__r.Requires_approval__c;
			itemWrapper.phase = getLabelFromPhase(item);

			if (!Test.isRunningTest()) { // These are aliased fields, so we can't access them in test context
				itemWrapper.reasonCancelled = (String)item.get('reasonCancelled');
				itemWrapper.reasonNotApplicable = (String)item.get('reasonNotApplicable');
			}

			wrapper.dossierItems.add(itemWrapper);
			// Update phasebar settings
			if (item.Dossier_item_definition__r.Prerequisite_for__c != null) {
				for (PhasebarSetting setting : wrapper.phasebarSettings) {
					if (setting.value == item.Dossier_item_definition__r.Prerequisite_for__c) {
						if (item.Status__c == DossierConstants.COMPLETED_STATUS || item.Status__c == DossierConstants.APPROVED_STATUS) {
							setting.current++;
						}
						if (item.Status__c != DossierConstants.CANCELLED_STATUS
						&& item.Status__c != DossierConstants.NON_APPLICABLE_STATUS) {
							setting.total++;
						}
						setting.isComplete = setting.current == setting.total;
						break;
					}
				}
			}
		}
		
		return wrapper;
	}

	@AuraEnabled
	public static void reopenDossierItem(Id dossierItemId) {
		DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
		Dossier_item__c dossierItem = DossierItemDomain.reopenDossierItem(new Dossier_item__c(Id = dossierItemId));
	   
		dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
	}

	@AuraEnabled
	public static void completeDossierItem(Id dossierItemId) {
		DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
		Dossier_item__c dossierItem = DossierItemDomain.completeDossierItem(new Dossier_item__c(Id = dossierItemId));
	   
		dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
	}
	
	@AuraEnabled
	public static void completeDossierItemWithDates(Id dossierItemId, Date startDate, Date endDate) {
		DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
		Dossier_item__c dossierItem = DossierItemDomain.completeDossierItemWithDates(new Dossier_item__c(Id = dossierItemId), startDate, endDate);
	   
		dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
	}

	@AuraEnabled
	public static void submitForApproval(Id dossierItemId) {
		DossierItemApprovalService dossierItemApprovalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
		dossierItemApprovalService.submitDossierItem(dossierItemId);
	}

	@AuraEnabled
	public static void completeDossierItemWithStartDate(Id dossierItemId, Date startDate) {
		DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
		Dossier_item__c dossierItem = DossierItemDomain.completeDossierItemWithStartDate(new Dossier_item__c(Id = dossierItemId), startDate);
	   
		dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
	}

	@TestVisible
	private static String getLabelFromRequiredFor(Dossier_item__c dossierItem) {
		return DossierConstants.requiredForToLabelMap.get(dossierItem.Dossier_item_definition__r.Required_for_every__c);
	}

	@TestVisible
	private static String getLabelFromPhase(Dossier_item__c dossierItem) {
		return DossierConstants.phaseToLabelMap.get(dossierItem.Dossier_item_definition__r.Prerequisite_for__c);
	}
}