public with sharing class DossierItemHistoryController {
    @AuraEnabled(cacheable=true)
    public static List<Dossier_item__c> getDossierItemHistory(Id dossierItemId) {
        String uniqueId = [SELECT Unique_id__c FROM Dossier_item__c WHERE Id = :dossierItemId].Unique_id__c;
        return [
            SELECT Id, Version__c, Status__c, toLabel(Status__c) statusLabel, CreatedBy.Name, CreatedDate, Completed_by__c, Cancelled_by__c, Submitted_by__c, Rejected_by__c, 
            Approved_by__c, Timestamp_reopened__c, Timestamp_completed__c, Timestamp_submitted__c, Timestamp_rejected__c, 
            Timestamp_approval__c, Dossier_item_definition__r.Name, Dossier_item_definition__r.Expires__c, Expiration_date__c,
            Cancel_reason__c, Other_cancel_reason__c, Timestamp_cancelled__c, Timestamp_declared_not_applicable__c,
            Declared_not_applicable_by__c, Declared_not_applicable_by__r.Name, Reason_not_applicable_other__c, Reason_not_applicable__c	
            FROM Dossier_item__c
            WHERE Unique_id__c = :uniqueId
            ORDER BY Version__c DESC
        ];
    }
}