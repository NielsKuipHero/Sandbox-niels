public with sharing class PlacementActivationScheduled implements Schedulable {
    private final PlacementStatusService placementStatusServiceInstance;

    public PlacementActivationScheduled() {
        this.placementStatusServiceInstance = PlacementServiceManager.getInstance().getPlacementStatusService();
    }

    public void execute(SchedulableContext context) {
        placementStatusServiceInstance.activatePlacements();
        placementStatusServiceInstance.endPlacements();
    }
}