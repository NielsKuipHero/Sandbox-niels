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
private class DossierItemFullfillmentServiceTest {

    @isTest
    static void testRequirementsAreCoveredByOtherItems() {
        Dossier_item__c coveredItem = new Dossier_item__c(
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'Requirement 1;Requirement 2'
            )
        );

        Dossier_item__c nonCoveredItem = new Dossier_item__c(
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'Requirement 3;Requirement 2'
            )
        );
        
        Dossier_item__c nullItem = new Dossier_item__c(
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = null
            )
        );
        
        Dossier_item__c emptyRequirementsItem = new Dossier_item__c(
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = '  '  // Just whitespace, should be treated as empty
            )
        );

        Map<Id, Set<String>> coveredRequirementsByDossierId = new Map<Id, Set<String>>();
        coveredRequirementsByDossierId.put(coveredItem.Dossier__c, new Set<String>{'Requirement 1', 'Requirement 2'});
        coveredRequirementsByDossierId.put(nonCoveredItem.Dossier__c, new Set<String>{'Requirement 2'});
        coveredRequirementsByDossierId.put(nullItem.Dossier__c, new Set<String>{'Requirement 1'});
        coveredRequirementsByDossierId.put(emptyRequirementsItem.Dossier__c, new Set<String>{'Requirement 1'});

        // Test item with requirements fully covered
        Boolean result = DossierItemFullfillmentService.requirementsAreCoveredByOtherItems(coveredItem, coveredRequirementsByDossierId);
        System.assert(result, 'Should return true when all requirements are covered');

        // Test item with requirements partially covered
        result = DossierItemFullfillmentService.requirementsAreCoveredByOtherItems(nonCoveredItem, coveredRequirementsByDossierId);
        System.assert(!result, 'Should return false when not all requirements are covered');

        // Test item with null requirements
        result = DossierItemFullfillmentService.requirementsAreCoveredByOtherItems(nullItem, coveredRequirementsByDossierId);
        System.assert(!result, 'Should return false for null requirements');
        
        // Test item with empty requirements
        result = DossierItemFullfillmentService.requirementsAreCoveredByOtherItems(emptyRequirementsItem, coveredRequirementsByDossierId);
        System.assert(!result, 'Should return false for empty requirements');
    }

    @isTest
    static void testGetCoveredRequirementsByDossierId() {
        DossierItemFullfillmentService service = new DossierItemFullfillmentService();

        Dossier_item__c item = new Dossier_item__c(
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'Requirement 1;Requirement 2'
            )
        );

        Test.startTest();
        Map<Id, Set<String>> coveredRequirementsByDossierId = service.getCoveredRequirementsByDossierId(new List<Dossier_item__c>{item});
        Test.stopTest();

        System.assert(coveredRequirementsByDossierId.containsKey(item.Dossier__c));
        System.assertEquals(new Set<String>{'Requirement 1', 'Requirement 2'}, coveredRequirementsByDossierId.get(item.Dossier__c));
    }

    @isTest
    static void testGetRedundantItems() {
        // Create mock dossier items with requirements
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        
        // Create one approved item with comprehensive requirements
        Dossier_item__c approvedItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossierId,
            Status__c = 'Approved',
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'G-Account;Tax Compliance'
            )
        );
        
        // Create open item with a subset of the requirements (should be detected as redundant)
        Dossier_item__c redundantItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossierId,
            Status__c = 'Open',
            Most_recent__c = true,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'G-Account'
            )
        );

        Dossier_item__c nonRedundantItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossierId,
            Status__c = 'Open',
            Most_recent__c = true,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'Fietsen'
            )
        );
        
        // Create a selector mock that will return our open redundant item when queried
        DossierItemSelector selectorMock = new DossierItemSelectorImplMock(
            new List<Dossier_item__c>{ approvedItem, redundantItem, nonRedundantItem }
        );
        
        // Create the service with our mock selector
        DossierItemFullfillmentService service = new DossierItemFullfillmentService(selectorMock);
        
        // Execute the cancelOpenDossierItemsThatFulfillSameRequirementsOnCompletion method which uses getRedundantItems
        Test.startTest();
        List<Dossier_item__c> redundantItems = service.getRedundantItems(new List<Dossier_item__c>{ approvedItem });
        Test.stopTest();

        System.assertEquals(1, redundantItems.size(), 'One redundant item should have been returned');
        System.assertEquals(redundantItem.Id, redundantItems[0].Id, 'The correct redundant item should have been returned');
    }

    @isTest
    static void testGetRedundantItemsNoRequirements() {
        // Create mock dossier items with requirements
        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        
        // Create one approved item with comprehensive requirements
        Dossier_item__c approvedItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossierId,
            Status__c = 'Approved',
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = null
            )
        );
        
        // Create open item with a subset of the requirements (should be detected as redundant)
        Dossier_item__c redundantItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossierId,
            Status__c = 'Open',
            Most_recent__c = true,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'G-Account'
            )
        );

        Dossier_item__c nonRedundantItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossierId,
            Status__c = 'Open',
            Most_recent__c = true,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Fulfills_requirements__c = 'Fietsen'
            )
        );
        
        // Create a selector mock that will return our open redundant item when queried
        DossierItemSelector selectorMock = new DossierItemSelectorImplMock(
            new List<Dossier_item__c>{ approvedItem, redundantItem, nonRedundantItem }
        );
        
        // Create the service with our mock selector
        DossierItemFullfillmentService service = new DossierItemFullfillmentService(selectorMock);
        
        // Execute the cancelOpenDossierItemsThatFulfillSameRequirementsOnCompletion method which uses getRedundantItems
        Test.startTest();
        List<Dossier_item__c> redundantItems = service.getRedundantItems(new List<Dossier_item__c>{ approvedItem });
        Test.stopTest();

        System.assertEquals(0, redundantItems.size(), 'No redundant items should have been returned');
    } 
}