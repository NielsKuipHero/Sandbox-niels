public with sharing class EmailService {
    public class EmailServiceException extends Exception {}

    public Integer emailInvocations = 0;
    public static Boolean EMAIL_DELIVERABILITY_ENABLED = getDeliverabilityStatus();

    private static Boolean getDeliverabilityStatus() {
        try {
            Messaging.reserveSingleEmailCapacity(1);
            Messaging.reserveMassEmailCapacity(1);
            return true;
        } catch (System.NoAccessException e) {
            return false;
        }
    }

    @TestVisible
    class EmailAttachment {
        String fileName;
        Blob body;
        String contentType;

        public EmailAttachment(String fileName, Blob body, String contentType) {
            this.fileName = fileName;
            this.body = body;
            this.contentType = contentType;
        }
    }

    public class EmailConfiguration {
        @TestVisible
        String templateDeveloperName;
        @TestVisible
        Id toContactId;
        @TestVisible
        Id relatedRecordId;
        @TestVisible
        List<Messaging.EmailFileAttachment> attachments;
        @TestVisible
        OrgWideEmailAddress orgWideEmail;

        public EmailConfiguration(String templateDeveloperName, Id toContactId, Id relatedRecordId) {
            this.templateDeveloperName = templateDeveloperName;
            this.toContactId = toContactId;
            this.relatedRecordId = relatedRecordId;
            this.attachments = new List<Messaging.EmailFileAttachment>();
        }

        public EmailConfiguration(String templateDeveloperName, Id toContactId) {
            this.templateDeveloperName = templateDeveloperName;
            this.toContactId = toContactId;
            this.relatedRecordId = null;
            this.attachments = new List<Messaging.EmailFileAttachment>();
        }

        public void addAttachments(List<EmailAttachment> attachments) {
            for (EmailAttachment attachment : attachments) {
                this.attachments.add(createEmailAttachment(attachment));
            }
        }

        public void setOrgWideEmail(OrgWideEmailAddress orgWideEmail) {
            this.orgWideEmail = orgWideEmail;
        }

        public void addAttachment(EmailAttachment attachment) {
            this.attachments.add(createEmailAttachment(attachment));
        }

        private Messaging.EmailFileAttachment createEmailAttachment(EmailAttachment attachment) {
            Messaging.EmailFileAttachment emailAttachment = new Messaging.EmailFileAttachment();
            emailAttachment.setFileName(attachment.fileName);
            emailAttachment.setBody(attachment.body);
            emailAttachment.setContentType(attachment.contentType);
            return emailAttachment;
        }
    }

    private EmailSelector selector;

    public EmailService(EmailSelector selector) {
        this.selector = selector;
    }

    public void setEmailSelector(EmailSelector selector) {
        this.selector = selector;
    }

    public Messaging.SingleEmailMessage getEmail(EmailConfiguration configuration) {
        EmailTemplate template = selector.getTemplateByDeveloperName(configuration.templateDeveloperName);
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

        email.setTemplateId(template.Id);
        email.setTargetObjectId(configuration.toContactId);
        email.setWhatId(configuration.relatedRecordId);
        email.setUseSignature(false);

        if (configuration.orgWideEmail != null) {
            email.setOrgWideEmailAddressId(configuration.orgWideEmail.Id);
        }

        if (!configuration.attachments.isEmpty()) {
            email.setFileAttachments(configuration.attachments);
        }

        return email;
    }

    public void sendEmail(EmailConfiguration configuration) {
        if (configuration != null) {
            Messaging.SingleEmailMessage email = getEmail(configuration);

            try {
                emailInvocations++;
                if (!EMAIL_DELIVERABILITY_ENABLED || Test.isRunningTest()) { // Prevents errors in unit tests
                    System.debug(LoggingLevel.WARN, 'Email deliverability is turned off or running in unit test');
                    return;
                }
                Messaging.reserveSingleEmailCapacity(1);
                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
            } catch (Exception e) {
                throw new EmailServiceException('Failed to send email: ' + e.getMessage());
            }
        }
    }

    public void sendEmails(List<EmailConfiguration> configurations) {
        if (!(configurations == null || configurations.isEmpty())) {
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            for (EmailConfiguration configuration : configurations) {
                emails.add(getEmail(configuration));
            }

            try {
                emailInvocations++;
                if (!EMAIL_DELIVERABILITY_ENABLED || Test.isRunningTest()) { // Prevents errors in unit tests
                    System.debug(LoggingLevel.WARN, 'Email deliverability is turned off or running in unit test');
                    return;
                }
                Messaging.reserveMassEmailCapacity(emails.size());
                Messaging.sendEmail(emails);
            } catch (Exception e) {
                throw new EmailServiceException('Failed to send emails: ' + e.getMessage());
            }
        }
    }

    public OrgWideEmailAddress getOrgWideEmail(String orgWideEmailAddress) {
        try {
            return selector.getOrgWideEmail(orgWideEmailAddress);
        } catch (Exception e) {
            throw new EmailServiceException('Failed to get org wide email: ' + e.getMessage());
        }
    }
}