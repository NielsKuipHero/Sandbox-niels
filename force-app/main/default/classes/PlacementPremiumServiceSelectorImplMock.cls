public with sharing class PlacementPremiumServiceSelectorImplMock implements PlacementPremiumServiceSelector, SelectorMock {
    public SelectorUtils.DMLTracker dmlTracker;
    public Map<String, Integer> calledMethods;

    List<Placement_premium_services__c> placementPremiumServices;
    
    public PlacementPremiumServiceSelectorImplMock() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
        this.calledMethods = new Map<String, Integer>();
    }

    public PlacementPremiumServiceSelectorImplMock(List<Placement_premium_services__c> placementPremiumServices) {
        this();
        this.placementPremiumServices = placementPremiumServices;
    }

    public List<Placement_premium_services__c> getPlacementPremiumServicesForPlacements(Set<Id> placementIds, Set<String> premiumServiceNames) {
        List<Placement_premium_services__c> placementPremiumServicesToReturn = new List<Placement_premium_services__c>();
        for (Placement_premium_services__c placementPremiumService : this.placementPremiumServices) {
            if (placementIds.contains(placementPremiumService.Placement__c) && premiumServiceNames.contains(placementPremiumService.Premium_service__r.Name)) {
                placementPremiumServicesToReturn.add(placementPremiumService);
            }
        }
        return placementPremiumServicesToReturn;
    }

    public void clearState() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
        this.calledMethods = new Map<String, Integer>();
    }
}