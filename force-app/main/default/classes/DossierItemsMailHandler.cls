public with sharing class DossierItemsMailHandler extends MailHandler {
    class DossierItemsMailHandlerException extends Exception {}

    private static final String ORG_WIDE_EMAIL_ADDRESS = 'contracts@hero.eu';

    enum MailType {
        DossierItemRejected,
        ContractingPhaseComplete, 
        AdditionalDossierItemsCreated,
        OpenActionsReminder,
        ItemRenewal
    }

    Map<MailType, String> mailTypeToTemplateName = new Map<MailType, String> {
        MailType.DossierItemRejected => 'Dossier item rejected',
        MailType.ContractingPhaseComplete => 'Contracting phase complete',
        MailType.AdditionalDossierItemsCreated => 'Additional Dossier Items Created',
        MailType.OpenActionsReminder => 'Open actions reminder',
        MailType.ItemRenewal => 'Dossier items renewal required'
    };

    public DossierItemsMailHandler() {
        super(ORG_WIDE_EMAIL_ADDRESS); // Send emails as org wide
    }

    public void sendDossierItemRejectedEmail(Id dossierItemId) {
        Id contactId = this.getContactIdFromDossierItem(dossierItemId);

        String templateName = mailTypeToTemplateName.get(MailType.DossierItemRejected);
        if (String.isBlank(templateName)) {
            throw new DossierItemsMailHandlerException('No template found for DossierItemRejected');
        }
        Id templateId = MailHandler.getTemplateId(templateName);
        if (String.isBlank(templateId)) {
            throw new DossierItemsMailHandlerException('No template found for DossierItemRejected with name ');
        }

        this.sendTemplateEmail(templateId, contactId, dossierItemId);
    }

    private Id getContactIdFromDossierItem(Id dossierItemId) {
        Dossier_item__c dossierItem = [
            SELECT Id, Assigned_to_candidate__r.cxsrec__Contact__c
            FROM Dossier_item__c 
            WHERE Id = :dossierItemId
        ];
        return dossierItem.Assigned_to_candidate__r?.cxsrec__Contact__c;
    }

    private Set<Id> getContactIdsFromDossierItems(Set<Id> dossierItemIds) {
        List<Dossier_item__c> dossierItems = [
            SELECT Id, Assigned_to_candidate__r.cxsrec__Contact__c
            FROM Dossier_item__c 
            WHERE Id IN :dossierItemIds
        ];

        Set<Id> contactIds = DeveloperUtils.getIdFieldSet(dossierItems, 'Assigned_to_candidate__r.cxsrec__Contact__c');
        contactIds.remove(null);
        return contactIds;
    }

    public void sendPlacementContractingPhaseCompleteEmails(Set<Id> placementIds) {
        List<cxsrec__Placement__c> placements = [
            SELECT Id, cxsrec__Candidate__r.cxsrec__Contact__c 
            FROM cxsrec__Placement__c 
            WHERE Id 
            IN :placementIds
        ];

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        Id templateId = MailHandler.getTemplateId(mailTypeToTemplateName.get(MailType.ContractingPhaseComplete));

        for(cxsrec__Placement__c placement : placements) {
            if (!String.isBlank(placement.cxsrec__Candidate__r.cxsrec__Contact__c)) {
                emails.add(this.getContractingPhaseCompleteEmail(placement, templateId));
            }
        }
        
        if(!emails.isEmpty()) {
            this.sendEmails(emails);
        }
    }

    private Messaging.SingleEmailMessage getContractingPhaseCompleteEmail(cxsrec__Placement__c placement, Id templateId) {
        MailHandler.EmailConfig config = new MailHandler.EmailConfig();
        config.templateId = templateId;
        config.targetObjectId = placement.cxsrec__Candidate__r.cxsrec__Contact__c;
        config.whatId = placement.Id;
        return this.createEmail(config);
    }

    public void sendAdditionalDossierItemsCreatedEmail(Id placementId) {
        cxsrec__Placement__c placement = [
            SELECT cxsrec__Candidate__r.cxsrec__Contact__c, cxsrec__Candidate__r.Has_access_to_portal__c
            FROM cxsrec__Placement__c 
            WHERE Id = :placementId
        ];

        if (placement.cxsrec__Candidate__r.Has_access_to_portal__c) {
            String templateName = mailTypeToTemplateName.get(MailType.AdditionalDossierItemsCreated);
            if (String.isBlank(templateName)) {
                throw new DossierItemsMailHandlerException('No template found for AdditionalDossierItemsCreated');
            }
            Id templateId = MailHandler.getTemplateId(templateName);
            if (String.isBlank(templateId)) {
                throw new DossierItemsMailHandlerException('No template found for AdditionalDossierItemsCreated with name ');
            }

            this.sendTemplateEmail(templateId, placement.cxsrec__Candidate__r.cxsrec__Contact__c, placementId);
        }
    }

    public void sendOpenActionsReminderEmails(Set<Id> contacts) {
        Id templateId = MailHandler.getTemplateId(mailTypeToTemplateName.get(MailType.OpenActionsReminder));
        if (String.isBlank(templateId)) {
            throw new DossierItemsMailHandlerException('No template found for OpenActionsReminder');
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Id contactId : contacts) {
            Messaging.SingleEmailMessage email = this.createTemplateEmail(templateId, contactId, null);
            emails.add(email);
        }
        sendEmails(emails);
    }

    public void sendItemRenewalEmails(Set<Id> dossierItemIds) {
        Id templateId = MailHandler.getTemplateId(mailTypeToTemplateName.get(MailType.ItemRenewal));
        if (String.isBlank(templateId)) {
            throw new DossierItemsMailHandlerException('No template found for ItemRenewal');
        }

        Set<Id> contactIds = this.getContactIdsFromDossierItems(dossierItemIds);

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Id contactId : contactIds) {
            Messaging.SingleEmailMessage email = this.createTemplateEmail(templateId, contactId, null);
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            sendEmails(emails);
        }
    }
}