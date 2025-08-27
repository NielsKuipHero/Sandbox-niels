public with sharing class AgreementServiceManager {
    private AgreementSelector agreementSelectorInstance;
    private AgreementStatusService agreementStatusServiceInstance;

    private AgreementServiceManager() {
        this.agreementSelectorInstance = SelectorManager.getInstance().getAgreementSelector();
    }

    public static AgreementServiceManager getInstance() {
        return new AgreementServiceManager();
    }

    public AgreementStatusService getAgreementStatusService() {
        if (this.agreementStatusServiceInstance == null) {
            this.agreementStatusServiceInstance = new AgreementStatusService(this.agreementSelectorInstance);
        }
        return this.agreementStatusServiceInstance;
    }
}