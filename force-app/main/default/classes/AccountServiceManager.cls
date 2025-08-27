public with sharing class AccountServiceManager {
    private static AccountServiceManager instance;
    private static PortalEmailService portalEmailServiceInstance;

    private AccountServiceManager() {
    }

    public static AccountServiceManager getInstance() {
        if (instance == null) {
            instance = new AccountServiceManager();
        }
        return instance;
    }

    public PortalEmailService getPortalEmailService() {
        if (portalEmailServiceInstance == null) {
            portalEmailServiceInstance = new PortalEmailService(SelectorManager.getInstance().getEmailSelector());
        }
        return portalEmailServiceInstance;
    }
}