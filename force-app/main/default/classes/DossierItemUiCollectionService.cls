public with sharing class DossierItemUiCollectionService {
    private static final String PLACEMENT_OBJECT_TYPE = 'Placement__c';

    private final PlacementDossierItemCollectionService placementDossierItemCollectionService;
    private final DossierItemSelector dossierItemSelector;
    private final PlacementSelector placementSelector;

    // Constructor for dependency injection
    public DossierItemUiCollectionService(
        PlacementDossierItemCollectionService placementDossierItemCollectionService,
        DossierItemSelector dossierItemSelector,
        PlacementSelector placementSelector
    ) {
        this.placementDossierItemCollectionService = placementDossierItemCollectionService;
        this.dossierItemSelector = dossierItemSelector;
        this.placementSelector = placementSelector;
    }

    private List<Dossier_item__c> getDossierItemsForPlacement(Id placementId) {
        Placement__c placement = placementSelector.getPlacementById(placementId);
        Map<Id, List<Dossier_item__c>> dossierItemsByPlacementId = 
            placementDossierItemCollectionService.collectMostRecentDossierItemsByPlacementId(new List<Placement__c>{placement});
        return dossierItemsByPlacementId.get(placementId);
    }

    private List<Dossier_item__c> getDossierItemsForEntity(Id entityId) {
        List<Dossier_item__c> dossierItems = dossierItemSelector.getMostRecentDossierItemsByEntityIds(new Set<Id>{entityId});
        return dossierItems;
    }

    public List<Dossier_item__c> getMostRecentDossierItems(Id recordId) {
        String objectType = SchemaUtils.getObjectNameFromRecordId(recordId);
        if (objectType == PLACEMENT_OBJECT_TYPE) {
            return getDossierItemsForPlacement(recordId);
        }
        else {
            return getDossierItemsForEntity(recordId);
        }
    }
}