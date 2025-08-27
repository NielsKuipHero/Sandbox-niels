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
private class DocumentationSelectorImplTest {
    @TestSetup
    static void setupTestData() {
        Placement__c placement = TestDataFactory.getCompleteNPlacement();

        Placement__c placement2 = TestDataFactory.getCompleteNPlacement();
        insert new List<Placement__c>{placement, placement2};

        Documentation_Template__c template = TestDataFactory.getDocumentationTemplate();
        template.Type__c = 'Content document';
        template.Name = 'Test Template';
        insert template;
    }

    @isTest
    static void testGetDocumentationsForPlacement() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        Documentation_Template__c template = [SELECT Id, 
        Content__c, Category__c, Item__c, Type__c, Url__c FROM Documentation_Template__c LIMIT 1];
        Documentation__c documentation = new TemplateDocumentationGenerator(template, placement.Id).generate();
        insert documentation;
        DocumentationSelectorImpl selector = new DocumentationSelectorImpl();
        List<Documentation__c> documentations = selector.getDocumentationsForPlacement(placement.Id);
        System.assertEquals(1, documentations.size());
    }

    @isTest
    static void testGetDocumentationsForPlacements() {
        Set<Id> placementIds = new Set<Id>{[SELECT Id FROM Placement__c LIMIT 1].Id};
        Documentation_Template__c template = [SELECT Id, 
        Content__c, Category__c, Item__c, Type__c, Url__c FROM Documentation_Template__c LIMIT 1];
        List<Documentation__c> documentations = new List<Documentation__c>();
        for (Id placementId : placementIds) {
            Documentation__c documentation = new TemplateDocumentationGenerator(template, placementId).generate();
            documentations.add(documentation);
        }
        insert documentations;
        DocumentationSelectorImpl selector = new DocumentationSelectorImpl();
        List<Documentation__c> result = selector.getDocumentationsForPlacements(placementIds);
        System.assertEquals(1, result.size());
    }

    @isTest
    static void testInsertDocumentations() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        Documentation_Template__c template = [SELECT Id, 
        Content__c, Category__c, Item__c, Type__c, Url__c FROM Documentation_Template__c LIMIT 1];
        Documentation__c documentation = new TemplateDocumentationGenerator(template, placement.Id).generate();
        DocumentationSelectorImpl selector = new DocumentationSelectorImpl();
        selector.insertDocumentations(new List<Documentation__c>{documentation});
        System.assertEquals(1, [SELECT COUNT() FROM Documentation__c WHERE Placement__c = :placement.Id]);
    }

    @isTest
    static void testDeleteDocumentations() {
        Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
        Documentation_Template__c template = [SELECT Id, Content__c, Category__c, Item__c, Type__c, Url__c FROM Documentation_Template__c LIMIT 1];
        Documentation__c documentation = new TemplateDocumentationGenerator(template, placement.Id).generate();
        insert documentation;
        DocumentationSelectorImpl selector = new DocumentationSelectorImpl();
        selector.deleteDocumentations(new List<Documentation__c>{documentation});
        System.assertEquals(0, [SELECT COUNT() FROM Documentation__c WHERE Placement__c = :placement.Id]);
    }
}