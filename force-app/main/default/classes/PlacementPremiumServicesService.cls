public with sharing class PlacementPremiumServicesService {
    @TestVisible
    private final Map<String, String> picklistValueByPremiumServiceName = new Map<String, String>{
        'Selfbilling' => 'Selfbilling - Customer prepares the invoice on behalf of Contractor',
        'Betaaltermijn van jouw factuur naar 30 dagen' => 'An abbreviated payment period of 30 days',
        'Betaaltermijn van jouw factuur naar 15 dagen' => 'An abbreviated payment period of 15 days',
        'Betaaltermijn van jouw factuur naar 10 dagen' => 'An abbreviated payment period of 10 days',
        'Betaaltermijn van jouw factuur naar 7 dagen' => 'An abbreviated payment period of 7 days',
        'Betaaltermijn van jouw factuur naar 48 uur' => 'An abbreviated payment period of 48 hours',
        'Bedrijfs/beroepsaansprakelijkheidsverzekering' => 'Customer\'s business and professional liability insurance'
    };

    private final PlacementPremiumServiceSelector placementPremiumServiceSelector;
    private final PlacementSelector placementSelector;

    public PlacementPremiumServicesService(PlacementPremiumServiceSelector placementPremiumServiceSelector, PlacementSelector placementSelector) {
        this.placementPremiumServiceSelector = placementPremiumServiceSelector;
        this.placementSelector = placementSelector;
    }

    public void updatePlacementHeroPremiumServices(Set<Id> placementIds) {
        List<Placement__c> placementsToUpdate = getPlacementsWithUpdatedSelectedServices(placementIds);

        if (!placementsToUpdate.isEmpty()) {
            this.placementSelector.updatePlacements(placementsToUpdate);
        }
    }

    public void enqueuePremiumServiceUpserts(Set<Id> premiumServiceIds) {
        AsyncUtil.runAsyncScript(premiumServiceIds, 'BCUpsertPremiumService');
    }

    public void enqueuePremiumServiceUpserts(List<Placement_Premium_Services__c> premiumServices) {
        AsyncUtil.runAsyncScript(DeveloperUtils.getIdFieldSet(premiumServices, 'Id'), 'BCUpsertPremiumService');
    }

    @TestVisible
    private List<Placement__c> getPlacementsWithUpdatedSelectedServices(Set<Id> placementIds) {
        List<Placement_premium_services__c> placementPremiumServices = this.placementPremiumServiceSelector.getPlacementPremiumServicesForPlacements(placementIds, this.picklistValueByPremiumServiceName.keySet());
        Map<Id, Set<String>> selectedServicesByPlacementId = new Map<Id, Set<String>>();

        for (Placement_premium_services__c placementPremiumService : placementPremiumServices) {
            if (!selectedServicesByPlacementId.containsKey(placementPremiumService.Placement__c)) {
                selectedServicesByPlacementId.put(placementPremiumService.Placement__c, new Set<String>());
            }

            selectedServicesByPlacementId.get(placementPremiumService.Placement__c).add(picklistValueByPremiumServiceName.get(placementPremiumService.Premium_service__r.Name));
        }

        List<Placement__c> placementsToUpdate = new List<Placement__c>();
        for (Id placementId : placementIds) {
            placementsToUpdate.add(new Placement__c(
                Id = placementId, 
                Hero_premium_services__c = String.join(new List<String>(selectedServicesByPlacementId.get(placementId)), ';')
            ));
        }

        return placementsToUpdate;
    }
}