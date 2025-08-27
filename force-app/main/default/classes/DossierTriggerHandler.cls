public without sharing class DossierTriggerHandler {
    private System.TriggerOperation triggerOperation;
    private List<Dossier__c> newList;
    private List<Dossier__c> oldList;
    private Map<Id, Dossier__c> newMap;
    private Map<Id, Dossier__c> oldMap;

    private InsuranceRequirementsService insuranceRequirementsService;
    private DossierPhaseProgressService dossierPhaseProgressService;
    private DossierItemSelector dossierItemSelector;

    public DossierTriggerHandler(TriggerContext triggerContext) {
        this.triggerOperation = triggerContext.triggerOperation;
        this.newList = (List<Dossier__c>)triggerContext.newList;
        this.oldList = (List<Dossier__c>)triggerContext.oldList;
        this.newMap = (Map<Id, Dossier__c>)triggerContext.newMap;
        this.oldMap = (Map<Id, Dossier__c>)triggerContext.oldMap;

        this.insuranceRequirementsService = PlacementServiceManager.getInstance().getInsuranceRequirementsService();
        this.dossierPhaseProgressService = DossierServiceManager.getInstance().getDossierPhaseProgressService();
        
        this.dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
    }

    public void execute() {
        switch on this.triggerOperation {
            when BEFORE_INSERT {
            }
            when AFTER_INSERT {
            }
            when BEFORE_UPDATE {
            }
            when AFTER_UPDATE{
                this.handleAfterUpdate();
            }
            when BEFORE_DELETE {
                this.handleBeforeDelete();
            }
            when AFTER_DELETE{
            }
        }
    }

    private void handleAfterUpdate() {
        Map<Id, Dossier__c> dossiersToRecalcuateInsuranceRequirementsFor = new Map<Id, Dossier__c>();

        for (Id dossierId: this.newMap.keySet()) {
            Dossier__c newDossier = this.newMap.get(dossierId);
            Dossier__c oldDossier = this.oldMap.get(dossierId);

            if (newDossier.Recalculate_insurance_requirements__c == true) {
                dossiersToRecalcuateInsuranceRequirementsFor.put(newDossier.Account__c, newDossier);
            }
        }

        this.insuranceRequirementsService.calculateVendorDossierInsuranceRequirements(dossiersToRecalcuateInsuranceRequirementsFor);
    }

    private void handleBeforeDelete() {
        List<Dossier_item__c> dossierItemsToDelete = this.dossierItemSelector.getDossierItemsByDossierId(new Set<Id>(this.oldMap.keySet()));
        this.dossierItemSelector.deleteDossierItems(dossierItemsToDelete);
    }
}