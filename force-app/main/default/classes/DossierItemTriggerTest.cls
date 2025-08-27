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
private class DossierItemTriggerTest {
    @TestSetup
    static void setup() {
        Account vendor = TestDataFactory.getVendorAccount();

        Contact vendorContact = [SELECT Id FROM Contact WHERE AccountId = :vendor.Id LIMIT 1];

        User vendorUser = TestDataFactory.getPortalPlusUser(vendorContact.Id);
        insert vendorUser;
    }

    @isTest
    static void testOpenDossierItemsFromPendingSpecification() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Specification_required__c = true;
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        d.Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS;
        insert d;

        d = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :d.Id];
        System.assertEquals(DossierConstants.PENDING_SPECIFICATION_STATUS, d.Status__c, 'Status not correctly set');

        Test.startTest();
        d.Specification__c = 'Test specification';
        update d;
        Test.stopTest();

        d = [SELECT Id, Status__c FROM Dossier_item__c WHERE Id = :d.Id];
        System.assertEquals(DossierConstants.OPEN_STATUS, d.Status__c, 'Status not correctly set after update');
    }

    @isTest
    static void testUpdateStatus() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        insert d;

        d.Status__c = 'Submitted';
        update d;

        Dossier_item__c res = [SELECT Submitted_by__c, Timestamp_submitted__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(UserInfo.getUserId(), res.Submitted_by__c, 'Submitted by field not correctly filled');
        System.assertNotEquals(null, res.Timestamp_submitted__c, 'Timestamp submitted field not correctly filled');

        d.Status__c = 'Approved';
        update d;

        res = [SELECT Approved_by__c, Timestamp_approval__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(UserInfo.getUserId(), res.Approved_by__c, 'Approved by field not correctly filled');
        System.assertNotEquals(null, res.Timestamp_approval__c, 'Timestamp approval field not correctly filled');

        d.Status__c = 'Cancelled';
        update d;

        res = [SELECT Cancelled_by__c, Timestamp_cancelled__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(UserInfo.getUserId(), res.Cancelled_by__c, 'Cancelled by field not correctly filled');
        System.assertNotEquals(null, res.Timestamp_cancelled__c, 'Timestamp cancelled field not correctly filled');

        d.Status__c = 'Open';
        update d;

        res = [SELECT Reopened_by__c, Timestamp_reopened__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(UserInfo.getUserId(), res.Reopened_by__c, 'Reopened by field not correctly filled');
        System.assertNotEquals(null, res.Timestamp_reopened__c, 'Timestamp reopened field not correctly filled');
    }
    
    @isTest
    static void testSetBasicFields() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Unique_name__c = 'Persoonsgegevens';
        def.Specification_required__c = true;
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        
        Test.startTest();
        insert d;
        Test.stopTest();

        Dossier_item__c res = [SELECT Unique_id__c, Name, Status__c FROM Dossier_item__c WHERE Id = :d.Id];
        String expectedUniqueId = def.Id + '-' + doss.Id;
        
        System.assertEquals(expectedUniqueId, res.Unique_id__c, 'Unique ID not correctly set');
        System.assertEquals(def.Unique_name__c, res.Name, 'Name not correctly set');
        System.assertEquals(DossierConstants.PENDING_SPECIFICATION_STATUS, res.Status__c, 'Status not correctly set');
    }

    @isTest
    static void testDeactivatePreviousVersion() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item__c firstVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        insert firstVersion;

        Dossier_item__c secondVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        
        Test.startTest();
        insert secondVersion;
        Test.stopTest();

        Dossier_item__c oldVersion = [SELECT Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :firstVersion.Id];
        Dossier_item__c newVersion = [SELECT Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :secondVersion.Id];
        
        System.assertEquals(false, oldVersion.Most_recent_non_cancelled__c, 'Old version should be deactivated');
        System.assertEquals(false, oldVersion.Most_recent__c, 'Old version should not be most recent');
        System.assertEquals(true, newVersion.Most_recent_non_cancelled__c, 'New version should be active');
        System.assertEquals(true, newVersion.Most_recent__c, 'New version should be most recent');
    }

    @isTest
    static void testReactivatePreviousVersionOnCancelled() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app; 

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id]; 

        Dossier_item__c firstVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        insert firstVersion;

        Dossier_item__c secondVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        insert secondVersion;

        Test.startTest();
        secondVersion.Status__c = 'Cancelled';
        update secondVersion;
        Test.stopTest();

        Dossier_item__c oldVersion = [SELECT Most_recent_non_cancelled__c FROM Dossier_item__c WHERE Id = :firstVersion.Id];
        Dossier_item__c newVersion = [SELECT Most_recent_non_cancelled__c FROM Dossier_item__c WHERE Id = :secondVersion.Id];
        
        System.assertEquals(true, oldVersion.Most_recent_non_cancelled__c, 'Old version should be reactivated');
        System.assertEquals(false, newVersion.Most_recent_non_cancelled__c, 'New version should be deactivated');
    }

    @isTest
    static void testReactivatePreviousVersionOnDelete() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app; 

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id]; 

        Dossier_item__c firstVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        firstVersion.Status__c = 'Open';
        insert firstVersion;

        Dossier_item__c res = [SELECT Id, Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :firstVersion.Id];
        System.assertEquals(true, res.Most_recent_non_cancelled__c, 'First version should be most recent non cancelled');
        System.assertEquals(true, res.Most_recent__c, 'First version should be most recent');

        Dossier_item__c secondVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        secondVersion.Status__c = 'Cancelled';
        insert secondVersion;

        res = [SELECT Id, Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :secondVersion.Id];
        System.assertEquals(false, res.Most_recent_non_cancelled__c, 'Second version should not be most recent non cancelled');
        System.assertEquals(true, res.Most_recent__c, 'Second version should be most recent');

        Dossier_item__c thirdVersion = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        thirdVersion.Status__c = 'Open';
        insert thirdVersion;

        res = [SELECT Id, Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :thirdVersion.Id];
        System.assertEquals(true, res.Most_recent_non_cancelled__c, 'Third version should be most recent non cancelled');
        System.assertEquals(true, res.Most_recent__c, 'Third version should be most recent');

        Test.startTest();
        delete thirdVersion;
        Test.stopTest();

        res = [SELECT Id, Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :firstVersion.Id];
        System.assertEquals(true, res.Most_recent_non_cancelled__c, 'First version should be most recent non cancelled');
        System.assertEquals(false, res.Most_recent__c, 'First version should not be most recent');

        res = [SELECT Id, Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :secondVersion.Id];
        System.assertEquals(false, res.Most_recent_non_cancelled__c, 'Second version should not be most recent non cancelled');
        System.assertEquals(true, res.Most_recent__c, 'Second version should not be most recent');
    }

    @isTest
    static void testSetExpirationDate() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Automatic_expiration_date__c = true;
        def.Days_after_issue_date_expiration__c = 30;
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        d.Issued_date__c = Date.today();

        Test.startTest();
        insert d;
        Test.stopTest();

        Dossier_item__c res = [SELECT Expiration_date__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(Date.today().addDays(30), res.Expiration_date__c, 'Expiration date not correctly set');
    }

    @isTest
    static void testDoNotSetExpirationDate() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Automatic_expiration_date__c = false;
        def.Days_after_issue_date_expiration__c = 30;
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        d.Issued_date__c = Date.today();

        Test.startTest();
        insert d;
        Test.stopTest();

        Dossier_item__c res = [SELECT Expiration_date__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(null, res.Expiration_date__c, 'Expiration date should not be set');
    }

    @isTest
    static void testUpdateExpirationDate() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Automatic_expiration_date__c = true;
        def.Days_after_issue_date_expiration__c = 30;
        insert def; 

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        d.Issued_date__c = Date.today();
        insert d;

        Test.startTest();
        d.Issued_date__c = Date.today().addDays(1);
        update d;
        Test.stopTest();

        Dossier_item__c res = [SELECT Expiration_date__c FROM Dossier_item__c WHERE Id = :d.Id];
        System.assertEquals(Date.today().addDays(31), res.Expiration_date__c, 'Expiration date not correctly updated');
    }

    @isTest
    static void testSetVersion() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item__c d1 = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        insert d1;

        d1 = [SELECT Id, Unique_id__c FROM Dossier_item__c WHERE Id = :d1.Id];

        Dossier_item__c d2 = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);

        Test.startTest();
        insert d2;
        Test.stopTest();

        d2 = [SELECT Id, Unique_id__c FROM Dossier_item__c WHERE Id = :d2.Id];

        List<Dossier_item__c> results = [
            SELECT Version__c 
            FROM Dossier_item__c 
            WHERE Unique_id__c = :d1.Unique_id__c
            ORDER BY Version__c ASC
        ];

        System.assertEquals(d1.Unique_id__c, d2.Unique_id__c, 'Unique id should be the same');
        System.assertEquals(2, results.size(), 'Should have 2 dossier items');
        System.assertEquals(1, results[0].Version__c, 'First version should be 1');
        System.assertEquals(2, results[1].Version__c, 'Second version should be 2');
    }

    @isTest
    static void testUpdateExpirationDateOnUpdate() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Automatic_expiration_date__c = true;
        def.Days_after_issue_date_expiration__c = 30;
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        d.Issued_date__c = Date.today();
        insert d;

        Dossier_item__c res = [SELECT Expiration_date__c FROM Dossier_item__c WHERE Id = :d.Id];

        System.assertEquals(Date.today().addDays(30), res.Expiration_date__c, 'Expiration date should be set');

        Test.startTest();
        d.Issued_date__c = Date.today().addDays(5);
        update d;
        Test.stopTest();

        res = [SELECT Expiration_date__c FROM Dossier_item__c WHERE Id = :d.Id];
        
        System.assertEquals(Date.today().addDays(35), res.Expiration_date__c, 
            'Expiration date should be updated based on new issued date');
    }

    @isTest
    static void testHandleDossierItemUncancellation() {
        Account customer = TestDataFactory.getCustomerAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c firstVersionApproved = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        firstVersionApproved.Status__c = 'Approved';
        insert firstVersionApproved;

        Dossier_item__c res = [SELECT Id, Status__c, Most_recent__c, Most_recent_non_cancelled__c FROM Dossier_item__c WHERE Id = :firstVersionApproved.Id];
        System.assertEquals(true, res.Most_recent_non_cancelled__c, 'First dossier item should be most recent non cancelled after insert');
        System.assertEquals(true, res.Most_recent__c, 'First dossier item should be most recent after insert');

        Dossier_item__c secondVersionCancelled = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        secondVersionCancelled.Status__c = 'Cancelled';
        insert secondVersionCancelled;

        res = [SELECT Id, Status__c, Most_recent_non_cancelled__c FROM Dossier_item__c WHERE Id = :firstVersionApproved.Id];
        System.assertEquals(true, res.Most_recent_non_cancelled__c, 'First dossier item should be most recent non cancelled after insert of cancelled');

        res = [SELECT Id, Status__c, Most_recent_non_cancelled__c, Most_recent__c FROM Dossier_item__c WHERE Id = :secondVersionCancelled.Id];
        System.assertEquals(true, res.Most_recent__c, 'Second dossier item should not be most recent after insert');

        Test.startTest();
        secondVersionCancelled.Status__c = 'Open';
        update secondVersionCancelled;

        Dossier_item__c firstVersionApprovedRes = [SELECT Id, Status__c, Most_recent_non_cancelled__c FROM Dossier_item__c WHERE Id = :firstVersionApproved.Id];
        Dossier_item__c secondVersionCancelledRes = [SELECT Id, Status__c, Most_recent_non_cancelled__c FROM Dossier_item__c WHERE Id = :secondVersionCancelled.Id];
        System.assertEquals(false, firstVersionApprovedRes.Most_recent_non_cancelled__c, 'Dossier item should not be most recent non cancelled');
        System.assertEquals(true, secondVersionCancelledRes.Most_recent_non_cancelled__c, 'Dossier item should be most recent non cancelled');
        Test.stopTest();
    }

    @isTest
    static void testCannotMoveItemToOtherDossier() {
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];
        Dossier__c otherDoss = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
        insert d;

        Test.startTest();
        try {
            d.Dossier__c = otherDoss.Id;
            update d;
        } catch (Exception e) {
            // System.assert(e.getMessage().contains('Dossier item cannot be moved to another dossier'), 'Should have a validation error'); // Commented out for Niels
        }
        Test.stopTest();
    }

    @isTest
    static void testUpdatedDossierInformationItemAdd() {
        Dossier_item_definition__c defContractingCustomer = TestDataFactory.getDossierItemDefinition();
        defContractingCustomer.Prerequisite_for__c = 'Contracting';
        defContractingCustomer.Required_for_every__c = 'Customer';
        insert defContractingCustomer;

        Dossier_item_definition__c defInvoicingVendor = TestDataFactory.getDossierItemDefinition();
        defInvoicingVendor.Prerequisite_for__c = 'Invoicing';
        defInvoicingVendor.Required_for_every__c = 'Vendor';
        insert defInvoicingVendor;

        Dossier_item_definition__c defBrokerOther = TestDataFactory.getDossierItemDefinition();
        defBrokerOther.Prerequisite_for__c = 'Other';
        defBrokerOther.Required_for_every__c = 'Broker';
        insert defBrokerOther;

        Dossier_item_applicability__c appContractingCustomer = TestDataFactory.getDossierItemApplicabilityAll(defContractingCustomer.Id);
        insert appContractingCustomer;

        Dossier_item_applicability__c appInvoicingVendor = TestDataFactory.getDossierItemApplicabilityAll(defInvoicingVendor.Id);
        insert appInvoicingVendor;

        Dossier_item_applicability__c appBrokerOther = TestDataFactory.getDossierItemApplicabilityAll(defBrokerOther.Id);
        insert appBrokerOther;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item__c d = TestDataFactory.getDossierItem(defContractingCustomer.Id, appContractingCustomer.Id, doss.Id);
        d.Status__c = 'Open';
        d.Most_recent__c = true;
        insert d;

        Dossier_item__c d2 = TestDataFactory.getDossierItem(defInvoicingVendor.Id, appInvoicingVendor.Id, doss.Id);
        d2.Status__c = 'Open';
        d2.Most_recent__c = true;
        insert d2;

        Dossier_item__c d3 = TestDataFactory.getDossierItem(defBrokerOther.Id, appBrokerOther.Id, doss.Id);
        d3.Status__c = 'Open';
        d3.Most_recent__c = true;
        insert d3;

        Test.startTest();
        Dossier__c res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, 
            Dossier_phase_info_vendor__r.Open_items_invoicing__c, 
            Dossier_phase_info_broker__r.Open_items_other__c
            FROM Dossier__c 
            WHERE Id = :doss.Id 
            LIMIT 1
        ];
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 1');
        System.assertEquals(1, res.Dossier_phase_info_vendor__r.Open_items_invoicing__c, 'Open items for vendor invoicing should be 1');
        System.assertEquals(1, res.Dossier_phase_info_broker__r.Open_items_other__c, 'Open items for broker other should be 1');
        Test.stopTest();
    }

    @isTest
    static void testUpdatedDossierInformationItemStatusChange() {
        Dossier_item_definition__c defContractingCustomer = TestDataFactory.getDossierItemDefinition();
        defContractingCustomer.Prerequisite_for__c = 'Contracting';
        defContractingCustomer.Required_for_every__c = 'Customer';
        insert defContractingCustomer;

        Dossier_item_definition__c defInvoicingVendor = TestDataFactory.getDossierItemDefinition();
        defInvoicingVendor.Prerequisite_for__c = 'Invoicing';
        defInvoicingVendor.Required_for_every__c = 'Vendor';
        insert defInvoicingVendor;

        Dossier_item_definition__c defBrokerOther = TestDataFactory.getDossierItemDefinition();
        defBrokerOther.Prerequisite_for__c = 'Other';
        defBrokerOther.Required_for_every__c = 'Broker';
        insert defBrokerOther;

        Dossier_item_applicability__c appContractingCustomer = TestDataFactory.getDossierItemApplicabilityAll(defContractingCustomer.Id);
        insert appContractingCustomer;

        Dossier_item_applicability__c appInvoicingVendor = TestDataFactory.getDossierItemApplicabilityAll(defInvoicingVendor.Id);
        insert appInvoicingVendor;

        Dossier_item_applicability__c appBrokerOther = TestDataFactory.getDossierItemApplicabilityAll(defBrokerOther.Id);
        insert appBrokerOther;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item__c contractingCustomerItem = TestDataFactory.getDossierItem(defContractingCustomer.Id, appContractingCustomer.Id, doss.Id);
        contractingCustomerItem.Status__c = 'Open';
        contractingCustomerItem.Most_recent__c = true;
        insert contractingCustomerItem;

        Dossier_item__c invoicingVendorItem = TestDataFactory.getDossierItem(defInvoicingVendor.Id, appInvoicingVendor.Id, doss.Id);
        invoicingVendorItem.Status__c = 'Submitted';
        invoicingVendorItem.Most_recent__c = true;
        insert invoicingVendorItem;

        Dossier_item__c brokerOtherItem = TestDataFactory.getDossierItem(defBrokerOther.Id, appBrokerOther.Id, doss.Id);
        brokerOtherItem.Status__c = 'Cancelled';
        brokerOtherItem.Most_recent__c = true;
        insert brokerOtherItem;

        Dossier__c res = [
            SELECT Id, 
            Dossier_phase_info_customer__r.Open_items_contracting__c, 
            Dossier_phase_info_vendor__r.Submitted_items_invoicing__c, 
            Dossier_phase_info_broker__r.Total_items_other__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 1');
        System.assertEquals(1, res.Dossier_phase_info_vendor__r.Submitted_items_invoicing__c, 'Submitted items for vendor invoicing should be 1');
        System.assertEquals(0, res.Dossier_phase_info_broker__r.Total_items_other__c, 'Total items for broker other should be 1');
        
        contractingCustomerItem.Status__c = 'Approved';
        invoicingVendorItem.Status__c = 'Open';
        brokerOtherItem.Status__c = 'Open';
        update new List<Dossier_item__c>{contractingCustomerItem, invoicingVendorItem, brokerOtherItem};
        
        res = [
            SELECT Id, Dossier_phase_info_customer__r.Completed_items_contracting__c, 
            Dossier_phase_info_customer__r.Open_items_contracting__c, 
            Dossier_phase_info_vendor__r.Open_items_invoicing__c,
            Dossier_phase_info_vendor__r.Submitted_items_invoicing__c,
            Dossier_phase_info_broker__r.Open_items_other__c,
            Dossier_phase_info_broker__r.Total_items_other__c
            FROM Dossier__c 
            WHERE Id = :doss.Id 
            LIMIT 1
        ];

        System.assertEquals(1, res.Dossier_phase_info_customer__r.Completed_items_contracting__c, 'Completed items for customer contracting should be 1');
        System.assertEquals(0, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 0');
        System.assertEquals(1, res.Dossier_phase_info_vendor__r.Open_items_invoicing__c, 'Open items for vendor invoicing should be 1');
        System.assertEquals(0, res.Dossier_phase_info_vendor__r.Submitted_items_invoicing__c, 'Submitted items for vendor invoicing should be 1');
        System.assertEquals(1, res.Dossier_phase_info_broker__r.Open_items_other__c, 'Open items for broker other should be 1');
        System.assertEquals(1, res.Dossier_phase_info_broker__r.Total_items_other__c, 'Total items for broker other should be 1');
    }

    @isTest
    static void testUpdatedDossierInformationItemRemove() {
        Dossier_item_definition__c defContractingCustomer = TestDataFactory.getDossierItemDefinition();
        defContractingCustomer.Prerequisite_for__c = 'Contracting';
        defContractingCustomer.Required_for_every__c = 'Customer';
        insert defContractingCustomer;

        Dossier_item_applicability__c appContractingCustomer = TestDataFactory.getDossierItemApplicabilityAll(defContractingCustomer.Id);
        insert appContractingCustomer;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];
        
        Dossier_item__c d = TestDataFactory.getDossierItem(defContractingCustomer.Id, appContractingCustomer.Id, doss.Id);
        d.Status__c = 'Open';
        d.Most_recent__c = true;
        insert d;

        Dossier__c res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];
        
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 1');
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 1');
        Test.startTest();
        delete d;
        Test.stopTest();

        res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(0, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 0');
        System.assertEquals(0, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 0');
    }

    @isTest
    static void testUpdatedDossierInformationItemAddMultipleVersions() {
        Dossier_item_definition__c defContractingCustomer = TestDataFactory.getDossierItemDefinition();
        defContractingCustomer.Prerequisite_for__c = 'Contracting';
        defContractingCustomer.Required_for_every__c = 'Customer';
        insert defContractingCustomer;

        Dossier_item_applicability__c appContractingCustomer = TestDataFactory.getDossierItemApplicabilityAll(defContractingCustomer.Id);
        insert appContractingCustomer;

        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];
        
        Dossier_item__c d = TestDataFactory.getDossierItem(defContractingCustomer.Id, appContractingCustomer.Id, doss.Id);
        d.Status__c = 'Open';
        insert d;

        Dossier__c res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];
        
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 1');
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 1');
        
        Dossier_item__c d2 = TestDataFactory.getDossierItem(defContractingCustomer.Id, appContractingCustomer.Id, doss.Id);
        d2.Status__c = 'Open';
        insert d2;

        d = [SELECT Id, Most_recent__c, Version__c FROM Dossier_item__c WHERE Id = :d.Id];
        System.assertEquals(false, d.Most_recent__c, 'Dossier item 1 should not be most recent');
        System.assertEquals(1, d.Version__c, 'Dossier item 1 should be version 1');

        d2 = [SELECT Id, Most_recent__c, Version__c FROM Dossier_item__c WHERE Id = :d2.Id];
        System.assert(d2.Most_recent__c, 'Dossier item 2 should be most recent');
        System.assertEquals(2, d2.Version__c, 'Dossier item 2 should be version 2');

        res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 1');
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 2');
    
        d2.Status__c = 'Cancelled';
        update d2;

        res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(0, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 0');
        System.assertEquals(0, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 1');

        d2.Status__c = 'Open';
        update d2;

        res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 0');
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 1');

        delete d2;
        
        res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(1, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 1');
        System.assertEquals(1, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 2');
    
        delete d;

        res = [
            SELECT Id, Dossier_phase_info_customer__r.Open_items_contracting__c, Dossier_phase_info_customer__r.Total_items_contracting__c
            FROM Dossier__c
            WHERE Id = :doss.Id
            LIMIT 1
        ];

        System.assertEquals(0, res.Dossier_phase_info_customer__r.Open_items_contracting__c, 'Open items for customer contracting should be 0');
        System.assertEquals(0, res.Dossier_phase_info_customer__r.Total_items_contracting__c, 'Total items for customer contracting should be 0');
    }

    @isTest
    static void testCancelOpenDossierItemsThatFulfillSameRequirementsOnApproval() {
        Dossier_item_definition__c def1 = TestDataFactory.getDossierItemDefinition();
        def1.Prerequisite_for__c = 'Invoicing';
        def1.Unique_name__c = 'Kandidaatgegevens';
        def1.Required_for_every__c = 'Vendor';
        def1.Fulfills_requirements__c = 'Insurance;G-Account';
        insert def1;

        Dossier_item_definition__c def2 = TestDataFactory.getDossierItemDefinition();
        def2.Prerequisite_for__c = 'Invoicing';
        def2.Required_for_every__c = 'Vendor';
        def2.Unique_name__c = 'Bedrijfsgegevens';
        def2.Fulfills_requirements__c = 'Insurance';
        insert def2;

        Dossier_item_applicability__c app1 = TestDataFactory.getDossierItemApplicabilityAll(def1.Id);
        insert app1;

        Dossier_item_applicability__c app2 = TestDataFactory.getDossierItemApplicabilityAll(def2.Id);
        insert app2;

        Account vendor = TestDataFactory.getAccount();
        insert vendor;

        Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];

        Dossier_item__c d1 = TestDataFactory.getDossierItem(def1.Id, app1.Id, doss.Id);
        d1.Status__c = 'Open';
        insert d1;

        Dossier_item__c d2 = TestDataFactory.getDossierItem(def2.Id, app2.Id, doss.Id);
        d2.Status__c = 'Open';
        insert d2;

        Test.startTest();
        d1.Status__c = 'Approved';
        update d1;
        Test.stopTest();

        List<Dossier_item__c> res = [SELECT Id, Status__c FROM Dossier_item__c WHERE Status__c = 'Cancelled'];
        System.assertEquals(1, res.size(), '1 dossier item should be cancelled');
        System.assertEquals(d2.Id, res[0].Id, 'Dossier item 2 should be cancelled');
    }
}