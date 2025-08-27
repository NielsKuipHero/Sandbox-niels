public class PlacementUpdateQueueable implements Queueable, Database.AllowsCallouts {
    private List<Placement__c> placementsToUpdate;
    private PlacementSelector placementSelector;
    
    public PlacementUpdateQueueable(List<Placement__c> placementsToUpdate, PlacementSelector placementSelector) {
        this.placementsToUpdate = placementsToUpdate;
        this.placementSelector = placementSelector;
    }
    
    public void execute(QueueableContext context) {
        if (!placementsToUpdate.isEmpty()) {
            placementSelector.updatePlacements(placementsToUpdate);
        }
    }
}