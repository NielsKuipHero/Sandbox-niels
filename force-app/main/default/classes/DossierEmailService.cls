public with sharing class DossierEmailService {
    private EmailService emailService;
    private EmailSelector emailSelector;

    private static final String REMINDER_TEMPLATE_PROFESSIONAL = 'Dossier_item_reminder_vendor_1746524873298';
    private static final String REMINDER_TEMPLATE_VENDOR = 'Dossier_item_reminder_professional_1746524776918';

    private static final String REJECTED_TEMPLATE = 'Dossier_item_rejected_new_1746169041482';

    public DossierEmailService(EmailService emailService, EmailSelector emailSelector) {
        this.emailService = emailService;
        this.emailSelector = emailSelector;
    }

    public void sendDossierItemReminderEmail(Set<Id> independentContractorsToRemind, Set<Id> vendorsToRemind) {
        List<EmailService.EmailConfiguration> configurations = new List<EmailService.EmailConfiguration>();

        for (Id independentContractorId : independentContractorsToRemind) {
            configurations.add(new EmailService.EmailConfiguration(REMINDER_TEMPLATE_PROFESSIONAL, independentContractorId));
        }

        for (Id vendorId : vendorsToRemind) {
            configurations.add(new EmailService.EmailConfiguration(REMINDER_TEMPLATE_VENDOR, vendorId));
        }

        emailService.sendEmails(configurations);
    }

    public void sendDossierItemRejectedEmail(Id dossierItemId, Id recipientId) {
        EmailService.EmailConfiguration configuration = new EmailService.EmailConfiguration(REJECTED_TEMPLATE, recipientId, dossierItemId);
        emailService.sendEmail(configuration);
    }
}