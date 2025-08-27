public class PlacementEventService {
    public static Map<String, Decimal> publishedEvents = new Map<String, Decimal>();
    private static Set<String> publishedEventIds = new Set<String>();
    
    /**
     * Publishes welcome email events for the given placements
     */
    public static void publishWelcomeEmailEvents(List<Placement__c> placements) {
        if (placements == null || placements.isEmpty()) {
            return;
        }
        
        List<Placement_update_event__e> events = new List<Placement_update_event__e>();
        
        for (Placement__c placement : placements) {
            String eventId = generateEventId(placement.Id, 'Welcome_email');

            // Check if this event was already published in this transaction
            if (!publishedEventIds.contains(eventId)) {
                events.add(new Placement_update_event__e(
                    Placement_id__c = placement.Id,
                    Update_type__c = 'Welcome_email',
                    Event_id__c = eventId
                ));
                publishedEventIds.add(eventId);
            }
        }
        
        if (!events.isEmpty()) {
            PlacementEventService.publishedEvents.put('Welcome_email', events.size());
            EventBus.publish(events);
        }
    }
    
    /**
     * Publishes dossier item creation events for the given placements
     */
    public static void publishDossierItemCreationEvents(List<Placement__c> placements) {
        if (placements == null || placements.isEmpty()) {
            return;
        }
        
        List<Placement_update_event__e> events = new List<Placement_update_event__e>();
        
        for (Placement__c placement : placements) {
            String eventId = generateEventId(placement.Id, 'Dossier_item_creation');
            
            // Check if this event was already published in this transaction
            if (!publishedEventIds.contains(eventId)) {
                events.add(new Placement_update_event__e(
                    Placement_id__c = placement.Id,
                    Update_type__c = 'Dossier_item_creation',
                    Event_id__c = eventId
                ));
                publishedEventIds.add(eventId);
            }
        }
        
        if (!events.isEmpty()) {
            PlacementEventService.publishedEvents.put('Dossier_item_creation', events.size());
            EventBus.publish(events);
        }
    }
    
    /**
     * Publishes events for multiple placement IDs and update types
     */
    public static void publishEvents(Map<String, Set<Id>> placementIdsByUpdateType) {
        if (placementIdsByUpdateType == null || placementIdsByUpdateType.isEmpty()) {
            return;
        }
        
        List<Placement_update_event__e> events = new List<Placement_update_event__e>();
        
        for (String updateType : placementIdsByUpdateType.keySet()) {
            Set<Id> placementIds = placementIdsByUpdateType.get(updateType);
            Integer publishedCount = 0;

            for (Id placementId : placementIds) {
                String eventId = generateEventId(placementId, updateType);
                
                // Check if this event was already published in this transaction
                if (!publishedEventIds.contains(eventId)) {
                    events.add(new Placement_update_event__e(
                        Placement_id__c = placementId,
                        Update_type__c = updateType,
                        Event_id__c = eventId
                    ));
                    publishedEventIds.add(eventId);
                    publishedCount++;
                }
            }
            
            PlacementEventService.publishedEvents.put(updateType, publishedCount);
        }
        
        if (!events.isEmpty()) {
            EventBus.publish(events);
        }
    }
    
    /**
     * Generates a unique event ID based on placement ID and update type
     */
    private static String generateEventId(Id placementId, String updateType) {
        return placementId + '_' + updateType;
    }
    
    /**
     * Clears the published event IDs set (useful for testing)
     */
    @TestVisible
    public static void resetInstance() {
        publishedEvents = new Map<String, Decimal>();
        publishedEventIds.clear();
    }
}