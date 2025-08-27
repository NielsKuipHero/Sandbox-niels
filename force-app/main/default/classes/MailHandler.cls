public with sharing virtual class MailHandler {
    private Boolean fromOrgWideEmail;
    private OrgWideEmailAddress orgWideEmail;
    
    public class MailHandlerException extends Exception {}
    
    // Email configuration wrapper class
    public class EmailConfig {
        public List<String> toAddresses;
        public List<String> ccAddresses;
        public List<String> bccAddresses;
        public String subject;
        public String htmlBody;
        public String plainTextBody;
        public Id templateId;
        public Id targetObjectId;
        public Id whatId;
        public List<Messaging.EmailFileAttachment> attachments;
        
        public EmailConfig() {
            this.toAddresses = new List<String>();
            this.ccAddresses = new List<String>();
            this.bccAddresses = new List<String>();
            this.attachments = new List<Messaging.EmailFileAttachment>();
        }
    }

    public MailHandler(String orgWideEmailAddress) {
        this.fromOrgWideEmail = true;
        if (fromOrgWideEmail) {
            this.orgWideEmail = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :orgWideEmailAddress LIMIT 1];
            if (this.orgWideEmail == null) {
                throw new MailHandlerException('OrgWideEmailAddress not found for ' + orgWideEmailAddress);
            }
        }
    }
    
    public MailHandler() {
        this.fromOrgWideEmail = false;
    }

    public Messaging.SingleEmailMessage createEmail(EmailConfig config) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        if (fromOrgWideEmail && orgWideEmail != null) {
            mail.setOrgWideEmailAddressId(orgWideEmail.Id);
        }
        
        if (!config.toAddresses.isEmpty()) {
            mail.setToAddresses(config.toAddresses);
        }
        if (!config.ccAddresses.isEmpty()) {
            mail.setCcAddresses(config.ccAddresses);
        }
        if (!config.bccAddresses.isEmpty()) {
            mail.setBccAddresses(config.bccAddresses);
        }
        if (!String.isBlank(config.targetObjectId)) {
            mail.setTargetObjectId(config.targetObjectId);
        }
        
        if (config.templateId != null) {
            if (config.targetObjectId == null) {
                throw new MailHandlerException('Target Object Id is required when using a template');
            }
            mail.setTemplateId(config.templateId);
            mail.setTargetObjectId(config.targetObjectId);
            if (config.whatId != null) {
                mail.setWhatId(config.whatId);
            }
        } else {
            mail.setSubject(config.subject);
            if (String.isNotBlank(config.htmlBody)) {
                mail.setHtmlBody(config.htmlBody);
            }
            if (String.isNotBlank(config.plainTextBody)) {
                mail.setPlainTextBody(config.plainTextBody);
            }
        }
        
        if (!config.attachments.isEmpty()) {
            mail.setFileAttachments(config.attachments);
        }

        return mail;
    }

    public void sendEmail(EmailConfig config) {
        Messaging.SingleEmailMessage mail = createEmail(config);
    
        try {
            Messaging.sendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
            if (results[0].isSuccess()) {
                System.debug('Email sent successfully');
            } else {
                System.debug('Email failed to send: ' + results[0].errors[0].message);
            }
        } catch (Exception e) {
            throw new MailHandlerException('Failed to send email: ' + e.getMessage());
        }
    }
    
    public void sendSimpleEmail(List<String> toAddresses, String subject, String htmlBody) {
        EmailConfig config = new EmailConfig();
        config.toAddresses = toAddresses;
        config.subject = subject;
        config.htmlBody = htmlBody;
        sendEmail(config);
    }

    public void sendSimpleEmail(Id targetObjectId, Id whatId, String subject, String htmlBody) {
        EmailConfig config = new EmailConfig();
        config.targetObjectId = targetObjectId;
        config.whatId = whatId;
        config.subject = subject;
        config.htmlBody = htmlBody;
        sendEmail(config);
    }

    public void sendTemplateEmail(Id templateId, Id targetObjectId, Id whatId) {
        EmailConfig config = new EmailConfig();
        config.templateId = templateId;
        config.targetObjectId = targetObjectId;
        config.whatId = whatId;
        sendEmail(config);
    }

    public Messaging.SingleEmailMessage createTemplateEmail(Id templateId, Id targetObjectId, Id whatId) {
        EmailConfig config = new EmailConfig();
        config.templateId = templateId;
        config.targetObjectId = targetObjectId;
        if (!String.isBlank(whatId)) {
            config.whatId = whatId;
        }
        return createEmail(config);
    }

    public static Messaging.EmailFileAttachment createAttachment(String fileName, Blob fileContent, String contentType) {
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName(fileName);
        attachment.setBody(fileContent);
        if (String.isNotBlank(contentType)) {
            attachment.setContentType(contentType);
        }
        return attachment;
    }

    public static Id getTemplateId(String templateName) {
        List<EmailTemplate> templates = [SELECT Id FROM EmailTemplate WHERE Name = :templateName];
        
        if (templates.size() == 0) {
            throw new MailHandlerException('Template not found: ' + templateName);
        }
        if (templates.size() > 1) {
            throw new MailHandlerException('Multiple templates found for: ' + templateName);
        }

        return templates[0].Id;
    }
    
    public void sendEmails(List<Messaging.SingleEmailMessage> emails) {
        Messaging.sendEmailResult[] results = Messaging.sendEmail(emails);
        if (results[0].isSuccess()) {
            System.debug('Emails sent successfully');
        } else {
            System.debug('Emails failed to send: ' + results[0].errors[0].message);
        }
    }
}