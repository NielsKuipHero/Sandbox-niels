public with sharing class AgreementStatusService {
	public static final Map<String, String> TRANSACTION_STATUS_TO_AGREEMENT_STATUS = new Map<String, String>{
		CongaConstants.TRANSACTION_STATUS_DRAFT => AgreementConstants.STATUS_DRAFT,
		CongaConstants.TRANSACTION_STATUS_SENT => AgreementConstants.STATUS_SENT,
		CongaConstants.TRANSACTION_STATUS_COMPLETE => AgreementConstants.STATUS_SIGNED,
		CongaConstants.TRANSACTION_STATUS_DECLINED => AgreementConstants.STATUS_DECLINED,
		CongaConstants.TRANSACTION_STATUS_CANCELLED => AgreementConstants.STATUS_CANCELLED
	};

    AgreementSelector agreementSelectorInstance;

    public AgreementStatusService(AgreementSelector agreementSelectorInstance) {
        this.agreementSelectorInstance = agreementSelectorInstance;
    }

    public void updateAgreementStatusFromTransactionStatus(Map<Id, String> newTransactionStatusByAgreementId) {
        List<Agreement__c> agreementsToUpdate = getAgreementsToUpdate(newTransactionStatusByAgreementId);
        this.agreementSelectorInstance.updateAgreements(agreementsToUpdate);
    }

    @TestVisible
    private List<Agreement__c> getAgreementsToUpdate(Map<Id, String> newTransactionStatusByAgreementId) {
        List<Agreement__c> agreementsToUpdate = new List<Agreement__c>();
        for (Id agreementId : newTransactionStatusByAgreementId.keySet()) {
            String transactionStatus = newTransactionStatusByAgreementId.get(agreementId);
            String status = TRANSACTION_STATUS_TO_AGREEMENT_STATUS.get(transactionStatus);
            
            Agreement__c agreement = AgreementDomain.updateAgreementStatus(agreementId, status);
            agreementsToUpdate.add(agreement);
        }

        return agreementsToUpdate;
    }
}