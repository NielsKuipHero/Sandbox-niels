public with sharing class PlacementPremiumServiceTriggerHandler {
    private TriggerContext triggerContext;
    private System.TriggerOperation triggerOperation;
    private List<Placement_premium_services__c> newList;
    private List<Placement_premium_services__c> oldList;
    private Map<Id, Placement_premium_services__c> newMap;
    private Map<Id, Placement_premium_services__c> oldMap;

    private PlacementPremiumServicesService placementPremiumServicesService;

    public PlacementPremiumServiceTriggerHandler(TriggerContext triggerContext) {
        this.triggerContext = triggerContext;
        this.triggerOperation = triggerContext.triggerOperation;
        this.newList = (List<Placement_premium_services__c>)triggerContext.newList;
        this.newMap = (Map<Id, Placement_premium_services__c>)triggerContext.newMap;
        this.oldMap = (Map<Id, Placement_premium_services__c>)triggerContext.oldMap;
        this.oldList = (List<Placement_premium_services__c>)triggerContext.oldList;

        this.placementPremiumServicesService = PlacementServiceManager.getInstance().getPlacementPremiumServicesService();
    }

    public void execute() {
        switch on this.triggerOperation {
            when AFTER_INSERT {
                handleAfterInsert();
            }
            when AFTER_UPDATE {
                handleAfterUpdate();
            }
            when AFTER_DELETE {
                handleAfterDelete();
            }
        }
    }

    private void handleAfterInsert() {
        // Update aggregated premium services on Placement
        this.placementPremiumServicesService.updatePlacementHeroPremiumServices(DeveloperUtils.getIdFieldSet(this.newList, 'Placement__c'));

        // Enqueue BC upsert for created premium services via service
        this.placementPremiumServicesService.enqueuePremiumServiceUpserts(this.newList);
    }

    private void handleAfterUpdate() {
        // Update aggregated premium services on Placement
        this.placementPremiumServicesService.updatePlacementHeroPremiumServices(DeveloperUtils.getIdFieldSet(this.newList, 'Placement__c'));
    }

    private void handleAfterDelete() {
        // Update aggregated premium services on Placement
        this.placementPremiumServicesService.updatePlacementHeroPremiumServices(DeveloperUtils.getIdFieldSet(this.oldList, 'Placement__c'));
    }
}