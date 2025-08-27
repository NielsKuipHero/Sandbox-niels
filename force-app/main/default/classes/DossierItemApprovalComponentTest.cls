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
private class DossierItemApprovalComponentTest {
    @TestSetup
    static void setup() {
        User contractsUser = TestDataFactory.getContractsUser('contracts@test.com');
    }

    @isTest
    static void testApproveDossierItem() {
        DossierItemApprovalService approvalServiceInstance = DossierItemServiceManager.getInstance().getDossierItemApprovalService();

        Dossier_item__c dossierItem = TestDataFactory.getCompleteDossierItem();
        insert dossierItem;

        approvalServiceInstance.submitDossierItem(dossierItem.Id);
        User contractsUser = [SELECT Id FROM User WHERE Email = 'contracts@test.com' LIMIT 1];
        
        System.runAs(contractsUser) {
            Test.startTest();
            DossierItemApprovalComponentController.approveDossierItem(dossierItem.Id, 'Test comment');
            Test.stopTest();
        }
        Dossier_item__c updatedDossierItem = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals(DossierConstants.APPROVED_STATUS, updatedDossierItem.Status__c);
    }

    @isTest
    static void testRejectDossierItem() {
        DossierItemApprovalService approvalServiceInstance = DossierItemServiceManager.getInstance().getDossierItemApprovalService();

        Dossier_item__c dossierItem = TestDataFactory.getCompleteDossierItem();
        insert dossierItem;

        approvalServiceInstance.submitDossierItem(dossierItem.Id);

        User contractsUser = [SELECT Id FROM User WHERE Email = 'contracts@test.com' LIMIT 1];

        System.runAs(contractsUser) {
            Test.startTest();
            DossierItemApprovalComponentController.rejectDossierItem(dossierItem.Id, 'Test comment');
            Test.stopTest();
        }
        
        Dossier_item__c updatedDossierItem = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals(DossierConstants.REJECTED_STATUS, updatedDossierItem.Status__c);
    }
}