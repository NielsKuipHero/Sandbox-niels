public with sharing class DossierSelectorImplMock implements DossierSelector, SelectorMock {
    public SelectorUtils.DMLTracker dmlTracker;
    private List<Dossier__c> dossiers;
    private List<Dossier_item_definition__c> dossierItemDefinitions;
    // private DossierDomain.PhaseProgressResult dossierPhaseProgress;

    public DossierSelectorImplMock(List<Dossier__c> dossiers) {
        this();
        this.dossiers = dossiers;
    }

    // public DossierSelectorImplMock(DossierDomain.PhaseProgressResult dossierPhaseProgress) {
    //     this();
    //     this.dossierPhaseProgress = dossierPhaseProgress;
    // }

    public DossierSelectorImplMock(List<Dossier_item_definition__c> dossierItemDefinitions) {
        this();
        this.dossierItemDefinitions = dossierItemDefinitions;
    }

    public DossierSelectorImplMock(List<Dossier__c> dossiers, List<Dossier_item_definition__c> dossierItemDefinitions) {
        this(dossiers);
        this.dossierItemDefinitions = dossierItemDefinitions;
    }

    public DossierSelectorImplMock() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
    }

    public Map<Id, Dossier__c> getDossiersByVendorId(Set<Id> vendorIds) {
        Map<Id, Dossier__c> dossiersByVendorId = new Map<Id, Dossier__c>();
        for (Dossier__c dossier : this.dossiers) {
            if (vendorIds.contains(dossier.Account__c)) {
                dossiersByVendorId.put(dossier.Account__c, dossier);
            }
        }

        return dossiersByVendorId;
    }

    public List<Dossier__c> getDossiersActiveOrFuturePlacementCount(Set<Id> relatedEntityIds) {
        List<Dossier__c> dossiersToReturn = new List<Dossier__c>();
        
        for (Dossier__c dossier : this.dossiers) {
            if (relatedEntityIds.contains(dossier.Related_entity_id__c)) {
                dossiersToReturn.add(dossier);
            }
        }
        return dossiersToReturn;
    }

    public Map<Id, Dossier__c> getDossiersActiveOrFuturePlacementCountByEntityId(Set<Id> relatedEntityIds) {
        Map<Id, Dossier__c> dossiersByEntityId = new Map<Id, Dossier__c>();
        for (Dossier__c dossier : this.dossiers) {
            if (relatedEntityIds.contains(dossier.Related_entity_id__c)) {
                dossiersByEntityId.put(dossier.Related_entity_id__c, dossier);
            }
        }
        return dossiersByEntityId;
    }

    public Map<Id, Id> getDossierIdsByRelatedEntityId(Set<Id> relatedEntityIds) {
        Map<Id, Id> dossierIdsByRelatedEntityId = new Map<Id, Id>();
        for (Dossier__c dossier : this.dossiers) {
            if (relatedEntityIds.contains(dossier.Related_entity_id__c)) {
                dossierIdsByRelatedEntityId.put(dossier.Related_entity_id__c, dossier.Id);
            }
        }
        return dossierIdsByRelatedEntityId;
    }

    public List<Dossier__c> getDossiersByRelatedEntityIds(Set<Id> relatedEntityIds) {
        List<Dossier__c> dossiersToReturn = new List<Dossier__c>();
        for (Dossier__c dossier : this.dossiers) {
            if (relatedEntityIds.contains(dossier.Related_entity_id__c)) {
                dossiersToReturn.add(dossier);
            }
        }
        return dossiersToReturn;
    }

    public void updateDossiers(List<Dossier__c> dossiers) {
        dmlTracker.recordsUpdated += dossiers.size();
    }

    public void updateDossierPhaseInfos(List<Dossier_phase_info__c> phaseInfos) {
        dmlTracker.recordsUpdated += phaseInfos.size();
    }

    public void insertDossiers(List<Dossier__c> dossiers) {
        dmlTracker.recordsInserted += dossiers.size();
    }

    public void deleteDossiers(List<Dossier__c> dossiers) {
        dmlTracker.recordsDeleted += dossiers.size();
    }

    public void deleteDossiers(Set<Id> dossierIds) {
        dmlTracker.recordsDeleted += dossierIds.size();
    }

    // public DossierDomain.PhaseProgressResult getDossierPhaseProgressByDossierId(Set<Id> dossierIds) {
    //     return this.dossierPhaseProgress;
    // }

    public List<Dossier__c> getDossiersByPlacementIds(List<Placement__c> placements) {
        Set<Id> placementIds = DeveloperUtils.getIdFieldSet(placements, 'Id');
    
        List<Dossier__c> dossiersToReturn = new List<Dossier__c>();
        for (Dossier__c dossier : this.dossiers) {
            if (placementIds.contains(dossier.NPlacement__c)) {
                dossiersToReturn.add(dossier);
            }
        }
        return dossiersToReturn;
    }

    public Map<Id, Dossier__c> getDossiersById(Set<Id> dossierIds) {
        return new Map<Id, Dossier__c>(this.dossiers);
    }

    // public Map<Id, Dossier_item_definition__c> getDossierItemDefinitionsById(Set<Id> dossierItemDefinitionIds) {
    //     return new Map<Id, Dossier_item_definition__c>(this.dossierItemDefinitions);
    // }

    public void clearState() {
        this.dossiers = new List<Dossier__c>();
        this.dmlTracker = new SelectorUtils.DMLTracker();
    }
}