public with sharing class DossierPhaseProgressService {
    private DossierSelector dossierSelector;
    private DossierItemDefinitionSelector dossierItemDefinitionSelector;

    public class DossierPhaseProgressServiceException extends Exception {}

    public DossierPhaseProgressService(DossierSelector dossierSelector, DossierItemDefinitionSelector dossierItemDefinitionSelector) {
        this.dossierSelector = dossierSelector;
        this.dossierItemDefinitionSelector = dossierItemDefinitionSelector;
    }

    @TestVisible
    private DossierPhaseProgressService() {}

    public void updateDossierInformationItemStatusChange(Map<Id, Dossier_item__c> oldDossierItems, Map<Id, Dossier_item__c> newDossierItems) {
        if (newDossierItems == null || oldDossierItems == null || newDossierItems.isEmpty() || oldDossierItems.isEmpty()) {
            return;
        }

        ContextRecords contextRecords = getContextRecords(newDossierItems.values());

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = getDeltasStatusChange(oldDossierItems, newDossierItems, contextRecords);
        List<Dossier_phase_info__c> phaseInfosToUpdate = getUpdatedPhaseInfos(contextRecords.dossiersByRelatedEntityId, deltas);
        if (!phaseInfosToUpdate.isEmpty()) {
            dossierSelector.updateDossierPhaseInfos(phaseInfosToUpdate);
            finalizeTransaction(deltas);
        }
    }

    @TestVisible
    private class ContextRecords {
        @TestVisible
        private Map<Id, Dossier__c> dossiers;
        @TestVisible
        private Map<Id, Dossier__c> dossiersByRelatedEntityId;
        @TestVisible
        private Map<Id, Dossier_item_definition__c> dossierItemDefinitions;

        public ContextRecords(Map<Id, Dossier__c> dossiers, Map<Id, Dossier_item_definition__c> dossierItemDefinitions) {
            this.dossiers = dossiers;
            this.dossierItemDefinitions = dossierItemDefinitions;
            this.dossiersByRelatedEntityId = new Map<Id, Dossier__c>();
            for (Dossier__c dossier: dossiers.values()) {
                this.dossiersByRelatedEntityId.put(dossier.Related_entity_id__c, dossier);
            }
        }
    }
    
    public void updateDossierInformationItemAdd(Map<Id, Dossier_item__c> newDossierItems) {
        if (newDossierItems == null || newDossierItems.isEmpty()) {
            return;
        }

        ContextRecords contextRecords = getContextRecords(newDossierItems.values());
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = getDeltasForAdd(newDossierItems, contextRecords);
        List<Dossier_phase_info__c> phaseInfosToUpdate = getUpdatedPhaseInfos(contextRecords.dossiersByRelatedEntityId, deltas);
        if (!phaseInfosToUpdate.isEmpty()) {
            dossierSelector.updateDossierPhaseInfos(phaseInfosToUpdate);
            finalizeTransaction(deltas);
        }
    }

    public void updateDossierInformationItemRemove(Map<Id, Dossier_item__c> oldDossierItems) {
        if (oldDossierItems == null || oldDossierItems.isEmpty()) {
            return;
        }

        ContextRecords contextRecords = getContextRecords(oldDossierItems.values());

        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = getDeltasForRemove(oldDossierItems, contextRecords);

        List<Dossier_phase_info__c> phaseInfosToUpdate = getUpdatedPhaseInfos(contextRecords.dossiersByRelatedEntityId, deltas);
        
        if (!phaseInfosToUpdate.isEmpty()) {
            dossierSelector.updateDossierPhaseInfos(phaseInfosToUpdate);
            finalizeTransaction(deltas);
        }
    }

    @TestVisible
    private ContextRecords getContextRecords(List<Dossier_item__c> dossierItems) {
        Set<Id> dossierIds = new Set<Id>(DeveloperUtils.getIdFieldSet(dossierItems, 'Dossier__c'));
        Set<Id> dossierItemDefinitionIds = new Set<Id>(DeveloperUtils.getIdFieldSet(dossierItems, 'Dossier_item_definition__c'));

        Map<Id, Dossier__c> allDossiers = dossierSelector.getDossiersById(dossierIds);
        Map<Id, Dossier_item_definition__c> dossierItemDefinitions = dossierItemDefinitionSelector.getDossierItemDefinitionsById(dossierItemDefinitionIds);

        // Filter out dossiers with null Related_entity_id__c to prevent null key issues
        Map<Id, Dossier__c> dossiers = new Map<Id, Dossier__c>();
        for (Dossier__c dossier : allDossiers.values()) {
            if (dossier.Related_entity_id__c != null) {
                dossiers.put(dossier.Id, dossier);
            }
        }

        return new ContextRecords(dossiers, dossierItemDefinitions);
    }


    private Map<Id, Dossier_item_definition__c> getDossierItemDefinitions(Set<Id> dossierItemDefinitionIds) {
        return dossierItemDefinitionSelector.getDossierItemDefinitionsById(dossierItemDefinitionIds);
    }

    @TestVisible
    private List<Dossier_phase_info__c> getUpdatedPhaseInfos(Map<Id, Dossier__c> dossiersByRelatedEntityId, 
    Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas) {
        List<Dossier_phase_info__c> phaseInfosToUpdate = new List<Dossier_phase_info__c>();
        Map<String, String> phaseInfoFieldMap = DossierConstants.PHASE_INFO_BY_REQUIRED_FOR;

        for (Id relatedEntityId : deltas.keySet()) {
            Dossier__c dossier = dossiersByRelatedEntityId.get(relatedEntityId);
            if (dossier == null) continue;

            Map<String, Map<String, Map<String, Decimal>>> phaseChangesForEntityId = deltas.get(relatedEntityId);
            
            for (String requiredForType : phaseChangesForEntityId.keySet()) {
                String phaseInfoField = phaseInfoFieldMap.get(requiredForType);
                if (phaseInfoField == null) continue;

                Dossier_phase_info__c phaseInfo = (Dossier_phase_info__c)dossier.getSObject(phaseInfoField);
                if (phaseInfo == null) continue;

                Map<String, Map<String, Decimal>> statusDeltaByPhase = phaseChangesForEntityId.get(requiredForType);
                updatePhaseInfoCounts(phaseInfo, statusDeltaByPhase);
                phaseInfosToUpdate.add(phaseInfo);
            }
        }

        return phaseInfosToUpdate;
    }

    @TestVisible
    private void updatePhaseInfoCounts(Dossier_phase_info__c phaseInfo, Map<String, Map<String, Decimal>> statusDeltaByPhase) {
        for (String phase : statusDeltaByPhase.keySet()) {
            Map<String, Decimal> statusDelta = statusDeltaByPhase.get(phase);

            if (phase == DossierConstants.CONTRACTING_PHASE_STRING) {
                phaseInfo.Completed_items_contracting__c = (phaseInfo.Completed_items_contracting__c ?? 0) + (statusDelta.get('Completed') ?? 0) + (statusDelta.get('Approved') ?? 0);
                phaseInfo.Open_items_contracting__c = (phaseInfo.Open_items_contracting__c ?? 0) + (statusDelta.get('Open') ?? 0) + (statusDelta.get('Rejected') ?? 0);
                phaseInfo.Submitted_items_contracting__c = (phaseInfo.Submitted_items_contracting__c ?? 0) + (statusDelta.get('Submitted') ?? 0);
                phaseInfo.Pending_specification_items_contracting__c = (phaseInfo.Pending_specification_items_contracting__c ?? 0) + (statusDelta.get('Pending specification') ?? 0);
                phaseInfo.Total_items_contracting__c = (phaseInfo.Total_items_contracting__c ?? 0) + (statusDelta.get('Total') ?? 0);
            } else if (phase == DossierConstants.INVOICING_PHASE_STRING) {
                phaseInfo.Completed_items_invoicing__c = (phaseInfo.Completed_items_invoicing__c ?? 0) + (statusDelta.get('Completed') ?? 0) + (statusDelta.get('Approved') ?? 0);
                phaseInfo.Open_items_invoicing__c = (phaseInfo.Open_items_invoicing__c ?? 0) + (statusDelta.get('Open') ?? 0) + (statusDelta.get('Rejected') ?? 0);
                phaseInfo.Submitted_items_invoicing__c = (phaseInfo.Submitted_items_invoicing__c ?? 0) + (statusDelta.get('Submitted') ?? 0);
                phaseInfo.Pending_specification_items_invoicing__c = (phaseInfo.Pending_specification_items_invoicing__c ?? 0) + (statusDelta.get('Pending specification') ?? 0);
                phaseInfo.Total_items_invoicing__c = (phaseInfo.Total_items_invoicing__c ?? 0) + (statusDelta.get('Total') ?? 0);
            } else if (phase == DossierConstants.OTHER_PHASE_STRING) {
                phaseInfo.Completed_items_other__c = (phaseInfo.Completed_items_other__c ?? 0) + (statusDelta.get('Completed') ?? 0) + (statusDelta.get('Approved') ?? 0);
                phaseInfo.Open_items_other__c = (phaseInfo.Open_items_other__c ?? 0) + (statusDelta.get('Open') ?? 0) + (statusDelta.get('Rejected') ?? 0);
                phaseInfo.Submitted_items_other__c = (phaseInfo.Submitted_items_other__c ?? 0) + (statusDelta.get('Submitted') ?? 0);
                phaseInfo.Pending_specification_items_other__c = (phaseInfo.Pending_specification_items_other__c ?? 0) + (statusDelta.get('Pending specification') ?? 0);
                phaseInfo.Total_items_other__c = (phaseInfo.Total_items_other__c ?? 0) + (statusDelta.get('Total') ?? 0);
            }
        }
    }

    /*
        Returns: 
        Map<RelatedEntityId, Map<RequiredFor, Map<Status, Map<Phase, Delta>>>>

        Example:
        {
            '0012x0000000000AAA' => {
                'Vendor' => {
                    'Completed' => {'CONTRACTING' => 1, 'INVOICING' => 1, 'OTHER' => 1},
                    'Open' => {'CONTRACTING' => 1, 'INVOICING' => 1, 'OTHER' => 1}, 
                    'Submitted' => {'CONTRACTING' => 1, 'INVOICING' => 1, 'OTHER' => 1},
                    'Total' => {'CONTRACTING' => 1, 'INVOICING' => 1, 'OTHER' => 1}
                }
            }
        }
    */
    @TestVisible
    private Map<Id, Map<String, Map<String, Map<String, Decimal>>>> getDeltasStatusChange(
        Map<Id, Dossier_item__c> oldDossierItems, 
        Map<Id, Dossier_item__c> newDossierItems, 
        ContextRecords contextRecords) {
        
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = new Map<Id, Map<String, Map<String, Map<String, Decimal>>>>();

        for (Id dossierItemId : newDossierItems.keySet()) {
            Dossier_item__c newItem = newDossierItems.get(dossierItemId);
            Dossier_item__c oldItem = oldDossierItems.get(dossierItemId);

            Map<String, Decimal> phaseDeltas = getPhaseDeltasForItem(newItem, contextRecords, deltas);
            if (phaseDeltas == null) continue;

            updateStatusDeltas(phaseDeltas, oldItem, newItem);
        }

        return deltas;
    }

    @TestVisible
    private Map<Id, Map<String, Map<String, Map<String, Decimal>>>> getDeltasForAdd(
        Map<Id, Dossier_item__c> newDossierItems, 
        ContextRecords contextRecords) {
        
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = new Map<Id, Map<String, Map<String, Map<String, Decimal>>>>();

        for (Id dossierItemId : newDossierItems.keySet()) {
            Dossier_item__c newItem = newDossierItems.get(dossierItemId);
            if (newItem == null) continue;

            Map<String, Decimal> phaseDeltas = getPhaseDeltasForItem(newItem, contextRecords, deltas);
            if (phaseDeltas == null) continue;

            updateStatusDeltas(phaseDeltas, null, newItem);
        }

        return deltas;
    }

    @TestVisible
    private Map<Id, Map<String, Map<String, Map<String, Decimal>>>> getDeltasForRemove(
        Map<Id, Dossier_item__c> oldDossierItems, 
        ContextRecords contextRecords) {
        
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas = new Map<Id, Map<String, Map<String, Map<String, Decimal>>>>();

        for (Id dossierItemId : oldDossierItems.keySet()) {
            Dossier_item__c oldItem = oldDossierItems.get(dossierItemId);
            if (oldItem == null) continue;

            Map<String, Decimal> phaseDeltas = getPhaseDeltasForItem(oldItem, contextRecords, deltas);
            if (phaseDeltas == null) continue;

            updateStatusDeltas(phaseDeltas, oldItem, null);
        }

        return deltas;
    }

    private Map<String, Decimal> getPhaseDeltasForItem(
        Dossier_item__c item,
        ContextRecords contextRecords,
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas) {
        
        Dossier__c dossier = contextRecords.dossiers.get(item.Dossier__c);
        if (dossier == null) return null;

        Dossier_item_definition__c dossierItemDefinition = contextRecords.dossierItemDefinitions.get(item.Dossier_item_definition__c);
        if (dossierItemDefinition == null) return null;

        Id relatedEntityId = dossier.Related_entity_id__c;
        Map<String, Map<String, Map<String, Decimal>>> entityDeltas = getOrCreateEntityDeltas(deltas, relatedEntityId);
        Map<String, Map<String, Decimal>> requiredForDeltas = getOrCreateRequiredForDeltas(entityDeltas, dossierItemDefinition.Required_for_every__c);
        return getOrCreatePhaseDeltas(requiredForDeltas, dossierItemDefinition.Prerequisite_for__c);
    }

    private Map<String, Map<String, Map<String, Decimal>>> getOrCreateEntityDeltas(
        Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas, 
        Id relatedEntityId) {
        if (!deltas.containsKey(relatedEntityId)) {
            deltas.put(relatedEntityId, new Map<String, Map<String, Map<String, Decimal>>>());
        }
        return deltas.get(relatedEntityId);
    }

    private Map<String, Map<String, Decimal>> getOrCreateRequiredForDeltas(
        Map<String, Map<String, Map<String, Decimal>>> entityDeltas, 
        String requiredFor) {
        if (!entityDeltas.containsKey(requiredFor)) {
            entityDeltas.put(requiredFor, new Map<String, Map<String, Decimal>>());
        }
        return entityDeltas.get(requiredFor);
    }

    private Map<String, Decimal> getOrCreatePhaseDeltas(
        Map<String, Map<String, Decimal>> requiredForDeltas, 
        String phase) {
        if (!requiredForDeltas.containsKey(phase)) {
            requiredForDeltas.put(phase, new Map<String, Decimal>());
        }
        return requiredForDeltas.get(phase);
    }

    @TestVisible
    private void updateStatusDeltas(
        Map<String, Decimal> phaseDeltas, 
        Dossier_item__c oldItem, 
        Dossier_item__c newItem) {

        if (isAdd(oldItem, newItem)) {
            String newStatus = newItem.Status__c;
            if (DossierItemDomain.isActiveStatus(newStatus)) {
                phaseDeltas.put(newStatus, (phaseDeltas.get(newStatus) ?? 0) + 1);
                phaseDeltas.put('Total', (phaseDeltas.get('Total') ?? 0) + 1);
            }
        }
        else if (isRemove(oldItem, newItem)) {
            String oldStatus = oldItem.Status__c;
            if (DossierItemDomain.isActiveStatus(oldStatus)) {
                phaseDeltas.put(oldStatus, (phaseDeltas.get(oldStatus) ?? 0) - 1);
                phaseDeltas.put('Total', (phaseDeltas.get('Total') ?? 0) - 1);
            }
        }
        else {
            String newStatus = newItem.Status__c;
            String oldStatus = oldItem.Status__c;

            if (DossierItemDomain.isActivated(oldItem, newItem)) {
                if (DossierItemDomain.isActiveStatus(newStatus)) {
                    phaseDeltas.put(newStatus, (phaseDeltas.get(newStatus) ?? 0) + 1);
                    phaseDeltas.put('Total', (phaseDeltas.get('Total') ?? 0) + 1);
                }
            }
            else if (DossierItemDomain.isDeactivated(oldItem, newItem)) {
                if (DossierItemDomain.isActiveStatus(oldStatus)) {
                    phaseDeltas.put(oldStatus, (phaseDeltas.get(oldStatus) ?? 0) - 1);
                    phaseDeltas.put('Total', (phaseDeltas.get('Total') ?? 0) - 1);
                }
            }
            else if (DossierItemDomain.isStatusChange(oldItem, newItem)) {
                Boolean oldStatusActive = DossierItemDomain.isActiveStatus(oldStatus);
                Boolean newStatusActive = DossierItemDomain.isActiveStatus(newStatus);
                
                if (oldStatusActive && newStatusActive) {
                    phaseDeltas.put(newStatus, (phaseDeltas.get(newStatus) ?? 0) + 1);
                    phaseDeltas.put(oldStatus, (phaseDeltas.get(oldStatus) ?? 0) - 1);
                }
                else if (oldStatusActive && !newStatusActive) {
                    phaseDeltas.put(oldStatus, (phaseDeltas.get(oldStatus) ?? 0) - 1);
                    phaseDeltas.put('Total', (phaseDeltas.get('Total') ?? 0) - 1);
                }
                else if (!oldStatusActive && newStatusActive) {
                    phaseDeltas.put(newStatus, (phaseDeltas.get(newStatus) ?? 0) + 1);
                    phaseDeltas.put('Total', (phaseDeltas.get('Total') ?? 0) + 1);
                }
            }
        }
    }

    private void finalizeTransaction(Map<Id, Map<String, Map<String, Map<String, Decimal>>>> deltas) {
        Map<Id, Set<String>> requiredForByEntityId = new Map<Id, Set<String>>();
        
        for (Id relatedEntityId : deltas.keySet()) {
            requiredForByEntityId.put(relatedEntityId, deltas.get(relatedEntityId).keySet());
        }

        Relation_dossier_progress_change__e event = new Relation_dossier_progress_change__e(
            data__c = JSON.serialize(requiredForByEntityId)
        );
        
        EventBus.publish(event);
    }

    @TestVisible
    private Boolean isAdd(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem == null && newItem != null;
    }

    @TestVisible
    private Boolean isRemove(Dossier_item__c oldItem, Dossier_item__c newItem) {
        return oldItem != null && newItem == null;
    }
}