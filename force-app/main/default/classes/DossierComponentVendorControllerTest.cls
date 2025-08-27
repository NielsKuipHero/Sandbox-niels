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
private class DossierComponentVendorControllerTest {
    
    @isTest
    static void testGetWrapper() {
        // Set up mock data
        // Create accounts 
        Account vendor = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Vendor'
        );
        
        Contact professional = new Contact(
            Id = fflib_IDGenerator.generate(Contact.SObjectType),
            FirstName = 'Test',
            LastName = 'Professional'
        );
        
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Professional__c = professional.Id,
            Professional__r = professional
        );
        
        // Create dossiers
        Dossier__c vendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = vendor.Id
        );
        
        Dossier__c placementDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            NPlacement__c = placement.Id,
            NPlacement__r = placement
        );
        
        Dossier__c professionalDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Professional__c = professional.Id,
            Professional__r = professional
        );
        
        // Create dossier item definitions with different required_for values
        Dossier_item_definition__c vendorDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Vendor Definition',
            Required_for_every__c = 'Vendor',
            Submit_type__c = 'Document'
        );
        
        Dossier_item_definition__c placementDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Placement Definition',
            Required_for_every__c = 'Placement',
            Submit_type__c = 'Document'
        );
        
        Dossier_item_definition__c professionalDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Professional Definition',
            Required_for_every__c = 'Professional',
            Submit_type__c = 'Document'
        );
        
        // Create dossier items
        Dossier_item__c vendorItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Name = 'Vendor Item',
            Dossier__c = vendorDossier.Id,
            Dossier__r = vendorDossier,
            Dossier_item_definition__c = vendorDefinition.Id,
            Dossier_item_definition__r = vendorDefinition,
            Status__c = 'Open',
            Most_recent__c = true
        );
        
        Dossier_item__c placementItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Name = 'Placement Item',
            Dossier__c = placementDossier.Id,
            Dossier__r = placementDossier,
            Dossier_item_definition__c = placementDefinition.Id,
            Dossier_item_definition__r = placementDefinition,
            Status__c = 'Open',
            Most_recent__c = true
        );
        
        Dossier_item__c professionalItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Name = 'Professional Item',
            Dossier__c = professionalDossier.Id,
            Dossier__r = professionalDossier,
            Dossier_item_definition__c = professionalDefinition.Id,
            Dossier_item_definition__r = professionalDefinition,
            Status__c = 'Open',
            Most_recent__c = true
        );
        
        // Create a list of all dossier items
        List<Dossier_item__c> allItems = new List<Dossier_item__c>{
            vendorItem, placementItem, professionalItem
        };
        
        // Create a DossierItemSelectorImplMock instance with our test data
        DossierItemSelector mockSelector = new DossierItemSelectorImplMock(allItems);
        
        // Register the mock with the selector manager
        SelectorManager.getInstance().setDossierItemSelector(mockSelector);
        
        // Call the method being tested
        Test.startTest();
        DossierComponentVendorController.VendorDossierItemsWrapper wrapper = 
            DossierComponentVendorController.getWrapper(allItems);
        Test.stopTest();

        System.debug('wrapper: ' + wrapper);
        
        // Verify the results
        System.assertEquals(1, wrapper.itemsForVendor.size(), 'Should have 1 vendor item');
        System.assertEquals(vendorItem.Id, wrapper.itemsForVendor[0].Id, 'Vendor item should match');
        
        System.assertEquals(1, wrapper.placementsForVendor.size(), 'Should have 1 placement wrapper');
        System.assertEquals(placement.Id, wrapper.placementsForVendor[0].itemId, 'Placement ID should match');
        System.assertEquals(professional.Name, wrapper.placementsForVendor[0].relatedName, 'Professional name should match');
        
        System.assertEquals(1, wrapper.professionalsForVendor.size(), 'Should have 1 professional wrapper');
        System.assertEquals(professional.Id, wrapper.professionalsForVendor[0].itemId, 'Professional ID should match');
        System.assertEquals(professional.Name, wrapper.professionalsForVendor[0].itemName, 'Professional name should match');
    }
}