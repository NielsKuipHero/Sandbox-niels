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
private class NPlacementTriggerHandlerTest {
	@TestSetup
	static void makeData(){
		TestDataFactory.getContractsUser('test.contractsuser@invalid.invalid');
	}

	@isTest
	static void testUpdateHeroPremiumFee() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		Placement__c placement = TestDataFactory.getNPlacement();
		insert placement;

		Test.startTest();
		System.runAs(contractsUser) {
			Placement_premium_services__c premiumService = TestDataFactory.getPlacementPremiumService();
			premiumService.Placement__c = placement.Id;
			premiumService.Name = 'Selfbilling';
			premiumService.Price__c = 100;
			insert premiumService;
		}
		Test.stopTest();

		Placement__c res = [SELECT Id, Hero_premium_fee__c FROM Placement__c WHERE Id = :placement.Id];
		System.assertEquals(100, res.Hero_premium_fee__c, 'Hero premium fee should be set');
	}

	@isTest
	static void testSetStatusOnNewPlacements() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(1);
			
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';

			Test.startTest();
			insert placement;

			Placement__c res = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(PlacementConstants.newStatus, res.Status__c, 'Status should be set to not started');

			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(1);
			update placement;

			res = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(PlacementConstants.activeStatus, res.Status__c, 'Status should be set to active');

			placement.Start_date__c = Date.today().addDays(-5);
			placement.Expected_end_date__c = Date.today().addDays(-1);
			update placement;

			res = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(PlacementConstants.endedStatus, res.Status__c, 'Status should be set to ended');

			placement.Status__c = PlacementConstants.cancelledStatus;
			update placement;
			Test.stopTest();

			res = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(PlacementConstants.cancelledStatus, res.Status__c, 'Status should not be changed');
		}
	}

	@isTest
	static void testSetTimesheetAccessInsert() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account vendor = TestDataFactory.getVendorAccount();

			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Professional__c = professional.Id;
			placement.Time_registration_via__c = 'Hero portal';
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';

			Test.startTest();
			insert placement;
			Test.stopTest();

			Contact res = [SELECT Id, Timesheet_registration_access__c FROM Contact WHERE Id = :professional.Id];
			System.assertEquals(true, res.Timesheet_registration_access__c, 'Timesheet registration access should be set');
		}
	}

	@isTest
	static void testSetTimesheetAccessUpdate() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account vendor = TestDataFactory.getVendorAccount();

			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Professional__c = professional.Id;
			placement.Time_registration_via__c = 'Customer timesheet';
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			insert placement;

			Contact res = [SELECT Id, Timesheet_registration_access__c FROM Contact WHERE Id = :professional.Id];
			System.assertEquals(false, res.Timesheet_registration_access__c, 'Timesheet registration access should not be');

			placement.Time_registration_via__c = 'Hero portal';
			Test.startTest();
			update placement;
			Test.stopTest();

			res = [SELECT Id, Timesheet_registration_access__c FROM Contact WHERE Id = :professional.Id];
			System.assertEquals(true, res.Timesheet_registration_access__c, 'Timesheet registration access should be set');
		}
	}

	static void testSetupFieldsIndependentContractor() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account vendor = TestDataFactory.getVendorAccount();
			
			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Vendor__c = vendor.Id;
			placement.Professional__c = professional.Id;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';

			Test.startTest();
			insert placement;
			Test.stopTest();

			Placement__c res = [SELECT Id, Vendor_contact__c, Vendor_signatory__c, Vendor_agreement_approver__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(professional.Id, res.Vendor_contact__c, 'Vendor contact should be set');
			System.assertEquals(professional.Id, res.Vendor_signatory__c, 'Vendor signatory should be set');
			System.assertEquals(professional.Id, res.Vendor_agreement_approver__c, 'Vendor agreement approver should be set');
		}
	}

    static void testSetupFields() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account standardBroker = new Account(
				Name = 'Standard Broker'
			);

			insert standardBroker;

			Account customerParent = new Account(
				Name = 'Test Customer Parent',
				Standard_rate_agreements__c = 'Test Rate Agreement',
				Standard_payment_term_brokering__c = '90 days',
				Standard_payment_term_interim__c = '3 months',
				Standard_notice_period_customer__c = '28 days',
				Standard_MSP_margin__c = 3.25,
				Standard_broker__c = standardBroker.Id,
				Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
				Business_liability_insurance_required__c = 'Yes (adequate)',
				Prof_liability_min_incident_coverage__c = 10,
				Prof_liability_min_yearly_coverage__c = 15,
				Business_liability_min_incident_coverage__c = 20,
				Business_liability_min_yearly_coverage__c = 25,
				Time_registration_via__c = 'Hero portal', 
				Standard_timesheet_approval_type__c = 'Basic',
				Standard_timesheet_date_notation__c = 'Months',
				Standard_timesheet_size__c = 30
			);

			insert customerParent;

			Account customerChild = new Account(
				Name = 'Test Customer Child',
				ParentId = customerParent.Id
			);

			insert customerChild;

			Account vendor = new Account(
				Name = 'Test Vendor',
				Vendor_type__c = 'Independent contractor'
			);

			insert vendor;

			Contact professional = new Contact(
				FirstName = 'Test',
				LastName = 'Professional',
				AccountId = vendor.Id,
				Email = 'test@test.com.invalid'
			);

			insert professional;

			professional = [SELECT Id, Name FROM Contact WHERE Id = :professional.Id];

			Placement__c placement = new Placement__c(
				Type__c = 'Broker',
				Customer__c = customerChild.Id,
				Vendor__c = vendor.Id,
				Purchase_rate__c = 100,
				Professional__c = professional.Id,
				Start_date__c = Date.today().addDays(-1),
				Expected_end_date__c = Date.today().addDays(2),
				Phase__c = 'New action',
				Action__c = 'No action required'
			);

			Test.startTest();
			insert placement;
			Test.stopTest();

			Placement__c res = [
				SELECT 
					Id,
					Customer__c,
					Vendor__c,
					Professional__c,
					Notes__c,
					Payment_term__c,
					Term_of_notice__c,
					Contract_manager__c,
					Candidate_search_name__c,
					Broker__c,
					Prof_liability_insurance_required__c,
					Business_liability_insurance_required__c,
					Timesheet_approval_type__c,
					Timesheet_date_notation__c,
					Timesheet_size__c,
					Time_registration_via__c,
					Vendor_contact__c,
					Vendor_agreement_approver__c,
					Vendor_signatory__c
				FROM Placement__c
				WHERE Id = :placement.Id
			];

			System.assertEquals(customerChild.Id, placement.Customer__c, 'Customer should be set');
			System.assertEquals(vendor.Id, placement.Vendor__c, 'Vendor should be set');
			System.assertEquals(professional.Id, placement.Professional__c, 'Professional should be set');
			System.assertEquals(customerParent.Standard_rate_agreements__c, res.Notes__c, 'Notes should be set');
			System.assertEquals(customerParent.Standard_payment_term_brokering__c, res.Payment_term__c, 'Payment term should be set');
			System.assertEquals(customerParent.Standard_notice_period_customer__c, res.Term_of_notice__c, 'Term of notice should be set');
			System.assertEquals(customerParent.Contract_manager__c, res.Contract_manager__c, 'Contract manager should be set');
			System.assertEquals(customerParent.Standard_broker__c, res.Broker__c, 'Broker should be set');
			System.assertEquals(customerParent.Prof_liability_insurance_required__c, res.Prof_liability_insurance_required__c, 'Prof liability insurance required should be set');
			System.assertEquals(customerParent.Business_liability_insurance_required__c, res.Business_liability_insurance_required__c, 'Business liability insurance required should be set');
			System.assertEquals(customerParent.Standard_timesheet_approval_type__c, res.Timesheet_approval_type__c, 'Timesheet approval type should be set');
			System.assertEquals(customerParent.Standard_timesheet_date_notation__c, res.Timesheet_date_notation__c, 'Timesheet date notation should be set');
			System.assertEquals(customerParent.Standard_timesheet_size__c, res.Timesheet_size__c, 'Timesheet size should be set');
			System.assertEquals(customerParent.Time_registration_via__c, res.Time_registration_via__c, 'Time registration via should be set');
			System.assertEquals(professional.Name, res.Candidate_search_name__c, 'Candidate search name should be set');
			System.assertEquals(professional.Id, res.Vendor_contact__c, 'Vendor contact should be set');
			System.assertEquals(professional.Id, res.Vendor_agreement_approver__c, 'Vendor agreement approver should be set');
			System.assertEquals(professional.Id, res.Vendor_signatory__c, 'Vendor signatory should be set');
		}
	}

	@isTest
	static void testCreatePlacementDossierProgress() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
			dossierItemDefinition.Unique_name__c = 'KvK-uittreksel';
			dossierItemDefinition.Required_for_every__c = 'Vendor';
			dossierItemDefinition.Prerequisite_for__c = 'Contracting';
			dossierItemDefinition.Create_only_if_active_relation__c = false;
			insert dossierItemDefinition;

			Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
			insert dossierItemApplicability;
			
			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Dossier__c vendorDossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Vendor__c = vendor.Id;
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Dossier_items_generated__c = false;
			placement.Status__c = PlacementConstants.activeStatus;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';

			Test.startTest();
			insert placement;
			Test.stopTest();

			Placement__c res = [SELECT Id, Ready_for_dossier_item_generation__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(true, res.Ready_for_dossier_item_generation__c, 'Placement should be ready for dossier items generation');

			List<Dossier_item__c> dossierItems = [SELECT Id, Dossier__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id];
			System.assertEquals(1, dossierItems.size(), 'Dossier item should be generated');

			res = [SELECT Id, Contracting_open_items__c, Contracting_submitted_items__c, Contracting_total_items__c FROM Placement__c WHERE Id = :placement.Id];

			System.assertEquals(1, res.Contracting_open_items__c, 'Contracting open items should be 1 after placement is created');
			System.assertEquals(0, res.Contracting_submitted_items__c, 'Contracting submitted items should be 0 after placement is created');
			System.assertEquals(1, res.Contracting_total_items__c, 'Contracting total items should be 1 after placement is created');
		}
	}

	@isTest
	static void testCreateInactivePlacementDossierProgress() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.debug(contractsUser);
		System.runAs(contractsUser) {
			Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
			dossierItemDefinition.Unique_name__c = 'KvK-uittreksel';
			dossierItemDefinition.Required_for_every__c = 'Vendor';
			dossierItemDefinition.Prerequisite_for__c = 'Contracting';
			dossierItemDefinition.Create_only_if_active_relation__c = false;
			insert dossierItemDefinition;

			Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
			insert dossierItemApplicability;
			
			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Dossier__c vendorDossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Vendor__c = vendor.Id;
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Dossier_items_generated__c = false;
			placement.Status__c = PlacementConstants.cancelledStatus;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			insert placement;

			placement.Status__c = PlacementConstants.activeStatus;
			Test.startTest();
			update placement;
			Test.stopTest();

			Placement__c res = [SELECT Id, Ready_for_dossier_item_generation__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(true, res.Ready_for_dossier_item_generation__c, 'Placement should be ready for dossier items generation');

			List<Dossier_item__c> dossierItems = [SELECT Id, Dossier__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id];
			System.assertEquals(1, dossierItems.size(), 'Dossier item should be generated');

			res = [SELECT Id, Contracting_open_items__c, Contracting_submitted_items__c, Contracting_total_items__c FROM Placement__c WHERE Id = :placement.Id];

			System.assertEquals(1, res.Contracting_open_items__c, 'Contracting open items should be 1 after placement is reactivated');
			System.assertEquals(0, res.Contracting_submitted_items__c, 'Contracting submitted items should be 0 after placement is reactivated');
			System.assertEquals(1, res.Contracting_total_items__c, 'Contracting total items should be 1 after placement is reactivated');
		}
	}

	@isTest
	static void testReactivatePlacementDossierProgress() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
			dossierItemDefinition.Unique_name__c = 'KvK-uittreksel';
			dossierItemDefinition.Required_for_every__c = 'Vendor';
			dossierItemDefinition.Prerequisite_for__c = 'Contracting';
			dossierItemDefinition.Create_only_if_active_relation__c = false;
			insert dossierItemDefinition;

			Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
			insert dossierItemApplicability;
			
			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Dossier__c vendorDossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Vendor__c = vendor.Id;
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Dossier_items_generated__c = false;
			placement.Status__c = PlacementConstants.cancelledStatus;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			insert placement;

			placement.Status__c = PlacementConstants.activeStatus;
			Test.startTest();
			update placement;
			Test.stopTest();

			Placement__c res = [SELECT Id, Ready_for_dossier_item_generation__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(true, res.Ready_for_dossier_item_generation__c, 'Placement should be ready for dossier items generation');

			List<Dossier_item__c> dossierItems = [SELECT Id, Dossier__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id];
			System.assertEquals(1, dossierItems.size(), 'Dossier item should be generated');

			res = [SELECT Id, Contracting_open_items__c, Contracting_submitted_items__c, Contracting_total_items__c FROM Placement__c WHERE Id = :placement.Id];

			System.assertEquals(1, res.Contracting_open_items__c, 'Contracting open items should be 1 after placement is reactivated');
			System.assertEquals(0, res.Contracting_submitted_items__c, 'Contracting submitted items should be 0 after placement is reactivated');
			System.assertEquals(1, res.Contracting_total_items__c, 'Contracting total items should be 1 after placement is reactivated');
		}
	}

	@isTest
	static void testWelcomeEmailTimestampSet() {
		Contact professional = TestDataFactory.getContact();
		insert professional;

		Contact vendorContact = TestDataFactory.getContact();
		
		Placement__c placement = TestDataFactory.getNPlacement();
		placement.Start_date__c = Date.today().addDays(-1);
		placement.Expected_end_date__c = Date.today().addDays(2);
		placement.Placement_vendor_relation__c = PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR;
		placement.Professional__c = professional.Id;
		placement.Vendor_contact__c = vendorContact.Id;
		placement.Phase__c = 'New action';
		placement.Action__c = 'No action required';

		Test.startTest();
		insert placement;
		Test.stopTest();

		placement = [SELECT Id, Timestamp_welcome_email_sent__c FROM Placement__c WHERE Id = :placement.Id];
		System.assert(placement.Timestamp_welcome_email_sent__c != null, 'Welcome email timestamp should be set');
	}
	@isTest
	static void testUpdateDossierPhaseCompletionNoChange() {
		Placement__c placement = TestDataFactory.getNPlacement();
		placement.Start_date__c = Date.today().addDays(1);
		placement.Expected_end_date__c = Date.today().addDays(2);
		placement.Phase__c = 'New action';
		placement.Action__c = 'No action required';
		insert placement;

		placement.Contracting_total_items__c = 10;
		placement.Contracting_completed_items__c = 8;

		Test.startTest();
		update placement;
		Test.stopTest();

		Placement__c res = [SELECT Id, Contracting_phase_complete__c FROM Placement__c WHERE Id = :placement.Id];
		System.assertEquals(false, res.Contracting_phase_complete__c, 'Contracting phase should not be complete');
	}

	@isTest
	static void testUpdateDossierPhaseCompletionCompleted() {
		Placement__c placement = TestDataFactory.getNPlacement();
		placement.Start_date__c = Date.today().addDays(-1);
		placement.Expected_end_date__c = Date.today().addDays(2);
		placement.Contracting_total_items__c = 10;
		placement.Phase__c = 'New action';
		placement.Action__c = 'No action required';
		insert placement;

		Placement__c result = [SELECT Id, Contracting_phase_complete__c FROM Placement__c WHERE Id = :placement.Id];
		System.assertEquals(false, result.Contracting_phase_complete__c, 'Contracting phase should not be complete');

		placement.Contracting_completed_items__c = 10;

		Test.startTest();
		update placement;
		Test.stopTest();

		Placement__c res = [SELECT Id, Contracting_phase_complete__c FROM Placement__c WHERE Id = :placement.Id];
		System.assertEquals(true, res.Contracting_phase_complete__c, 'Contracting phase should be complete');
	}
	
	@isTest
	static void testUpdateDossierPhaseCompletionUncompleted() {
		Placement__c placement = TestDataFactory.getNPlacement();
		placement.Start_date__c = Date.today().addDays(-1);
		placement.Expected_end_date__c = Date.today().addDays(2);
		placement.Phase__c = 'New action';
		placement.Action__c = 'No action required';
		Test.startTest();

		insert placement;

		placement.Contracting_total_items__c = 10;
		placement.Contracting_completed_items__c = 10;

		update placement;

		Placement__c result = [SELECT Id, Contracting_phase_complete__c FROM Placement__c WHERE Id = :placement.Id];
		System.assertEquals(true, result.Contracting_phase_complete__c, 'Contracting phase should not be complete');

		placement.Contracting_completed_items__c = 9;

		update placement;
		Test.stopTest();

		Placement__c res = [SELECT Id, Contracting_phase_complete__c FROM Placement__c WHERE Id = :placement.Id];
		System.assertEquals(false, res.Contracting_phase_complete__c, 'Contracting phase should not be complete');
	}

	@isTest
	static void testCreateDossierItems() {
		Dossier_item_definition__c dossierItemDefinition = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition.Unique_name__c = 'KvK-uittreksel';
		dossierItemDefinition.Prerequisite_for__c = 'Contracting';
        dossierItemDefinition.Required_for_every__c = 'Vendor';
		dossierItemDefinition.Assign_to__c = 'Vendor';
        dossierItemDefinition.Create_only_if_active_relation__c = false;

		Dossier_item_definition__c dossierItemDefinition2 = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition2.Unique_name__c = 'Persoonsgegevens';
		dossierItemDefinition2.Prerequisite_for__c = 'Contracting';
        dossierItemDefinition2.Required_for_every__c = 'Placement';
		dossierItemDefinition2.Assign_to__c = 'Vendor';

		Dossier_item_definition__c dossierItemDefinition3 = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition3.Unique_name__c = 'Persoonsgegevens';
		dossierItemDefinition3.Prerequisite_for__c = 'Invoicing';
        dossierItemDefinition3.Required_for_every__c = 'Professional';
		dossierItemDefinition3.Assign_to__c = 'Professional';

		Dossier_item_definition__c dossierItemDefinition4 = TestDataFactory.getDossierItemDefinition();
        dossierItemDefinition4.Unique_name__c = 'Persoonsgegevens';
		dossierItemDefinition4.Prerequisite_for__c = 'Other';
        dossierItemDefinition4.Required_for_every__c = 'Placement';
		dossierItemDefinition4.Assign_to__c = 'Vendor';

		List<Dossier_item_definition__c> dossierItemDefinitions = new List<Dossier_item_definition__c>{
			dossierItemDefinition,
			dossierItemDefinition2,
			dossierItemDefinition3,
			dossierItemDefinition4
		};

		insert dossierItemDefinitions;

		Dossier_item_applicability__c dossierItemApplicability = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition.Id);
        insert dossierItemApplicability;

		Dossier_item_applicability__c dossierItemApplicability2 = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition2.Id);
        insert dossierItemApplicability2;

		Dossier_item_applicability__c dossierItemApplicability3 = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition3.Id);
        insert dossierItemApplicability3;

		Dossier_item_applicability__c dossierItemApplicability4 = TestDataFactory.getDossierItemApplicabilityAll(dossierItemDefinition4.Id);
		dossierItemApplicability4.Applies_to__c = 'Vendor type';
		dossierItemApplicability4.Vendor_type__c = 'Vendor';
        insert dossierItemApplicability4;

		Account vendor = TestDataFactory.getVendorAccount();
		vendor.Name = 'Test Vendor';
		vendor.Vendor_type__c = 'Vendor';
		update vendor;

		Id pointOfContactContractingId = [SELECT Point_of_contact_contracting__c FROM Account WHERE Id = :vendor.Id].Point_of_contact_contracting__c;

		Account customer = TestDataFactory.getCustomerAccount();
		customer.Name = 'Test Customer';
		insert customer;

		Contact professional = TestDataFactory.getContact();
		insert professional;

		Contact vendorContact = TestDataFactory.getContact();
		vendorContact.AccountId = vendor.Id;
		insert vendorContact;

		Placement__c placement = new Placement__c();
		placement.Start_date__c = Date.today().addDays(10);
		placement.Expected_end_date__c = Date.today().addDays(25);
		placement.Professional__c = professional.Id;
		placement.Vendor_contact__c = vendorContact.Id;
		placement.Placement_vendor_relation__c = PlacementConstants.PLACEMENT_RELATION_VENDOR;
		placement.Vendor__c = vendor.Id;
		placement.Customer__c = customer.Id;
		placement.Dossier_items_generated__c = false;
		placement.Phase__c = 'New action';
		placement.Action__c = 'No action required';

		Placement__c placement2 = new Placement__c();
		placement2.Start_date__c = Date.today().addDays(-1);
		placement2.Expected_end_date__c = Date.today().addDays(2);
		placement2.Professional__c = professional.Id;
		placement2.Vendor_contact__c = vendorContact.Id;
		placement2.Placement_vendor_relation__c = PlacementConstants.PLACEMENT_RELATION_VENDOR;
		placement2.Vendor__c = vendor.Id;
		placement2.Customer__c = customer.Id;
		placement2.Dossier_items_generated__c = false;
		placement2.Phase__c = 'New action';
		placement2.Action__c = 'No action required';

		Placement__c placement3 = new Placement__c();
		placement3.Start_date__c = Date.today().addDays(-1);
		placement3.Expected_end_date__c = Date.today().addDays(2);
		placement3.Professional__c = professional.Id;
		placement3.Vendor_contact__c = vendorContact.Id;
		placement3.Placement_vendor_relation__c = PlacementConstants.PLACEMENT_RELATION_VENDOR;
		placement3.Vendor__c = vendor.Id;
		placement3.Customer__c = customer.Id;
		placement3.Dossier_items_generated__c = true;
		placement3.Phase__c = 'New action';
		placement3.Action__c = 'No action required';

		Test.startTest();
		insert new List<Placement__c>{placement, placement2, placement3};
		Test.stopTest();
		
		Dossier__c vendorDossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];
		Dossier__c placementDossier = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];
		Dossier__c placementDossier2 = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement2.Id];
		Dossier__c placementDossier3 = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement3.Id];
		Dossier__c professionalDossier = [SELECT Id FROM Dossier__c WHERE Professional__c = :professional.Id];
		
		List<Dossier_item__c> dossierItems = [SELECT Id, Dossier_item_definition__r.Unique_name__c FROM Dossier_item__c];
		
		System.assertEquals(6, [SELECT COUNT() FROM Dossier_item__c]);
		List<Dossier_item__c> vendorDossierItems = [SELECT Id, Status__c, Dossier_item_definition__c, Assigned_to__c, Assigned_to_account__c FROM Dossier_item__c WHERE Dossier__c = :vendorDossier.Id];
		List<Dossier_item__c> placementDossierItems = [SELECT Id, Status__c, Dossier_item_definition__c, Assigned_to__c, Assigned_to_account__c FROM Dossier_item__c WHERE Dossier__c = :placementDossier.Id];
		List<Dossier_item__c> placementDossierItems2 = [SELECT Id, Status__c, Dossier_item_definition__c, Assigned_to__c, Assigned_to_account__c FROM Dossier_item__c WHERE Dossier__c = :placementDossier2.Id];
		List<Dossier_item__c> professionalDossierItems = [SELECT Id, Status__c, Dossier_item_definition__c, Assigned_to__c, Assigned_to_account__c FROM Dossier_item__c WHERE Dossier__c = :professionalDossier.Id];
		List<Dossier_item__c> placementDossierItems3 = [SELECT Id, Status__c, Dossier_item_definition__c, Assigned_to__c, Assigned_to_account__c FROM Dossier_item__c WHERE Dossier__c = :placementDossier3.Id];
		
		System.assertEquals(1, vendorDossierItems.size());
		System.assertEquals(2, placementDossierItems.size());
		System.assertEquals(1, professionalDossierItems.size());
		System.assertEquals(2, placementDossierItems2.size());
		System.assertEquals(0, placementDossierItems3.size());

		System.assertEquals(dossierItemDefinition.Id, vendorDossierItems[0].Dossier_item_definition__c);
		Set<Id> definitionIdsPlacement = new Set<Id>{dossierItemDefinition2.Id, dossierItemDefinition4.Id};
		for (Dossier_item__c dossierItem : placementDossierItems) {
			System.assert(definitionIdsPlacement.contains(dossierItem.Dossier_item_definition__c), 'Dossier item should be in placement dossier');
		}
		for (Dossier_item__c dossierItem : placementDossierItems2) {
			System.assert(definitionIdsPlacement.contains(dossierItem.Dossier_item_definition__c), 'Dossier item should be in placement dossier');
		}
		System.assertEquals(dossierItemDefinition3.Id, professionalDossierItems[0].Dossier_item_definition__c);
		
		System.assertEquals('Open', vendorDossierItems[0].Status__c);
		System.assertEquals('Open', placementDossierItems[0].Status__c);
		System.assertEquals('Open', professionalDossierItems[0].Status__c);
		System.assertEquals('Open', placementDossierItems2[0].Status__c);

		System.assertEquals(pointOfContactContractingId, vendorDossierItems[0].Assigned_to__c, 'Vendor dossier item should be assigned to the vendor contact');
		System.assertEquals(vendorContact.Id, placementDossierItems[0].Assigned_to__c, 'Placement dossier item should be assigned to the professional');
		System.assertEquals(professional.Id, professionalDossierItems[0].Assigned_to__c, 'Professional dossier item should be assigned to the professional');
		
		Placement__c res = [SELECT Id, Dossier_items_generated__c FROM Placement__c WHERE Id = :placement.Id];
		Placement__c res2 = [SELECT Id, Dossier_items_generated__c FROM Placement__c WHERE Id = :placement2.Id];
		System.assertEquals(true, res.Dossier_items_generated__c);
		System.assertEquals(true, res2.Dossier_items_generated__c);
		
		// Check that placement dossier phase progress has been updated correctly
		Dossier__c placementDossierWithPhaseInfo = [SELECT Id, Dossier_phase_info_placement__r.Open_items_contracting__c, Dossier_phase_info_placement__r.Total_items_contracting__c, 
			Dossier_phase_info_placement__r.Open_items_invoicing__c, Dossier_phase_info_placement__r.Total_items_invoicing__c,
			Dossier_phase_info_placement__r.Open_items_other__c, Dossier_phase_info_placement__r.Total_items_other__c
			FROM Dossier__c WHERE Id = :placementDossier.Id];
		
		Dossier__c placementDossier2WithPhaseInfo = [SELECT Id, Dossier_phase_info_placement__r.Open_items_contracting__c, Dossier_phase_info_placement__r.Total_items_contracting__c,
			Dossier_phase_info_placement__r.Open_items_invoicing__c, Dossier_phase_info_placement__r.Total_items_invoicing__c,
			Dossier_phase_info_placement__r.Open_items_other__c, Dossier_phase_info_placement__r.Total_items_other__c
			FROM Dossier__c WHERE Id = :placementDossier2.Id];
		
		System.assertEquals(1, placementDossierWithPhaseInfo.Dossier_phase_info_placement__r.Open_items_contracting__c, 'Placement dossier should have 1 open contracting item');
		System.assertEquals(1, placementDossierWithPhaseInfo.Dossier_phase_info_placement__r.Total_items_contracting__c, 'Placement dossier should have 1 total contracting item');
		System.assertEquals(0, placementDossierWithPhaseInfo.Dossier_phase_info_placement__r.Open_items_invoicing__c, 'Placement dossier should have 0 open invoicing items');
		System.assertEquals(0, placementDossierWithPhaseInfo.Dossier_phase_info_placement__r.Total_items_invoicing__c, 'Placement dossier should have 0 total invoicing items');
		System.assertEquals(1, placementDossierWithPhaseInfo.Dossier_phase_info_placement__r.Open_items_other__c, 'Placement dossier should have 1 open other item');
		System.assertEquals(1, placementDossierWithPhaseInfo.Dossier_phase_info_placement__r.Total_items_other__c, 'Placement dossier should have 1 total other item');
		
		System.assertEquals(1, placementDossier2WithPhaseInfo.Dossier_phase_info_placement__r.Open_items_contracting__c, 'Placement dossier 2 should have 1 open contracting item');
		System.assertEquals(1, placementDossier2WithPhaseInfo.Dossier_phase_info_placement__r.Total_items_contracting__c, 'Placement dossier 2 should have 1 total contracting item');
		System.assertEquals(0, placementDossier2WithPhaseInfo.Dossier_phase_info_placement__r.Open_items_invoicing__c, 'Placement dossier 2 should have 0 open invoicing items');
		System.assertEquals(0, placementDossier2WithPhaseInfo.Dossier_phase_info_placement__r.Total_items_invoicing__c, 'Placement dossier 2 should have 0 total invoicing items');
		System.assertEquals(1, placementDossier2WithPhaseInfo.Dossier_phase_info_placement__r.Open_items_other__c, 'Placement dossier 2 should have 1 open other item');
		System.assertEquals(1, placementDossier2WithPhaseInfo.Dossier_phase_info_placement__r.Total_items_other__c, 'Placement dossier 2 should have 1 total other item');
	}

    @isTest
    static void testSetInheritedFieldsOnPlacements() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            Account parentAccount = TestDataFactory.getAccount();
            parentAccount.Name = 'Parent Account';
            parentAccount.Prof_liability_insurance_required__c = 'Yes (adequate)';
            insert parentAccount;

            Account childAccount1 = TestDataFactory.getAccount();
            childAccount1.ParentId = parentAccount.Id;
            childAccount1.Name = 'Child Account 1';
            insert childAccount1;

            Account childAccount2 = TestDataFactory.getAccount();
            childAccount2.ParentId = childAccount1.Id;
            childAccount2.Name = 'Child Account 2';
            insert childAccount2;

            Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
            placement.Customer__c = childAccount2.Id;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
            insert placement;

            placement = [SELECT Id, Dossier__c, Prof_liability_insurance_required__c FROM Placement__c WHERE Id = :placement.Id];
            System.assertEquals(parentAccount.Prof_liability_insurance_required__c, placement.Prof_liability_insurance_required__c, 'Prof liability insurance required should be inherited from parent account');
        }
    }

    @isTest
    static void testCreateDossiers() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
            insert placement;

            Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id];
            placement = [SELECT Id, Dossier__c FROM Placement__c WHERE Id = :placement.Id];
            System.assertEquals(dossier.Id, placement.Dossier__c, 'Dossier should be created and field should be set');
        }
    }

	@IsTest
	public static void testDeleteDossier() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Placement__c pl = TestDataFactory.getNPlacement();
			pl.Phase__c = 'New action';
			pl.Action__c = 'No action required';
			insert pl;

			Id placementId = pl.Id;

			Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :pl.Id];

			List<Dossier__c> dossiersBeforeDelete = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :pl.Id];
			System.assertEquals(1, dossiersBeforeDelete.size(), 'One dossier should be created');

			Test.startTest();
			delete pl;
			Test.stopTest();

			List<Dossier__c> dossiersAfterDelete = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placementId];
			System.assertEquals(0, dossiersAfterDelete.size(), 'Dossier should be deleted');
		}
	}

    @isTest
	static void testUpdateActivePlacementsCount() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account customer = TestDataFactory.getCustomerAccount();
			insert customer;

			Account vendor = TestDataFactory.getVendorAccount();

			Contact professional = TestDataFactory.getContact();
			professional.accountId = vendor.Id;
			insert professional;

			Placement__c pl = TestDataFactory.getNPlacement();
			pl.Customer__c = customer.Id;
			pl.Vendor__c = vendor.Id;
			pl.Broker__c = vendor.Id;
			pl.Professional__c = professional.Id;
			pl.Status__c = PlacementConstants.activeStatus;
			pl.Phase__c = 'New action';
			pl.Action__c = 'No action required';
			insert pl;

			Dossier__c vendorDossier = [SELECT Id, Active_or_future_placements_vendor__c, Active_or_future_placements_broker__c FROM Dossier__c WHERE Account__c = :vendor.Id];
			Dossier__c customerDossier = [SELECT Id, Active_or_future_placements_customer__c FROM Dossier__c WHERE Account__c = :customer.Id];
			Dossier__c professionalDossier = [SELECT Id, Active_or_future_placements_professional__c FROM Dossier__c WHERE Professional__c = :professional.Id];
			System.assertEquals(1, vendorDossier.Active_or_future_placements_vendor__c, 'Vendor dossier should have 1 active placement');
			System.assertEquals(1, vendorDossier.Active_or_future_placements_broker__c, 'Vendor dossier should have 1 active placement');
			System.assertEquals(1, customerDossier.Active_or_future_placements_customer__c, 'Customer dossier should have 1 active placement');
			System.assertEquals(1, professionalDossier.Active_or_future_placements_professional__c, 'Professional dossier should have 1 active placement');
			pl.Status__c = PlacementConstants.cancelledStatus;
			update pl;

			vendorDossier = [SELECT Id, Active_or_future_placements_vendor__c, Active_or_future_placements_broker__c FROM Dossier__c WHERE Account__c = :vendor.Id];
			customerDossier = [SELECT Id, Active_or_future_placements_customer__c FROM Dossier__c WHERE Account__c = :customer.Id];
			professionalDossier = [SELECT Id, Active_or_future_placements_professional__c FROM Dossier__c WHERE Professional__c = :professional.Id];
			
			System.assertEquals(0, vendorDossier.Active_or_future_placements_vendor__c, 'Vendor dossier should have 0 active placements');
			System.assertEquals(0, vendorDossier.Active_or_future_placements_broker__c, 'Vendor dossier should have 0 active placements');
			System.assertEquals(0, customerDossier.Active_or_future_placements_customer__c, 'Customer dossier should have 0 active placements');
			System.assertEquals(0, professionalDossier.Active_or_future_placements_professional__c, 'Professional dossier should have 0 active placements');
		}
	}

    
	@isTest
	static void testUpdateVendorDossierInsuranceAdded() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {

			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Contact professional = TestDataFactory.getContact();
			professional.accountId = vendor.Id;
			insert professional;

			Account customer = TestDataFactory.getCustomerAccount();
			customer.Name = 'Test Customer';
			insert customer;

			Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Account__c = :vendor.Id];
			dossier.Prof_liability_insurance_required__c = 'No';
			dossier.Business_liability_insurance_required__c = 'No';
			dossier.Business_liability_min_incident_coverage__c = 0;
			dossier.Business_liability_min_yearly_coverage__c = 0;
			dossier.Prof_liability_min_incident_coverage__c = 0;
			dossier.Prof_liability_min_yearly_coverage__c = 0;

			update dossier;

			Placement__c placement1 = TestDataFactory.getNPlacement();
			placement1.Vendor__c = vendor.Id;
			placement1.Customer__c = customer.Id;
			placement1.Professional__c = professional.Id;
			placement1.Status__c = PlacementConstants.activeStatus;
			placement1.Action__c = 'Prepare for welcome mail';
			placement1.Prof_liability_min_incident_coverage__c = 100000;
			placement1.Prof_liability_min_yearly_coverage__c = 1000000;
			placement1.Business_liability_min_incident_coverage__c = 200000;
			placement1.Business_liability_min_yearly_coverage__c = 2500000;
			placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement1.Business_liability_insurance_required__c = 'No';
			placement1.Phase__c = 'New action';
			placement1.Action__c = 'No action required';
			
			Test.startTest();
			insert placement1;
			Test.stopTest();

			Dossier__c updatedDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Id = :dossier.Id
			];

			System.assertEquals('Yes (minimum coverage)', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should be required');
			System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance is not expected value');
			System.assertEquals(200000, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage is not expected value ' + updatedDossier.Business_liability_min_incident_coverage__c);
			System.assertEquals(2500000, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage is not expected value ' + updatedDossier.Business_liability_min_yearly_coverage__c);
			System.assertEquals(100000, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage is not expected value ' + updatedDossier.Prof_liability_min_incident_coverage__c);
			System.assertEquals(1000000, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage is not expected value ' + updatedDossier.Prof_liability_min_yearly_coverage__c);
		}
	}

	@isTest
	static void testLastPlacementDeletion() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {

			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Account customer = TestDataFactory.getAccount();
			customer.Name = 'Test Customer';
			insert customer;

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Vendor__c = vendor.Id;
			placement.Customer__c = customer.Id;
			placement.Professional__c = professional.Id;
			placement.Status__c = PlacementConstants.activeStatus;
			placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement.Business_liability_insurance_required__c = 'No';
			placement.Prof_liability_min_incident_coverage__c = 100000;
			placement.Prof_liability_min_yearly_coverage__c = 1000000;
			placement.Business_liability_min_incident_coverage__c = 200000;
			placement.Business_liability_min_yearly_coverage__c = 2500000;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			insert placement;

			Id placementId = placement.Id;

			Placement__c insertedPlacement = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placementId];
			System.assertNotEquals(null, insertedPlacement, 'Placement should be inserted');
			System.assertEquals('Active', insertedPlacement.Status__c, 'Placement status should be Active');

			Test.startTest();
			delete placement;
			Test.stopTest();

			Integer countPlacements = [SELECT COUNT() FROM Placement__c WHERE Id = :placementId];
			System.assertEquals(0, countPlacements, 'Placement should be deleted');

			Dossier__c updatedDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('No', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should not be required');
			System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance should not be required');
			System.assertEquals(0, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 0');
			System.assertEquals(0, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 0');
			System.assertEquals(0, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 0');
			System.assertEquals(0, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 0');
		}
	}

	@isTest
	static void testPlacementDeletion() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {

			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Account customer = TestDataFactory.getAccount();
			customer.Name = 'Test Customer';
			insert customer;

			Placement__c placement1 = TestDataFactory.getNPlacement();
			placement1.Vendor__c = vendor.Id;
			placement1.Customer__c = customer.Id;
			placement1.Professional__c = professional.Id;
			placement1.Status__c = PlacementConstants.activeStatus;
			placement1.Start_date__c = Date.today().addDays(-1);
			placement1.Expected_end_date__c = Date.today().addDays(2);
			placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement1.Business_liability_insurance_required__c = 'No';
			placement1.Prof_liability_min_incident_coverage__c = 100000;
			placement1.Prof_liability_min_yearly_coverage__c = 1000000;
			placement1.Business_liability_min_incident_coverage__c = 200000;
			placement1.Business_liability_min_yearly_coverage__c = 2500000;
			placement1.Phase__c = 'New action';
			placement1.Action__c = 'No action required';
			insert placement1;

			Placement__c placement2 = TestDataFactory.getNPlacement();
			placement2.Vendor__c = vendor.Id;
			placement2.Customer__c = customer.Id;
			placement2.Professional__c = professional.Id;
			placement2.Status__c = PlacementConstants.activeStatus;
			placement2.Start_date__c = Date.today().addDays(-1);
			placement2.Expected_end_date__c = Date.today().addDays(2);
			placement2.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement2.Business_liability_insurance_required__c = 'No';
			placement2.Prof_liability_min_incident_coverage__c = 10000;
			placement2.Prof_liability_min_yearly_coverage__c = 1000000;
			placement2.Business_liability_min_incident_coverage__c = 20000;
			placement2.Business_liability_min_yearly_coverage__c = 500000;
			placement2.Phase__c = 'New action';
			placement2.Action__c = 'No action required';
			insert placement2;

			Test.startTest();
			delete placement1;
			Test.stopTest();

			Dossier__c updatedDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('Yes (minimum coverage)', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should be required');
			System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance should not be required');
			System.assertEquals(20000, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 20000');
			System.assertEquals(500000, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 500000');
			System.assertEquals(10000, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 10000');
			System.assertEquals(1000000, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 1000000');
		}
	}

	@isTest
	static void testUpdateVendorDossierInsuranceOnVendorChange() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {

			Account vendor2 = TestDataFactory.getVendorAccount();
			vendor2.Name = 'Test Vendor 2';
			update vendor2;

			Account vendor1 = TestDataFactory.getVendorAccount();
			vendor1.Name = 'Test Vendor 1';
			update vendor1;
			
			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor1.Id;
			insert professional;

			Account customer = TestDataFactory.getAccount();
			insert customer;

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Vendor__c = vendor1.Id;
			placement.Customer__c = customer.Id;
			placement.Professional__c = professional.Id;
			placement.Status__c = PlacementConstants.activeStatus;
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement.Prof_liability_min_incident_coverage__c = 100000;
			placement.Prof_liability_min_yearly_coverage__c = 1000000;
			placement.Business_liability_min_incident_coverage__c = 200000;
			placement.Business_liability_min_yearly_coverage__c = 2500000;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			insert placement;

			Test.startTest();
			placement.Vendor__c = vendor2.Id;
			update placement;
			Test.stopTest();

			Dossier__c dossier1 = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor1.Id
			];

			System.assertEquals('No', dossier1.Prof_liability_insurance_required__c, 'Professional liability insurance should not be required for first vendor');
			System.assertEquals('No', dossier1.Business_liability_insurance_required__c, 'Business liability insurance should not be required for first vendor');
			System.assertEquals(0, dossier1.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 0 for first vendor');
			System.assertEquals(0, dossier1.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 0 for first vendor');
			System.assertEquals(0, dossier1.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 0 for first vendor');
			System.assertEquals(0, dossier1.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 0 for first vendor');

			Dossier__c dossier2 = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor2.Id
			];

			System.assertEquals('Yes (minimum coverage)', dossier2.Prof_liability_insurance_required__c, 'Professional liability insurance should be required for second vendor');
			System.assertEquals('Yes (minimum coverage)', dossier2.Business_liability_insurance_required__c, 'Business liability insurance should be required for second vendor');
			System.assertEquals(200000, dossier2.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 200000 for second vendor');
			System.assertEquals(2500000, dossier2.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 2500000 for second vendor');
			System.assertEquals(100000, dossier2.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 100000 for second vendor');
			System.assertEquals(1000000, dossier2.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 1000000 for second vendor');
		}
	}

	@isTest
	static void testPlacementInsuranceRequirementsChange() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Account customer = TestDataFactory.getAccount();
			customer.Name = 'Test Customer';
			insert customer;

			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Vendor__c = vendor.Id;
			placement.Customer__c = customer.Id;
			placement.Professional__c = professional.Id;
			placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement.Prof_liability_min_incident_coverage__c = 10;
			placement.Prof_liability_min_yearly_coverage__c = 10;
			placement.Business_liability_min_incident_coverage__c = 20;
			placement.Business_liability_min_yearly_coverage__c = 25;
			placement.Status__c = PlacementConstants.activeStatus;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			insert placement;

			Placement__c placementStatus = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(PlacementConstants.activeStatus, placementStatus.Status__c, 'Placement status should be new');

            Dossier__c dossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c
				WHERE Account__c = :vendor.Id
			];

            System.assertEquals('Yes (minimum coverage)', dossier.Prof_liability_insurance_required__c, 'Professional liability insurance requirement should be minimum coverage');
            System.assertEquals('Yes (minimum coverage)', dossier.Business_liability_insurance_required__c, 'Business liability insurance requirement should be minimum coverage');
            System.assertEquals(20, dossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 10');
            System.assertEquals(25, dossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 10');
            System.assertEquals(10, dossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 10');
            System.assertEquals(10, dossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 10');

			Test.startTest();
			placement.Prof_liability_insurance_required__c = 'Yes (adequate)';
			placement.Business_liability_insurance_required__c = 'Yes (adequate)';
			placement.Prof_liability_min_incident_coverage__c = 50;
			placement.Prof_liability_min_yearly_coverage__c = 50;
			placement.Business_liability_min_incident_coverage__c = 100;
			placement.Business_liability_min_yearly_coverage__c = 100;
			update placement;
			Test.stopTest();

			dossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('Yes (adequate)', dossier.Prof_liability_insurance_required__c, 'Professional liability insurance requirement should be updated');
			System.assertEquals('Yes (adequate)', dossier.Business_liability_insurance_required__c, 'Business liability insurance requirement should be updated');
			System.assertEquals(100, dossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be updated');
			System.assertEquals(100, dossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be updated');
			System.assertEquals(50, dossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be updated');
			System.assertEquals(50, dossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be updated');
		}
	}

    @isTest 
    static void testPlacementInsuranceRequirementsChangeWithDossier() {
        User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
        System.runAs(contractsUser) {
            Account vendor = TestDataFactory.getAccount();
            vendor.Name = 'Test Vendor';
            insert vendor;

            Placement__c placement = TestDataFactory.getNPlacement();
            placement.Vendor__c = vendor.Id;
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
            placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
            placement.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
            placement.Prof_liability_min_incident_coverage__c = 10;
            placement.Prof_liability_min_yearly_coverage__c = 10;
            placement.Business_liability_min_incident_coverage__c = 20;
            placement.Business_liability_min_yearly_coverage__c = 25;
            placement.Status__c = PlacementConstants.activeStatus;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
            insert placement;

			Placement__c placementStatus = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement.Id];
			System.assertEquals(PlacementConstants.activeStatus, placementStatus.Status__c, 'Placement status should be active');
            
            Dossier__c vendorDossier = [
                SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
                    Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
                    Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
                FROM Dossier__c
                WHERE Account__c = :vendor.Id
            ];

            System.assertEquals('Yes (minimum coverage)', vendorDossier.Prof_liability_insurance_required__c, 'Professional liability insurance requirement should be minimum coverage');
            System.assertEquals('Yes (minimum coverage)', vendorDossier.Business_liability_insurance_required__c, 'Business liability insurance requirement should be minimum coverage');
            System.assertEquals(20, vendorDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 20');
            System.assertEquals(25, vendorDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 25');
            System.assertEquals(10, vendorDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 10');
            System.assertEquals(10, vendorDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 10');

            Test.startTest();
            placement.Prof_liability_insurance_required__c = 'Yes (adequate)';
            placement.Business_liability_insurance_required__c = 'Yes (adequate)';
            update placement;
            Test.stopTest();

            vendorDossier = [
                SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
                    Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
                    Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
                FROM Dossier__c
                WHERE Account__c = :vendor.Id
            ];

            System.assertEquals('Yes (adequate)', vendorDossier.Prof_liability_insurance_required__c, 'Professional liability insurance requirement should be adequate');
            System.assertEquals('Yes (adequate)', vendorDossier.Business_liability_insurance_required__c, 'Business liability insurance requirement should be adequate');
            System.assertEquals(20, vendorDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 20');
            System.assertEquals(25, vendorDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 25');
            System.assertEquals(10, vendorDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 10');
            System.assertEquals(10, vendorDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 10');
        }
    }

	@isTest
	static void testPlacementAdditionsDeletionsUncancellingWithInsuranceUpdate() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			// Setup test data
			Account vendor = TestDataFactory.getVendorAccount();
			vendor.Name = 'Test Vendor';
			update vendor;

			Contact professional = TestDataFactory.getContact();
			professional.AccountId = vendor.Id;
			insert professional;

			Account customer = TestDataFactory.getAccount();
			customer.Name = 'Test Customer';
			insert customer;

			Test.startTest();
			// Create and insert placements
			// active placement
			Placement__c placement1 = TestDataFactory.getNPlacement();
			placement1.Vendor__c = vendor.Id;
			placement1.Customer__c = customer.Id;
			placement1.Professional__c = professional.Id;
			placement1.Status__c = PlacementConstants.activeStatus;
			placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement1.Business_liability_insurance_required__c = 'No';
			placement1.Prof_liability_min_incident_coverage__c = 100000;
			placement1.Prof_liability_min_yearly_coverage__c = 25000000;
			placement1.Business_liability_min_incident_coverage__c = 200000;
			placement1.Business_liability_min_yearly_coverage__c = 2500000;
			placement1.Phase__c = 'New action';
			placement1.Action__c = 'No action required';
			placement1.Start_date__c = Date.today().addDays(-1);
			placement1.Expected_end_date__c = Date.today().addDays(2);
			insert placement1;

			// active placement
			Placement__c placement2 = TestDataFactory.getNPlacement();
			placement2.Vendor__c = vendor.Id;
			placement2.Customer__c = customer.Id;
			placement2.Professional__c = professional.Id;
			placement2.Status__c = PlacementConstants.activeStatus;
			placement2.Prof_liability_insurance_required__c = 'Yes (adequate)';
			placement2.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement2.Prof_liability_min_incident_coverage__c = 150000;
			placement2.Prof_liability_min_yearly_coverage__c = 1200000;
			placement2.Business_liability_min_incident_coverage__c = 250000;
			placement2.Business_liability_min_yearly_coverage__c = 3000000;
			placement2.Phase__c = 'New action';
			placement2.Action__c = 'No action required';
			placement2.Start_date__c = Date.today().addDays(-1);
			placement2.Expected_end_date__c = Date.today().addDays(2);
			insert placement2;

			Dossier__c initialDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
						Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
						Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('Yes (minimum coverage)', initialDossier.Business_liability_insurance_required__c, 'Initial business liability insurance should be required');
			System.assertEquals('Yes (minimum coverage)', initialDossier.Prof_liability_insurance_required__c, 'Initial professional liability insurance should be required');
			System.assertEquals(250000, initialDossier.Business_liability_min_incident_coverage__c, 'Initial business liability min incident coverage should be 250000');
			System.assertEquals(3000000, initialDossier.Business_liability_min_yearly_coverage__c, 'Initial business liability min yearly coverage should be 3000000');
			System.assertEquals(150000, initialDossier.Prof_liability_min_incident_coverage__c, 'Initial professional liability min incident coverage should be 150000');
			System.assertEquals(25000000, initialDossier.Prof_liability_min_yearly_coverage__c, 'Initial professional liability min yearly coverage should be 1200000');

			// Test deletion of a placement
			delete placement1;

			Dossier__c afterDeletionDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
						Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
						Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('Yes (adequate)', afterDeletionDossier.Prof_liability_insurance_required__c, 'After deletion, professional liability insurance should be adequate');
			System.assertEquals('Yes (minimum coverage)', afterDeletionDossier.Business_liability_insurance_required__c, 'After deletion, business liability insurance should be required');
			System.assertEquals(250000, afterDeletionDossier.Business_liability_min_incident_coverage__c, 'After deletion, business liability min incident coverage should be 250000');
			System.assertEquals(3000000, afterDeletionDossier.Business_liability_min_yearly_coverage__c, 'After deletion, business liability min yearly coverage should be 3000000');
			System.assertEquals(150000, afterDeletionDossier.Prof_liability_min_incident_coverage__c, 'After deletion, professional liability min incident coverage should be 150000');
			System.assertEquals(1200000, afterDeletionDossier.Prof_liability_min_yearly_coverage__c, 'After deletion, professional liability min yearly coverage should be 1200000');

			// Test cancelling and uncancelling a placement
			placement2.Status__c = PlacementConstants.cancelledStatus;
			update placement2;

			Placement__c placement2Status = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement2.Id];
			System.assertEquals(PlacementConstants.cancelledStatus, placement2Status.Status__c, 'Placement status should be cancelled');

			Dossier__c afterCancellationDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
						Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
						Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('No', afterCancellationDossier.Prof_liability_insurance_required__c, 'After cancellation, professional liability insurance should not be required');
			System.assertEquals('No', afterCancellationDossier.Business_liability_insurance_required__c, 'After cancellation, business liability insurance should not be required');
			System.assertEquals(0, afterCancellationDossier.Business_liability_min_incident_coverage__c, 'After cancellation, business liability min incident coverage should be 0');
			System.assertEquals(0, afterCancellationDossier.Business_liability_min_yearly_coverage__c, 'After cancellation, business liability min yearly coverage should be 0');
			System.assertEquals(0, afterCancellationDossier.Prof_liability_min_incident_coverage__c, 'After cancellation, professional liability min incident coverage should be 0');
			System.assertEquals(0, afterCancellationDossier.Prof_liability_min_yearly_coverage__c, 'After cancellation, professional liability min yearly coverage should be 0');

			placement2.Status__c = PlacementConstants.activeStatus;
			update placement2;

			placement2Status = [SELECT Id, Status__c FROM Placement__c WHERE Id = :placement2.Id];
			System.assertEquals(PlacementConstants.activeStatus, placement2Status.Status__c, 'Placement status should be active');

			Test.stopTest();

			Dossier__c afterUncancellationDossier = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
						Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
						Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
				FROM Dossier__c 
				WHERE Account__c = :vendor.Id
			];

			System.assertEquals('Yes (adequate)', afterUncancellationDossier.Prof_liability_insurance_required__c, 'After uncancellation, professional liability insurance should be adequate');
			System.assertEquals('Yes (minimum coverage)', afterUncancellationDossier.Business_liability_insurance_required__c, 'After uncancellation, business liability insurance should be required');
			System.assertEquals(250000, afterUncancellationDossier.Business_liability_min_incident_coverage__c, 'After uncancellation, business liability min incident coverage should be 250000');
			System.assertEquals(3000000, afterUncancellationDossier.Business_liability_min_yearly_coverage__c, 'After uncancellation, business liability min yearly coverage should be 3000000');
			System.assertEquals(150000, afterUncancellationDossier.Prof_liability_min_incident_coverage__c, 'After uncancellation, professional liability min incident coverage should be 150000');
			System.assertEquals(1200000, afterUncancellationDossier.Prof_liability_min_yearly_coverage__c, 'After uncancellation, professional liability min yearly coverage should be 1200000');
		}
	}

	@isTest
	static void testGetInsuranceRequirementsFromCustomer() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account customer = TestDataFactory.getAccount();
			customer.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			customer.Business_liability_insurance_required__c = 'Yes (adequate)';
			customer.Prof_liability_min_incident_coverage__c = 100000;
			customer.Prof_liability_min_yearly_coverage__c = 1000000;
			customer.Business_liability_min_incident_coverage__c = 200000;
			customer.Business_liability_min_yearly_coverage__c = 2000000;
			insert customer;

			Test.startTest();
			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Customer__c = customer.Id;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			insert placement;
			Test.stopTest();

			placement = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c
				FROM Placement__c
				WHERE Id = :placement.Id
			];

			System.assertEquals('Yes (minimum coverage)', placement.Prof_liability_insurance_required__c, 
				'Professional liability requirement should match customer');
			System.assertEquals('Yes (adequate)', placement.Business_liability_insurance_required__c,
				'Business liability requirement should match customer');
			System.assertEquals(100000, placement.Prof_liability_min_incident_coverage__c,
				'Professional liability incident coverage should match customer');
			System.assertEquals(1000000, placement.Prof_liability_min_yearly_coverage__c,
				'Professional liability yearly coverage should match customer');
			System.assertEquals(200000, placement.Business_liability_min_incident_coverage__c,
				'Business liability incident coverage should match customer');
			System.assertEquals(2000000, placement.Business_liability_min_yearly_coverage__c,
				'Business liability yearly coverage should match customer');
		}
	}

	@isTest
	static void testGetInsuranceRequirementsFromCustomerWhenAlreadySet() {
		User contractsUser = [SELECT Id FROM User WHERE Email = 'test.contractsuser@invalid.invalid'];
		System.runAs(contractsUser) {
			Account customer = TestDataFactory.getAccount();
			customer.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			customer.Business_liability_insurance_required__c = 'Yes (adequate)';
			customer.Prof_liability_min_incident_coverage__c = 100000;
			customer.Prof_liability_min_yearly_coverage__c = 1000000;
			customer.Business_liability_min_incident_coverage__c = 200000;
			customer.Business_liability_min_yearly_coverage__c = 2000000;
			insert customer;

			Test.startTest();
			Placement__c placement = TestDataFactory.getNPlacement();
			placement.Start_date__c = Date.today().addDays(-1);
			placement.Expected_end_date__c = Date.today().addDays(2);
			placement.Customer__c = customer.Id;
			placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
			placement.Business_liability_insurance_required__c = 'No';
			placement.Prof_liability_min_incident_coverage__c = 0;
			placement.Phase__c = 'New action';
			placement.Action__c = 'No action required';
			insert placement;
			Test.stopTest();

			placement = [
				SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
					Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c,
					Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c
				FROM Placement__c
				WHERE Id = :placement.Id
			];

			System.assertEquals('Yes (minimum coverage)', placement.Prof_liability_insurance_required__c, 
				'Professional liability requirement should not be updated');
			System.assertEquals('No', placement.Business_liability_insurance_required__c,
				'Business liability requirement should not be updated');
			System.assertEquals(0, placement.Prof_liability_min_incident_coverage__c,
				'Professional liability incident coverage should not be updated');
			System.assertEquals(1000000, placement.Prof_liability_min_yearly_coverage__c,
				'Professional liability yearly coverage should match customer');
			System.assertEquals(200000, placement.Business_liability_min_incident_coverage__c,
				'Business liability incident coverage should match customer');
			System.assertEquals(2000000, placement.Business_liability_min_yearly_coverage__c,
				'Business liability yearly coverage should match customer');
		}
	}
}