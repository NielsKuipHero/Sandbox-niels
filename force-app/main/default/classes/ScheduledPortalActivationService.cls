public class ScheduledPortalActivationService implements Schedulable {
    private final PlacementSelector placementSelector;
    private final PortalActivationService portalActivationService;

    public ScheduledPortalActivationService() {
        this.placementSelector = SelectorManager.getInstance().getPlacementSelector();
        this.portalActivationService = PlacementServiceManager.getInstance().getPortalActivationService();
    }

    public void execute(SchedulableContext sc) {
        System.enqueueJob(new PortalActivationQueueable());
    }

    public class PortalActivationQueueable implements Queueable {
        private final PlacementSelector placementSelector;
        private final PortalActivationService portalActivationService;
        private final Integer batchSize = 200;
    
        public PortalActivationQueueable() {
            this.placementSelector = SelectorManager.getInstance().getPlacementSelector();
            this.portalActivationService = PlacementServiceManager.getInstance().getPortalActivationService();
        }
    
        public void execute(QueueableContext context) {
            List<Placement__c> placementsStartingToday = placementSelector.getActivePlacementsWithStartDateTodayAndHeroPortalTimesheet();
            
            if (placementsStartingToday.isEmpty()) {
                return;
            }
    
            Set<Id> hiringManagersToActivate = PlacementDomain.getTimesheetApprovers(placementsStartingToday);
    
            if (!hiringManagersToActivate.isEmpty()) {
                portalActivationService.activateHiringManagers(hiringManagersToActivate);
            }
        }
    }
}