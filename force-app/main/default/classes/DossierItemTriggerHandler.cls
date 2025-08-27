public without sharing class DossierItemTriggerHandler {
    private System.TriggerOperation triggerOperation;
    private List<Dossier_item__c> newList;
    private List<Dossier_item__c> oldList;
    private Map<Id, Dossier_item__c> newMap;
    private Map<Id, Dossier_item__c> oldMap;

    private DossierSelector dossierSelectorInstance;
    private DossierItemSelector dossierItemSelectorInstance;
    private DossierPhaseProgressService dossierPhaseProgressService;
    private DossierItemVersionService dossierItemVersionService;
    private DossierItemStatusService dossierItemStatusService;
    private DossierItemAutomatedFieldService dossierItemAutomatedFieldService;
    private DossierItemFullfillmentService dossierItemFullfillmentServiceInstance;
    // Domain instance
    private DossierItemDomain dossierItemDomainInstance;

    public DossierItemTriggerHandler(TriggerContext context) {
        this.triggerOperation = context.triggerOperation;
        this.newList = (List<Dossier_item__c>)context.newList;
        this.oldList = (List<Dossier_item__c>)context.oldList;
        this.newMap = (Map<Id, Dossier_item__c>)context.newMap;
        this.oldMap = (Map<Id, Dossier_item__c>)context.oldMap;

        this.dossierSelectorInstance = SelectorManager.getInstance().getDossierSelector();
        this.dossierItemSelectorInstance = SelectorManager.getInstance().getDossierItemSelector();
        
        this.dossierItemAutomatedFieldService = DossierItemServiceManager.getInstance().getDossierItemAutomatedFieldService();
        this.dossierItemStatusService = DossierItemServiceManager.getInstance().getDossierItemStatusService();
        this.dossierItemVersionService = DossierItemServiceManager.getInstance().getDossierItemVersionService();
        this.dossierPhaseProgressService = DossierServiceManager.getInstance().getDossierPhaseProgressService();
        this.dossierItemFullfillmentServiceInstance = DossierItemServiceManager.getInstance().getDossierItemFullfillmentService();

		this.dossierItemDomainInstance = new DossierItemDomain(this.oldList, this.oldMap, this.newList, this.newMap);
    }
    
    public void execute() {
        switch on this.triggerOperation {
            when BEFORE_INSERT {
                this.handleBeforeInsert();
            }
            when AFTER_INSERT {
                this.handleAfterInsert();
            }
            when BEFORE_UPDATE {
                this.handleBeforeUpdate();
            }
            when AFTER_UPDATE {
                this.handleAfterUpdate();
            }
            when BEFORE_DELETE {
                this.handleBeforeDelete();
            }
        }
    }

    private void handleBeforeInsert() {
        // Process basic field setup and derivations that must happen before insert
        DossierItemDomain.ProcessingResult result = dossierItemDomainInstance.processBeforeInsert();
        
        // Set basic fields (Name, Unique ID, etc.)
        dossierItemAutomatedFieldService.setBasicFields(result.itemsNeedingBasicFields);
        
        // Set status transition fields (timestamp opened etc)
        dossierItemStatusService.setStatusTransitionFields(result.itemsNeedingStatusTransitionFieldsSet);
        
        // Set version information (version number, etc)
        dossierItemVersionService.setVersionInfoOnInsert(result.itemsNeedingVersionSetup);
        
        // Set expiration date if needed (based onissued date)
        dossierItemAutomatedFieldService.setExpirationDate(result.itemsNeedingExpirationDateCalculation);
    }

    private void handleAfterInsert() {
        DossierItemDomain.ProcessingResult result = dossierItemDomainInstance.processAfterInsert();
        
        // Update older versions' flags (Most recent, etc.)
        dossierItemVersionService.updateVersionInfoOlderVersionsOnInsert(new Map<Id, Dossier_item__c>(result.itemsNeedingOlderVersionUpdates));
        
        // Update dossier phase progress information
        dossierPhaseProgressService.updateDossierInformationItemAdd(new Map<Id, Dossier_item__c>(result.itemsWarrantingDossierInformationUpdate));
    }

    private void handleBeforeUpdate() {
        DossierItemDomain.ProcessingResult result = dossierItemDomainInstance.processBeforeUpdate();
        
        DossierItemDomain.openDossierItemsFromPendingSpecification(result.dossierItemsToOpenFromPendingSpecification);
        
        // Set status transition timestamps and user fields
        dossierItemStatusService.updateSetStatusTransitionFields(
            result.oldDossierItemsStatusChanged,
            result.newDossierItemsStatusChanged);
        
        // Update expiration date if issued date changed
        dossierItemAutomatedFieldService.setExpirationDate(result.itemsNeedingExpirationDateCalculation);
    }

    private void handleAfterUpdate() {
        DossierItemDomain.ProcessingResult result = dossierItemDomainInstance.processAfterUpdate();
        
        // Handle cancellation of items if needed (reset most recent / most recent non cancelled)
        if (!result.cancelledItems.isEmpty()) {
            dossierItemVersionService.handleDossierItemCancellation(
                new Map<Id, Dossier_item__c>(result.cancelledItems));
        }
        
        if (result.uncancelledItems.size() > 0) {
            dossierItemVersionService.handleDossierItemUncancellation(
                new Map<Id, Dossier_item__c>(result.uncancelledItems));
        }

        // Cancel redundant open items if any items were completed
        if (!result.completedItemsForFulfillmentCheck.isEmpty()) {
            dossierItemFullfillmentServiceInstance.cancelOpenDossierItemsThatFulfillSameRequirementsOnCompletion(
                result.completedItemsForFulfillmentCheck);
        }
        
        // Update dossier phase progress information for status changes
        if (!result.newDossierItemsStatusChanged.isEmpty()) {
            dossierPhaseProgressService.updateDossierInformationItemStatusChange(
                result.oldDossierItemsStatusChanged, 
                result.newDossierItemsStatusChanged);
        }
    }

    private void handleBeforeDelete() {
        // Get items with most recent flags that need special handling
        DossierItemDomain.ProcessingResult result = dossierItemDomainInstance.processBeforeDelete();
        
        // Update version info for older versions (make previous most recent etc)
        dossierItemVersionService.handleDossierItemDeletion(
            new Map<Id, Dossier_item__c>(result.itemsNeedingOlderVersionUpdates));
        
        // Update dossier phase information (remove item from dossier phase progress)
        dossierPhaseProgressService.updateDossierInformationItemRemove(
            new Map<Id, Dossier_item__c>(result.itemsWarrantingDossierInformationUpdate));
    }
}