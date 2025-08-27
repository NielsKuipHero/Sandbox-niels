public interface DossierSelector {
    Map<Id, Dossier__c> getDossiersByVendorId(Set<Id> vendorIds);
    void updateDossiers(List<Dossier__c> dossiers);
    void updateDossierPhaseInfos(List<Dossier_phase_info__c> phaseInfos);
    void insertDossiers(List<Dossier__c> dossiers);
    void deleteDossiers(List<Dossier__c> dossiers);
    void deleteDossiers(Set<Id> dossierIds);
    List<Dossier__c> getDossiersActiveOrFuturePlacementCount(Set<Id> relatedEntityIds);
    Map<Id, Dossier__c> getDossiersActiveOrFuturePlacementCountByEntityId(Set<Id> relatedEntityIds);
    Map<Id, Id> getDossierIdsByRelatedEntityId(Set<Id> relatedEntityIds);
    List<Dossier__c> getDossiersByRelatedEntityIds(Set<Id> relatedEntityIds);
    Map<Id, Dossier__c> getDossiersById(Set<Id> dossierIds);
    // Map<Id, Dossier_item_definition__c> getDossierItemDefinitionsById(Set<Id> dossierItemDefinitionIds);
}