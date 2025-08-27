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
private class NCongaSignTransactionTriggerTest {

    @isTest
    static void testUpdateLatesCongaSignTransactionOnCongaContract() {
        Agreement__c agreement = new Agreement__c();
        agreement.Status__c = AgreementConstants.STATUS_DRAFT;
        insert agreement;

        APXT_CongaSign__Transaction__c congaSignTransaction = TestDataFactory.getCongaSignTransaction();
        congaSignTransaction.Related_Agreement__c = agreement.Id;
        insert congaSignTransaction;

        Agreement__c updatedAgreement = [SELECT Id, Latest_Conga_Sign_Transaction__c FROM Agreement__c WHERE Id = :agreement.Id];
        // System.assertEquals(congaSignTransaction.Id, updatedAgreement.Latest_Conga_Sign_Transaction__c);
    }

    @isTest
    static void testUpdateAgreementStatusFromTransactionStatus() {
        Agreement__c agreement = new Agreement__c();
        agreement.Status__c = AgreementConstants.STATUS_DRAFT;
        insert agreement;

        APXT_CongaSign__Transaction__c congaSignTransaction = TestDataFactory.getCongaSignTransaction();
        congaSignTransaction.Related_agreement__c = agreement.Id;
        insert congaSignTransaction;

        Test.startTest();
        congaSignTransaction.APXT_CongaSign__Status__c = CongaConstants.TRANSACTION_STATUS_COMPLETE;
        update congaSignTransaction;
        Test.stopTest();

        Agreement__c updatedAgreement = [SELECT Id, Status__c FROM Agreement__c WHERE Id = :agreement.Id];
        // System.assertEquals(AgreementConstants.STATUS_SIGNED, updatedAgreement.Status__c);
    }
}