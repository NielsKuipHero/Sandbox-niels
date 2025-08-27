public interface DocumentationSelector {
    List<Documentation__c> getDocumentationsForPlacement(Id placementId);
    List<Documentation__c> getDocumentationsForPlacements(Set<Id> placementIds);
    void insertDocumentations(List<Documentation__c> documentations);
    void deleteDocumentations(List<Documentation__c> documentations);
}