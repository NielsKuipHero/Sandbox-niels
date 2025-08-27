/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class AgreementStatusServiceTest {

    @isTest
    static void testUpdateAgreementStatusFromTransactionStatusSent() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        String transactionStatus = CongaConstants.TRANSACTION_STATUS_SENT;
        
        Map<Id, String> newTransactionStatusByAgreementId = new Map<Id, String>{agreementId => transactionStatus};

        AgreementStatusService agreementStatusService = new AgreementStatusService(new AgreementSelectorImplMock());
        List<Agreement__c> agreementsToUpdate = agreementStatusService.getAgreementsToUpdate(newTransactionStatusByAgreementId);

        System.assertEquals(1, agreementsToUpdate.size());
        System.assertEquals(AgreementConstants.STATUS_SENT, agreementsToUpdate[0].Status__c);
        System.assertNotEquals(null, agreementsToUpdate[0].Timestamp_sent__c);
    }

    @isTest
    static void testUpdateAgreementStatusFromTransactionStatusComplete() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        String transactionStatus = CongaConstants.TRANSACTION_STATUS_COMPLETE;
        
        Map<Id, String> newTransactionStatusByAgreementId = new Map<Id, String>{agreementId => transactionStatus};

        AgreementStatusService agreementStatusService = new AgreementStatusService(new AgreementSelectorImplMock());
        List<Agreement__c> agreementsToUpdate = agreementStatusService.getAgreementsToUpdate(newTransactionStatusByAgreementId);

        System.assertEquals(1, agreementsToUpdate.size());
        System.assertEquals(AgreementConstants.STATUS_SIGNED, agreementsToUpdate[0].Status__c);
        System.assertNotEquals(null, agreementsToUpdate[0].Timestamp_signed__c);
    }

    @isTest
    static void testUpdateAgreementStatusFromTransactionStatusDeclined() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        String transactionStatus = CongaConstants.TRANSACTION_STATUS_DECLINED;
        
        Map<Id, String> newTransactionStatusByAgreementId = new Map<Id, String>{agreementId => transactionStatus};

        AgreementStatusService agreementStatusService = new AgreementStatusService(new AgreementSelectorImplMock());
        List<Agreement__c> agreementsToUpdate = agreementStatusService.getAgreementsToUpdate(newTransactionStatusByAgreementId);

        System.assertEquals(1, agreementsToUpdate.size());
        System.assertEquals(AgreementConstants.STATUS_DECLINED, agreementsToUpdate[0].Status__c);
        System.assertNotEquals(null, agreementsToUpdate[0].Timestamp_declined__c);
    }

    @isTest
    static void testUpdateAgreementStatusFromTransactionStatusCancelled() {
        Id agreementId = fflib_IDGenerator.generate(Agreement__c.SObjectType);
        String transactionStatus = CongaConstants.TRANSACTION_STATUS_CANCELLED;
        
        Map<Id, String> newTransactionStatusByAgreementId = new Map<Id, String>{agreementId => transactionStatus};

        AgreementStatusService agreementStatusService = new AgreementStatusService(new AgreementSelectorImplMock());
        List<Agreement__c> agreementsToUpdate = agreementStatusService.getAgreementsToUpdate(newTransactionStatusByAgreementId);

        System.assertEquals(1, agreementsToUpdate.size());
        System.assertEquals(AgreementConstants.STATUS_CANCELLED, agreementsToUpdate[0].Status__c);
        System.assertNotEquals(null, agreementsToUpdate[0].Timestamp_cancelled__c);
    }
}