public with sharing class DossierItemProfessionalPortalController {
    @AuraEnabled(cacheable=true)
    public static List<Dossier_item__c> getDossierItems() {
        Contact contact = [SELECT Id, cxsrec__Candidate__c FROM Contact WHERE Id IN (SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId())];

        if (contact == null) {
            return null;
        }
        
        Id candidateId = contact.cxsrec__Candidate__c;

        List<Dossier_item__c> dossierItems = [
            SELECT
                Id, Name, Status__c, toLabel(Status__c) translatedStatus,
                Submitted_by__c, Timestamp_submitted__c, Timestamp_approval__c,
                Reason_rejected_clarification__c,
                Dossier_item_definition__c,
                Dossier_item_definition__r.Requirements__c,
                Dossier_item_definition__r.Reason_requested__c,
                Dossier_item_definition__r.Accepted_file_types__c,
                Dossier_item_definition__r.Assignee_can_cancel__c,
                Dossier_item_applicability__c,
                Dossier_item_applicability__r.Share_with_customer__c
            FROM Dossier_item__c 
            WHERE Assigned_to_candidate__c = :candidateId
            AND Status__c != 'Cancelled'
            WITH SECURITY_ENFORCED
        ];
        
        return dossierItems;
    }

    @AuraEnabled
    public static string setStatusToCancelled(Id recordId   ){
        try {
            Dossier_item__c dossierItem = [SELECT Id, Status__c, Cancelled_by__c FROM Dossier_item__c WHERE Id = :recordId];
            dossierItem.Status__c = 'Cancelled';
            dossierItem.Cancelled_by__c = UserInfo.getUserId();
            dossierItem.Timestamp_cancelled__c = System.now();
            update dossierItem;
            return 'Success';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}