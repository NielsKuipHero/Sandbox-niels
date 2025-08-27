public with sharing class DossierItemDomain {
	List<Dossier_item__c> dossierItems;
	List<Dossier_item__c> newList;
	List<Dossier_item__c> oldList;
	Map<Id, Dossier_item__c> oldMap;
	Map<Id, Dossier_item__c> newMap;

	public class DossierItemDomainException extends Exception {}

	@TestVisible
	private DossierItemDomain() {}
	
	public DossierItemDomain(List<Dossier_item__c> dossierItems) {
		this.dossierItems = dossierItems;
	}

	public DossierItemDomain(List<Dossier_item__c> oldList, Map<Id, Dossier_item__c> oldMap, 
							  List<Dossier_item__c> newList, Map<Id, Dossier_item__c> newMap) {
		this.oldList = oldList;
		this.newList = newList;
		this.oldMap = oldMap;
		this.newMap = newMap;
	}

	// Active statuses that should be counted in totals (excludes cancelled and non-applicable)
	public static final Set<String> ACTIVE_STATUSES = new Set<String>{
		DossierConstants.OPEN_STATUS,
		DossierConstants.SUBMITTED_STATUS,
		DossierConstants.APPROVED_STATUS,
		DossierConstants.COMPLETED_STATUS,
		DossierConstants.REJECTED_STATUS,
		DossierConstants.PENDING_SPECIFICATION_STATUS
	};

	// Helper method to check if a status is active
	public static Boolean isActiveStatus(String status) {
		return ACTIVE_STATUSES.contains(status);
	}

	// Result container to aggregate all changes
    public class ProcessingResult {
        // Before insert
        public List<Dossier_item__c> itemsNeedingBasicFields = new List<Dossier_item__c>();
        public List<Dossier_item__c> itemsNeedingVersionSetup = new List<Dossier_item__c>();
        public List<Dossier_item__c> itemsNeedingExpirationDateCalculation = new List<Dossier_item__c>();
        public List<Dossier_item__c> itemsNeedingStatusTransitionFieldsSet = new List<Dossier_item__c>();
        
        // After insert
        public List<Dossier_item__c> itemsNeedingOlderVersionUpdates = new List<Dossier_item__c>();
        public List<Dossier_item__c> itemsWarrantingDossierInformationUpdate = new List<Dossier_item__c>();

        // Before/After update
        public Map<Id, Dossier_item__c> oldDossierItemsStatusChanged = new Map<Id, Dossier_item__c>();
        public Map<Id, Dossier_item__c> newDossierItemsStatusChanged = new Map<Id, Dossier_item__c>();
        public List<Dossier_item__c> dossierItemsToOpenFromPendingSpecification = new List<Dossier_item__c>();
        
        // After update
        public List<Dossier_item__c> completedItemsForFulfillmentCheck = new List<Dossier_item__c>();
        
        // Cancellation handling
        public List<Dossier_item__c> cancelledItems = new List<Dossier_item__c>();
        public List<Dossier_item__c> uncancelledItems = new List<Dossier_item__c>();
    }

    /* ------------- BATCH PROCESSING METHODS ------------- */
    
    public ProcessingResult processBeforeInsert() {
        this.validateUniqueIdsForInsert();

		ProcessingResult result = new ProcessingResult();

        result.itemsNeedingBasicFields = this.newList;
        result.itemsNeedingVersionSetup = this.newList;
        result.itemsNeedingStatusTransitionFieldsSet = this.newList;
        
        for (Dossier_item__c item : this.newList) {
            // Expiration date calculation
            if (item.Issued_date__c != null) {
                result.itemsNeedingExpirationDateCalculation.add(item);
            }
        }
        
        return result;
    }
    
    public ProcessingResult processAfterInsert() {
        ProcessingResult result = new ProcessingResult();
        
        for (Dossier_item__c item : this.newList) {
            // Items needing version setup for older versions
            if (item.Unique_id__c != null) {
                result.itemsNeedingOlderVersionUpdates.add(item);
            }
            
            // For most recent items (needed in the trigger handler)
            if (item.Most_recent__c == true) {
                result.itemsWarrantingDossierInformationUpdate.add(item);
            }
        }
        
        return result;
    }
    
    public ProcessingResult processBeforeUpdate() {
		ProcessingResult result = new ProcessingResult();
        
        for (Id itemId : this.newMap.keySet()) {
            Dossier_item__c newItem = this.newMap.get(itemId);
            Dossier_item__c oldItem = this.oldMap.get(itemId);
            
            // Status changes
            if (newItem.Status__c != oldItem.Status__c) {
                result.oldDossierItemsStatusChanged.put(itemId, oldItem);
                result.newDossierItemsStatusChanged.put(itemId, newItem);
            }
            
            // Issued date changes (for expiration calculation)
            if (newItem.Issued_date__c != oldItem.Issued_date__c && newItem.Issued_date__c != null) {
                result.itemsNeedingExpirationDateCalculation.add(newItem);
            }

            // Check for pending specification changes
            if (DossierItemDomain.needsToBeOpenedFromPendingSpecification(oldItem, newItem)) {
                result.dossierItemsToOpenFromPendingSpecification.add(newItem);
            }
        }
        
        return result;
    }
    
    public ProcessingResult processAfterUpdate() {
        ProcessingResult result = new ProcessingResult();
        
		this.validateCannotMoveDossierItem();
        
		for (Id itemId : this.newMap.keySet()) {
            Dossier_item__c newItem = this.newMap.get(itemId);
            Dossier_item__c oldItem = this.oldMap.get(itemId);
            
            // Check for status changes (using hasStatusChange from DossierPhaseProgressService)
            if (DossierItemDomain.hasStatusChange(oldItem, newItem)) {
                result.oldDossierItemsStatusChanged.put(itemId, oldItem);
                result.newDossierItemsStatusChanged.put(itemId, newItem);
            }
            
            // Handle cancelled items
            if (DossierItemDomain.isMostRecentNonCancelledCancelled(oldItem, newItem)) {
                result.cancelledItems.add(newItem);
            }

            // Handle uncancelled items
            if (DossierItemDomain.isMostRecentUncancelled(oldItem, newItem)) {
                result.uncancelledItems.add(newItem);
            }
            
            // Handle approved items
            if (DossierItemDomain.isCompleted(oldItem, newItem)) {
                result.completedItemsForFulfillmentCheck.add(newItem);
            }
        }
        
        return result;
    }
    
    public ProcessingResult processBeforeDelete() {
        ProcessingResult result = new ProcessingResult();
        
        for (Dossier_item__c item : this.oldList) {
            if (!String.isBlank(item.Dossier__c)) {
                result.itemsWarrantingDossierInformationUpdate.add(item);
            }
            
            if (item.Most_recent__c == true || item.Most_recent_non_cancelled__c == true) {
                result.itemsNeedingOlderVersionUpdates.add(item);
            }
        }
        
        return result;
    }

    /* ------------- VALIDATION METHODS ------------- */
    
    public void validateUniqueIdsForInsert() {
        System.debug('VALIDATING UNIQUE IDS FOR INSERT: ');
        Map<String, Integer> uniqueIdCounts = new Map<String, Integer>();
        
        for (Dossier_item__c item : this.newList) {
            System.debug('item.Unique_id__c: ' + item.Unique_id__c);
            if (item.Unique_id__c != null) {
                Integer count = uniqueIdCounts.get(item.Unique_id__c);
                uniqueIdCounts.put(item.Unique_id__c, count == null ? 1 : count + 1);
            }
        }
        
        for (Dossier_item__c item : this.newList) {
            if (item.Unique_id__c != null && uniqueIdCounts.get(item.Unique_id__c) > 1) {
                item.addError('Multiple dossier items with the same Unique ID cannot be created in a single operation.');
            }
        }
    }

	public void validateCannotMoveDossierItem() {
		for (Id dossierItemId: this.newMap.keySet()) {
            Dossier_item__c newItem = this.newMap.get(dossierItemId);
            Dossier_item__c oldItem = this.oldMap.get(dossierItemId);
            if (oldItem.Dossier__c != newItem.Dossier__c) {
                newItem.addError('Dossier item cannot be moved to another dossier');
            }
        }
	}
	
	/* ------------- HELPER METHODS ------------- */

    public static Boolean needsToBeOpenedFromPendingSpecification(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem.Status__c == DossierConstants.PENDING_SPECIFICATION_STATUS
        && newItem.Status__c == DossierConstants.PENDING_SPECIFICATION_STATUS
        && !String.isBlank(newItem.Specification__c)
        && String.isBlank(oldItem.Specification__c);
    }
	
    public static Boolean isCompleted(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return (oldItem.Status__c != DossierConstants.COMPLETED_STATUS
        && newItem.Status__c == DossierConstants.COMPLETED_STATUS)
        || (oldItem.Status__c != DossierConstants.APPROVED_STATUS
        && newItem.Status__c == DossierConstants.APPROVED_STATUS);
    }

    public static Boolean isMostRecentNonCancelledCancelled(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return newItem.Status__c == DossierConstants.CANCELLED_STATUS 
        && oldItem.Status__c != DossierConstants.CANCELLED_STATUS
        && newItem.Most_recent_non_cancelled__c == true;
    }

    public static Boolean isMostRecentUncancelled(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem.Status__c == DossierConstants.CANCELLED_STATUS
        && newItem.Status__c != DossierConstants.CANCELLED_STATUS
        && newItem.Most_recent__c == true;
    }

	public static Boolean isApprovedItem(Dossier_item__c item) {
		return item.Status__c == DossierConstants.APPROVED_STATUS;
	}
	
	public static Boolean hasStatusChange(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return DossierItemDomain.isStatusChange(oldItem, newItem) || DossierItemDomain.isActivated(oldItem, newItem) || DossierItemDomain.isDeactivated(oldItem, newItem);
    }

    public static Boolean isStatusChange(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem != null && newItem != null 
        && oldItem.Status__c != newItem.Status__c
        && oldItem.Most_recent__c == true
        && newItem.Most_recent__c == true;
    }

	public static Boolean isActivated(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem != null && newItem != null
        && newItem.Most_recent__c == true
        && oldItem.Most_recent__c == false;
    }

	public static Boolean isDeactivated(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem != null && newItem != null
        && oldItem.Most_recent__c == true
        && newItem.Most_recent__c == false;
    }

    /* ------------- Dossier item status updaters ------------- */

    public static Dossier_item__c cancelDossierItem(Dossier_item__c item) {
        item.Status__c = DossierConstants.CANCELLED_STATUS;

        return item;
    }

    public static Dossier_item__c completeDossierItem(Dossier_item__c item) {
        item.Status__c = DossierConstants.COMPLETED_STATUS;

        return item;
    }

    public static Dossier_item__c completeDossierItemWithDates(Dossier_item__c item, Date startDate, Date endDate) {
        item.Status__c = DossierConstants.COMPLETED_STATUS;
        item.Start_date__c = startDate;
        item.End_date__c = endDate;

        return item;
    }

    public static Dossier_item__c completeDossierItemWithStartDate(Dossier_item__c item, Date startDate) {
        item.Status__c = DossierConstants.COMPLETED_STATUS;
        item.Start_date__c = startDate;

        return item;
    }

    public static void openDossierItemsFromPendingSpecification(List<Dossier_item__c> dossierItems) {
        for (Dossier_item__c dossierItem : dossierItems) {
            dossierItem.Status__c = DossierConstants.OPEN_STATUS;
        }
    }

    public static Dossier_item__c reopenDossierItem(Dossier_item__c item) {
        item.Status__c = DossierConstants.OPEN_STATUS;

        return item;
    }

    public static Dossier_item__c rejectDossierItem(Dossier_item__c item) {
        item.Status__c = DossierConstants.REJECTED_STATUS;

        return item;
    }

    public static void rejectDossierItemWithReason(Dossier_item__c dossierItem, String reason, String otherReason, String clarification) {
        dossierItem.Status__c = DossierConstants.REJECTED_STATUS;
        dossierItem.Reason_rejected__c = reason;
        dossierItem.Reason_rejected_other__c = otherReason;
        dossierItem.Reason_rejected_clarification__c = clarification;
    }

    public static void rejectDossierItemWithReason(Dossier_item__c dossierItem, String reason, String clarification) {
        rejectDossierItemWithReason(dossierItem, reason, null, clarification);
    }

    public static Dossier_item__c approveDossierItem(Dossier_item__c item) {
        item.Status__c = DossierConstants.APPROVED_STATUS;

        return item;
    }

    public static Dossier_item__c cancelItem(Dossier_item__c item) {
        item.Status__c = DossierConstants.CANCELLED_STATUS;

        return item;
    }

    public static Dossier_item__c cloneDossierItem(Dossier_item__c item) {
        Dossier_item__c clonedItem = new Dossier_item__c(
            Dossier__c = item.Dossier__c,
            Dossier_item_definition__c = item.Dossier_item_definition__c,
            Dossier_item_applicability__c = item.Dossier_item_applicability__c,

            Status__c = DossierConstants.OPEN_STATUS,
            Assigned_to__c = item.Assigned_to__c,
            Assigned_to_account__c = item.Assigned_to_account__c,
            Specification__c = item.Specification__c
        );

        return clonedItem;
    }
}