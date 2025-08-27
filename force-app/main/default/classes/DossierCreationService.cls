public with sharing class DossierCreationService {
    private DossierSelector dossierSelector;
    private DossierPhaseInfoSelector dossierPhaseInfoSelector;
    private SObjectSelector objectSelector;

    public class DossierCreationServiceException extends Exception {}
    
    public DossierCreationService(DossierSelector dossierSelector, DossierPhaseInfoSelector dossierPhaseInfoSelector, 
    SObjectSelector objectSelector) {
        this.dossierSelector = dossierSelector;
        this.dossierPhaseInfoSelector = dossierPhaseInfoSelector;
        this.objectSelector = objectSelector;
    }

    @TestVisible
    private DossierCreationService() {}

    public void createDossiersAndUpdateDossierFields(Map<Id, SObject> entities, DossierConstants.LookupType lookupType) {
        Set<Id> entityIds = entities.keySet();
        List<Dossier__c> dossiersToCreate = getDossiersToCreate(entityIds, lookupType);
        Integer factor = getFactor(lookupType);
        Integer numPhaseInfosToCreate = dossiersToCreate.size() * factor;

        List<Dossier_phase_info__c> dossierPhaseInfosToCreate = new List<Dossier_phase_info__c>(numPhaseInfosToCreate);
        initializePhaseInfos(dossierPhaseInfosToCreate);

        SavePoint sp = Database.setSavePoint();
        try {
            dossierPhaseInfoSelector.insertDossierPhaseInfos(dossierPhaseInfosToCreate);
            assignPhaseInfosToDossiers(dossiersToCreate, dossierPhaseInfosToCreate, lookupType);
            dossierSelector.insertDossiers(dossiersToCreate);
            List<SObject> entitiesToUpdate = getEntitiesToUpdate(dossiersToCreate, entities, lookupType);
            objectSelector.updateRecords(entitiesToUpdate);
        } catch (Exception e) {
            Database.rollback(sp);
            throw e;
        }
    }
    
    private List<SObject> getEntitiesToUpdate(List<Dossier__c> dossiers, Map<Id, SObject> entities, DossierConstants.LookupType lookupType) {
        List<SObject> entitiesToUpdate = new List<SObject>();
        for (Dossier__c dossier : dossiers) {
            entitiesToUpdate.add(getEntityToUpdate(entities, dossier, lookupType));
        }

        return entitiesToUpdate;
    }

    private SObject getEntityToUpdate(Map<Id, SObject> entities, Dossier__c dossier, DossierConstants.LookupType lookupType) {
        SObject entity;
        SObject entityToUpdate;
        
        if (lookupType == DossierConstants.LookupType.ACCOUNT) {
            entity = entities.get(dossier.Account__c);
            entityToUpdate = new Account(Id = entity.Id, Dossier__c = dossier.Id);
        }
        else if (lookupType == DossierConstants.LookupType.CONTACT) {
            entity = entities.get(dossier.Professional__c);
            entityToUpdate = new Contact(Id = entity.Id, Dossier__c = dossier.Id);
        }
        else if (lookupType == DossierConstants.LookupType.PLACEMENT) {
            entity = entities.get(dossier.NPlacement__c);
            entityToUpdate = new Placement__c(Id = entity.Id, Dossier__c = dossier.Id);
        }

        return entityToUpdate;
    }

    @TestVisible
    private Integer getFactor(DossierConstants.LookupType lookupType) {
        switch on lookupType {
            when ACCOUNT {
                return DossierConstants.NUM_PHASE_INFOS_PER_ACCOUNT;
            }
            when CONTACT {
                return DossierConstants.NUM_PHASE_INFOS_PER_PROFESSIONAL;
            }
            when PLACEMENT {
                return DossierConstants.NUM_PHASE_INFOS_PER_PLACEMENT;
            }
            when else {
                throw new DossierCreationServiceException('Invalid lookup type');
            }
        }
    }

    @TestVisible
    private List<Dossier__c> getDossiersToCreate(Set<Id> entityIds, DossierConstants.LookupType lookupType) {
        List<Dossier__c> dossiersToCreate = new List<Dossier__c>();
        for (Id entityId : entityIds) {
            if (lookupType == DossierConstants.LookupType.ACCOUNT
            ) {
                dossiersToCreate.add(new Dossier__c(Account__c = entityId));
            }
            else if (lookupType == DossierConstants.LookupType.CONTACT) {
                dossiersToCreate.add(new Dossier__c(Professional__c = entityId));
            }
            else if (lookupType == DossierConstants.LookupType.PLACEMENT) {
                dossiersToCreate.add(new Dossier__c(NPlacement__c = entityId));
            }
        }
        
        return dossiersToCreate;
    }

    private void initializePhaseInfos(List<Dossier_phase_info__c> phaseInfos) {
        for (Integer i = 0; i < phaseInfos.size(); i++) {
            phaseInfos[i] = new Dossier_phase_info__c();
        }
    }

    @TestVisible
    private void assignPhaseInfosToDossiers(List<Dossier__c> dossiers, List<Dossier_phase_info__c> phaseInfos, DossierConstants.LookupType lookupType) {
        Integer currentPhaseInfoIndex = 0;
        
        for (Dossier__c dossier : dossiers) {
            switch on lookupType {
                when ACCOUNT {
                    assignAccountPhaseInfos(dossier, phaseInfos, currentPhaseInfoIndex);
                    currentPhaseInfoIndex += DossierConstants.NUM_PHASE_INFOS_PER_ACCOUNT;
                }
                when CONTACT {
                    assignContactPhaseInfos(dossier, phaseInfos, currentPhaseInfoIndex);
                    currentPhaseInfoIndex += DossierConstants.NUM_PHASE_INFOS_PER_PROFESSIONAL;
                }
                when PLACEMENT {
                    assignPlacementPhaseInfos(dossier, phaseInfos, currentPhaseInfoIndex);
                    currentPhaseInfoIndex += DossierConstants.NUM_PHASE_INFOS_PER_PLACEMENT;
                }
            }
        }
    }

    @TestVisible
    private void assignAccountPhaseInfos(Dossier__c dossier, List<Dossier_phase_info__c> phaseInfos, Integer startIndex) {
        dossier.Dossier_phase_info_broker__c = phaseInfos[startIndex].Id;
        dossier.Dossier_phase_info_vendor__c = phaseInfos[startIndex + 1].Id;
        dossier.Dossier_phase_info_customer__c = phaseInfos[startIndex + 2].Id;
        dossier.Dossier_phase_info_margin_only__c = phaseInfos[startIndex + 3].Id;
    }

    @TestVisible
    private void assignContactPhaseInfos(Dossier__c dossier, List<Dossier_phase_info__c> phaseInfos, Integer startIndex) {
        dossier.Dossier_phase_info_professional__c = phaseInfos[startIndex].Id;
    }

    @TestVisible
    private void assignPlacementPhaseInfos(Dossier__c dossier, List<Dossier_phase_info__c> phaseInfos, Integer startIndex) {
        dossier.Dossier_phase_info_placement__c = phaseInfos[startIndex].Id;
    }
}