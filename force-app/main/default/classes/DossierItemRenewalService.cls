public with sharing class DossierItemRenewalService {
    enum MODE {
        NEW_PLACEMENT,
        EXPIRATION,
        CONTRACT_RENEWAL
    }

    private MODE mode;
    private DossierItemSelector dossierItemSelector;
    private DossierItemApplicabilitySelector dossierItemApplicabilitySelector;
    private PlacementSelector placementSelector;
    private DossierItemEligibilityService eligibilityService;
    
    public DossierItemRenewalService(
        DossierItemSelector dossierItemSelector, 
        DossierItemApplicabilitySelector dossierItemApplicabilitySelector,
        PlacementSelector placementSelector,
        DossierItemEligibilityService eligibilityService
    ) {
        this.dossierItemSelector = dossierItemSelector;
        this.dossierItemApplicabilitySelector = dossierItemApplicabilitySelector;
        this.placementSelector = placementSelector;
        this.eligibilityService = eligibilityService;
    }

    @TestVisible
    private DossierItemRenewalService() {}
    
    public void renewDossierItemsExpiration() {
        this.mode = DossierItemRenewalService.MODE.EXPIRATION;
        
        // Get dossier items eligible for expiration renewal
        List<Dossier_item__c> itemsForExpiration = this.dossierItemSelector.getDossierItemsForExpiration();
        
        // Find all related placements
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = getEntityIdsByFieldNameOnPlacement(itemsForExpiration);
        List<Placement__c> relatedPlacements = placementSelector.getActivePlacementsByEntityFieldMap(entityIdsByFieldNameOnPlacement);
        
        // Get renewal data
        Map<Id, Id> vendorByEntityId = DossierItemServiceUtils.getVendorByPlacementId(relatedPlacements);
        Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = eligibilityService.getApplicableDefinitionsByEntityIds(relatedPlacements);
        Map<Id, Set<Id>> definitionsByEntityId = DossierItemServiceUtils.getApplicableDefinitionsByEntityIds(applicableDefinitionsByEntityId);
        
        // Generate renewed items
        List<Dossier_item__c> renewedItems = getRenewedDossierItems(itemsForExpiration, definitionsByEntityId, vendorByEntityId);
        
        // Insert the items
        this.dossierItemSelector.insertDossierItems(renewedItems);
    }

    public void renewDossierItemsOnPlacementExtension(List<Placement__c> renewablePlacements) {
        this.mode = DossierItemRenewalService.MODE.CONTRACT_RENEWAL;
        
        // Find all related active placements
        List<Placement__c> relatedPlacements = getActivePlacementsWithRelationsInCommon(renewablePlacements);
        
        // Get items eligible for contract renewal
        List<Dossier_item__c> itemsForRenewal = this.dossierItemSelector.getDossierItemsForContractRenewal(
            PlacementDomain.getEntityIds(relatedPlacements)
        );
        
        // Get renewal data
        Map<Id, Id> vendorByEntityId = DossierItemServiceUtils.getVendorByPlacementId(relatedPlacements);
        Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = eligibilityService.getApplicableDefinitionsByEntityIds(relatedPlacements);
        Map<Id, Set<Id>> definitionsByEntityId = DossierItemServiceUtils.getApplicableDefinitionsByEntityIds(applicableDefinitionsByEntityId);
        
        // Generate renewed items
        List<Dossier_item__c> renewedItems = getRenewedDossierItems(itemsForRenewal, definitionsByEntityId, vendorByEntityId);
        
        // Insert the items
        this.dossierItemSelector.insertDossierItems(renewedItems);
    }

    public void renewDossierItemsNewPlacements(List<Placement__c> createdPlacements) {
        this.mode = DossierItemRenewalService.MODE.NEW_PLACEMENT;
        
        // Find all related active placements
        List<Placement__c> relatedPlacements = getActivePlacementsWithRelationsInCommon(createdPlacements);
        // Get items eligible for new placement renewal
        List<Dossier_item__c> itemsForRenewal = this.dossierItemSelector.getDossierItemsForNewPlacement(
            PlacementDomain.getEntityIds(relatedPlacements)
        );
        // Get renewal data
        Map<Id, Id> vendorByEntityId = DossierItemServiceUtils.getVendorByPlacementId(relatedPlacements);
        Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = eligibilityService.getApplicableDefinitionsByEntityIds(relatedPlacements);
        Map<Id, Set<Id>> definitionsByEntityId = DossierItemServiceUtils.getApplicableDefinitionsByEntityIds(applicableDefinitionsByEntityId);
        // Generate renewed items
        List<Dossier_item__c> renewedItems = getRenewedDossierItems(itemsForRenewal, definitionsByEntityId, vendorByEntityId);
        // Insert the items
        this.dossierItemSelector.insertDossierItems(renewedItems);
    }

    @TestVisible
    private List<Placement__c> getActivePlacementsWithRelationsInCommon(List<Placement__c> inputPlacements) {
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = getEntityIdsByFieldNameOnPlacement(inputPlacements);
        return placementSelector.getActivePlacementsByEntityFieldMap(entityIdsByFieldNameOnPlacement);
    }

    @TestVisible
    private List<Dossier_item__c> getRenewedDossierItems(List<Dossier_item__c> itemsWithRenewableStatus, Map<Id, Set<Id>> definitionsByEntityId, Map<Id, Id> vendorByEntityId) {
        List<Dossier_item__c> renewedItems = new List<Dossier_item__c>();
        for (Dossier_item__c item : itemsWithRenewableStatus) {
            if (definitionsByEntityId.containsKey(item.Dossier__r.Related_entity_id__c)) {
                Set<Id> applicableDefinitions = definitionsByEntityId.get(item.Dossier__r.Related_entity_id__c);
                if (applicableDefinitions.contains(item.Dossier_item_definition__c)) {
                    Dossier_item__c newItem = createRenewedDossierItem(item, item.Dossier__r.Related_entity_id__c, vendorByEntityId);
                    renewedItems.add(newItem);
                }
            }
        }

        return renewedItems;
    }
    
    @TestVisible
    private Dossier_item__c createRenewedDossierItem(
        Dossier_item__c existingItem,
        Id entityId,
        Map<Id, Id> vendorByEntityId
    ) {
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Dossier_item_definition__c = existingItem.Dossier_item_definition__c;
        newItem.Dossier__c = existingItem.Dossier__c;
        newItem.Dossier_item_applicability__c = existingItem.Dossier_item_applicability__c;
        newItem.Status__c = 'Open';

        DossierItemServiceUtils.assignDossierItem(newItem, entityId, vendorByEntityId);
        
        return newItem;
    }

    @TestVisible
    private Map<String, Set<Id>> getEntityIdsByFieldNameOnPlacement(List<Dossier_item__c> dossierItems) {
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = new Map<String, Set<Id>>();

        for (Dossier_item__c item : dossierItems) {
            if (item.Dossier_item_definition__r.Required_for_every__c != null) {
                String fieldNameOnPlacement = PlacementDossierDomain.getFieldNameOnPlacementByRequiredFor(
                    DossierDomain.getRequiredFor(item.Dossier_item_definition__r.Required_for_every__c));
                
                if (!entityIdsByFieldNameOnPlacement.containsKey(fieldNameOnPlacement)) {
                    entityIdsByFieldNameOnPlacement.put(fieldNameOnPlacement, new Set<Id>());
                }

                entityIdsByFieldNameOnPlacement.get(fieldNameOnPlacement).add(item.Dossier__r.Related_entity_id__c);
            }
        }

        return entityIdsByFieldNameOnPlacement;
    }

    @TestVisible
    private Map<String, Set<Id>> getEntityIdsByFieldNameOnPlacement(List<Placement__c> placements) {
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = new Map<String, Set<Id>>();
        
        // Add each relevant field and its value if not null
        for (Placement__c placement : placements) {
            for (String relationField : PlacementConstants.relationFields) {
                if (placement.get(relationField) != null) {
                    if (!entityIdsByFieldNameOnPlacement.containsKey(relationField)) {
                        entityIdsByFieldNameOnPlacement.put(relationField, new Set<Id>());
                    }

                    entityIdsByFieldNameOnPlacement.get(relationField).add((Id)placement.get(relationField));
                }
            }
        }
        
        return entityIdsByFieldNameOnPlacement;
    }
}