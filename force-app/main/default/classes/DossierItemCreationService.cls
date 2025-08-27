public with sharing class DossierItemCreationService {
    private final DossierItemEligibilityService eligibilityService;
    private final DossierSelector dossierSelector;
    private final DossierItemSelector dossierItemSelector;
    private final PlacementSelector placementSelector;

    private static Map<String, String> assignToContactByAssignTo = new Map<String, String>{
        'Vendor' => 'Vendor_contact__c',
        'Professional' => 'Professional__c'
    };

    // Wrapper class to hold existing definition IDs and requirements they fulfill
    public class ExistingDefinitionsWrapper {
        public Set<Id> definitionIds;
        public Set<String> fulfilledRequirements;
        
        public ExistingDefinitionsWrapper() {
            this.definitionIds = new Set<Id>();
            this.fulfilledRequirements = new Set<String>();
        }

        @TestVisible
        public ExistingDefinitionsWrapper(Set<Id> definitionIds, Set<String> fulfilledRequirements) {
            this.definitionIds = definitionIds;
            this.fulfilledRequirements = fulfilledRequirements;
        }
    }
    
    public DossierItemCreationService(DossierSelector dossierSelector, 
    DossierItemSelector dossierItemSelector, 
    PlacementSelector placementSelector,
    DossierItemEligibilityService eligibilityService) {
        this.dossierSelector = dossierSelector;
        this.dossierItemSelector = dossierItemSelector;
        this.placementSelector = placementSelector;
        this.eligibilityService = eligibilityService;
    }

    @TestVisible
    private DossierItemCreationService() {}

    @TestVisible
    private DossierItemCreationService(DossierItemSelector dossierItemSelector) {
        this.dossierItemSelector = dossierItemSelector;
    }

    public void reassignDossierItemsToPointOfContact(Map<Id, Id> assignToPointOfContactByAccountId) {
        if (!(assignToPointOfContactByAccountId == null || assignToPointOfContactByAccountId.isEmpty())) {
            List<Dossier_item__c> dossierItems = getDossierItemsToReassign(assignToPointOfContactByAccountId);
            dossierItemSelector.updateDossierItems(dossierItems);
        }
    }

    @TestVisible
    private List<Dossier_item__c> getDossierItemsToReassign(Map<Id, Id> assignToPointOfContactByAccountId) {
        List<Dossier_item__c> dossierItems = dossierItemSelector.getDossierItemsByAssignedToAccountId(assignToPointOfContactByAccountId.keySet());
        for (Dossier_item__c dossierItem : dossierItems) {
            dossierItem.Assigned_to__c = assignToPointOfContactByAccountId.get(dossierItem.Assigned_to_account__c);
        }
        
        return dossierItems;
    }

    public void createNonApplicableDossierItems(Map<Id, Set<Id>> definitionIdsByPlacementId) {
        // Get all required data
        Map<Id, Placement__c> placements = new Map<Id, Placement__c>(
            placementSelector.getPlacementsByIds(definitionIdsByPlacementId.keySet())
        );
        Map<Id, Dossier__c> dossiersByEntityId = getDossiersByPlacementIds(definitionIdsByPlacementId);
        Map<Id, Dossier_item_definition__c> definitions = getDefinitionsFromMap(definitionIdsByPlacementId);

        // Create and insert applicabilities
        List<Dossier_item_applicability__c> applicabilities = createApplicabilities(
            definitionIdsByPlacementId, 
            placements, 
            definitions
        );

        dossierItemSelector.insertDossierItemApplicability(applicabilities);

        // Map applicabilities to placements
        Map<Id, Map<Id, Dossier_item_applicability__c>> applicabilityByDefinitionIdByPlacementId = 
            mapApplicabilitiesToPlacements(applicabilities);

        // Create and insert dossier items
        List<Dossier_item__c> dossierItems = createDossierItems(
            definitionIdsByPlacementId,
            applicabilityByDefinitionIdByPlacementId,
            definitions,
            placements,
            dossiersByEntityId
        );
        dossierItemSelector.insertDossierItems(dossierItems);
    }

    public void createDossierItemsForVendorAccounts(List<Account> accounts) {
        if (!(accounts == null || accounts.isEmpty())) {
            Set<Id> accountIds = DeveloperUtils.getIdFieldSet(accounts, 'Id');
            Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId = 
                eligibilityService.getVendorOnboardingApplicableDefinitions(accounts);
            
            Map<Id, Dossier__c> dossiersByEntityId = getDossiersByRelatedEntityIds(accountIds);
            Map<Id, ExistingDefinitionsWrapper> existingDefinitionsByEntityId = getExistingDefinitionsByEntityIdForAccounts(accountIds, dossiersByEntityId);
            Map<Id, Id> vendorContactByAccountId = DeveloperUtils.mapIdToIdField(accounts, 'Id', 'Point_of_contact_contracting__c');

            List<Dossier_item__c> dossierItemsToCreate = getDossierItemsToCreateForVendorOnboarding(
                applicableDefinitionsByEntityId, 
                existingDefinitionsByEntityId, 
                dossiersByEntityId, 
                vendorContactByAccountId
            );

            dossierItemSelector.insertDossierItems(dossierItemsToCreate);
        }
    }
    
    public void createDossierItemsForPlacements(Set<Id> placementIds) {
        if (!(placementIds == null || placementIds.isEmpty())) {
            List<Placement__c> placements = placementSelector.getPlacementsByIds(placementIds);
            Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByPlacementId = eligibilityService.getApplicableDefinitionsByPlacementIds(placements);
            Set<Id> entityIds = PlacementDomain.getEntityIds(placements);
            Map<Id, Dossier__c> dossiersByEntityId = getDossiersByRelatedEntityIds(entityIds);
            Map<Id, ExistingDefinitionsWrapper> existingDefinitionsByEntityId = getExistingDefinitionsByEntityId(placements, dossiersByEntityId);
            // Map<Id, Id> vendorByPlacementId = getVendorByPlacementId(placements);

            List<Dossier_item__c> dossierItemsToCreate = getDossierItemsToCreateForPlacements(
                applicableDefinitionsByPlacementId, 
                existingDefinitionsByEntityId,
                dossiersByEntityId, 
                new Map<Id, Placement__c>(placements)
            );

            List<Placement__c> placementsToUpdate = setDossierItemsGeneratedOnPlacements(placements);
            
            dossierItemSelector.insertDossierItems(dossierItemsToCreate);
            if (!placementsToUpdate.isEmpty()) {
                this.placementSelector.updatePlacements(placementsToUpdate);
            }
        }
    }

    private Map<Id, Dossier__c> getDossiersByPlacementIds(Map<Id, Set<Id>> definitionIdsByPlacementId) {
        Map<Id, Placement__c> placements = new Map<Id, Placement__c>(
            placementSelector.getPlacementsByIds(definitionIdsByPlacementId.keySet())
        );
        Set<Id> entityIds = PlacementDomain.getEntityIds(placements.values());
        return getDossiersByRelatedEntityIds(entityIds);
    }

    private Map<Id, Dossier_item_definition__c> getDefinitionsFromMap(Map<Id, Set<Id>> definitionIdsByPlacementId) {
        Set<Id> definitionIds = new Set<Id>();
        for (Set<Id> definitionIdsForPlacement : definitionIdsByPlacementId.values()) {
            definitionIds.addAll(definitionIdsForPlacement);
        }
        return new Map<Id, Dossier_item_definition__c>(
            dossierItemSelector.getDossierItemDefinitionsByIds(definitionIds)
        );
    }

    private List<Dossier_item_applicability__c> createApplicabilities(
        Map<Id, Set<Id>> definitionIdsByPlacementId,
        Map<Id, Placement__c> placements,
        Map<Id, Dossier_item_definition__c> definitions
    ) {
        List<Dossier_item_applicability__c> applicabilities = new List<Dossier_item_applicability__c>();
        
        for (Id placementId : definitionIdsByPlacementId.keySet()) {
            Placement__c placement = placements.get(placementId);
            for (Id definitionId : definitionIdsByPlacementId.get(placementId)) {
                applicabilities.add(new Dossier_item_applicability__c(
                    Is_active__c = true,
                    Name = placement.Name + ' - ' + definitions.get(definitionId).Name,
                    Placement__c = placementId,
                    Dossier_item_definition__c = definitionId,
                    Applies_to__c = DossierConstants.APPLIES_TO_MAP.get(DossierConstants.APPLIES_TO.PLACEMENT)
                ));
            }
        }
        
        return applicabilities;
    }

    private Map<Id, Map<Id, Dossier_item_applicability__c>> mapApplicabilitiesToPlacements(
        List<Dossier_item_applicability__c> applicabilities
    ) {
        Map<Id, Map<Id, Dossier_item_applicability__c>> applicabilityByDefinitionIdByPlacementId = 
            new Map<Id, Map<Id, Dossier_item_applicability__c>>();
        
        for (Dossier_item_applicability__c applicability : applicabilities) {
            if (!applicabilityByDefinitionIdByPlacementId.containsKey(applicability.Placement__c)) {
                applicabilityByDefinitionIdByPlacementId.put(
                    applicability.Placement__c, 
                    new Map<Id, Dossier_item_applicability__c>()
                );
            }
            applicabilityByDefinitionIdByPlacementId.get(applicability.Placement__c)
                .put(applicability.Dossier_item_definition__c, applicability);
        }
        
        return applicabilityByDefinitionIdByPlacementId;
    }

    private List<Dossier_item__c> createDossierItems(
        Map<Id, Set<Id>> definitionIdsByPlacementId,
        Map<Id, Map<Id, Dossier_item_applicability__c>> applicabilityByDefinitionIdByPlacementId,
        Map<Id, Dossier_item_definition__c> definitions,
        Map<Id, Placement__c> placements,
        Map<Id, Dossier__c> dossiersByEntityId
    ) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        
        for (Id placementId : definitionIdsByPlacementId.keySet()) {
            Map<Id, Dossier_item_applicability__c> applicabilityByDefinitionId = 
                applicabilityByDefinitionIdByPlacementId.get(placementId);
                
            for (Id definitionId : definitionIdsByPlacementId.get(placementId)) {
                Dossier_item_definition__c definition = definitions.get(definitionId);
                Set<Id> entityIds = DossierDomain.getRequiredForIds(
                    placements.get(placementId), 
                    DossierConstants.REQUIRED_FOR_MAP.get(definition.Required_for_every__c)
                );
                
                for (Id entityId : entityIds) {
                    dossierItems.add(new Dossier_item__c(
                        Dossier_item_definition__c = definitionId,
                        Dossier_item_applicability__c = applicabilityByDefinitionId.get(definitionId).Id,
                        Dossier__c = dossiersByEntityId.get(entityId).Id
                    ));
                }
            }
        }
        
        return dossierItems;
    }

    @TestVisible
    private List<Placement__c> setDossierItemsGeneratedOnPlacements(List<Placement__c> placements) {
        List<Placement__c> placementsToUpdate = new List<Placement__c>();
        
        for (Placement__c placement : placements) {
            Placement__c placementToUpdate = new Placement__c(
                Id = placement.Id,
                Dossier_items_generated__c = true
            );
            placementsToUpdate.add(placementToUpdate);
        }

        return placementsToUpdate;
    }

    @TestVisible
    private Map<Id, ExistingDefinitionsWrapper> getExistingDefinitionsByEntityId(List<Placement__c> placements, Map<Id, Dossier__c> dossiersByEntityId) {
        Set<Id> entityIds = PlacementDomain.getEntityIds(placements);
        return getExistingDefinitionsByEntityIds(dossiersByEntityId);
    }
    
    @TestVisible
    private Map<Id, ExistingDefinitionsWrapper> getExistingDefinitionsByEntityIdForAccounts(Set<Id> accountIds, Map<Id, Dossier__c> dossiersByEntityId) {
        return getExistingDefinitionsByEntityIds(dossiersByEntityId);
    }
    
    @TestVisible
    private Map<Id, ExistingDefinitionsWrapper> getExistingDefinitionsByEntityIds(Map<Id, Dossier__c> dossiersByEntityId) {
        // Get all dossier IDs for query
        Set<Id> dossierIds = DeveloperUtils.getIdFieldSet(dossiersByEntityId.values(), 'Id');
        
        // Get existing dossier items with the related definition's requirements
        List<Dossier_item__c> dossierItems = dossierItemSelector.getCurrentDossierItemsThatDoNotWarrantCreation(dossierIds);
        
        // Group dossier items by dossier ID
        Map<Id, Set<Dossier_item__c>> itemsByDossierId = new Map<Id, Set<Dossier_item__c>>();
        for (Dossier_item__c item : dossierItems) {
            if (!itemsByDossierId.containsKey(item.Dossier__c)) {
                itemsByDossierId.put(item.Dossier__c, new Set<Dossier_item__c>());
            }
            itemsByDossierId.get(item.Dossier__c).add(item);
        }
        
        // Prepare result with both definition IDs and requirements
        Map<Id, ExistingDefinitionsWrapper> existingDefinitionsByEntityId = new Map<Id, ExistingDefinitionsWrapper>();
        
        for (Id entityId : dossiersByEntityId.keySet()) {
            ExistingDefinitionsWrapper wrapper = new ExistingDefinitionsWrapper();
            existingDefinitionsByEntityId.put(entityId, wrapper);
            
            Id dossierId = dossiersByEntityId.get(entityId)?.Id;
            if (dossierId != null && itemsByDossierId.containsKey(dossierId)) {
                Set<Dossier_item__c> entityItems = itemsByDossierId.get(dossierId);

                for (Dossier_item__c item : entityItems) {
                    // Add definition ID
                    wrapper.definitionIds.add(item.Dossier_item_definition__c);
                    wrapper.fulfilledRequirements.addAll(DossierDomain.getFullfillsRequirementsAsSet(item.Dossier_item_definition__r?.Fulfills_requirements__c));
                }
            }
        }
        
        return existingDefinitionsByEntityId;
    }

    @TestVisible
    private List<Dossier_item__c> getDossierItemsToCreateForPlacements(
        Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByPlacementId, 
        Map<Id, ExistingDefinitionsWrapper> existingDefinitionsByEntityId,
        Map<Id, Dossier__c> dossiersByEntityId,
        Map<Id, Placement__c> placementsById
    ) {
        List<Dossier_item__c> dossierItemsToCreate = new List<Dossier_item__c>();
        for (Id placementId : applicableDefinitionsByPlacementId.keySet()) {
            Placement__c placement = placementsById.get(placementId);
            Map<String, Id> entityIdByRole = PlacementDomain.getPlacementRelationMap(placement);
            Set<Dossier_item_applicability__c> applicableDefinitions = applicableDefinitionsByPlacementId.get(placementId);
            
            for (Dossier_item_applicability__c applicableDefinition : applicableDefinitions) {
                Id definitionId = applicableDefinition.Dossier_item_definition__c;

                
                // Get requirements for this definition
                Set<String> definitionRequirements = new Set<String>();
                if (applicableDefinition.Dossier_item_definition__r?.Fulfills_requirements__c != null) {
                    definitionRequirements.addAll(applicableDefinition.Dossier_item_definition__r?.Fulfills_requirements__c?.split(';'));
                }
                
                String assignTo = applicableDefinition.Dossier_item_definition__r?.Assign_to__c;
                String requiredFor = applicableDefinition.Dossier_item_definition__r?.Required_for_every__c;
                System.debug('requiredFor: ' + requiredFor);
                System.debug('entityIdByRole: ' + entityIdByRole);
                Id entityId = entityIdByRole.get(requiredFor);

                ExistingDefinitionsWrapper existing = existingDefinitionsByEntityId.get(entityId);
                // If no existing wrapper found, create an empty one
                if (existing == null) {
                    existing = new ExistingDefinitionsWrapper();
                }

                // Skip if definition already exists
                if (existing.definitionIds.contains(definitionId)) {
                    continue;
                }

                // If no requirements defined or empty, just check the definition ID (original behavior)
                System.debug('dossiersByEntityId: ' + dossiersByEntityId);
                System.debug('entityId: ' + entityId);
                System.debug('dossiersByEntityId.get(entityId): ' + dossiersByEntityId.get(entityId));
                if (definitionRequirements == null || definitionRequirements.isEmpty()) {
                    Dossier_item__c dossierItem = new Dossier_item__c(
                        Dossier_item_definition__c = definitionId, 
                        Dossier_item_applicability__c = applicableDefinition.Id,
                        Dossier__c = dossiersByEntityId.get(entityId).Id,
                        Assigned_to__c = getAssigneeIdForPlacement(assignTo, entityIdByRole, placement)
                    );
                    
                    // assignDossierItem(dossierItem, entityId, vendorByEntityId);
                    dossierItemsToCreate.add(dossierItem);
                    existing.definitionIds.add(definitionId);
                } else {
                    // Check if all requirements are already fulfilled
                    Boolean allRequirementsFulfilled = true;
                    for (String req : definitionRequirements) {
                        if (!existing.fulfilledRequirements.contains(req)) {
                            allRequirementsFulfilled = false;
                            break;
                        }
                    }
                    
                    // Create item only if some requirements are not yet fulfilled
                    if (!allRequirementsFulfilled) {
                        Dossier_item__c dossierItem = new Dossier_item__c(
                            Dossier_item_definition__c = definitionId, 
                            Dossier_item_applicability__c = applicableDefinition.Id,
                            Dossier__c = dossiersByEntityId.get(entityId).Id,
                            Assigned_to__c = getAssigneeIdForPlacement(assignTo, entityIdByRole, placement)
                        );
                        
                        // assignDossierItem(dossierItem, entityId, vendorByEntityId);
                        dossierItemsToCreate.add(dossierItem);
                        existing.definitionIds.add(definitionId);
                    }
                }
            }
        }

        return dossierItemsToCreate;
    }

    @TestVisible
    private List<Dossier_item__c> getDossierItemsToCreateForVendorOnboarding(
        Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId, 
        Map<Id, ExistingDefinitionsWrapper> existingDefinitionsByEntityId,
        Map<Id, Dossier__c> dossiersByEntityId,
        Map<Id, Id> vendorContactByEntityId
    ) {
        List<Dossier_item__c> dossierItemsToCreate = new List<Dossier_item__c>();
        for (Id entityId : applicableDefinitionsByEntityId.keySet()) {
            Set<Dossier_item_applicability__c> applicableDefinitions = applicableDefinitionsByEntityId.get(entityId);
            ExistingDefinitionsWrapper existing = existingDefinitionsByEntityId.get(entityId);
            
            // If no existing wrapper found, create an empty one
            if (existing == null) {
                existing = new ExistingDefinitionsWrapper();
            }
            
            for (Dossier_item_applicability__c applicableDefinition : applicableDefinitions) {
                Id definitionId = applicableDefinition.Dossier_item_definition__c;
                
                // Skip if definition already exists
                if (existing.definitionIds.contains(definitionId)) {
                    continue;
                }
                
                // Get requirements for this definition
                Set<String> definitionRequirements = new Set<String>();
                if (applicableDefinition.Dossier_item_definition__r?.Fulfills_requirements__c != null) {
                    definitionRequirements.addAll(applicableDefinition.Dossier_item_definition__r?.Fulfills_requirements__c?.split(';'));
                }
                
                // If no requirements defined or empty, just check the definition ID (original behavior)
                if (definitionRequirements == null || definitionRequirements.isEmpty()) {
                    Dossier_item__c dossierItem = new Dossier_item__c(
                        Dossier_item_definition__c = definitionId, 
                        Dossier_item_applicability__c = applicableDefinition.Id,
                        Dossier__c = dossiersByEntityId.get(entityId).Id,
                        Assigned_to__c = vendorContactByEntityId.get(entityId),
                        Assigned_to_account__c = entityId
                    );
                    
                    dossierItemsToCreate.add(dossierItem);
                } else {
                    // Check if all requirements are already fulfilled
                    Boolean allRequirementsFulfilled = true;
                    for (String req : definitionRequirements) {
                        if (!existing.fulfilledRequirements.contains(req)) {
                            allRequirementsFulfilled = false;
                            break;
                        }
                    }
                    
                    // Create item only if some requirements are not yet fulfilled
                    if (!allRequirementsFulfilled) {
                        Dossier_item__c dossierItem = new Dossier_item__c(
                            Dossier_item_definition__c = definitionId, 
                            Dossier_item_applicability__c = applicableDefinition.Id,
                            Dossier__c = dossiersByEntityId.get(entityId).Id,
                            Assigned_to__c = vendorContactByEntityId.get(entityId),
                            Assigned_to_account__c = entityId
                        );
                        
                        dossierItemsToCreate.add(dossierItem);
                    }
                }
            }
        }

        return dossierItemsToCreate;
    }

    @TestVisible
    private Id getAssigneeIdForPlacement(String assignTo, Map<String, Id> entityIdByRole, Placement__c placement) {
        String field = assignToContactByAssignTo.get(assignTo);
        if (field == null) {
            return null;
        }

        return (Id)placement.get(field);
    }

    @TestVisible
    private Map<Id, Id> getVendorByPlacementId(List<Placement__c> placements) {
        return DossierItemServiceUtils.getVendorByPlacementId(placements);
    }

    @TestVisible
    private Map<Id, Dossier__c> getDossiersByRelatedEntityIds(Set<Id> entityIds) {
        return DossierItemServiceUtils.getDossiersByRelatedEntityIds(entityIds, dossierSelector);
    }
}