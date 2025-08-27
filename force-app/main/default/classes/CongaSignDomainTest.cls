@isTest
public with sharing class CongaSignDomainTest {
    @isTest
    static void testProcessAfterInsert() {
        APXT_CongaSign__Transaction__c congaSignTransaction = new APXT_CongaSign__Transaction__c(
            Id = fflib_IDGenerator.generate(APXT_CongaSign__Transaction__c.SObjectType),
            APXT_CongaSign__Status__c = CongaConstants.TRANSACTION_STATUS_SENT,
            Related_Agreement__c = fflib_IDGenerator.generate(Agreement__c.SObjectType)
        );

        List<APXT_CongaSign__Transaction__c> newTransactions = new List<APXT_CongaSign__Transaction__c>{congaSignTransaction};

        CongaSignDomain congaSignDomain = new CongaSignDomain(newTransactions);
        CongaSignDomain.ProcessingResult processingResult = congaSignDomain.processAfterInsert();

        System.assertEquals(1, processingResult.transactionIdByAgreementId.size());
        System.assertEquals(congaSignTransaction.Id, processingResult.transactionIdByAgreementId.get(congaSignTransaction.Related_Agreement__c));
    }

    @isTest
    static void testProcessAfterUpdate() {
        Id transactionId = fflib_IDGenerator.generate(APXT_CongaSign__Transaction__c.SObjectType);
        APXT_CongaSign__Transaction__c congaSignTransaction = new APXT_CongaSign__Transaction__c(
            Id = transactionId,
            APXT_CongaSign__Status__c = CongaConstants.TRANSACTION_STATUS_SENT,
            Related_Agreement__c = fflib_IDGenerator.generate(Agreement__c.SObjectType)
        );

        Map<Id, APXT_CongaSign__Transaction__c> oldTransactionsMap = new Map<Id, APXT_CongaSign__Transaction__c>{congaSignTransaction.Id => congaSignTransaction};
        
        APXT_CongaSign__Transaction__c congaSignTransaction2 = new APXT_CongaSign__Transaction__c(
            Id = transactionId,
            APXT_CongaSign__Status__c = CongaConstants.TRANSACTION_STATUS_COMPLETE,
            Related_Agreement__c = congaSignTransaction.Related_Agreement__c
        );

        Map<Id, APXT_CongaSign__Transaction__c> newTransactionsMap = new Map<Id, APXT_CongaSign__Transaction__c>{congaSignTransaction2.Id => congaSignTransaction2};

        CongaSignDomain congaSignDomain = new CongaSignDomain(oldTransactionsMap, newTransactionsMap);
        CongaSignDomain.ProcessingResult processingResult = congaSignDomain.processAfterUpdate();

        System.assertEquals(1, processingResult.transactionStatusByAgreementIdForStatusUpdate.size());
        System.assertEquals(CongaConstants.TRANSACTION_STATUS_COMPLETE, processingResult.transactionStatusByAgreementIdForStatusUpdate.get(congaSignTransaction.Related_Agreement__c));
    }
}