/**
 * Test class for DossierItemRenewalService
 * 
 * This class contains unit tests for validating the behavior of the DossierItemRenewalService class
 * which handles renewal of dossier items based on different conditions like new placement, 
 * contract renewal, or expiration.
 */
@isTest
private class DossierItemRenewalServiceTest {
    
    /**
     * Tests for renewal status calculation based on different scenarios
     */
    
    @isTest
    static void testRenewalStatusWrongType() {
        Dossier_item_definition__c wrongTypeDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_PLACEMENT_EXTENSION,
            Type__c = 'Dossier'
        );

        insert wrongTypeDefinition;

        Dossier_item_applicability__c wrongTypeApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = wrongTypeDefinition.Id,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        insert wrongTypeApplicability;

        // Make sure we have an active vendor
        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];

        Dossier_item__c wrongTypeDossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = wrongTypeDefinition.Id,
            Dossier_item_applicability__c = wrongTypeApplicability.Id,
            Status__c = 'Approved'
        );

        insert wrongTypeDossierItem;

        Dossier_item__c res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :wrongTypeDossierItem.Id];
        System.assertEquals('Renew on placement extension', res.Renewal_status__c, 'The dossier item should be renewed because it is a contract renewal');

        wrongTypeDefinition.Type__c = 'Archive';
        update wrongTypeDefinition;

        System.formula.recalculateFormulas(new List<Dossier_item__c>{wrongTypeDossierItem});

        res = [SELECT Id, Renewal_status__c, Dossier_item_definition__r.Type__c FROM Dossier_item__c WHERE Id = :wrongTypeDossierItem.Id];
        System.assertEquals('Archive', res.Dossier_item_definition__r.Type__c, 'The dossier item definition should be an archive');
        System.assertEquals('Archive item', res.Renewal_status__c, 'The dossier item should not be renewed because it is an archive');
    }
    
    @isTest
    static void testNewPlacementRenewalStatusses() {
        Dossier_item_definition__c renewOnNewPlacementDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_NEW_PLACEMENT,
            Type__c = 'Dossier'
        );

        insert renewOnNewPlacementDefinition;

        Dossier_item_definition__c renewOnNewPlacementIfExpiredDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_NEW_PLACEMENT_IF_EXPIRED,
            Days_before_expiration_renewal__c = 7,
            Type__c = 'Dossier'
        );

        insert renewOnNewPlacementIfExpiredDefinition;

        Dossier_item_applicability__c renewOnNewPlacementApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = renewOnNewPlacementDefinition.Id,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        insert renewOnNewPlacementApplicability;

        Dossier_item_applicability__c renewOnNewPlacementIfExpiredApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = renewOnNewPlacementIfExpiredDefinition.Id,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        insert renewOnNewPlacementIfExpiredApplicability;
        
        // Make sure we have an active vendor
        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];
        
        System.assert(vendorDossier.Has_active_or_future_placements_vendor__c);

        Dossier_item__c nonApprovedDossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = renewOnNewPlacementDefinition.Id,
            Dossier_item_applicability__c = renewOnNewPlacementApplicability.Id,
            End_date__c = Date.today().addDays(-1),
            Status__c = 'Open'
        );

        Dossier_item__c nonExpiredDossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = renewOnNewPlacementIfExpiredDefinition.Id,
            Dossier_item_applicability__c = renewOnNewPlacementIfExpiredApplicability.Id,
            End_date__c = Date.today().addDays(8),
            Status__c = 'Approved'
        );

        insert nonApprovedDossierItem;
        insert nonExpiredDossierItem;
        
        // Test 1: Non-approved item should not be renewed
        Dossier_item__c res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonApprovedDossierItem.Id];
        System.assertEquals('Not approved yet', res.Renewal_status__c, 'The dossier item should not be renewed because it is not approved yet');

        // Test 2: Once approved, it should be renewed on new placement
        nonApprovedDossierItem.Status__c = 'Approved';
        update nonApprovedDossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonApprovedDossierItem.Id];
        System.assertEquals('Renew on new placement', res.Renewal_status__c, 'The dossier item should be renewed because it is approved');

        // Test 3: Non-expired item should not be renewed
        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonExpiredDossierItem.Id];
        System.assertEquals('Don\'t renew', res.Renewal_status__c, 'The dossier item should not be renewed because it is not expired');

        // Test 4: Expired item should be renewed on new placement
        nonExpiredDossierItem.End_date__c = Date.today().addDays(-8);
        update nonExpiredDossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonExpiredDossierItem.Id];
        System.assertEquals('Renew on new placement', res.Renewal_status__c, 'The dossier item should be renewed because it is expired');

        // Test 5: Not most recent version should not be renewed
        Dossier_item__c clonedDossierItem = nonExpiredDossierItem.clone(false, true, false, false);
        clonedDossierItem.Status__c = 'Open';

        insert clonedDossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonExpiredDossierItem.Id];
        System.assertEquals('Not most recent', res.Renewal_status__c, 'The dossier item should not be renewed because it is not the most recent version');
    }

    @isTest
    static void testContractRenewalRenewalStatusses() {
        Dossier_item_definition__c renewOnNewPlacementDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_PLACEMENT_EXTENSION,
            Type__c = 'Dossier'
        );

        insert renewOnNewPlacementDefinition;

        Dossier_item_definition__c renewOnNewPlacementIfExpiredDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_PLACEMENT_EXTENSION_IF_EXPIRED,
            Days_before_expiration_renewal__c = 7,
            Type__c = 'Dossier'
        );

        insert renewOnNewPlacementIfExpiredDefinition;

        Dossier_item_applicability__c renewOnNewPlacementApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = renewOnNewPlacementDefinition.Id,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        insert renewOnNewPlacementApplicability;

        Dossier_item_applicability__c renewOnNewPlacementIfExpiredApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = renewOnNewPlacementIfExpiredDefinition.Id,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        insert renewOnNewPlacementIfExpiredApplicability;
        
        // Make sure we have an active vendor
        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        System.debug([SELECT Status__c, Is_active_or_future__c FROM Placement__c WHERE Id = :placement.Id]);

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];
        
        System.assert(vendorDossier.Has_active_or_future_placements_vendor__c, 'The vendor dossier should have active or future placements');

        Dossier_item__c nonApprovedDossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = renewOnNewPlacementDefinition.Id,
            Dossier_item_applicability__c = renewOnNewPlacementApplicability.Id,
            End_date__c = Date.today().addDays(-1),
            Status__c = 'Open'
        );

        Dossier_item__c nonExpiredDossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = renewOnNewPlacementIfExpiredDefinition.Id,
            Dossier_item_applicability__c = renewOnNewPlacementIfExpiredApplicability.Id,
            End_date__c = Date.today().addDays(8),
            Status__c = 'Approved'
        );

        insert nonApprovedDossierItem;
        insert nonExpiredDossierItem;
        
        // Test 1: Non-approved item should not be renewed
        Dossier_item__c res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonApprovedDossierItem.Id];
        System.assertEquals('Not approved yet', res.Renewal_status__c, 'The dossier item should not be renewed because it is not approved yet');

        // Test 2: Once approved, it should be renewed on contract renewal
        nonApprovedDossierItem.Status__c = 'Approved';
        update nonApprovedDossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonApprovedDossierItem.Id];
        System.assertEquals('Renew on placement extension', res.Renewal_status__c, 'The dossier item should be renewed because it is approved');

        // Test 3: Non-expired item should not be renewed
        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonExpiredDossierItem.Id];
        System.assertEquals('Don\'t renew', res.Renewal_status__c, 'The dossier item should not be renewed because it is not expired');

        // Test 4: Expired item should be renewed on contract renewal
        nonExpiredDossierItem.End_date__c = Date.today().addDays(-8);
        update nonExpiredDossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonExpiredDossierItem.Id];
        System.assertEquals('Renew on placement extension', res.Renewal_status__c, 'The dossier item should be renewed because it is expired');

        // Test 5: Not most recent version should not be renewed
        Dossier_item__c clonedDossierItem = nonExpiredDossierItem.clone(false, true, false, false);
        clonedDossierItem.Status__c = 'Open';

        insert clonedDossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :nonExpiredDossierItem.Id];
        System.assertEquals('Not most recent', res.Renewal_status__c, 'The dossier item should not be renewed because it is not the most recent version');
    }

    @isTest
    static void testRenewOnExpirationRenewalStatusses() {
        Dossier_item_definition__c renewOnExpirationDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Type__c = 'Dossier',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_EXPIRATION
        );

        insert renewOnExpirationDefinition;

        Dossier_item_applicability__c renewOnExpirationApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = renewOnExpirationDefinition.Id,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        insert renewOnExpirationApplicability;

        // Make sure we have an active vendor
        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];
        
        System.assert(vendorDossier.Has_active_or_future_placements_vendor__c);
        
        Dossier_item__c dossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = renewOnExpirationDefinition.Id,
            Dossier_item_applicability__c = renewOnExpirationApplicability.Id,
            End_date__c = Date.today().addDays(-1),
            Status__c = 'Approved'
        );

        insert dossierItem;

        // Test 1: Expired item should be renewed
        Dossier_item__c res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Renew', res.Renewal_status__c, 'The dossier item should be renewed because it is expired');

        // Test 2: Non-expired item should not be renewed
        dossierItem.End_date__c = Date.today().addDays(8);
        update dossierItem;

        res = [SELECT Id, Renewal_status__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Don\'t renew', res.Renewal_status__c, 'The dossier item should not be renewed because it is not expired');
    }

    /**
     * Tests for renewal service action methods
     */
    
    @isTest
    static void testRenewOnNewPlacement() {
        // Setup test data
        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_NEW_PLACEMENT,
            Type__c = 'Dossier'
        );

        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Applies_to__c = 'Vendor type',
            Vendor_type__c = 'Independent contractor'
        );

        insert dossierItemApplicability;

        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];

        Dossier_item__c dossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Dossier_item_applicability__c = dossierItemApplicability.Id,
            End_date__c = Date.today().addDays(-1),
            Status__c = 'Approved'
        );

        insert dossierItem;

        // Verify setup data is correct
        Dossier_item__c res = [SELECT Renewal_status__c, Related_to_active_entity__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Renew on new placement', res.Renewal_status__c, 'The dossier item should have renewal status set to renew on new placement');
        
        // Create a new placement that should trigger renewal
        Placement__c newPlacement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.cancelledStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert newPlacement;
        
        // Call the service method
        DossierItemRenewalService dossierItemRenewalService = DossierItemServiceManager.getInstance().getDossierItemRenewalService();

        Test.startTest();
        dossierItemRenewalService.renewDossierItemsNewPlacements(new List<Placement__c>{newPlacement});
        Test.stopTest();

        // Verify a new version was created
        List<Dossier_item__c> dossierItems = [SELECT Id, Version__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id
        ORDER BY Version__c DESC];
        System.assertEquals(2, dossierItems.size(), 'A new dossier item should be created');
        System.assertEquals(2, dossierItems.get(0).Version__c, 'The new dossier item should have version 2');
        System.assertEquals(1, dossierItems.get(1).Version__c, 'The original dossier item should have version 1');
    }

    @isTest
    static void testRenewOnContractRenewal() {
        // Setup test data
        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_PLACEMENT_EXTENSION,
            Type__c = 'Dossier'
        );

        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Applies_to__c = 'Vendor type',
            Vendor_type__c = 'Independent contractor'
        );

        insert dossierItemApplicability;

        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];

        Dossier_item__c dossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Dossier_item_applicability__c = dossierItemApplicability.Id,
            End_date__c = Date.today().addDays(-1),
            Status__c = 'Approved'
        );

        insert dossierItem;

        // Verify setup data is correct
        Dossier_item__c res = [SELECT Renewal_status__c, Related_to_active_entity__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Renew on placement extension', res.Renewal_status__c, 'The dossier item should have renewal status set to renew on contract renewal');
        
        // Create a new placement 
        Placement__c newPlacement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.cancelledStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert newPlacement;
        
        // Call the service method with the active placement to trigger contract renewal
        DossierItemRenewalService dossierItemRenewalService = DossierItemServiceManager.getInstance().getDossierItemRenewalService();

        Test.startTest();
        dossierItemRenewalService.renewDossierItemsOnPlacementExtension(new List<Placement__c>{placement});
        Test.stopTest();

        // Verify a new version was created
        List<Dossier_item__c> dossierItems = [SELECT Id, Version__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id
        ORDER BY Version__c DESC];
        System.assertEquals(2, dossierItems.size(), 'A new dossier item should be created');
        System.assertEquals(2, dossierItems.get(0).Version__c, 'The new dossier item should have version 2');
        System.assertEquals(1, dossierItems.get(1).Version__c, 'The original dossier item should have version 1');
    }

    @isTest
    static void testRenewOnExpiration() {
        // Setup test data
        Dossier_item_definition__c dossierItemDefinition = new Dossier_item_definition__c(
            Required_for_every__c = 'Vendor',
            Unique_name__c = 'Kvk-uittreksel',
            Expires__c = true,
            Renew_on__c = DossierDomain.RENEW_ON_EXPIRATION,
            Days_before_expiration_renewal__c = 10,
            Type__c = 'Dossier'
        );

        insert dossierItemDefinition;

        Dossier_item_applicability__c dossierItemApplicability = new Dossier_item_applicability__c(
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Applies_to__c = 'Vendor type',
            Vendor_type__c = 'Independent contractor'
        );

        insert dossierItemApplicability;

        Account vendor = new Account(
            Name = 'Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        insert vendor;

        Placement__c placement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert placement;

        Dossier__c vendorDossier = [SELECT Id, Has_active_or_future_placements_vendor__c, Active_or_future_placements_vendor__c FROM Dossier__c WHERE Related_entity_id__c = :vendor.Id];

        Dossier_item__c dossierItem = new Dossier_item__c(
            Dossier__c = vendorDossier.Id,
            Dossier_item_definition__c = dossierItemDefinition.Id,
            Dossier_item_applicability__c = dossierItemApplicability.Id,
            End_date__c = Date.today().addDays(-1),
            Status__c = 'Approved'
        );

        insert dossierItem;

        // Verify setup data is correct
        Dossier_item__c res = [SELECT Renewal_status__c, Related_to_active_entity__c FROM Dossier_item__c WHERE Id = :dossierItem.Id];
        System.assertEquals('Renew', res.Renewal_status__c, 'The dossier item should have renewal status set to renew');
        
        // Create a new placement that should not directly cause renewal
        Placement__c newPlacement = new Placement__c(
            Vendor__c = vendor.Id,
            Status__c = PlacementConstants.cancelledStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        insert newPlacement;
        
        // Call the service method
        DossierItemRenewalService dossierItemRenewalService = DossierItemServiceManager.getInstance().getDossierItemRenewalService();

        Test.startTest();
        dossierItemRenewalService.renewDossierItemsExpiration();
        Test.stopTest();

        // Verify a new version was created
        List<Dossier_item__c> dossierItems = [SELECT Id, Version__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id
        ORDER BY Version__c DESC];
        System.assertEquals(2, dossierItems.size(), 'A new dossier item should be created');
        System.assertEquals(2, dossierItems.get(0).Version__c, 'The new dossier item should have version 2');
        System.assertEquals(1, dossierItems.get(1).Version__c, 'The original dossier item should have version 1');
    }
    
    /**
     * Tests for helper methods
     */
    
    @isTest
    static void testGetEntityIdsByFieldNameOnPlacementFromPlacements() {
        // Setup test data
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
            Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
            Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Margin_only_vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
            Margin_only_vendor_second__c = fflib_IDGenerator.generate(Account.SObjectType),
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        Placement__c placement2 = new Placement__c(
            Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        List<Placement__c> placements = new List<Placement__c>{placement, placement2};
        
        // Call the method to test
        DossierItemRenewalService dossierItemRenewalService = new DossierItemRenewalService();
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = dossierItemRenewalService.getEntityIdsByFieldNameOnPlacement(placements);

        // Verify results
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Vendor__c').size(), 'Should have 1 Vendor ID');
        System.assertEquals(2, entityIdsByFieldNameOnPlacement.get('Customer__c').size(), 'Should have 2 Customer IDs');
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Broker__c').size(), 'Should have 1 Broker ID');
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Professional__c').size(), 'Should have 1 Professional ID');
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Margin_only_vendor__c').size(), 'Should have 1 Margin only vendor ID');
        System.assertEquals(1, entityIdsByFieldNameOnPlacement.get('Margin_only_vendor_second__c').size(), 'Should have 1 Margin only vendor second ID');

        System.assertEquals(placement.Vendor__c, entityIdsByFieldNameOnPlacement.get('Vendor__c').iterator().next(), 'Should match the Vendor ID');
        System.assert(entityIdsByFieldNameOnPlacement.get('Customer__c').contains(placement.Customer__c), 'Should contain the first Customer ID');
        System.assert(entityIdsByFieldNameOnPlacement.get('Customer__c').contains(placement2.Customer__c), 'Should contain the second Customer ID');
        System.assertEquals(placement.Broker__c, entityIdsByFieldNameOnPlacement.get('Broker__c').iterator().next(), 'Should match the Broker ID');
        System.assertEquals(placement.Professional__c, entityIdsByFieldNameOnPlacement.get('Professional__c').iterator().next(), 'Should match the Professional ID');
        System.assertEquals(placement.Margin_only_vendor__c, entityIdsByFieldNameOnPlacement.get('Margin_only_vendor__c').iterator().next(), 'Should match the Margin only vendor ID');
        System.assertEquals(placement.Margin_only_vendor_second__c, entityIdsByFieldNameOnPlacement.get('Margin_only_vendor_second__c').iterator().next(), 'Should match the Margin only vendor second ID');
    }

    @isTest
    static void testGetEntityIdsByFieldNameOnPlacementFromDossierItems() {
        // Setup test data
        Dossier__c vendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier__c customerDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier__c brokerDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier__c professionalDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
        );

        Dossier__c marginOnlyVendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{
            vendorDossier, customerDossier, brokerDossier, professionalDossier, marginOnlyVendorDossier});

        Dossier_item__c vendorDossierItem = new Dossier_item__c(
            Dossier__r = vendorDossier,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Required_for_every__c = 'Vendor'
            )
        );

        Dossier_item__c customerDossierItem = new Dossier_item__c(
            Dossier__r = customerDossier,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Required_for_every__c = 'Customer'
            )
        );

        Dossier_item__c brokerDossierItem = new Dossier_item__c(
            Dossier__r = brokerDossier,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Required_for_every__c = 'Broker'
            )
        );

        Dossier_item__c professionalDossierItem = new Dossier_item__c(
            Dossier__r = professionalDossier,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Required_for_every__c = 'Professional'
            )
        );

        Dossier_item__c marginOnlyVendorDossierItem = new Dossier_item__c(
            Dossier__r = marginOnlyVendorDossier,
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Required_for_every__c = 'Margin only vendor'
            )
        );

        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>{
            vendorDossierItem, customerDossierItem, brokerDossierItem, 
            professionalDossierItem, marginOnlyVendorDossierItem
        };
        
        // Call the method to test
        DossierItemRenewalService dossierItemRenewalService = new DossierItemRenewalService();
        Map<String, Set<Id>> entityIdsByFieldNameOnDossierItem = dossierItemRenewalService.getEntityIdsByFieldNameOnPlacement(dossierItems);

        // Verify results
        System.assertEquals(1, entityIdsByFieldNameOnDossierItem.get('Vendor__c').size(), 'Should have 1 Vendor ID');
        System.assertEquals(1, entityIdsByFieldNameOnDossierItem.get('Customer__c').size(), 'Should have 1 Customer ID');
        System.assertEquals(1, entityIdsByFieldNameOnDossierItem.get('Broker__c').size(), 'Should have 1 Broker ID');
        System.assertEquals(1, entityIdsByFieldNameOnDossierItem.get('Professional__c').size(), 'Should have 1 Professional ID');
        System.assertEquals(1, entityIdsByFieldNameOnDossierItem.get('Margin_only_vendor__c').size(), 'Should have 1 Margin only vendor ID');

        System.assertEquals(vendorDossier.Account__c, entityIdsByFieldNameOnDossierItem.get('Vendor__c').iterator().next(), 'Should match the Vendor ID');
        System.assertEquals(customerDossier.Account__c, entityIdsByFieldNameOnDossierItem.get('Customer__c').iterator().next(), 'Should match the Customer ID');
        System.assertEquals(brokerDossier.Account__c, entityIdsByFieldNameOnDossierItem.get('Broker__c').iterator().next(), 'Should match the Broker ID');
        System.assertEquals(professionalDossier.Professional__c, entityIdsByFieldNameOnDossierItem.get('Professional__c').iterator().next(), 'Should match the Professional ID');
        System.assertEquals(marginOnlyVendorDossier.Account__c, entityIdsByFieldNameOnDossierItem.get('Margin_only_vendor__c').iterator().next(), 'Should match the Margin only vendor ID');
    }
    
    @isTest
    static void testCreateRenewedDossierItem() {
        // Setup test data
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Dossier_item_definition__r = new Dossier_item_definition__c(
                Required_for_every__c = 'Vendor'
            ),
            Dossier_item_definition__c = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Dossier_item_applicability__c = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType)
        );

        Id vendorId = fflib_IDGenerator.generate(Account.SObjectType);
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);
        Map<Id, Id> vendorByPlacementId = new Map<Id, Id>{
            placementId => vendorId
        };

        // Call the method to test
        DossierItemRenewalService dossierItemRenewalService = new DossierItemRenewalService();
        Dossier_item__c renewedDossierItem = dossierItemRenewalService.createRenewedDossierItem(dossierItem, placementId, vendorByPlacementId);

        // Verify results
        System.assertEquals(dossierItem.Dossier__c, renewedDossierItem.Dossier__c, 'Should preserve the Dossier ID');
        System.assertEquals(dossierItem.Dossier_item_definition__c, renewedDossierItem.Dossier_item_definition__c, 'Should preserve the Dossier item definition ID');
        System.assertEquals(dossierItem.Dossier_item_applicability__c, renewedDossierItem.Dossier_item_applicability__c, 'Should preserve the Dossier item applicability ID');
        System.assertEquals('Open', renewedDossierItem.Status__c, 'Should set the status to Open');
        System.assertEquals(vendorId, renewedDossierItem.Assigned_to_account__c, 'Should assign to the vendor account');
    }

    @isTest
    static void testGetRenewedDossierItems() {
        // Setup test data
        Dossier__c dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier__c dossier2 = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        System.Formula.recalculateFormulas(new List<Dossier__c>{dossier, dossier2});

        Dossier_item__c renewableItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossier.Id,
            Dossier__r = dossier,
            Dossier_item_definition__c = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType)
        );

        Dossier_item__c noLongerApplicableItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier__c = dossier2.Id,
            Dossier__r = dossier2,
            Dossier_item_definition__c = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType)
        );

        // Map of applicable definitions 
        Map<Id, Set<Id>> applicableDefinitionsByEntityId = new Map<Id, Set<Id>>{
            dossier.Related_entity_id__c => new Set<Id>{renewableItem.Dossier_item_definition__c}
        };

        Map<Id, Id> vendorByEntityId = new Map<Id, Id>{};

        // Call the method to test
        DossierItemRenewalService dossierItemRenewalService = new DossierItemRenewalService();

        Test.startTest();
        List<Dossier_item__c> renewedItems = dossierItemRenewalService.getRenewedDossierItems(
            new List<Dossier_item__c>{renewableItem, noLongerApplicableItem}, 
            applicableDefinitionsByEntityId, 
            vendorByEntityId
        );
        Test.stopTest();

        // Verify results
        System.assertEquals(1, renewedItems.size(), 'Only one item should be renewed');
        System.assertEquals(dossier.Id, renewedItems.get(0).Dossier__c, 'The renewed item should be in the same dossier as the renewable item');
        System.assertEquals(renewableItem.Dossier_item_definition__c, renewedItems.get(0).Dossier_item_definition__c, 'The renewed item should have the same definition as the renewable item');
        System.assertEquals('Open', renewedItems.get(0).Status__c, 'The renewed item should be open');
        System.assertEquals(dossier.Account__c, renewedItems.get(0).Assigned_to_account__c, 'The renewed item should be assigned to the vendor');
    }

    @isTest
    static void testGetActivePlacementsWithRelationsInCommon() {
        // Setup test data
        Id customerId = fflib_IDGenerator.generate(Account.SObjectType);

        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
            Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
            Customer__c = customerId,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        Placement__c placement2 = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = customerId,
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        Placement__c placement3 = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
            Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
            Status__c = PlacementConstants.activeStatus,
            Start_date__c = Date.today().addDays(-1),
            Expected_end_date__c = Date.today().addDays(1)
        );

        List<Placement__c> placements = new List<Placement__c>{placement, placement2, placement3};
        
        // Create mock selector and service
        PlacementSelector placementSelector = new PlacementSelectorImplMock(placements);
        DossierItemRenewalService dossierItemRenewalService = new DossierItemRenewalService(
            new DossierItemSelectorImplMock(),
            new DossierItemApplicabilitySelectorImplMock(new List<Dossier_item_applicability__c>{}),
            placementSelector,
            new DossierItemEligibilityService(DossierItemEligibilityService.EVALUATION_MODE.RENEWAL)
        );

        // Call the method to test
        Test.startTest();
        List<Placement__c> activePlacements = dossierItemRenewalService.getActivePlacementsWithRelationsInCommon(new List<Placement__c>{placement});
        Test.stopTest();

        // Verify results
        System.assertEquals(2, activePlacements.size(), 'Two placements should be returned');
        System.assert(activePlacements.contains(placement), 'The input placement should be returned');
        System.assert(activePlacements.contains(placement2), 'The placement with common customer should be returned');
    }
}