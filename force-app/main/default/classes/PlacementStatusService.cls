public with sharing class PlacementStatusService {
    PlacementSelector placementSelector;

    public PlacementStatusService(PlacementSelector placementSelector) {
        this.placementSelector = placementSelector;
    }

    @TestVisible
    private PlacementStatusService() {}

    public void setStatusOnNewPlacements(List<Placement__c> placements) {
        if (!(placements == null || placements.isEmpty())) {
            for (Placement__c placement : placements) {
                String status = PlacementDomain.getStatusFromDates(placement);
                placement.Status__c = status;
            }
        }
    }

    public void updateStatusOnPlacements(List<Placement__c> placements) {
        List<Placement__c> placementsToUpdate = this.getPlacementsForStatusUpdate(placements);
        
        if (!placementsToUpdate.isEmpty()) {
            this.placementSelector.updatePlacements(placementsToUpdate);
        }
    }

    @TestVisible
    private List<Placement__c> getPlacementsForStatusUpdate(List<Placement__c> placements) {
        List<Placement__c> placementsToUpdate = new List<Placement__c>();
        for (Placement__c placement : placements) {
            String status = PlacementDomain.getStatusFromDates(placement);
            Placement__c placementToUpdate = new Placement__c(
                Id = placement.Id,
                Status__c = status
            );
            placementsToUpdate.add(placementToUpdate);
        }

        return placementsToUpdate;
    }

    public void activatePlacements() {
        List<Placement__c> placements = this.placementSelector.getPlacementsForActivation();
        System.debug('placements to activate: ' + placements);
        for (Placement__c placement : placements) {
            placement.Status__c = PlacementConstants.activeStatus;
        }
        this.placementSelector.updatePlacements(placements);
    }

    public void endPlacements() {
        List<Placement__c> placements = this.placementSelector.getPlacementsForEnd();
        System.debug('placements to end: ' + placements);
        for (Placement__c placement : placements) {
            placement.Status__c = PlacementConstants.endedStatus;
        }
        this.placementSelector.updatePlacements(placements);
    }
}