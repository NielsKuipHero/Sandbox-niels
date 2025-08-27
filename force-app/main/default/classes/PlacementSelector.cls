public interface PlacementSelector {
    Placement__c getPlacementById(Id placementId);
    List<Placement__c> getPlacementsByIds(Set<Id> placementIds);
    List<Placement__c> getPlacementsByProfessionalId(Id contactId);
    List<Placement__c> getActiveAndNewPlacementsByVendorIds(Set<Id> vendorIds);
    Map<Id, Map<String, Object>> getMaxInsuranceRequirementsByVendorIds(Set<Id> vendorIds);
    List<Placement__c> getActivePlacementsByEntityFieldMap(Map<String, Set<Id>> entityIdsByFieldNameOnPlacement);
    List<Placement__c> getPlacementsByEntityFieldMap(Map<String, Set<Id>> entityIdsByFieldNameOnPlacement);
    List<Placement__c> getPlacementsForActivation();
    List<Placement__c> getPlacementsForEnd();
    List<Placement__c> getActivePlacementsWithStartDateTodayAndHeroPortalTimesheet();
    Map<Id, Placement__c> getPlacementsForAgreementGeneration(Set<Id> placementIds);
    Map<Id, Placement__c> getPlacementsForDocumentationGeneration(Set<Id> placementIds);
    List<Placement__c> getPlacementsForWelcomeEmail(Set<Id> placementIds);
    List<Placement__c> getPlacementsForDossierItemCreation(Set<Id> placementIds);
    
    void updatePlacement(Placement__c placement);
    void updatePlacements(List<Placement__c> placements);
}