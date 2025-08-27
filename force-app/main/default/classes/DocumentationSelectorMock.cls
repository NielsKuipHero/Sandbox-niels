public with sharing class DocumentationSelectorMock implements DocumentationSelector {
    
    public Integer insertedRecords;
    public Integer deletedRecords;

    List<Documentation__c> documentations;

    public DocumentationSelectorMock() {
        insertedRecords = 0;
        deletedRecords = 0;
    }

    public DocumentationSelectorMock(List<Documentation__c> documentations){
        this();
        this.documentations = documentations;
    }

    public List<Documentation__c> getDocumentationsForPlacement(Id placementId){
        List<Documentation__c> result = new List<Documentation__c>();
        for (Documentation__c documentation : documentations){
            if (documentation.Placement__c == placementId){
                result.add(documentation);
            }
        }
        return result;
    }

    public List<Documentation__c> getDocumentationsForPlacements(Set<Id> placementIds){
        List<Documentation__c> result = new List<Documentation__c>();
        for (Documentation__c documentation : documentations){
            if (placementIds.contains(documentation.Placement__c)){
                result.add(documentation);
            }
        }
        return result;
    }

    public void insertDocumentations(List<Documentation__c> documentations){
        insertedRecords += documentations.size();
    }

    public void deleteDocumentations(List<Documentation__c> documentations){
        deletedRecords += documentations.size();
    }
}