public with sharing class DocumentationSelectorImpl implements DocumentationSelector{
    public DocumentationSelectorImpl() {
    }

    public List<Documentation__c> getDocumentationsForPlacement(Id placementId){
        return [
            SELECT Id, Name, Category__c, Content__c, Item__c, Type__c, Url__c,
            toLabel(Category__c) categoryLabel, toLabel(Item__c) itemLabel
            FROM Documentation__c 
            WHERE Placement__c = :placementId
            ORDER BY Category__c, Item__c
        ];
    }

    public List<Documentation__c> getDocumentationsForPlacements(Set<Id> placementIds){
        return [
            SELECT Id, Name, Category__c, Content__c, Item__c, Type__c, Url__c,
            toLabel(Category__c) categoryLabel, toLabel(Item__c) itemLabel
            FROM Documentation__c 
            WHERE Placement__c IN :placementIds
            ORDER BY Category__c, Item__c
        ];
    }

    public void insertDocumentations(List<Documentation__c> documentations){
        insert documentations;
    }

    public void deleteDocumentations(List<Documentation__c> documentations){
        delete documentations;
    }
}