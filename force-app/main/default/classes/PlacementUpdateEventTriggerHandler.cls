public class PlacementUpdateEventTriggerHandler {
    private PlacementSelector placementSelector;
    private PlacementEmailService placementEmailService;
    private DossierItemCreationService dossierItemCreationService;
    
    public PlacementUpdateEventTriggerHandler() {
        PlacementServiceManager placementServiceManager = PlacementServiceManager.getInstance();
        DossierItemServiceManager dossierItemServiceManager = DossierItemServiceManager.getInstance();
        this.placementSelector = SelectorManager.getInstance().getPlacementSelector();
        this.placementEmailService = placementServiceManager.getPlacementEmailService();
        this.dossierItemCreationService = dossierItemServiceManager.getDossierItemCreationService();
    }
    
    public void handleAfterInsert(List<Placement_update_event__e> events) {
        // Group events by type for bulk processing
        Map<String, List<Placement_update_event__e>> eventsByType = new Map<String, List<Placement_update_event__e>>();
        
        for (Placement_update_event__e event : events) {
            if (!eventsByType.containsKey(event.Update_type__c)) {
                eventsByType.put(event.Update_type__c, new List<Placement_update_event__e>());
            }
            eventsByType.get(event.Update_type__c).add(event);
        }
        
        // Process each event type
        if (eventsByType.containsKey('Welcome_email')) {
            processWelcomeEmailEvents(eventsByType.get('Welcome_email'));
        }
        
        if (eventsByType.containsKey('Dossier_item_creation')) {
            processDossierItemCreationEvents(eventsByType.get('Dossier_item_creation'));
        }
    }
    
    private void processWelcomeEmailEvents(List<Placement_update_event__e> events) {
        Set<Id> placementIds = new Set<Id>();
        for (Placement_update_event__e event : events) {
            placementIds.add(event.Placement_id__c);
        }
        
        // Re-query placements with fresh data
        Map<Id, Placement__c> placementsById = new Map<Id, Placement__c>(
            this.placementSelector.getPlacementsForWelcomeEmail(placementIds)
        );
        
        if (!placementsById.isEmpty()) {
            this.placementEmailService.sendWelcomeEmail(placementsById.values());
        }
    }
    
    private void processDossierItemCreationEvents(List<Placement_update_event__e> events) {
        Set<Id> placementIds = new Set<Id>();
        for (Placement_update_event__e event : events) {
            placementIds.add(event.Placement_id__c);
        }
        
        // Re-query placements with fresh data
        Map<Id, Placement__c> placementsById = new Map<Id, Placement__c>(
            this.placementSelector.getPlacementsForDossierItemCreation(placementIds)
        );
        
        if (!placementsById.isEmpty()) {
            this.dossierItemCreationService.createDossierItemsForPlacements(placementsById.keySet());
        }
    }
}