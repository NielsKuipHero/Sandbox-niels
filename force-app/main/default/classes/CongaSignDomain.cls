public with sharing class CongaSignDomain {
    List<APXT_CongaSign__Transaction__c> newTransactions;
    Map<Id, APXT_CongaSign__Transaction__c> newTransactionsMap;
    Map<Id, APXT_CongaSign__Transaction__c> oldTransactionsMap;

    public CongaSignDomain(List<APXT_CongaSign__Transaction__c> newTransactions) {
        this.newTransactions = newTransactions;
        this.newTransactionsMap = new Map<Id, APXT_CongaSign__Transaction__c>(newTransactions);
    }

    public CongaSignDomain(Map<Id, APXT_CongaSign__Transaction__c> oldTransactions, Map<Id, APXT_CongaSign__Transaction__c> newTransactions) {
        this.oldTransactionsMap = oldTransactions;
        this.newTransactionsMap = newTransactions;
    }

    public class ProcessingResult {
        public Map<Id, Id> transactionIdByAgreementId;
        public Map<Id, String> transactionStatusByAgreementIdForStatusUpdate;

        public ProcessingResult() {
            this.transactionIdByAgreementId = new Map<Id, Id>();
            this.transactionStatusByAgreementIdForStatusUpdate = new Map<Id, String>();
        }
    }

    public ProcessingResult processAfterInsert() {
        ProcessingResult result = new ProcessingResult();
        
        for (APXT_CongaSign__Transaction__c newTransaction : this.newTransactions) {
            if (newTransaction.Related_Agreement__c != null) {
                result.transactionIdByAgreementId.put(newTransaction.Related_Agreement__c, newTransaction.Id);
            }
        }

        return result;
    }

    public ProcessingResult processAfterUpdate() {
        ProcessingResult result = new ProcessingResult();
        
        for (Id transactionId : this.newTransactionsMap.keySet()) {
            APXT_CongaSign__Transaction__c newTransaction = this.newTransactionsMap.get(transactionId);
            APXT_CongaSign__Transaction__c oldTransaction = this.oldTransactionsMap.get(transactionId);

            if (CongaSignDomain.isAgreementNeedsUpdate(oldTransaction, newTransaction)) {
                result.transactionStatusByAgreementIdForStatusUpdate.put(newTransaction.Related_Agreement__c, newTransaction.APXT_CongaSign__Status__c);
            }
        }

        return result;
    }

    // Helper methods
    private static Boolean isAgreementNeedsUpdate(APXT_CongaSign__Transaction__c oldTransaction, APXT_CongaSign__Transaction__c newTransaction) {
        return CongaConstants.TRANSACTION_STATUS_TO_UPDATE_AGREEMENT_STATUS.contains(newTransaction.APXT_CongaSign__Status__c)
            && newTransaction.Related_Agreement__c != null
            && newTransaction.APXT_CongaSign__Status__c != oldTransaction.APXT_CongaSign__Status__c;
    }
}