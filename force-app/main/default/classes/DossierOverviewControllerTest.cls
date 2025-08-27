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
private class DossierOverviewControllerTest {

    @isTest
    static void testGetWrapper() {
        // Create a dossier item definition
        Dossier_item_definition__c vendorContracting = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Contracting',
            Required_for_every__c = 'Vendor'
        );

        Dossier_item_definition__c vendorInvoicing = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Invoicing',
            Required_for_every__c = 'Vendor'
        );

        Dossier_item_definition__c vendorOther = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Prerequisite_for__c = 'Other',
            Required_for_every__c = 'Vendor'
        );

        Dossier_item__c vendorContractingOpen = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = vendorContracting.Id,
            Dossier_item_definition__r = vendorContracting,
            Status__c = 'Open'
        );

        Dossier_item__c vendorInvoicingCancelled = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = vendorInvoicing.Id,
            Dossier_item_definition__r = vendorInvoicing,
            Status__c = 'Cancelled'
        );
        
        Dossier_item__c vendorOtherCompleted = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = vendorOther.Id,
            Dossier_item_definition__r = vendorOther,
            Status__c = 'Completed'
        );
        
        Dossier_item__c vendorOtherApproved = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = vendorOther.Id,
            Dossier_item_definition__r = vendorOther,
            Status__c = 'Approved'
        );
        
        Test.startTest();
        DossierOverviewController.DossierItemListWrapper wrapper = DossierOverviewController.getWrapper(new List<Dossier_item__c>{
            vendorContractingOpen,
            vendorInvoicingCancelled,
            vendorOtherCompleted,
            vendorOtherApproved
        });

        Test.stopTest();

        System.assert(wrapper != null);
        System.assert(wrapper.dossierItems.size() == 4, 'There should be 4 dossier items');
        System.assert(wrapper.phasebarSettings.size() == 3, 'There should be 3 phasebar settings');

        DossierOverviewController.PhasebarSetting contractingPhase = wrapper.phasebarSettings[0];
        DossierOverviewController.PhasebarSetting invoicingPhase = wrapper.phasebarSettings[1];
        DossierOverviewController.PhasebarSetting otherPhase = wrapper.phasebarSettings[2];

        System.assert(contractingPhase.value == 'Contracting', 'Contracting phase should have the value "Contracting"');
        System.assert(contractingPhase.total == 1, 'Contracting phase should have 1 total item');
        System.assert(contractingPhase.current == 0, 'Contracting phase should have 0 current item');
        System.assert(contractingPhase.isComplete == false, 'Contracting phase should not be complete');

        System.assert(invoicingPhase.value == 'Invoicing', 'Invoicing phase should have the value "Invoicing"');
        System.assert(invoicingPhase.total == 0, 'Invoicing phase should have 0 total item');
        System.assert(invoicingPhase.current == 0, 'Invoicing phase should have 0 current item');
        System.assert(invoicingPhase.isComplete == true, 'Invoicing phase should be complete');

        System.assert(otherPhase.value == 'Other', 'Other phase should have the value "Other"');
        System.assert(otherPhase.total == 2, 'Other phase should have 2 total items');
        System.assert(otherPhase.current == 2, 'Other phase should have 2 current items');
        System.assert(otherPhase.isComplete == true, 'Other phase should be complete');

        List<DossierOverviewController.DossierItemWrapper> dossierItems = wrapper.dossierItems;
        System.assert(dossierItems.size() == 4, 'There should be 4 dossier items');
        System.assert(dossierItems[0].Id == vendorContractingOpen.Id, 'Vendor Contracting should be the first dossier item');
        System.assert(dossierItems[1].Id == vendorInvoicingCancelled.Id, 'Vendor Invoicing should be the second dossier item');
        System.assert(dossierItems[2].Id == vendorOtherCompleted.Id, 'Vendor Other completed should be the third dossier item');
        System.assert(dossierItems[3].Id == vendorOtherApproved.Id, 'Vendor Other approved should be the fourth dossier item');
    }
}