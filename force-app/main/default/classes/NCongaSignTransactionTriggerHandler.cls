public with sharing class NCongaSignTransactionTriggerHandler {
    private TriggerContext triggerContext;
    private System.TriggerOperation triggerOperation;
    private List<APXT_CongaSign__Transaction__c> newList;
    private List<APXT_CongaSign__Transaction__c> oldList;
    private Map<Id, APXT_CongaSign__Transaction__c> newMap;
    private Map<Id, APXT_CongaSign__Transaction__c> oldMap;
    
    private AgreementSelector agreementSelectorInstance;
    private CongaSignDomain congaSignDomainInstance;

    private AgreementStatusService agreementStatusServiceInstance;

    public NCongaSignTransactionTriggerHandler(TriggerContext triggerContext) {
        this.triggerContext = triggerContext;
		this.triggerOperation = triggerContext.triggerOperation;
		this.newList = (List<APXT_CongaSign__Transaction__c>)triggerContext.newList;
		this.newMap = (Map<Id, APXT_CongaSign__Transaction__c>)triggerContext.newMap;
		this.oldMap = (Map<Id, APXT_CongaSign__Transaction__c>)triggerContext.oldMap;
		this.oldList = (List<APXT_CongaSign__Transaction__c>)triggerContext.oldList;

        this.agreementSelectorInstance = SelectorManager.getInstance().getAgreementSelector();
        this.agreementStatusServiceInstance = AgreementServiceManager.getInstance().getAgreementStatusService();
    }

    public void execute() {
        switch on this.triggerOperation {
            when AFTER_INSERT {
                handleAfterInsert();
            }
            when AFTER_UPDATE {
                handleAfterUpdate();
            }
        }
    }

    private void handleAfterInsert() {
        this.congaSignDomainInstance = new CongaSignDomain(this.newList);
        CongaSignDomain.ProcessingResult processingResult = this.congaSignDomainInstance.processAfterInsert();

        Map<Id, Id> transactionIdByAgreementId = processingResult.transactionIdByAgreementId;

        List<Agreement__c> agreementsToUpdate = AgreementDomain.updateLatestCongaSignTransactions(transactionIdByAgreementId);
 
        this.agreementSelectorInstance.updateAgreements(agreementsToUpdate);
    }

    private void handleAfterUpdate() {
        this.congaSignDomainInstance = new CongaSignDomain(this.oldMap, this.newMap);
        CongaSignDomain.ProcessingResult processingResult = this.congaSignDomainInstance.processAfterUpdate();

        Map<Id, String> transactionStatusByAgreementIdForStatusUpdate = processingResult.transactionStatusByAgreementIdForStatusUpdate;

        this.agreementStatusServiceInstance.updateAgreementStatusFromTransactionStatus(transactionStatusByAgreementIdForStatusUpdate);
    }
}