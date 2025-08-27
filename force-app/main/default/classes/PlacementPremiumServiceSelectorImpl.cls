public with sharing class PlacementPremiumServiceSelectorImpl implements PlacementPremiumServiceSelector {
    public List<Placement_premium_services__c> getPlacementPremiumServicesForPlacements(Set<Id> placementIds, Set<String> premiumServiceNames) {
        return [SELECT Id, Placement__c, Premium_service__r.Name FROM Placement_premium_services__c WHERE Placement__c IN :placementIds
        AND Premium_service__r.Name IN :premiumServiceNames];
    }
}