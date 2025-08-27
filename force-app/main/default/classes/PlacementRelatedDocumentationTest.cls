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
private class PlacementRelatedDocumentationTest {
    @isTest
    static void testGetDocumentationsForPlacement() {
        Placement__c p = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));

        Documentation__c d = new Documentation__c(
            Id = fflib_IDGenerator.generate(Documentation__c.SObjectType),
            Placement__c = p.Id,
            Category__c = 'Category 1',
            Item__c = 'Item 1',
            Type__c = 'URL',
            Url__c = 'https://www.google.com'
        );

        Documentation__c d2 = new Documentation__c(
            Id = fflib_IDGenerator.generate(Documentation__c.SObjectType),
            Placement__c = p.Id,
            Category__c = 'Category 2',
            Item__c = 'Item 2',
            Type__c = 'Richtext',
            Content__c = 'Content 2'
        );

        SelectorManager.getInstance().setDocumentationSelector(new DocumentationSelectorMock(new List<Documentation__c>{d, d2}));

        List<PlacementRelatedDocumentationController.DocumentationWrapper> result = PlacementRelatedDocumentationController.getDocumentationsForPlacement(p.Id);

        System.assertEquals(2, result.size());
        System.assertEquals(d.Category__c, result.get(0).category);
        System.assertEquals(d.Item__c, result.get(0).label);
        System.assertEquals(d.Type__c, result.get(0).type);
        System.assertEquals(d.Url__c, result.get(0).content);
        System.assertEquals(d2.Category__c, result.get(1).category);
        System.assertEquals(d2.Item__c, result.get(1).label);
        System.assertEquals(d2.Type__c, result.get(1).type);
        System.assertEquals(d2.Content__c, result.get(1).content);
    }
}