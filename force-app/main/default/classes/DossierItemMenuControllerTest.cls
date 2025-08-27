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
private class DossierItemMenuControllerTest {
    
    @isTest
    static void testFilterDossierItemsForReview() {
        // Create test data
        Dossier_item_definition__c def = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Contracting'
        );

        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>{
            new Dossier_item__c(
                Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                Status__c = DossierConstants.SUBMITTED_STATUS,
                Dossier_item_definition__c = def.Id,
                Dossier_item_definition__r = def
            ),
            new Dossier_item__c(
                Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                Status__c = DossierConstants.OPEN_STATUS,
                Dossier_item_definition__c = def.Id,
                Dossier_item_definition__r = def
            ),
            new Dossier_item__c(
                Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                Status__c = DossierConstants.SUBMITTED_STATUS,
                Dossier_item_definition__c = def.Id,
                Dossier_item_definition__r = def
            )
        };

        Test.startTest();
        List<Dossier_item__c> filteredItems = DossierItemMenuController.filterDossierItemsForReview(dossierItems);
        Test.stopTest();

        System.assertEquals(2, filteredItems.size(), 'Should only return items with Submitted status');
        for(Dossier_item__c item : filteredItems) {
            System.assertEquals(DossierConstants.SUBMITTED_STATUS, item.Status__c, 'All items should have Submitted status');
        }
    }

    @isTest
    static void testGroupDossierItemsByCategory() {
        // Create test data
        Dossier_item_definition__c contractingDef = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Contracting'
        );

        Dossier_item_definition__c invoicingDef = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Invoicing'
        );

        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>{
            new Dossier_item__c(
                Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                Status__c = 'Open',
                Dossier_item_definition__c = contractingDef.Id,
                Dossier_item_definition__r = contractingDef
            ),
            new Dossier_item__c(
                Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                Status__c = 'Open',
                Dossier_item_definition__c = contractingDef.Id,
                Dossier_item_definition__r = contractingDef
            ),
            new Dossier_item__c(
                Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                Status__c = 'Open',
                Dossier_item_definition__c = invoicingDef.Id,
                Dossier_item_definition__r = invoicingDef
            )
        };

        Test.startTest();
        Map<String, List<Dossier_item__c>> groupedItems = DossierItemMenuController.groupDossierItemsByCategory(dossierItems);
        Test.stopTest();

        System.assertEquals(2, groupedItems.size(), 'Should have two categories');
        System.assertEquals(2, groupedItems.get('Contracting').size(), 'Should have two items in Contracting category');
        System.assertEquals(1, groupedItems.get('Invoicing').size(), 'Should have one item in Invoicing category');
    }

    @isTest
    static void testGetCategoriesWithDossierItems() {
        // Create test data
        Dossier_item_definition__c contractingDef = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Contracting'
        );

        Dossier_item_definition__c invoicingDef = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Invoicing'
        );

        Map<String, List<Dossier_item__c>> dossierItemsByCategory = new Map<String, List<Dossier_item__c>>{
            'Contracting' => new List<Dossier_item__c>{
                new Dossier_item__c(
                    Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                    Status__c = 'Open',
                    Dossier_item_definition__c = contractingDef.Id,
                    Dossier_item_definition__r = contractingDef
                )
            },
            'Invoicing' => new List<Dossier_item__c>{
                new Dossier_item__c(
                    Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
                    Status__c = 'Open',
                    Dossier_item_definition__c = invoicingDef.Id,
                    Dossier_item_definition__r = invoicingDef
                )
            }
        };

        Test.startTest();
        List<DossierItemMenuController.DossierItemCategory> categories = DossierItemMenuController.getCategoriesWithDossierItems(dossierItemsByCategory);
        Test.stopTest();

        System.assertEquals(3, categories.size(), 'Should have three categories (Contracting, Invoicing, Other)');
        
        // Find the categories
        DossierItemMenuController.DossierItemCategory contractingCategory = null;
        DossierItemMenuController.DossierItemCategory invoicingCategory = null;
        DossierItemMenuController.DossierItemCategory otherCategory = null;
        
        for(DossierItemMenuController.DossierItemCategory category : categories) {
            if(category.contractingPhase == 'Contracting') {
                contractingCategory = category;
            } else if(category.contractingPhase == 'Invoicing') {
                invoicingCategory = category;
            } else if(category.contractingPhase == 'Other') {
                otherCategory = category;
            }
        }

        System.assertNotEquals(null, contractingCategory, 'Should have Contracting category');
        System.assertNotEquals(null, invoicingCategory, 'Should have Invoicing category');
        System.assertNotEquals(null, otherCategory, 'Should have Other category');

        System.assertEquals(1, contractingCategory.dossierItems.size(), 'Contracting category should have one item');
        System.assertEquals(1, invoicingCategory.dossierItems.size(), 'Invoicing category should have one item');
        System.assertEquals(0, otherCategory.dossierItems.size(), 'Other category should have no items');
    }
}