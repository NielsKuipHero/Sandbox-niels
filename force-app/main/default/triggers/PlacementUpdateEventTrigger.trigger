trigger PlacementUpdateEventTrigger on Placement_update_event__e (after insert) {
    PlacementUpdateEventTriggerHandler handler = new PlacementUpdateEventTriggerHandler();
    handler.handleAfterInsert(Trigger.new);
}