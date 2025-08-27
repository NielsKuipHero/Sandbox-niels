public with sharing class PlacementDossierPhaseService {
    private PlacementSelector placementSelector;

    public PlacementDossierPhaseService(PlacementSelector placementSelector) {
        this.placementSelector = placementSelector;
    }

    @TestVisible
    private PlacementDossierPhaseService() {}
    
    public void updateDossierPhaseCompletionChanged(Placement__c oldPlacement, Placement__c newPlacement, 
    Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId) {
        for (DossierConstants.PHASE phase : PlacementDossierConstants.dossierProgressPhaseFields.keySet()) {
            String fieldPrefix = PlacementDossierConstants.dossierProgressPhaseFields.get(phase);
            String completedFieldName = fieldPrefix + PlacementDossierConstants.fieldNamePostFixesByStatus.get('Completed');
            String totalFieldName = fieldPrefix + PlacementDossierConstants.fieldNamePostFixesByStatus.get('Total');
            
            Decimal oldCompleted = (Decimal)oldPlacement.get(completedFieldName);
            Decimal oldTotal = (Decimal)oldPlacement.get(totalFieldName);
            Decimal newCompleted = (Decimal)newPlacement.get(completedFieldName);
            Decimal newTotal = (Decimal)newPlacement.get(totalFieldName);
            
            Boolean wasCompleted = oldTotal != null && oldCompleted != null && oldTotal > 0 && oldCompleted == oldTotal;
            Boolean isCompleted = newTotal != null && newCompleted != null && newTotal > 0 && newCompleted == newTotal;
            
            if (wasCompleted != isCompleted) {
                if (!phaseCompletionChangesByPlacementId.containsKey(newPlacement.Id)) {
                    phaseCompletionChangesByPlacementId.put(newPlacement.Id, new Map<DossierConstants.PHASE, Boolean>());
                }
                phaseCompletionChangesByPlacementId.get(newPlacement.Id).put(phase, isCompleted);
            }
        }
    }

    public void updateDossierPhaseCompletionChanged(Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId) {
        if (!(phaseCompletionChangesByPlacementId == null || phaseCompletionChangesByPlacementId.isEmpty())) {
            List<Placement__c> placementsToUpdate = this.getUpdatedPlacements(phaseCompletionChangesByPlacementId);
            
            if (!placementsToUpdate.isEmpty()) {
                this.placementSelector.updatePlacements(placementsToUpdate);
            }
        }
    }
    
    @TestVisible
    private List<Placement__c> getUpdatedPlacements(Map<Id, Map<DossierConstants.PHASE, Boolean>> phaseCompletionChangesByPlacementId) {
        List<Placement__c> placementsToUpdate = new List<Placement__c>();

        for (Id placementId : phaseCompletionChangesByPlacementId.keySet()) {
            Placement__c placement = new Placement__c(Id = placementId);
            Map<DossierConstants.PHASE, Boolean> phaseCompletionChanges = phaseCompletionChangesByPlacementId.get(placementId);
            for (DossierConstants.PHASE phase : phaseCompletionChanges.keySet()) {
                Boolean isCompleted = phaseCompletionChanges.get(phase);
                String fieldName = PlacementDossierConstants.progressCompletedFieldNames.get(phase);
                String timestampFieldName = 'Timestamp_' + fieldName;
                placement.put(fieldName, isCompleted);
                placement.put(timestampFieldName, System.now());
            }
            placementsToUpdate.add(placement);
        }

        return placementsToUpdate;
    }
}