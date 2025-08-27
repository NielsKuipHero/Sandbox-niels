public with sharing class DossierItemReviewContentController {
    @AuraEnabled(cacheable=true)
    public static Dossier_item__c getDossierItem(Id dossierItemId) {
        if (String.isBlank(dossierItemId)) {
            return null;
        }
        return [
            SELECT Id, Name, Status__c, Dossier_item_definition__r.Review_type__c, 
            Dossier_item_definition__r.URL__c, Mutation_request__r.Layout_name__c,
            Mutation_request__c
            FROM Dossier_item__c 
            WHERE Id = :dossierItemId
        ];
    }
}