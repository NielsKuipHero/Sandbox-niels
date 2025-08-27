/* Updated dossier progress when dossier items (indirectly) related to it change. Only updates placements with active status. */
public with sharing class CombinedDossierProgressService {
    private PlacementSelector placementSelector;
    private PlacementDossierItemCollectionService placementDossierItemCollectionService;
    
    class CombinedDossierProgressServiceException extends Exception {}
    
    public CombinedDossierProgressService(PlacementSelector placementSelector, PlacementDossierItemCollectionService placementDossierItemCollectionService) {
        this.placementSelector = placementSelector;
        this.placementDossierItemCollectionService = placementDossierItemCollectionService;
    }
    
    @TestVisible
    private CombinedDossierProgressService() {}

    @TestVisible
    private class PlacementDossierProgress {
        public Map<DossierConstants.PHASE, Map<String, Decimal>> statusCountByPhase;
        public Map<DossierConstants.PHASE, Decimal> totalItemsPerPhase;
        
        public PlacementDossierProgress() {
            this.statusCountByPhase = new Map<DossierConstants.PHASE, Map<String, Decimal>>();
            this.totalItemsPerPhase = new Map<DossierConstants.PHASE, Decimal>();
        }
    }

    public void updateDossierProgressOnRelatedPlacements(Map<Id, Set<String>> requiredForByEntityId) {
        if (!(requiredForByEntityId == null || requiredForByEntityId.isEmpty())) {
            Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = this.getEntityIdsByFieldNameOnPlacement(requiredForByEntityId);
            List<Placement__c> placements = this.placementSelector.getPlacementsByEntityFieldMap(entityIdsByFieldNameOnPlacement);
            this.updateDossierProgress(placements);
        }
    }
    
    public void updateDossierProgress(List<Placement__c> placements) {
        List<Placement__c> placementsToUpdate = getUpdatedPlacements(placements);
        
        if (!placementsToUpdate.isEmpty()) {
            this.placementSelector.updatePlacements(placementsToUpdate);
        }
    }

    @TestVisible    
    private Map<String, Set<Id>> getEntityIdsByFieldNameOnPlacement(Map<Id, Set<String>> requiredForByEntityId) {
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = new Map<String, Set<Id>>();

        for (Id entityId : requiredForByEntityId.keySet()) {
            Set<String> requiredForRelations = requiredForByEntityId.get(entityId);

            for (String requiredFor : requiredForRelations) {
                String fieldNameOnPlacement = PlacementDossierDomain.getFieldNameOnPlacementByRequiredFor(DossierDomain.getRequiredFor(requiredFor));

                if (!entityIdsByFieldNameOnPlacement.containsKey(fieldNameOnPlacement)) {
                    entityIdsByFieldNameOnPlacement.put(fieldNameOnPlacement, new Set<Id>());
                }

                entityIdsByFieldNameOnPlacement.get(fieldNameOnPlacement).add(entityId);
            }
        }

        return entityIdsByFieldNameOnPlacement;
    }

    @TestVisible
    private List<Placement__c> getUpdatedPlacements(List<Placement__c> placements) {
        Map<Id, List<Dossier_item__c>> dossierItemsByPlacementId = this.placementDossierItemCollectionService.collectMostRecentDossierItemsByPlacementId(placements);
        List<Placement__c> placementsToUpdate = new List<Placement__c>();

        for (Placement__c placement : placements) {
            List<Dossier_item__c> dossierItems = dossierItemsByPlacementId.get(placement.Id);
            PlacementDossierProgress progressData = calculateDossierProgress(dossierItems);
            Placement__c placementToUpdate = createPlacementToUpdate(placement.Id, progressData);
            placementsToUpdate.add(placementToUpdate);
        }

        return placementsToUpdate;
    }
    
    @TestVisible
    private PlacementDossierProgress calculateDossierProgress(List<Dossier_item__c> dossierItems) {
        PlacementDossierProgress progress = new PlacementDossierProgress();
        
        for (Dossier_item__c dossierItem : dossierItems) {
            DossierConstants.PHASE phase = DossierDomain.getPhase(dossierItem.Dossier_item_definition__r.Prerequisite_for__c);
            String status = dossierItem.Status__c;
            if (DossierItemDomain.isActiveStatus(status)) {
                updateTotalItemsCount(progress, phase);
                updateStatusCount(progress, phase, status);
            }
        }
        
        return progress;
    }
    
    @TestVisible
    private void updateTotalItemsCount(PlacementDossierProgress progress, DossierConstants.PHASE phase) {
        if (!progress.totalItemsPerPhase.containsKey(phase)) {
            progress.totalItemsPerPhase.put(phase, 0);
        }
        
        progress.totalItemsPerPhase.put(phase, progress.totalItemsPerPhase.get(phase) + 1);
    }
    
    @TestVisible
    private void updateStatusCount(PlacementDossierProgress progress, DossierConstants.PHASE phase, String status) {
        // Initialize the map for this phase if it doesn't exist
        if (!progress.statusCountByPhase.containsKey(phase)) {
            progress.statusCountByPhase.put(phase, new Map<String, Decimal>());
        }
        
        // Initialize the count for this status if it doesn't exist
        if (!progress.statusCountByPhase.get(phase).containsKey(status)) {
            progress.statusCountByPhase.get(phase).put(status, 0);
        }
        
        // Increment the count
        Decimal currentCount = progress.statusCountByPhase.get(phase).get(status);
        progress.statusCountByPhase.get(phase).put(status, currentCount + 1);
    }
    
    @TestVisible
    private Placement__c createPlacementToUpdate(Id placementId, PlacementDossierProgress progressData) {
        Placement__c placementToUpdate = new Placement__c(Id = placementId);
        updatePlacementWithProgressData(placementToUpdate, progressData);
        return placementToUpdate;
    }
    
    @TestVisible
    private void updatePlacementWithProgressData(Placement__c placement, PlacementDossierProgress progressData) {
        for (DossierConstants.PHASE phase : DossierConstants.PHASE.values()) {
            if (DossierConstants.phaseToFieldPrefixMap.containsKey(phase)) {
                String fieldPrefix = PlacementDossierConstants.dossierProgressPhaseFields.get(phase);
                Decimal totalItems = progressData.totalItemsPerPhase.get(phase);
                Map<String, Decimal> statusCounts = progressData.statusCountByPhase.get(phase);
                updatePhaseProgress(placement, fieldPrefix, totalItems, statusCounts);
            } else {
                throw new CombinedDossierProgressServiceException('Invalid phase: ' + phase);
            }
        }
    }
    
    @TestVisible
    private void updatePhaseProgress(Placement__c placement, String fieldPrefix, Decimal totalItemsPhase, Map<String, Decimal> countByStatus) {
        // Initialize all fields to zero
        initializeProgressFields(placement, fieldPrefix);
        
        if (countByStatus != null) {
            updateStatusFields(placement, fieldPrefix, countByStatus);
        }
        
        placement.put(fieldPrefix + PlacementDossierConstants.totalItemsFieldPostFix, totalItemsPhase ?? 0);
    }
    
    @TestVisible
    private void initializeProgressFields(Placement__c placement, String fieldPrefix) {
        for (String fieldPostFix : PlacementDossierConstants.dossierProgressFieldPostFixes) {
            placement.put(fieldPrefix + fieldPostFix, 0);
        }
    }
    
    @TestVisible
    private void updateStatusFields(Placement__c placement, String fieldPrefix, Map<String, Decimal> countByStatus) {
        for (String status : countByStatus.keySet()) {
            Decimal count = countByStatus.get(status);
            if (DossierConstants.COMPLETED_STATUS == status || DossierConstants.APPROVED_STATUS == status) {
                Decimal currentValue = (Decimal)placement.get(fieldPrefix + 'completed_items__c') ?? 0;
                placement.put(fieldPrefix + 'completed_items__c', currentValue + count);
            }
            else if (DossierConstants.OPEN_STATUS == status || DossierConstants.REJECTED_STATUS == status) {
                Decimal currentValue = (Decimal)placement.get(fieldPrefix + 'open_items__c') ?? 0;
                placement.put(fieldPrefix + 'open_items__c', currentValue + count);
            }
            else if (DossierConstants.SUBMITTED_STATUS == status) {
                Decimal currentValue = (Decimal)placement.get(fieldPrefix + 'submitted_items__c') ?? 0;
                placement.put(fieldPrefix + 'submitted_items__c', currentValue + count);
            }
            else if (DossierConstants.PENDING_SPECIFICATION_STATUS == status) {
                Decimal currentValue = (Decimal)placement.get(fieldPrefix + 'pending_specification_items__c') ?? 0;
                placement.put(fieldPrefix + 'pending_specification_items__c', currentValue + count);
            }
        }
    }
}