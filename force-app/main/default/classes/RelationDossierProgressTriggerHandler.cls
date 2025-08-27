public with sharing class RelationDossierProgressTriggerHandler {
    private List<Relation_dossier_progress_change__e> newEvents;

    private CombinedDossierProgressService combinedDossierProgressService;

    public RelationDossierProgressTriggerHandler(List<Relation_dossier_progress_change__e> newEvents) {
        System.debug('RelationDossierProgressTriggerHandler constructor');
        this.newEvents = newEvents;
        this.combinedDossierProgressService = PlacementServiceManager.getInstance().getCombinedDossierProgressService();
    }

    public void execute() {
        handleAfterInsert();
    }

    private void handleAfterInsert() {
        System.debug('handleAfterInsert');
        this.updatePlacementsDossierProgress();
    }

    private void updatePlacementsDossierProgress() {
        Map<Id, Set<String>> requiredForByEntityId = combineEventData(this.newEvents);
        this.combinedDossierProgressService.updateDossierProgressOnRelatedPlacements(requiredForByEntityId);
    }

    @TestVisible
    private Map<Id, Set<String>> combineEventData(List<Relation_dossier_progress_change__e> events) {
        Map<Id, Set<String>> requiredForByEntityId = new Map<Id, Set<String>>();

        for (Relation_dossier_progress_change__e event : events) {
            Map<Id, Set<String>> requiredForByEntityIdEvent = (Map<Id, Set<String>>)JSON.deserialize(event.data__c, Map<Id, Set<String>>.class);

            for (Id entityId : requiredForByEntityIdEvent.keySet()) {
                if (!requiredForByEntityId.containsKey(entityId)) {
                    requiredForByEntityId.put(entityId, new Set<String>());
                }

                requiredForByEntityId.get(entityId).addAll(requiredForByEntityIdEvent.get(entityId));
            }
        }

        return requiredForByEntityId;
    }
}