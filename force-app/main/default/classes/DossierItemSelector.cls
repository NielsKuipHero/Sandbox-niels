public interface DossierItemSelector {
    void updateDossierItems(List<Dossier_item__c> dossierItems);
    void insertDossierItemApplicability(List<Dossier_item_applicability__c> applicabilities);
    void deleteDossierItems(List<Dossier_item__c> dossierItems);
    void insertDossierItems(List<Dossier_item__c> dossierItems);

    String getDefinitionName(Id dossierItemId);
    List<Dossier_item__c> getDossierItemsByAssignedToAccountId(Set<Id> accountIds);
    List<Dossier_item__c> getDossierItemsByIds(Set<Id> dossierItemIds);
    List<Dossier_item__c> getDossierItemsByDossierId(Set<Id> dossierIds);
    List<Dossier_item__c> getCurrentDossierItemsThatDoNotWarrantCreation(Set<Id> dossierIds);
    Map<String, Decimal> getMaxVersionByUniqueId(Set<String> uniqueIds);
    Map<String, List<Dossier_item__c>> getAllOldVersionsByUniqueId(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude);
    Map<String, Dossier_item__c> getHighestVersionNonCancelled(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude);
    Map<String, Dossier_item__c> getHighestVersion(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude);
    Map<String, List<Dossier_item__c>> getDossierItemsByUniqueId(Set<String> uniqueIds);
    List<Dossier_item__c> getMostRecentDossierItemsByEntityIds(Set<Id> entityIds);
    List<Dossier_item__c> getDossierItemsForNewPlacement(Set<Id> relatedEntityIds);
    List<Dossier_item__c> getDossierItemsForExpiration();
    List<Dossier_item__c> getDossierItemsForContractRenewal(Set<Id> relatedEntityIds);
    List<Dossier_item__c> getOpenDossierItemsThatFulfillSameRequirements(Map<Id, Set<String>> requirementsByDossierId);
    List<Dossier_item__c> filterByFulfillsRequirements(Set<Id> dossierItemIds);
    List<Dossier_item_definition__c> getDossierItemDefinitionsByIds(Set<Id> definitionIds);

    List<Dossier_item__c> getAccessibleMostRecentNonCancelledDossierItems();

    List<Dossier_item_reminder_exception__c> getActiveDossierItemReminderExceptions();
    List<Dossier_item__c> getDossierItemsForReminders(Integer daysToRemind);
    List<Dossier_item__c> getDossierItemsByAgreementId(Set<Id> agreementIds);
    List<Dossier_item__c> getPurchaseAndSalesAgreementsByPlacementId(Set<Id> placementIds);
}