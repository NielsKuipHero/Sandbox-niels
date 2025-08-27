public with sharing class DossierItemServiceUtils {
    
    public static Map<Id, Id> getVendorByPlacementId(List<Placement__c> placements) {
        Map<Id, Id> vendorByPlacementId = new Map<Id, Id>();
        for (Placement__c placement : placements) {
            if (placement.Vendor__c != null) {
                vendorByPlacementId.put(placement.Id, placement.Vendor__c);
            }
        }
        return vendorByPlacementId;
    }
    
    public static Map<Id, Dossier__c> getDossiersByRelatedEntityIds(Set<Id> entityIds, DossierSelector dossierSelector) {
        List<Dossier__c> dossiers = dossierSelector.getDossiersByRelatedEntityIds(entityIds);
        Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>();
        
        for (Dossier__c dossier : dossiers) {
            dossiersByEntityId.put(dossier.Related_entity_id__c, dossier);
        }

        return dossiersByEntityId;
    }
    
    public static void assignDossierItem(Dossier_item__c dossierItem, Id entityId, Map<Id, Id> vendorByEntityId) {
        if (!String.isBlank(entityId)) {
            Id assigneeId = getAssigneeId(entityId, vendorByEntityId);
            String assigneeType = getAssigneeType(assigneeId);

            if (assigneeType == 'Contact') {
                dossierItem.Assigned_to__c = assigneeId;
            } else if (assigneeType == 'Account') {
                dossierItem.Assigned_to_account__c = assigneeId;
            }
        }
    }
    
    public static Id getAssigneeId(Id entityId, Map<Id, Id> vendorByEntityId) {
        if (entityId.getSobjectType() == Schema.Placement__c.SObjectType) {
            return vendorByEntityId.get(entityId);
        }
        return entityId;
    }
    
    public static String getAssigneeType(Id entityId) {
        if (entityId.getSobjectType() == Schema.Contact.SObjectType) {
            return 'Contact';
        }
        if (entityId.getSobjectType() == Schema.Account.SObjectType) {
            return 'Account';
        }
        return null;
    }

    public static Map<Id, List<Dossier_item__c>> getDossierItemsByEntityId(List<Dossier_item__c> dossierItems) {
        Map<Id, List<Dossier_item__c>> dossierItemsByEntityId = new Map<Id, List<Dossier_item__c>>();
        for (Dossier_item__c item : dossierItems) {
            if (!dossierItemsByEntityId.containsKey(item.Dossier__r.Related_entity_id__c)) {
                dossierItemsByEntityId.put(item.Dossier__r.Related_entity_id__c, new List<Dossier_item__c>());
            }
            dossierItemsByEntityId.get(item.Dossier__r.Related_entity_id__c).add(item);
        }
        return dossierItemsByEntityId;
    }

    public static Map<Id, Set<Id>> getApplicableDefinitionsByEntityIds(Map<Id, Set<Dossier_item_applicability__c>> applicableDefinitionsByEntityId) {
        Map<Id, Set<Id>> definitionsByEntityId = new Map<Id, Set<Id>>();
        
        for (Id entityId : applicableDefinitionsByEntityId.keySet()) {
            Set<Dossier_item_applicability__c> applicableDefinitions = applicableDefinitionsByEntityId.get(entityId);
            Set<Id> definitionIds = new Set<Id>();
            for (Dossier_item_applicability__c applicability : applicableDefinitions) {
                definitionIds.add(applicability.Dossier_item_definition__c);
            }
            definitionsByEntityId.put(entityId, definitionIds);
        }
        return definitionsByEntityId;
    }
}