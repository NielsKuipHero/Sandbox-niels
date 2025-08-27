public with sharing class EmailMessageServiceManager {
    private static EmailMessageServiceManager instance;

    // Services (lazy loaded)
    private EmailMessageService emailMessageService;

    public EmailMessageServiceManager() {
        // No selectors needed for this simple service
    }

    public static EmailMessageServiceManager getInstance() {
        if (instance == null) {
            instance = new EmailMessageServiceManager();
        }
        return instance;
    }

    public EmailMessageService getEmailMessageService() {
        if (this.emailMessageService == null) {
            this.emailMessageService = new EmailMessageService();
        }
        return this.emailMessageService;
    }

    // Mock setter for testing
    public void setEmailMessageService(EmailMessageService mockService) {
        this.emailMessageService = mockService;
    }
}