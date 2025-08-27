/**
 * This class contains unit tests for validating the behavior of DossierItemSelectorImpl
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
private class DossierItemSelectorImplTest {

    @TestSetup
    static void setup() {
        // Create test data that will be used across multiple test methods
        Account vendor = TestDataFactory.getVendorAccount();

        Contact vendorContact = [SELECT Id FROM Contact WHERE AccountId = :vendor.Id LIMIT 1];
        User vendorUser = TestDataFactory.getPortalPlusUser(vendorContact.Id);
        insert vendorUser;
    }

    @isTest
    static void testGetDossierItemsByDossierId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsByDossierId(new Set<Id>{dossier.Id});

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
        System.assertEquals('Open', result[0].Status__c, 'Should return correct status');
        System.assertEquals(true, result[0].Most_recent__c, 'Should return correct most recent flag');
    }

    @isTest
    static void testUpdateDossierItems() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Update the dossier item
        dossierItem.Status__c = 'Submitted';
        dossierItem.Submitted_by__c = UserInfo.getUserId();

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        selector.updateDossierItems(new List<Dossier_item__c>{dossierItem});

        // Verify the update
        Dossier_item__c updatedItem = [SELECT Id, Status__c, Submitted_by__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Submitted', updatedItem.Status__c, 'Status should be updated');
        System.assertEquals(UserInfo.getUserId(), updatedItem.Submitted_by__c, 'Submitted by should be updated');
    }

    @isTest
    static void testDeleteDossierItems() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        selector.deleteDossierItems(new List<Dossier_item__c>{dossierItem});

        // Verify the deletion
        List<Dossier_item__c> remainingItems = [SELECT Id FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals(0, remainingItems.size(), 'Dossier item should be deleted');
    }

    @isTest
    static void testInsertDossierItems() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        selector.insertDossierItems(new List<Dossier_item__c>{dossierItem});

        // Verify the insertion
        System.assertNotEquals(null, dossierItem.Id, 'Dossier item should have an Id after insertion');
        Dossier_item__c insertedItem = [SELECT Id, Status__c, Dossier__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Open', insertedItem.Status__c, 'Status should be set correctly');
        System.assertEquals(dossier.Id, insertedItem.Dossier__c, 'Dossier should be set correctly');
    }

    @isTest
    static void testInsertDossierItemApplicability() {
        // Create test data
        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        selector.insertDossierItemApplicability(new List<Dossier_item_applicability__c>{app});

        // Verify the insertion
        System.assertNotEquals(null, app.Id, 'Applicability should have an Id after insertion');
        Dossier_item_applicability__c insertedApp = [SELECT Id, Applies_to__c, Is_active__c FROM Dossier_item_applicability__c WHERE Id = :app.Id];
        System.assertEquals('All', insertedApp.Applies_to__c, 'Applies to should be set correctly');
        System.assertEquals(true, insertedApp.Is_active__c, 'Is active should be set correctly');
    }

    @isTest
    static void testGetDefinitionName() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Unique_name__c = 'Kandidaatgegevens';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        String definitionName = selector.getDefinitionName(dossierItem.Id);

        // Assertions
        System.assertEquals('Kandidaatgegevens', definitionName, 'Should return correct definition name');
    }

    @isTest
    static void testGetDossierItemsByIds() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsByIds(new Set<Id>{dossierItem.Id});

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
        System.assertEquals('Open', result[0].Status__c, 'Should return correct status');
        System.assertEquals(true, result[0].Most_recent__c, 'Should return correct most recent flag');
    }

    @isTest
    static void testGetMaxVersionByUniqueId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        // Create multiple versions of the same dossier item
        Dossier_item__c dossierItem1 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem1;

        Dossier_item__c dossierItem2 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem2;

        String uniqueId = [SELECT Unique_id__c FROM Dossier_item__c WHERE Id = :dossierItem1.Id].Unique_id__c;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        Map<String, Decimal> result = selector.getMaxVersionByUniqueId(new Set<String>{uniqueId});

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one entry');
        System.assertEquals(2, result.get(uniqueId), 'Should return the maximum version');
    }

    @isTest
    static void testGetHighestVersionNonCancelled() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        // Create multiple versions with different statuses
        Dossier_item__c dossierItem1 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem1.Status__c = 'Approved';
        insert dossierItem1;

        Dossier_item__c dossierItem2 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem2.Status__c = 'Cancelled';
        insert dossierItem2;

        Dossier_item__c dossierItem3 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem3.Status__c = 'Open';
        insert dossierItem3;

        String uniqueId = [SELECT Unique_id__c FROM Dossier_item__c WHERE Id = :dossierItem1.Id].Unique_id__c;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        Map<String, Dossier_item__c> result = selector.getHighestVersionNonCancelled(
            new Set<String>{uniqueId}, 
            new Set<Id>{}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one entry');
        System.assertEquals(dossierItem3.Id, result.get(uniqueId).Id, 'Should return the highest non-cancelled version');
    }

    @isTest
    static void testGetHighestVersion() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        // Create multiple versions
        Dossier_item__c dossierItem1 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem1;

        String uniqueId = [SELECT Unique_id__c FROM Dossier_item__c WHERE Id = :dossierItem1.Id].Unique_id__c;

        Dossier_item__c dossierItem2 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem2;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        Map<String, Dossier_item__c> result = selector.getHighestVersion(
            new Set<String>{uniqueId}, 
            new Set<Id>{}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one entry');
        System.assertEquals(dossierItem2.Id, result.get(uniqueId).Id, 'Should return the highest version');
    }

    @isTest
    static void testGetAllOldVersionsByUniqueId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        // Create multiple versions
        Dossier_item__c dossierItem1 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem1;

        Dossier_item__c dossierItem2 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem2;

        String uniqueId = [SELECT Unique_id__c FROM Dossier_item__c WHERE Id = :dossierItem1.Id].Unique_id__c;
        System.debug('uniqueId: ' + uniqueId);

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        Map<String, List<Dossier_item__c>> result = selector.getAllOldVersionsByUniqueId(
            new Set<String>{uniqueId}, 
            new Set<Id>{}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one entry');
        System.assertEquals(2, result.get(uniqueId).size(), 'Should return all versions');
    }

    @isTest
    static void testGetDossierItemsByUniqueId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        // Create multiple versions
        Dossier_item__c dossierItem1 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem1;

        Dossier_item__c dossierItem2 = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem2;

        String uniqueId = [SELECT Unique_id__c FROM Dossier_item__c WHERE Id = :dossierItem1.Id].Unique_id__c;
        System.debug('uniqueId: ' + uniqueId);
        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        Map<String, List<Dossier_item__c>> result = selector.getDossierItemsByUniqueId(
            new Set<String>{uniqueId}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one entry');
        System.assertEquals(2, result.get(uniqueId).size(), 'Should return all versions');
    }

    @isTest
    static void testGetCurrentDossierItemsThatDoNotWarrantCreation() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Status__c = 'Open';
        dossierItem.Most_recent__c = true;
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getCurrentDossierItemsThatDoNotWarrantCreation(
            new Set<Id>{dossier.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetDossierItemsForNewPlacement() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];
        dossier.Active_or_future_placements_customer__c = 1;
        update dossier;

        Dossier__c res = [SELECT Id, Has_active_or_future_placements_customer__c FROM Dossier__c WHERE Id = :dossier.Id];
        System.debug('res: ' + res);

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Type__c = 'Dossier';
        def.Expires__c = true;
        def.Renew_on__c = 'New placement';
        def.Required_for_every__c = 'Customer';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Expiration_date__c = Date.today().addDays(-5);
        dossierItem.Status__c = 'Approved';
        insert dossierItem;

        String renewalStatus = [SELECT Renewal_status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id].Renewal_status__c;
        System.assertEquals('Renew on new placement', renewalStatus, 'Should return the correct renewal status');

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsForNewPlacement(
            new Set<Id>{customer.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item for new placement');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetDossierItemsForExpiration() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];
        dossier.Active_or_future_placements_customer__c = 1;
        update dossier;

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Expires__c = true;
        def.Renew_on__c = 'Expiration';
        def.Required_for_every__c = 'Customer';
        def.Type__c = 'Dossier';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Expiration_date__c = Date.today().addDays(-5);
        dossierItem.Status__c = 'Approved';
        insert dossierItem;

        String renewalStatus = [SELECT Renewal_status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id].Renewal_status__c;
        System.assertEquals('Renew', renewalStatus, 'Should return the correct renewal status');

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsForExpiration();

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item for expiration');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetDossierItemsForContractRenewal() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];
        dossier.Active_or_future_placements_customer__c = 1;
        update dossier;

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Expires__c = true;
        def.Renew_on__c = 'Placement extension';
        def.Required_for_every__c = 'Customer';
        def.Type__c = 'Dossier';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Status__c = 'Approved';
        insert dossierItem;

        String renewalStatus = [SELECT Renewal_status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id].Renewal_status__c;
        System.assertEquals('Renew on placement extension', renewalStatus, 'Should return the correct renewal status');

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsForContractRenewal(
            new Set<Id>{customer.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item for contract renewal');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetMostRecentDossierItemsByEntityIds() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Most_recent__c = true;
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getMostRecentDossierItemsByEntityIds(
            new Set<Id>{customer.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one most recent dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetOpenDossierItemsThatFulfillSameRequirements() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Fulfills_requirements__c = 'Insurance;G-account';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Status__c = 'Open';
        dossierItem.Most_recent__c = true;
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        Map<Id, Set<String>> requirementsByDossierId = new Map<Id, Set<String>>{
            dossier.Id => new Set<String>{'Insurance', 'G-account'}
        };
        List<Dossier_item__c> result = selector.getOpenDossierItemsThatFulfillSameRequirements(requirementsByDossierId);

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item that fulfills requirements');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testFilterByFulfillsRequirements() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Fulfills_requirements__c = 'Insurance;G-account';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.filterByFulfillsRequirements(
            new Set<Id>{dossierItem.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item that fulfills requirements');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetActiveDossierItemReminderExceptions() {
        // Create test data
        Dossier_item_reminder_exception__c exception1 = new Dossier_item_reminder_exception__c(
            End_date__c = Date.today().addDays(30)
        );
        insert exception1;

        Dossier_item_reminder_exception__c exception2 = new Dossier_item_reminder_exception__c(
            End_date__c = Date.today().addDays(-1)
        );
        insert exception2;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item_reminder_exception__c> result = selector.getActiveDossierItemReminderExceptions();

        // Assertions
        System.assertEquals(1, result.size(), 'Should return only active exceptions');
        System.assertEquals(exception1.Id, result[0].Id, 'Should return the active exception');
    }

    @isTest
    static void testGetDossierItemsForReminders() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        customer.Active_in_portal__c = true;
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Status__c = 'Open';
        dossierItem.Assigned_to_account__c = customer.Id;
        insert dossierItem;

        dossierItem.Timestamp_requested__c = DateTime.now().addDays(-10);
        update dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsForReminders(5);

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item for reminders');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetAccessibleMostRecentNonCancelledDossierItems() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Status__c = 'Open';
        dossierItem.Most_recent__c = true;
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getAccessibleMostRecentNonCancelledDossierItems();

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one accessible dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetDossierItemDefinitionsByIds() {
        // Create test data
        Dossier_item_definition__c def1 = TestDataFactory.getDossierItemDefinition();
        def1.Name = 'Definition 1';
        insert def1;

        Dossier_item_definition__c def2 = TestDataFactory.getDossierItemDefinition();
        def2.Name = 'Definition 2';
        insert def2;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item_definition__c> result = selector.getDossierItemDefinitionsByIds(
            new Set<Id>{def1.Id, def2.Id}
        );

        // Assertions
        System.assertEquals(2, result.size(), 'Should return two definitions');
    }

    @isTest
    static void testGetDossierItemsByAssignedToAccountId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Assigned_to_account__c = customer.Id;
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsByAssignedToAccountId(
            new Set<Id>{customer.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetDossierItemsByAgreementId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :customer.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Agreement__c agreement = new Agreement__c();
        insert agreement;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        dossierItem.Agreement__c = agreement.Id;
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getDossierItemsByAgreementId(
            new Set<Id>{agreement.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one dossier item');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }

    @isTest
    static void testGetPurchaseAndSalesAgreementsByPlacementId() {
        // Create test data
        Account customer = TestDataFactory.getAccount();
        insert customer;

        Placement__c placement = TestDataFactory.getNPlacement();
        insert placement;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];

        Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
        def.Unique_name__c = 'Inkoopcontract';
        insert def;

        Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
        insert app;

        Dossier_item__c dossierItem = TestDataFactory.getDossierItem(def.Id, app.Id, dossier.Id);
        insert dossierItem;

        // Test the method
        DossierItemSelectorImpl selector = new DossierItemSelectorImpl();
        List<Dossier_item__c> result = selector.getPurchaseAndSalesAgreementsByPlacementId(
            new Set<Id>{placement.Id}
        );

        // Assertions
        System.assertEquals(1, result.size(), 'Should return one purchase/sales agreement');
        System.assertEquals(dossierItem.Id, result[0].Id, 'Should return the correct dossier item');
    }
}