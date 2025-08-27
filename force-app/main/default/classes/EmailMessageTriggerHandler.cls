public without sharing class EmailMessageTriggerHandler {
    private System.TriggerOperation triggerOperation;
    private List<EmailMessage> newList;
    private List<EmailMessage> oldList;
    private Map<Id, EmailMessage> newMap;
    private Map<Id, EmailMessage> oldMap;

    private EmailMessageService emailMessageService;

    public EmailMessageTriggerHandler(TriggerContext context) {
        this.triggerOperation = context.triggerOperation;
        this.newList = (List<EmailMessage>)context.newList;
        this.oldList = (List<EmailMessage>)context.oldList;
        this.newMap = (Map<Id, EmailMessage>)context.newMap;
        this.oldMap = (Map<Id, EmailMessage>)context.oldMap;

        this.emailMessageService = EmailMessageServiceManager.getInstance().getEmailMessageService();
    }
    
    public void execute() {
        switch on this.triggerOperation {
            when BEFORE_INSERT {
                this.handleBeforeInsert();
            }
            when AFTER_INSERT {
                this.handleAfterInsert();
            }
            when BEFORE_UPDATE {
            }
            when AFTER_UPDATE {
            }
            when BEFORE_DELETE {
            }
            when AFTER_DELETE {
            }
        }
    }

    private void handleBeforeInsert() {
        // Handle any before insert logic here
    }

    private void handleAfterInsert() {
        emailMessageService.updateCaseActionRequiredByForEmails(newList);
    }

}