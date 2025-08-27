public with sharing class EmailMessageService {
    public class EmailMessageServiceException extends Exception {}

    public EmailMessageService() {
        // No dependencies needed for this simple service
    }

    public void updateCaseActionRequiredByForEmails(List<EmailMessage> messages) {
        Set<Id> caseIds = new Set<Id>();
        Map<Id, String> caseActionRequiredByMap = new Map<Id, String>();

        // Filter for emails related to cases and determine action required by
        for (EmailMessage message : messages) {
            if (message.RelatedToId != null && message.RelatedToId.getSObjectType() == Schema.Case.getSObjectType()) {
                caseIds.add(message.RelatedToId);
                
                // Set action required by based on email direction
                String actionRequiredBy = message.Incoming ? 'Hero' : 'Relation';
                caseActionRequiredByMap.put(message.RelatedToId, actionRequiredBy);
            }
        }

        // Update case Action_required_by if we have emails for cases
        if (!caseIds.isEmpty()) {
            List<Case> casesToUpdate = new List<Case>();
            for (Id caseId : caseIds) {
                Case caseRecord = new Case(
                    Id = caseId, 
                    Action_required_by__c = caseActionRequiredByMap.get(caseId)
                );
                
                if(caseRecord.Action_required_by__c == 'Hero') {
                    caseRecord.Status = 'In Progress';
                }

                casesToUpdate.add(caseRecord);
            }
            
            if (!casesToUpdate.isEmpty()) {
                try {
                    update casesToUpdate;
                } catch (Exception e) {
                    throw new EmailMessageServiceException('Failed to update case Action_required_by: ' + e.getMessage());
                }
            }
        }
    }
}