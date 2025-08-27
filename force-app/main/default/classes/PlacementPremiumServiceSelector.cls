public interface PlacementPremiumServiceSelector {
    List<Placement_premium_services__c> getPlacementPremiumServicesForPlacements(Set<Id> placementIds, Set<String> premiumServiceNames);
}