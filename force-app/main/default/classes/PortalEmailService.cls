public with sharing class PortalEmailService {
    private static final String VENDOR_WELCOME_EMAIL_TEMPLATE = 'Portal_activation_welcome_email_vendor_1746538037347';
    private static final String ORG_WIDE_EMAIL_ADDRESS = 'contracts@hero.eu';

    @TestVisible
    private EmailService emailService;

    public Integer getEmailInvocations() {
        return emailService.emailInvocations;
    }

    public PortalEmailService(EmailSelector emailSelector) {
        this.emailService = new EmailService(emailSelector);
    }

    public void sendVendorActivationEmail(List<Account> accounts) {
        if (!(accounts == null || accounts.isEmpty())) {
            List<EmailService.EmailConfiguration> configurations = getVendorActivationEmailConfigurations(accounts);
            emailService.sendEmails(configurations);
        }
    }

    @TestVisible
    private List<EmailService.EmailConfiguration> getVendorActivationEmailConfigurations(List<Account> accounts) {
        List<EmailService.EmailConfiguration> configurations = new List<EmailService.EmailConfiguration>();
        OrgWideEmailAddress orgWideEmail = this.emailService.getOrgWideEmail(ORG_WIDE_EMAIL_ADDRESS);

        for (Account account : accounts) {
            EmailService.EmailConfiguration configuration = new EmailService.EmailConfiguration(VENDOR_WELCOME_EMAIL_TEMPLATE, account.Point_of_contact_contracting__c);
            configuration.setOrgWideEmail(orgWideEmail);
            configurations.add(configuration);
        }

        return configurations;
    }
}