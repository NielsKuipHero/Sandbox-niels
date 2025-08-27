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
private class DocumentationTriggerHandlerTest {
    @testSetup
    static void setupTestData() {
        Placement__c placement = TestDataFactory.getCompleteNPlacement();
        insert placement;

        Documentation_Template__c template = TestDataFactory.getDocumentationTemplate();
        template.Type__c = 'Content document';
        template.Name = 'Test Template';
        insert template;

        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = 'Test Content';
        contentVersion.PathOnClient = 'Test Content';
        contentVersion.VersionData = Blob.valueOf('Test Content');
        insert contentVersion;

        Id contentDocumentId = [
			SELECT ContentDocumentId 
			FROM ContentVersion 
			WHERE Id = :contentVersion.Id
		].ContentDocumentId;

        System.assertNotEquals(null, contentDocumentId, 'Should create 1 ContentDocument');

        ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
        contentDocumentLink.ContentDocumentId = contentDocumentId;
        contentDocumentLink.LinkedEntityId = template.Id;
        contentDocumentLink.ShareType = 'V';
        contentDocumentLink.Visibility = 'AllUsers';
        insert contentDocumentLink;

        System.assertEquals(1, [SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId = :template.Id], 'Should create 1 ContentDocumentLink');
    }

    @isTest
    static void testCopyDocumentLinksFromTemplate() {
        Documentation_Template__c template = [SELECT Id, Category__c, Item__c, Type__c, 
        Content__c, Url__c, Name FROM Documentation_Template__c WHERE Name = 'Test Template'];
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];

        Test.startTest();
        Documentation__c documentation1 = new TemplateDocumentationGenerator(template, placement.Id).generate();
        insert new List<Documentation__c>{documentation1};
        Test.stopTest();

        List<ContentDocumentLink> contentDocumentLinks = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :documentation1.Id];
        System.assertEquals(1, contentDocumentLinks.size(), 'Should create 1 ContentDocumentLink');
    }
}