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
private class ApprovalServiceTest {
    @testSetup
    static void setupData() {
        User contractsUser = TestDataFactory.getContractsUser('contractsUser@invalid.invalid');
    }

    @isTest
    static void testGetSubmitRequest() {
        ApprovalService service = new ApprovalService();
        Id recordId = fflib_IDGenerator.generate(Account.SObjectType);
        Approval.ProcessSubmitRequest request = service.getSubmitRequest(recordId, 'Test Comment');
        
        System.assert(request != null);
        System.assertEquals('Test Comment', request.getComments());
        System.assertEquals(recordId, request.getObjectId());
        System.assertEquals(UserInfo.getUserId(), request.getSubmitterId());
    }

    @isTest
    static void testSubmit() {
        ApprovalService service = new ApprovalService();

        Account account = TestDataFactory.getAccount();
        insert account;

        Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Requires_approval__c = true;
        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
        insert dossierItemApplicability;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id LIMIT 1];

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(dossierItemDefinition.Id, dossierItemApplicability.Id, dossier.Id);
        insert dossierItem;

        Test.startTest();
        service.submit(dossierItem.Id);
        Test.stopTest();

        List<ProcessInstanceWorkItem> piwis = [SELECT Id, ProcessInstance.Status FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId = :dossierItem.Id];
        System.assert(piwis.size() == 1);
        System.assertEquals('Pending', piwis[0].ProcessInstance.Status);

        Dossier_item__c result = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Submitted', result.Status__c);
    }

    @isTest
    static void testApprove() {
        ApprovalService service = new ApprovalService(new ApprovalSelectorImpl());

        Account account = TestDataFactory.getAccount();
        insert account;

        Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Requires_approval__c = true;
        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
        insert dossierItemApplicability;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id LIMIT 1];

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(dossierItemDefinition.Id, dossierItemApplicability.Id, dossier.Id);
        insert dossierItem;

        service.submit(dossierItem.Id);

        List<ProcessInstanceWorkItem> piwis = [SELECT Id, ProcessInstance.Status FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId = :dossierItem.Id];
        System.assert(piwis.size() == 1);
        System.assertEquals('Pending', piwis[0].ProcessInstance.Status);

        Dossier_item__c result = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Submitted', result.Status__c);

        User u = [SELECT Id FROM User WHERE Email = 'contractsUser@invalid.invalid' LIMIT 1];
        System.runAs(u) {
            Test.startTest();
            service.approve(dossierItem.Id);
            Test.stopTest();
        }

        result = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Approved', result.Status__c);
    }

    @isTest
    static void testReject() {
        ApprovalService service = new ApprovalService(new ApprovalSelectorImpl());

        Account account = TestDataFactory.getAccount();
        insert account;

        Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Requires_approval__c = true;
        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
        insert dossierItemApplicability;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id LIMIT 1];

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(dossierItemDefinition.Id, dossierItemApplicability.Id, dossier.Id);
        insert dossierItem;

        service.submit(dossierItem.Id);

        List<ProcessInstanceWorkItem> piwis = [SELECT Id, ProcessInstance.Status FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId = :dossierItem.Id];
        System.assert(piwis.size() == 1);
        System.assertEquals('Pending', piwis[0].ProcessInstance.Status);

        Dossier_item__c result = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Submitted', result.Status__c);

        User u = [SELECT Id FROM User WHERE Email = 'contractsUser@invalid.invalid' LIMIT 1];
        System.runAs(u) {
            Test.startTest();
            service.reject(dossierItem.Id);
            Test.stopTest();
        }

        result = [SELECT Id, Status__c, Timestamp_rejected__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Rejected', result.Status__c);
        System.assert(result.Timestamp_rejected__c != null);
    }

    @isTest
    static void testRecall() {
        ApprovalService service = new ApprovalService(new ApprovalSelectorImpl());

        Account account = TestDataFactory.getAccount();
        insert account;

        Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Requires_approval__c = true;
        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
        insert dossierItemApplicability;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :account.Id LIMIT 1];

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(dossierItemDefinition.Id, dossierItemApplicability.Id, dossier.Id);
        insert dossierItem;

        service.submit(dossierItem.Id);

        List<ProcessInstanceWorkItem> piwis = [SELECT Id, ProcessInstance.Status FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId = :dossierItem.Id];
        System.assert(piwis.size() == 1);
        System.assertEquals('Pending', piwis[0].ProcessInstance.Status);

        Dossier_item__c result = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Submitted', result.Status__c);

        Test.startTest();
        service.recall(dossierItem.Id);
        Test.stopTest();

        result = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Open', result.Status__c);
    }
}