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
private class RelationDossierProgressTriggerTest {

    @isTest
    static void testUpdatePlacementsDossierProgress() {
        Account customer = TestDataFactory.getCustomerAccount();
        customer.Name = 'Test Customer';
        insert customer;

        Account vendor = TestDataFactory.getVendorAccount();
        vendor.Name = 'Test Vendor';
        vendor.Vendor_type__c = 'Vendor';
        update vendor;

        Dossier__c vendorDossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];
        Dossier__c customerDossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Required_for_every__c = 'Vendor';
        dossierItemDefinition.Prerequisite_for__c = 'Invoicing';
        dossierItemDefinition.Create_only_if_active_relation__c = true;
        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityVendorType(dossierItemDefinition.Id, 'Vendor');
        dossierItemApplicability.Creation_criteria__c = '{!Placement.Status__c} == "Active"';
        insert dossierItemApplicability;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(dossierItemDefinition.Id, dossierItemApplicability.Id, vendorDossier.Id);
        dossierItem.Status__c = 'Open';
        insert dossierItem;

        Dossier_item_definition__c dossierItemDefinition2 = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition2.Required_for_every__c = 'Customer';
        dossierItemDefinition2.Prerequisite_for__c = 'Contracting';
        insert dossierItemDefinition2;

        Dossier_item_applicability__c dossierItemApplicability2 = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition2.Id);
        insert dossierItemApplicability2;

        Dossier_item__c dossierItem2 = TestDataFactory.getDossierItem(dossierItemDefinition2.Id, dossierItemApplicability2.Id, customerDossier.Id);
        dossierItem2.Status__c = 'Completed';
        insert dossierItem2;

        Map<Id, Set<String>> requiredForByEntityId = new Map<Id, Set<String>>();
        requiredForByEntityId.put(customer.Id, new Set<String>{'Customer'});
        requiredForByEntityId.put(vendor.Id, new Set<String>{'Vendor'});

        Placement__c placement = TestDataFactory.getNPlacement();
        placement.Customer__c = customer.Id;
        placement.Vendor__c = vendor.Id;
        placement.Status__c = 'Active';
        insert placement;

        Placement__c placement2 = TestDataFactory.getNPlacement();
        placement2.Customer__c = customer.Id;
        placement2.Vendor__c = null;
        placement2.Status__c = 'Active';
        insert placement2;

        Test.startTest();
        EventBus.publish(new Relation_dossier_progress_change__e(
            data__c = JSON.serialize(requiredForByEntityId)
        ));
        Test.stopTest();

        Placement__c updatedPlacement = [
            SELECT Id, 
            Contracting_completed_items__c, Contracting_total_items__c,
            Invoicing_open_items__c, Invoicing_total_items__c, Invoicing_completed_items__c
            FROM 
            Placement__c WHERE Id = :placement.Id
        ];

        System.debug('updatedPlacement: ' + updatedPlacement);

        System.assertEquals(1, updatedPlacement.Invoicing_open_items__c, 'Should have 1 open item in INVOICING phase');
        System.assertEquals(1, updatedPlacement.Invoicing_total_items__c, 'Should have 1 total item in INVOICING phase');
        System.assertEquals(0, updatedPlacement.Invoicing_completed_items__c, 'Should have 0 completed items in INVOICING phase');
        System.assertEquals(1, updatedPlacement.Contracting_completed_items__c, 'Should have 1 completed item in CONTRACTING phase');
        System.assertEquals(1, updatedPlacement.Contracting_total_items__c, 'Should have 1 total item in CONTRACTING phase');

        Placement__c updatedPlacement2 = [
            SELECT Id, 
            Contracting_completed_items__c, Contracting_total_items__c,
            Invoicing_open_items__c, Invoicing_total_items__c, Invoicing_completed_items__c
            FROM 
            Placement__c WHERE Id = :placement2.Id
        ];

        System.assertEquals(0, updatedPlacement2.Invoicing_open_items__c, 'Should have 0 open items in INVOICING phase');
        System.assertEquals(0, updatedPlacement2.Invoicing_total_items__c, 'Should have 0 total items in INVOICING phase');
        System.assertEquals(0, updatedPlacement2.Invoicing_completed_items__c, 'Should have 0 completed items in INVOICING phase');
        System.assertEquals(1, updatedPlacement2.Contracting_completed_items__c, 'Should have 1 completed item in CONTRACTING phase');
        System.assertEquals(1, updatedPlacement2.Contracting_total_items__c, 'Should have 1 total item in CONTRACTING phase');
    }
}