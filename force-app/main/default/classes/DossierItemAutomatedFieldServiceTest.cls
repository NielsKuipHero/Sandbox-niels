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
private class DossierItemAutomatedFieldServiceTest {
    @isTest
    static void testSetUniqueId() {
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType)
        );
        
        DossierItemAutomatedFieldService dossierItemAutomatedFieldService = new DossierItemAutomatedFieldService();
        dossierItemAutomatedFieldService.setUniqueId(dossierItem);

        System.assertEquals(dossierItem.Dossier_item_definition__c + '-' + dossierItem.Dossier__c, dossierItem.Unique_id__c);
    }

    @isTest
    static void testSetName() {
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType)
        );

        DossierItemAutomatedFieldService dossierItemAutomatedFieldService = new DossierItemAutomatedFieldService();
        dossierItemAutomatedFieldService.setName(dossierItem, 'Test Dossier Item Definition');

        System.assertEquals('Test Dossier Item Definition', dossierItem.Name);
    }

    @isTest
    static void testSetBasicFields() {
        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Test Dossier Item Definition'
        );

        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = dossierItemDefinition
        );

        DossierItemDefinitionSelector dossierItemDefinitionSelector = new DossierItemDefinitionSelectorImplMock(new Map<Id, Dossier_item_definition__c>{dossierItemDefinition.Id => dossierItemDefinition});
        DossierItemAutomatedFieldService dossierItemAutomatedFieldService = new DossierItemAutomatedFieldService(dossierItemDefinitionSelector, new DossierItemSelectorImpl());
        dossierItemAutomatedFieldService.setBasicFields(new List<Dossier_item__c>{dossierItem});

        System.assertEquals(dossierItemDefinition.Name, dossierItem.Name);
        System.assertEquals(dossierItem.Dossier_item_definition__c + '-' + dossierItem.Dossier__c, dossierItem.Unique_id__c);
    }

    @isTest
    static void testSetExpirationDate() {
        Id definitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        
        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Id = definitionId,
            Automatic_expiration_date__c = true,
            Days_after_issue_date_expiration__c = 30
       );
       
       Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = definitionId,
            Issued_date__c = Date.today()
       );

       DossierItemDefinitionSelector dossierItemDefinitionSelector = new DossierItemDefinitionSelectorImplMock(new Map<Id, Dossier_item_definition__c>{definitionId => dossierItemDefinition});

       DossierItemAutomatedFieldService dossierItemAutomatedFieldService = new DossierItemAutomatedFieldService(dossierItemDefinitionSelector, new DossierItemSelectorImpl());
       dossierItemAutomatedFieldService.setExpirationDate(new List<Dossier_item__c>{dossierItem});

       System.assertEquals(Date.today().addDays(30), dossierItem.Expiration_date__c);
    }

    @isTest
    static void testSetExpirationDateException() {
        Id definitionId = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        
        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Id = definitionId,
            Automatic_expiration_date__c = true,
            Days_after_issue_date_expiration__c = null
        );
       
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = definitionId,
            Issued_date__c = Date.today()
        );

        DossierItemDefinitionSelector dossierItemDefinitionSelector = new DossierItemDefinitionSelectorImplMock(new Map<Id, Dossier_item_definition__c>{definitionId => dossierItemDefinition});

        DossierItemAutomatedFieldService dossierItemAutomatedFieldService = new DossierItemAutomatedFieldService(dossierItemDefinitionSelector, new DossierItemSelectorImpl());

        try {
            dossierItemAutomatedFieldService.setExpirationDate(new List<Dossier_item__c>{dossierItem});
            System.assert(false, 'Expected an exception to be thrown due to null Issued_date__c');
        } catch (Exception e) {
            System.assertEquals('Days after issue date expiration is not set for dossier item definition ' + definitionId, e.getMessage());
        }
    }
}