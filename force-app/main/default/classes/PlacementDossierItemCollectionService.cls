public with sharing class PlacementDossierItemCollectionService {
    private final DossierItemEligibilityService dossierItemEligibilityService;
    private final DossierItemSelector dossierItemSelector;
    
    public PlacementDossierItemCollectionService(DossierItemSelector dossierItemSelector, DossierItemEligibilityService dossierItemEligibilityService) {
        this.dossierItemSelector = dossierItemSelector;
        this.dossierItemEligibilityService = dossierItemEligibilityService;
    }

    @TestVisible
    private PlacementDossierItemCollectionService() {}

    public Map<Id, List<Dossier_item__c>> collectMostRecentDossierItemsByPlacementId(List<Placement__c> placements) {
        if (placements == null || placements.isEmpty()) {
            return new Map<Id, List<Dossier_item__c>>();
        }
        
        Map<Id, Set<Dossier_item_applicability__c>> applicabilitiesByPlacementId = 
            getApplicableDefinitions(placements);

        Map<Id, List<Dossier_item__c>> dossierItemsByPlacementId = initializeResultMap(placements);
        
        Map<String, Map<Id, List<Dossier_item__c>>> dossierItemsByRequiredForByEntity = 
            groupDossierItemsByRequiredForAndEntity(placements);

        matchDossierItemsToPlacements(
            placements, 
            applicabilitiesByPlacementId, 
            dossierItemsByRequiredForByEntity, 
            dossierItemsByPlacementId
        );
        
        return dossierItemsByPlacementId;
    }

    private Map<Id, Set<Dossier_item_applicability__c>> getApplicableDefinitions(List<Placement__c> placements) {
        return dossierItemEligibilityService.getApplicableDefinitionsByPlacementIds(placements);
    }

    private Map<Id, List<Dossier_item__c>> initializeResultMap(List<Placement__c> placements) {
        Map<Id, List<Dossier_item__c>> resultMap = new Map<Id, List<Dossier_item__c>>();
        for (Placement__c placement : placements) {
            resultMap.put(placement.Id, new List<Dossier_item__c>());
        }
        return resultMap;
    }

    @TestVisible
    private Map<String, Map<Id, List<Dossier_item__c>>> groupDossierItemsByRequiredForAndEntity(List<Placement__c> placements) {
        Set<Id> entityIds = collectPlacementEntityIds(placements);
        List<Dossier_item__c> allDossierItems = dossierItemSelector.getMostRecentDossierItemsByEntityIds(entityIds);
        Map<String, Map<Id, List<Dossier_item__c>>> dossierItemsByRequiredForByEntity = 
            new Map<String, Map<Id, List<Dossier_item__c>>>();
            
        for (Dossier_item__c item : allDossierItems) {
            String requiredFor = item.Dossier_item_definition__r.Required_for_every__c;
            Id entityId = item.Dossier__r.Related_entity_id__c;
            
            if (!dossierItemsByRequiredForByEntity.containsKey(requiredFor)) {
                dossierItemsByRequiredForByEntity.put(requiredFor, new Map<Id, List<Dossier_item__c>>());
            }
            if (!dossierItemsByRequiredForByEntity.get(requiredFor).containsKey(entityId)) {
                dossierItemsByRequiredForByEntity.get(requiredFor).put(entityId, new List<Dossier_item__c>());
            }
            dossierItemsByRequiredForByEntity.get(requiredFor).get(entityId).add(item);
        }
        
        return dossierItemsByRequiredForByEntity;
    }

    @TestVisible
    private void matchDossierItemsToPlacements(
        List<Placement__c> placements,
        Map<Id, Set<Dossier_item_applicability__c>> applicabilitiesByPlacementId,
        Map<String, Map<Id, List<Dossier_item__c>>> dossierItemsByRequiredForByEntity,
        Map<Id, List<Dossier_item__c>> dossierItemsByPlacementId
    ) {
        for (Placement__c placement : placements) {
            Set<Dossier_item_applicability__c> applicableDefinitions = applicabilitiesByPlacementId.get(placement.Id);
            if (applicableDefinitions == null) continue;
            
            Map<String, Id> roleToEntityId = PlacementDomain.getPlacementRelationMap(placement);
            
            for (Dossier_item_applicability__c applicability : applicableDefinitions) {
                matchDossierItemsForApplicability(
                    placement.Id,
                    applicability,
                    roleToEntityId,
                    dossierItemsByRequiredForByEntity,
                    dossierItemsByPlacementId
                );
            }
        }
    }

    @TestVisible
    private void matchDossierItemsForApplicability(
        Id placementId,
        Dossier_item_applicability__c applicability,
        Map<String, Id> roleToEntityId,
        Map<String, Map<Id, List<Dossier_item__c>>> dossierItemsByRequiredForByEntity,
        Map<Id, List<Dossier_item__c>> dossierItemsByPlacementId
    ) {
        String requiredFor = applicability.Dossier_item_definition__r.Required_for_every__c;
        DossierConstants.REQUIRED_FOR requiredForEnum = DossierDomain.getRequiredFor(requiredFor);
        DossierConstants.ROLE correspondingRole = DossierDomain.getCorrespondingRole(requiredForEnum);
        String roleString = DossierDomain.getRoleString(correspondingRole);
        
        Id entityId = roleToEntityId.get(roleString);
        if (entityId != null && dossierItemsByRequiredForByEntity.containsKey(requiredFor)) {
            Map<Id, List<Dossier_item__c>> itemsByEntity = dossierItemsByRequiredForByEntity.get(requiredFor);
            if (itemsByEntity.containsKey(entityId)) {
                for (Dossier_item__c item : itemsByEntity.get(entityId)) {
                    if (item.Dossier_item_definition__c == applicability.Dossier_item_definition__c) {
                        dossierItemsByPlacementId.get(placementId).add(item);
                    }
                }
            }
        }
    }
    
    @TestVisible
    private Set<Id> collectPlacementEntityIds(List<Placement__c> placements) {
        Set<Id> allEntityIds = new Set<Id>();
        
        for (Placement__c placement : placements) {
            allEntityIds.addAll(PlacementDomain.getEntityIds(new List<Placement__c>{placement}));
        }
        
        return allEntityIds;
    }
}