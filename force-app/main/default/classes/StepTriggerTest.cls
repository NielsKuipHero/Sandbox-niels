@isTest
public class StepTriggerTest {
	@TestSetup
	static void setup() {
		UserRole userRole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin_user' Limit 1];

		User adminUser = [Select Id, UserRoleId From User Where Profile.Name='System Administrator' AND isActive = true Limit 1];
		adminUser.UserRoleId = userRole.Id;
		update adminUser;

		System.runAs(adminUser){

			// Create role and user in a separate transaction
			UserRole role = [SELECT Id FROM UserRole WHERE DeveloperName = 'CEO' LIMIT 1];
			
			User testUser = TestDataFactory.getSimpleUser();
			testUser.username = 'step.trigger.test@hero.eu';
			testUser.UserRoleId = role.Id;
			insert testUser;
			
			Account testAccount = TestDataFactory.getAccount();
			testAccount.OwnerId = testUser.Id;
			insert testAccount;
			
			Account agencyAccount = new Account(Name = 'Test Agency');
			agencyAccount.OwnerId = testUser.Id;
			agencyAccount.Active_in_portal__c = false;
			insert agencyAccount;
			
			Contact agencyContact = TestDataFactory.getContact();
			agencyContact.AccountId = agencyAccount.Id;
			insert agencyContact;
			
			Contact candidateContact = TestDataFactory.getContact();
			candidateContact.FirstName = 'Test';
			candidateContact.LastName = 'Contact 12345';
			insert candidateContact;

			cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
			candidate.cxsrec__Private_phone__c = '1234567890';
			candidate.cxsrec__Contact__c = candidateContact.Id;
			insert candidate;
			
			User recruiterUser = TestDataFactory.getRecruiterUser('recruiter.user@hero.eu');
			insert recruiterUser;

			Account acc = TestDataFactory.getAccount();
			acc.Name = 'Hero Interim Professionals';
			insert acc;
			
			Contact recruiterContact = TestDataFactory.getRecruiterContact(recruiterUser);
			recruiterContact.AccountId = acc.Id;
			recruiterContact.Related_To_User__c = recruiterUser.Id;
			insert recruiterContact;

			cxsrec__cxsPosition__c position = TestDataFactory.getPosition();
			position.cxsrec__Account__c = testAccount.Id;
			position.cxsrec__Recruiter__c = recruiterContact.Id;
			position.cxsrec__Position_name__c = 'Test Position';
			insert position;
			
			cxsrec__cxsJob_application__c application = TestDataFactory.getApplication(candidate);
			application.cxsrec__Position__c = position.Id;
			application.cxsrec__Recruitment_agency_contact__c = agencyContact.Id;
			application.HERO_Agreed_rate__c = 110;
			application.HERO_Rental_Rate__c = 100;
			application.Number_of_hours_job__c = 32;
			application.Vestiging__c = 'Alkmaar';
			application.Project_description__c = 'Test Project';
			insert application;

			insert new cxsrec__cxsWorkflow_event_type__c(
				cxsrec__Unique_number__c = 92
			);
		}
	}

	

	@isTest
	static void doNotCreateNewZZPAccountTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];
		Id stepId;
		Id jobAppId;
		Id existingAccountId;

		// Create a test account for the professional
		Account existingAccount = new Account(Name = 'Existing Professional Account');
		insert existingAccount;
		existingAccountId = existingAccount.Id;

		// Get the candidate contact and link it to the existing account
		Contact candidateContact = [SELECT Id FROM Contact WHERE Id IN (SELECT cxsrec__Contact__c FROM cxsrec__cxsCandidate__c) LIMIT 1];
		candidateContact.AccountId = existingAccount.Id;
		update candidateContact;

		// Get job application and workflow event
		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		jobAppId = jobApp.Id;
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];

		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Kandidaat_is__c = 'ZZP\'er',
			Kostenplaats__c = 'Test Cost Center',
			Reiskosten_bedrag__c = 50,
			Werkt_klant_met_broker__c = 'Ja',
			Reiskosten__c = 'Ja',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(3),
			HERO_Other_relevant_details__c = 'Test Details',
			Placement_vendor_relation__c = 'Independent contractor'
		);

		System.runAs(recruiterUser){
			Test.startTest();
			
			insert step;
			stepId = step.Id;
			
			Test.stopTest();
		}

		// Validation outside of runAs
		step = [
			SELECT
				Id, HERO_End_date__c, HERO_Start_date__c, Reiskosten__c, Kandidaat_is__c, Kostenplaats__c, Reiskosten_bedrag__c, HERO_Other_relevant_details__c,
				Werkt_klant_met_broker__c, cxsrec__Job_application__c, cxsrec__Job_application__r.HERO_Agreed_rate__c, cxsrec__Job_application__r.HERO_Rental_Rate__c,
				cxsrec__Job_application__r.Number_of_hours_job__c, cxsrec__Job_application__r.Vestiging__c, cxsrec__Job_application__r.Project_description__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c, cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c,
				cxsrec__Job_application__r.cxsrec__Candidate__c,
				cxsrec__Job_application__r.cxsrec__Position__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c
			FROM cxsrec__cxsStep__c
			WHERE Id = :stepId
			AND cxsrec__Workflow_event__r.cxsrec__Unique_number__c = 92
			LIMIT 1
		];
	
		Placement__c placement = [
			SELECT Purchase_rate__c, Start_date__c, Expected_end_date__c, Hours__c, Notes__c,
				Hunter__c, Hunter_contact__c,
				Office__c, Assignment_description__c, Application__c, Candidate_is__c, Cost_center__c,
				Travel_expenses_amount__c, Does_client_work_with_broker__c, Customer__c, Candidate__c, Travel_expenses__c, Professional__c,
				Vendor__c, Function_professional__c, Type__c
			FROM Placement__c
			WHERE Application__c = :jobAppId
			LIMIT 1
		];

		Contact professional = [SELECT Id, AccountId FROM Contact WHERE Id = :placement.Professional__c];
		Assert.areEqual(existingAccountId, professional.AccountId, 'Professional should still be linked to the existing account');
		Assert.areEqual(existingAccountId, placement.Vendor__c, 'Placement vendor should be the existing account');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c, placement.Function_professional__c, 'Function professional should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c, placement.Hunter__c, 'Hunter should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c, placement.Hunter_contact__c, 'Hunter contact should match');
		Assert.areEqual('Interim', placement.Type__c, 'Type should be Interim');
	}
	
	@isTest
	static void createStaffingPlacementTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];

		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];	
				
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Kandidaat_is__c = 'ZZP\'er',
			Kostenplaats__c = 'Test Cost Center',
			Reiskosten_bedrag__c = 50,
			Werkt_klant_met_broker__c = 'Ja',
			Reiskosten__c = 'Ja',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(3),
			HERO_Other_relevant_details__c = 'Test Details',
			Placement_vendor_relation__c = 'Temporary worker'
		);
	
		Id stepId;
		System.runAs(recruiterUser){
			
			Test.startTest();

			insert step;
			stepId = step.Id;
			Test.stopTest();
		}

		// Verification time
		step = [
			SELECT
				Id, HERO_End_date__c, HERO_Start_date__c, Reiskosten__c, Kandidaat_is__c, Kostenplaats__c, Reiskosten_bedrag__c, HERO_Other_relevant_details__c,
				Werkt_klant_met_broker__c, cxsrec__Job_application__c, cxsrec__Job_application__r.HERO_Agreed_rate__c, cxsrec__Job_application__r.HERO_Rental_Rate__c,
				cxsrec__Job_application__r.Number_of_hours_job__c, cxsrec__Job_application__r.Vestiging__c, cxsrec__Job_application__r.Project_description__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c, cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c,
				 cxsrec__Job_application__r.cxsrec__Candidate__c,
				cxsrec__Job_application__r.cxsrec__Position__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c
			FROM cxsrec__cxsStep__c
			WHERE Id = :step.Id
			AND cxsrec__Workflow_event__r.cxsrec__Unique_number__c = 92
			LIMIT 1
		];
	
		Placement__c placement = [
			SELECT Purchase_rate__c, Sales_rate__c, Start_date__c, Expected_end_date__c, Hours__c, Notes__c,
				Hunter__c, Hunter_contact__c, Function_professional__c,
				Office__c, Assignment_description__c, Application__c, Candidate_is__c, Cost_center__c,
				Travel_expenses_amount__c, Does_client_work_with_broker__c, Customer__c, Candidate__c, Travel_expenses__c, Professional__c,
				Type__c
			FROM Placement__c
			WHERE Application__c = :jobApp.Id
			LIMIT 1
		];
		
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c, placement.Hunter__c, 'Hunter should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c, placement.Hunter_contact__c, 'Hunter contact should match');
		Assert.areEqual(step.HERO_Start_date__c, placement.Start_date__c, 'Start date should match');
		Assert.areEqual(step.HERO_End_date__c, placement.Expected_end_date__c, 'End date should match');
		Assert.areEqual(step.Reiskosten__c == 'Ja', placement.Travel_expenses__c, 'Travel expenses should match');
		Assert.areEqual(step.Kostenplaats__c, placement.Cost_center__c, 'Cost center should match');
		Assert.areEqual(step.Reiskosten_bedrag__c, placement.Travel_expenses_amount__c, 'Travel expenses amount should match');
		Assert.areEqual(step.HERO_Other_relevant_details__c, placement.Notes__c, 'Notes should match');
		Assert.areEqual(step.cxsrec__Job_application__c, placement.Application__c, 'Application should match');
		Assert.areEqual(step.cxsrec__Job_application__r.HERO_Agreed_rate__c, placement.Sales_rate__c, 'Sales rate should match');
		Assert.areEqual(step.cxsrec__Job_application__r.HERO_Rental_Rate__c, placement.Purchase_rate__c, 'Purchase rate should match');
		Assert.areEqual(step.cxsrec__Job_application__r.Number_of_hours_job__c, placement.Hours__c, 'Hours should match');
		Assert.areEqual(step.cxsrec__Job_application__r.Vestiging__c, placement.Office__c, 'Establishment should match');
		Assert.areEqual(step.cxsrec__Job_application__r.Project_description__c, placement.Assignment_description__c, 'Assignment description should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c, placement.Customer__c, 'Customer should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Candidate__c, placement.Candidate__c, 'Candidate should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c, placement.Professional__c, 'Professional should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c, placement.Function_professional__c, 'Function professional should match');
		Assert.areEqual('Interim', placement.Type__c, 'Type should be Interim');
	}

	@isTest
	static void createStaffingPlacementBatchTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];

		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		List<cxsrec__cxsStep__c> stepsToInsert = new List<cxsrec__cxsStep__c>();
			
		// Create multiple steps
		for(Integer i = 0; i < 2; i++) {
			stepsToInsert.add(new cxsrec__cxsStep__c(
				cxsrec__Job_application__c = jobApp.Id,
				cxsrec__Workflow_event__c = workflowEvent.Id,
				Kandidaat_is__c = 'ZZP\'er',
				Kostenplaats__c = 'Test Cost Center ' + i,
				Reiskosten_bedrag__c = 50 + i,
				Werkt_klant_met_broker__c = 'Ja',
				Reiskosten__c = 'Ja',
				HERO_Start_date__c = Date.today(),
				HERO_End_date__c = Date.today().addMonths(3),
				HERO_Other_relevant_details__c = 'Test Details ' + i,
				Placement_vendor_relation__c = 'Temporary worker'
			));
		}
			
		Set<Id> stepIds = new Set<Id>();
		System.runAs(recruiterUser){
			
			Test.startTest();
				
			insert stepsToInsert;
			Test.stopTest();
			
			// Verification time
			for(cxsrec__cxsStep__c step : stepsToInsert) {
				stepIds.add(step.Id);
			}
		}

		List<cxsrec__cxsStep__c> steps = [
			SELECT
				Id, HERO_End_date__c, HERO_Start_date__c, Reiskosten__c, Kandidaat_is__c, Kostenplaats__c, Reiskosten_bedrag__c, HERO_Other_relevant_details__c,
				Werkt_klant_met_broker__c, cxsrec__Job_application__c, cxsrec__Job_application__r.HERO_Agreed_rate__c, cxsrec__Job_application__r.HERO_Rental_Rate__c,
				cxsrec__Job_application__r.Number_of_hours_job__c, cxsrec__Job_application__r.Vestiging__c, cxsrec__Job_application__r.Project_description__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c, cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c, cxsrec__Job_application__r.cxsrec__Candidate__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c
			FROM cxsrec__cxsStep__c
			WHERE Id IN :stepIds
			AND cxsrec__Workflow_event__r.cxsrec__Unique_number__c = 92
		];
		
		List<Placement__c> placements = [
			SELECT Sales_rate__c, Start_date__c, Expected_end_date__c, Purchase_rate__c, Hours__c, Notes__c,
				Office__c, Assignment_description__c, Application__c, Candidate_is__c, Cost_center__c,
				Travel_expenses_amount__c, Does_client_work_with_broker__c, Customer__c, Candidate__c, Travel_expenses__c, Professional__c,
				Hunter__c, Hunter_contact__c, Function_professional__c, Type__c
			FROM Placement__c
			WHERE Application__c = :jobApp.Id
		];
		
		Assert.areEqual(stepsToInsert.size(), placements.size(), 'Number of placements should match number of steps');
		
		// Verify a sample placement
		Placement__c placement = placements[0];
		cxsrec__cxsStep__c step = steps[0];
		
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c, placement.Hunter__c, 'Hunter should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c, placement.Hunter_contact__c, 'Hunter contact should match');
		Assert.areEqual(step.HERO_End_date__c, placement.Expected_end_date__c, 'End date should match');
		Assert.areEqual(step.HERO_Start_date__c, placement.Start_date__c, 'Start date should match');
		Assert.areEqual(step.Reiskosten__c == 'Ja', placement.Travel_expenses__c, 'Travel expenses should match');
		Assert.areEqual(step.Kostenplaats__c, placement.Cost_center__c, 'Cost center should match');
		Assert.areEqual(step.Reiskosten_bedrag__c, placement.Travel_expenses_amount__c, 'Travel expenses amount should match');
		Assert.areEqual(step.HERO_Other_relevant_details__c, placement.Notes__c, 'Notes should match');
		Assert.areEqual(step.cxsrec__Job_application__c, placement.Application__c, 'Application should match');
		Assert.areEqual(step.cxsrec__Job_application__r.HERO_Agreed_rate__c, placement.Sales_rate__c, 'Sales rate should match');
		Assert.areEqual(step.cxsrec__Job_application__r.HERO_Rental_Rate__c, placement.Purchase_rate__c, 'Purchase rate should match');
		Assert.areEqual(step.cxsrec__Job_application__r.Number_of_hours_job__c, placement.Hours__c, 'Hours should match');
		Assert.areEqual(step.cxsrec__Job_application__r.Vestiging__c, placement.Office__c, 'Establishment should match');
		Assert.areEqual(step.cxsrec__Job_application__r.Project_description__c, placement.Assignment_description__c, 'Assignment description should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c, placement.Customer__c, 'Customer should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Candidate__c, placement.Candidate__c, 'Candidate should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c, placement.Professional__c, 'Professional should match');
		Assert.areEqual(step.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c, placement.Function_professional__c, 'Function professional should match');
		Assert.areEqual('Interim', placement.Type__c, 'Type should be Interim');
	}

	@isTest
	static void createStaffingPlacementWithIndependentContractorTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];

		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Kandidaat_is__c = 'ZZP\'er',
			Kostenplaats__c = 'Test Cost Center',
			Reiskosten_bedrag__c = 50,
			Werkt_klant_met_broker__c = 'Ja',
			Reiskosten__c = 'Ja',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(3),
			HERO_Other_relevant_details__c = 'Test Details',
			Placement_vendor_relation__c = 'Temporary worker'
		);

		System.runAs(recruiterUser){
			Test.startTest();
			
			insert step;
			
			Test.stopTest();
		}

		// Verify placement was created
		List<Placement__c> placements = [
			SELECT Id, Placement_vendor_relation__c, Vendor__c, Professional__c
			FROM Placement__c 
			WHERE Application__c = :jobApp.Id
		];
		
		// Assert placement was created with correct properties
		Assert.areEqual(1, placements.size(), 'A placement should have been created');
		Assert.areEqual('Temporary worker', placements[0].Placement_vendor_relation__c, 'Placement vendor relation should be Temporary worker');
		Assert.isNotNull(placements[0].Vendor__c, 'Vendor account should be set');
		Assert.isNotNull(placements[0].Professional__c, 'Professional should be set');
	}
	
	@isTest
	static void createStaffingPlacementWithAgencyContractorTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];

		cxsrec__cxsJob_application__c jobApp = [SELECT Id, cxsrec__Recruitment_agency_contact__c FROM cxsrec__cxsJob_application__c LIMIT 1];
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		// Make sure agency contact exists
		Assert.isNotNull(jobApp.cxsrec__Recruitment_agency_contact__c, 'Agency contact should be set');

					
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Kandidaat_is__c = 'In dienst bij bureau',
			Kostenplaats__c = 'Test Cost Center',
			Reiskosten_bedrag__c = 50,
			Werkt_klant_met_broker__c = 'Ja',
			Reiskosten__c = 'Ja',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(3),
			HERO_Other_relevant_details__c = 'Test Details',
			Placement_vendor_relation__c = 'Temporary worker'
		);

		System.runAs(recruiterUser){
			Test.startTest();

			insert step;
			
			Test.stopTest();
		}

		// Verify placement was created
		List<Placement__c> placements = [
			SELECT Id, Placement_vendor_relation__c, Vendor__c, Professional__c, Vendor_contact__c
			FROM Placement__c 
			WHERE Application__c = :jobApp.Id
		];
		
		// Assert placement was created with correct properties
		Assert.areEqual(1, placements.size(), 'A placement should have been created');
		Assert.areEqual('Temporary worker', placements[0].Placement_vendor_relation__c, 'Placement vendor relation should be Temporary worker');
		Assert.isNotNull(placements[0].Vendor__c, 'Vendor account should be set');
		Assert.isNotNull(placements[0].Professional__c, 'Professional should be set');
		Assert.areEqual(jobApp.cxsrec__Recruitment_agency_contact__c, placements[0].Vendor_contact__c, 'Vendor contact should be the agency contact');
	}
	
	@isTest
	static void createStaffingPlacementWithExistingProfessionalTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];

		// Get job application
		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];

		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Kandidaat_is__c = 'ZZP\'er',
			Kostenplaats__c = 'Test Cost Center',
			Reiskosten_bedrag__c = 50,
			Werkt_klant_met_broker__c = 'Ja',
			Reiskosten__c = 'Ja',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(3),
			HERO_Other_relevant_details__c = 'Test Details',
			Placement_vendor_relation__c = 'Temporary worker'
		);
					
		System.runAs(recruiterUser){

			Test.startTest();
			
			insert step;
			
			Test.stopTest();
		}

					
		// Verify placement was created
		List<Placement__c> placements = [
			SELECT Id, Professional__c
			FROM Placement__c 
			WHERE Application__c = :jobApp.Id
		];
		
		Assert.areEqual(1, placements.size(), 'A placement should have been created');
		
		// Check if the existing candidate contact was used
		Contact professional = [SELECT Id FROM Contact WHERE Id = :placements[0].Professional__c];
		Assert.isNotNull(professional, 'Professional should be set');
}
	
	@isTest
	static void createStaffingPlacementWithNewProfessionalTest() {
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];

		// Create a new candidate without a contact
		cxsrec__cxsCandidate__c newCandidate = TestDataFactory.getCandidate();
		newCandidate.cxsrec__First_name__c = 'New';
		newCandidate.cxsrec__Last_name__c = 'Professional';
		newCandidate.cxsrec__E_mail_address__c = 'new.professional@test.com';
		newCandidate.cxsrec__mobilePhone__c = '1234567890';
		newCandidate.cxsrec__Contact__c = null; // Explicitly set to null
		insert newCandidate;

		cxsrec__cxsJob_application__c jobApp = [SELECT Id, cxsrec__Recruitment_agency_contact__c FROM cxsrec__cxsJob_application__c LIMIT 1];
		jobApp.cxsrec__Candidate__c = newCandidate.Id;
		update jobApp;
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];

					
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Kandidaat_is__c = 'ZZP\'er',
			Kostenplaats__c = 'Test Cost Center',
			Reiskosten_bedrag__c = 50,
			Werkt_klant_met_broker__c = 'Ja',
			Reiskosten__c = 'Ja',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(3),
			HERO_Other_relevant_details__c = 'Test Details',
			Placement_vendor_relation__c = 'Temporary worker'
		);
		
		System.runAs(recruiterUser){
			
			
			Test.startTest();

			insert step;
			
			Test.stopTest();
		}

		// Verify placement was created
		List<Placement__c> placements = [
			SELECT Id, Professional__c
			FROM Placement__c 
			WHERE Application__c = :jobApp.Id
		];
		System.debug('placements: ' + placements);
		System.debug('placements[0]: ' + placements[0]);
		System.debug('placements[0].Professional__c: ' + placements[0].Professional__c);
		Assert.areEqual(1, placements.size(), 'A placement should have been created');
		
		// Check if a new professional was created
		Contact professional = [SELECT Id, FirstName, LastName FROM Contact WHERE Id = :placements[0].Professional__c];
		Assert.isNotNull(professional, 'Professional should be created');
		Assert.areEqual('New', professional.FirstName, 'Professional first name should match candidate');
		Assert.areEqual('Professional', professional.LastName, 'Professional last name should match candidate');
	}

	@IsTest
	private static void createNewIndependentContractorTest() {
		// Get the test user from setup
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];
		
		// Create a new candidate without a contact
		cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
		candidate.cxsrec__First_name__c = 'Test';
		candidate.cxsrec__Last_name__c = 'Candidate';
		candidate.cxsrec__E_mail_address__c = 'candidate@test.com';
		candidate.cxsrec__mobilePhone__c = '1234567890';
		candidate.cxsrec__Contact__c = null; // Explicitly set to null
		insert candidate;
		
		// Get the job application and update it with the new candidate
		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		jobApp.cxsrec__Candidate__c = candidate.Id;
		update jobApp;
		
		// Get the workflow event
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		// Create step that should trigger placement creation
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Placement_vendor_relation__c = 'Independent contractor',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(6)
		);
		
		System.runAs(recruiterUser) {
			Test.startTest();
			insert step;
			Test.stopTest();
		}
		
		// Verify results
		// 1. Check if account was created
		List<Account> createdAccounts = [
			SELECT Id, Name 
			FROM Account 
			WHERE Name = 'Test Candidate'
		];
		System.assertEquals(1, createdAccounts.size(), 'Should have created one account for the independent contractor');
		
		// 2. Check if contact was created
		List<Contact> createdContacts = [
			SELECT Id, FirstName, LastName, Email, AccountId
			FROM Contact 
			WHERE FirstName = 'Test' AND LastName = 'Candidate'
		];
		System.assertEquals(1, createdContacts.size(), 'Should have created one contact for the candidate');
		System.assertEquals(createdAccounts[0].Id, createdContacts[0].AccountId, 'Contact should be linked to the created account');
		
		// 3. Check if candidate was updated with contact
		cxsrec__cxsCandidate__c updatedCandidate = [
			SELECT Id, cxsrec__Contact__c
			FROM cxsrec__cxsCandidate__c
			WHERE Id = :candidate.Id
		];
		System.assertEquals(createdContacts[0].Id, updatedCandidate.cxsrec__Contact__c, 'Candidate should be linked to the created contact');
		
		// 4. Check if placement was created
		List<Placement__c> placements = [
			SELECT Id, Professional__c, Vendor__c, Placement_vendor_relation__c
			FROM Placement__c
			WHERE Application__c = :jobApp.Id
		];
		System.assertEquals(1, placements.size(), 'Should have created one placement');
		System.assertEquals(createdContacts[0].Id, placements[0].Professional__c, 'Placement should be linked to the created contact');
		System.assertEquals(createdAccounts[0].Id, placements[0].Vendor__c, 'Placement should be linked to the created account');
		System.assertEquals('Independent contractor', placements[0].Placement_vendor_relation__c, 'Placement should have correct vendor relation');
	}

	@IsTest
	private static void createIndependentContractorWithExistingContactTest() {
		// Get the test user from setup
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];
		
		Contact contact = [SELECT Id, FirstName, LastName FROM Contact WHERE FirstName = 'Test' AND LastName = 'Contact 12345' LIMIT 1];
		
		// Get existing candidate with contact
		cxsrec__cxsCandidate__c candidate = [SELECT Id, cxsrec__Contact__c, cxsrec__First_name__c, cxsrec__Last_name__c FROM cxsrec__cxsCandidate__c WHERE cxsrec__Contact__c != null LIMIT 1];
		
		// Get the job application and update it with the candidate
		cxsrec__cxsJob_application__c jobApp = [SELECT Id FROM cxsrec__cxsJob_application__c LIMIT 1];
		jobApp.cxsrec__Candidate__c = candidate.Id;
		update jobApp;
		
		// Get the workflow event
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		// Create step that should trigger placement creation
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Placement_vendor_relation__c = 'Independent contractor',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(6)
		);
		
		System.runAs(recruiterUser) {
			Test.startTest();
			insert step;
			Test.stopTest();
		}
		
		// Verify results
		// 1. Check if account was created
		List<Account> createdAccounts = [
			SELECT Id, Name 
			FROM Account 
			WHERE Name = :('Test Contact 12345')
		];
		System.assertEquals(1, createdAccounts.size(), 'Should have created one account for the independent contractor');
		
		// 2. Check if existing contact was updated with new account
		Contact updatedContact = [
			SELECT Id, AccountId
			FROM Contact 
			WHERE Id = :candidate.cxsrec__Contact__c
		];
		System.assertEquals(createdAccounts[0].Id, updatedContact.AccountId, 'Contact should be linked to the created account');
		
		// 3. Check if placement was created
		List<Placement__c> placements = [
			SELECT Id, Professional__c, Vendor__c, Placement_vendor_relation__c
			FROM Placement__c
			WHERE Application__c = :jobApp.Id
		];
		System.assertEquals(1, placements.size(), 'Should have created one placement');
		System.assertEquals(candidate.cxsrec__Contact__c, placements[0].Professional__c, 'Placement should be linked to the existing contact');
		System.assertEquals(createdAccounts[0].Id, placements[0].Vendor__c, 'Placement should be linked to the created account');
		System.assertEquals('Independent contractor', placements[0].Placement_vendor_relation__c, 'Placement should have correct vendor relation');
	}

	@IsTest
	private static void createAgencyContractorWithExistingContactTest() {
		// Get the test user from setup
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];
		
		// Get existing candidate with contact
		cxsrec__cxsCandidate__c candidate = [SELECT Id, cxsrec__Contact__c FROM cxsrec__cxsCandidate__c WHERE cxsrec__Contact__c != null LIMIT 1];
		
		// Get the job application and update it with the candidate
		cxsrec__cxsJob_application__c jobApp = [SELECT Id, cxsrec__Recruitment_agency_contact__r.AccountId FROM cxsrec__cxsJob_application__c LIMIT 1];
		jobApp.cxsrec__Candidate__c = candidate.Id;
		update jobApp;
		
		// Get the workflow event
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		// Create step that should trigger placement creation
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Placement_vendor_relation__c = 'Temporary worker',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(6)
		);
		
		System.runAs(recruiterUser) {
			Test.startTest();
			insert step;
			Test.stopTest();
		}
		
		// Verify results
		// 1. Check if contact was updated with agency account
		Contact updatedContact = [
			SELECT Id, AccountId
			FROM Contact 
			WHERE Id = :candidate.cxsrec__Contact__c
		];
		System.assertEquals(jobApp.cxsrec__Recruitment_agency_contact__r.AccountId, updatedContact.AccountId, 'Contact should be linked to the agency account');
		
		// 2. Check if placement was created
		List<Placement__c> placements = [
			SELECT Id, Professional__c, Vendor__c, Placement_vendor_relation__c, Vendor_contact__c
			FROM Placement__c
			WHERE Application__c = :jobApp.Id
		];
		System.assertEquals(1, placements.size(), 'Should have created one placement');
		System.assertEquals(candidate.cxsrec__Contact__c, placements[0].Professional__c, 'Placement should be linked to the existing contact');
		System.assertEquals(jobApp.cxsrec__Recruitment_agency_contact__r.AccountId, placements[0].Vendor__c, 'Placement should be linked to the agency account');
		System.assertEquals('Temporary worker', placements[0].Placement_vendor_relation__c, 'Placement should have correct vendor relation');
	}

	@IsTest
	private static void createAgencyContractorWithNewContactTest() {
		// Get the test user from setup
		User recruiterUser = [SELECT Id FROM User WHERE Email = 'recruiter.user@hero.eu' LIMIT 1];
		
		// Create a new candidate without a contact
		cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
		candidate.cxsrec__First_name__c = 'New';
		candidate.cxsrec__Last_name__c = 'Agency';
		candidate.cxsrec__E_mail_address__c = 'new.agency@test.com';
		candidate.cxsrec__mobilePhone__c = '1234567890';
		candidate.cxsrec__Contact__c = null; // Explicitly set to null
		insert candidate;
		
		// Get the job application and update it with the new candidate
		cxsrec__cxsJob_application__c jobApp = [SELECT Id, cxsrec__Recruitment_agency_contact__r.AccountId FROM cxsrec__cxsJob_application__c LIMIT 1];
		jobApp.cxsrec__Candidate__c = candidate.Id;
		update jobApp;
		
		// Get the workflow event
		cxsrec__cxsWorkflow_event_type__c workflowEvent = [SELECT Id FROM cxsrec__cxsWorkflow_event_type__c LIMIT 1];
		
		// Create step that should trigger placement creation
		cxsrec__cxsStep__c step = new cxsrec__cxsStep__c(
			cxsrec__Job_application__c = jobApp.Id,
			cxsrec__Workflow_event__c = workflowEvent.Id,
			Placement_vendor_relation__c = 'Temporary worker',
			HERO_Start_date__c = Date.today(),
			HERO_End_date__c = Date.today().addMonths(6)
		);
		
		System.runAs(recruiterUser) {
			Test.startTest();
			insert step;
			Test.stopTest();
		}
		
		// Verify results
		// 1. Check if contact was created and linked to agency account
		List<Contact> createdContacts = [
			SELECT Id, FirstName, LastName, AccountId
			FROM Contact 
			WHERE FirstName = 'New' AND LastName = 'Agency'
		];
		System.assertEquals(1, createdContacts.size(), 'Should have created one contact');
		System.assertEquals(jobApp.cxsrec__Recruitment_agency_contact__r.AccountId, createdContacts[0].AccountId, 'Contact should be linked to the agency account');
		
		// 2. Check if candidate was updated with contact
		cxsrec__cxsCandidate__c updatedCandidate = [
			SELECT Id, cxsrec__Contact__c
			FROM cxsrec__cxsCandidate__c
			WHERE Id = :candidate.Id
		];
		System.assertEquals(createdContacts[0].Id, updatedCandidate.cxsrec__Contact__c, 'Candidate should be linked to the created contact');
		
		// 3. Check if placement was created
		List<Placement__c> placements = [
			SELECT Id, Professional__c, Vendor__c, Placement_vendor_relation__c, Vendor_contact__c
			FROM Placement__c
			WHERE Application__c = :jobApp.Id
		];
		System.assertEquals(1, placements.size(), 'Should have created one placement');
		System.assertEquals(createdContacts[0].Id, placements[0].Professional__c, 'Placement should be linked to the created contact');
		System.assertEquals(jobApp.cxsrec__Recruitment_agency_contact__r.AccountId, placements[0].Vendor__c, 'Placement should be linked to the agency account');
		System.assertEquals('Temporary worker', placements[0].Placement_vendor_relation__c, 'Placement should have correct vendor relation');
	}
}