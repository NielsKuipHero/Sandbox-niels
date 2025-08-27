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
private class ValidationRuleTest {
    private static final String VALIDATION_RULES_JSON = '[' +
        '{' +
          '"name": "supplier_must_be_filled_or_mobile_email",' +
          '"id": "03d0X0000001VozQAE",' +
          '"object": "cxsrec__cxsCandidate__c",' +
          '"errorMessage": "Let op, je dient een mobiel nummer en mailadres in te voeren als de kandidaat niet via een leverancier binnenkomt.",' +
          '"errorDisplayLocation": "Top",' +
          '"formula": "ISBLANK(cxsrec__mobilePhone__c) &&  ISBLANK(  cxsrec__E_mail_address__c)\\r\\n&& ISBLANK(Supplier_contact__c)",' +
          '"errorDisplayField": null' +
        '},' +
        '{' +
          '"name": "Dit_is_geen_geldig_mailadres",' +
          '"id": "03dbg0000003jNBAAY",' +
          '"object": "cxsrec__cxsCandidate__c",' +
          '"errorMessage": "Dit lijkt me niet het mailadres van een kandidaat.",' +
          '"errorDisplayLocation": "Field",' +
          '"formula": "cxsrec__E_mail_address__c = \'contracts@hero.eu\' ||\\ncxsrec__E_mail_address__c = \'Megan.Wools@hero.eu\' ||\\ncxsrec__E_mail_address__c = \'Fenna.Wilcke@hero.eu\' ||\\ncxsrec__E_mail_address__c = \'lol@lol.lol\'",' +
          '"errorDisplayField": "cxsrec__E_mail_address__c"' +
        '},' +
        '{' +
          '"name": "Portal_phone_number",' +
          '"id": "03dbg00000048mzAAA",' +
          '"object": "cxsrec__cxsCandidate__c",' +
          '"errorMessage": "Validation_rule_portal_invalid_phone",' +
          '"errorDisplayLocation": "Top",' +
          '"formula": "IF(\\r\\n    NOT($Permission.Portal_user),\\r\\n    false,\\r\\n    NOT(\\r\\n        REGEX(cxsrec__Private_phone__c, \\"^\\\\\\\\+?[0-9]+(\\\\\\\\-[0-9]+)?$\\")\\r\\n    )\\r\\n)",' +
          '"errorDisplayField": null' +
        '}' +
      ']';

		@TestSetup
		static void makeData(){
			Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
			User adminUser = new User(
				FirstName = 'Test',
				LastName = 'Admin',
				Email = 'testadmin@test.com',
				Username = 'testadmin@test.com' + System.currentTimeMillis(),
				Alias = 'tadmin',
				EmailEncodingKey = 'UTF-8',
				LanguageLocaleKey = 'en_US',
				LocaleSidKey = 'en_US',
				TimeZoneSidKey = 'America/Los_Angeles',
				ProfileId = adminProfile.Id
			);
			insert adminUser;

			PermissionSet customPermissionSet = [SELECT Id FROM PermissionSet WHERE Name = 'Hero_portal_access' LIMIT 1];
			insert new PermissionSetAssignment(
				AssigneeId = adminUser.Id,
				PermissionSetId = customPermissionSet.Id
			);

		}

		@isTest
		static void testSetFieldValue() {
			// Create a sample ValidationRule with a formula that references fields
			Map<String, Object> ruleMap = new Map<String, Object>{
				'name' => 'Test Rule',
				'id' => '00X000000000000002',
				'object' => 'Contact',
				'errorMessage' => 'Test Error Message',
				'errorDisplayLocation' => 'Contact.Name',
				'errorDisplayField' => 'Name',
				'formula' => 'AND(Account.Name == \'Test Account\', Dossier__r.Active_or_future_placements_count__c == 0)'
			};
			ValidationRule validationRule = new ValidationRule(ruleMap);

			Account a = new Account(
				Name = 'Test Account'
			);
			insert a;

			// Create a Contact record with only the FirstName populated
			Contact contact = new Contact();
			contact.FirstName = 'Test';
			contact.LastName = 'Contact';
			contact.Email = 'test@test.com';
			contact.Phone = '0612345678';
			contact.AccountId = a.Id;
			insert contact;

			List<Dossier__c> dossiers = [SELECT Id FROM Dossier__c WHERE Professional__c = :contact.Id];
			Dossier__c dossier = dossiers[0];
			dossier.Active_or_future_placements_count__c = 0;
			update dossier;

			// Call the private method addMissingFieldsToRecord using reflection
			Contact updatedContact = (Contact)validationRule.addMissingFieldsToRecord(contact);
			System.debug('updatedContact: ' + updatedContact);

			// Verify that the missing fields (Email and Phone) are added to the record
			System.assertEquals('test@test.com', updatedContact.Email);
			System.assertEquals('Test Account', updatedContact.Account.Name);
			System.assertEquals(0, updatedContact.Dossier__r.Active_or_future_placements_count__c);
		}
    
		@isTest
		static void testParseFormula() {
			User user = [SELECT Id FROM User WHERE Email = 'testadmin@test.com' LIMIT 1];
			System.runAs(user) {
				List<ValidationRule> validationRules = ValidationRule.parseJson(VALIDATION_RULES_JSON);

				System.assert(validationRules.size() == 3);
				System.assert(validationRules[0].validationName == 'supplier_must_be_filled_or_mobile_email');
				System.assert(validationRules[1].validationName == 'Dit_is_geen_geldig_mailadres');
				System.assert(validationRules[2].validationName == 'Portal_phone_number');

				Contact contact = new Contact();
				contact.FirstName = 'Test';
				contact.LastName = 'Contact';
				contact.Email = 'test@test.com';
				contact.Phone = '0612345678';
				insert contact;

				cxsrec__cxsCandidate__c candidate = new cxsrec__cxsCandidate__c();
				candidate.cxsrec__E_mail_address__c = 'test@test.com';
				candidate.cxsrec__Private_phone__c = 'G';
				candidate.Supplier_contact__c = contact.Id;
				
				ValidationRule portalPhoneNumberRule = validationRules[2];
				System.assertEquals(true, portalPhoneNumberRule.hasValidationError(candidate), 'Candidate phone number should not be valid');

				candidate.cxsrec__Private_phone__c = '+31612345678';
				System.assertEquals(false, portalPhoneNumberRule.hasValidationError(candidate), 'Candidate phone number should be valid');
			}
		}

		@isTest 
		public static void testGetMissingFields() {
			// Create a sample ValidationRule with a formula that references fields
			Map<String, Object> ruleMap = new Map<String, Object>{
				'name' => 'Test Rule',
				'id' => '00X000000000000002',
				'object' => 'Contact',
				'errorMessage' => 'Test Error Message',
				'errorDisplayLocation' => 'Contact.Name',
				'errorDisplayField' => 'Name',
				'formula' => 'ISBLANK(Email) || ISBLANK(Phone)'
			};
			ValidationRule validationRule = new ValidationRule(ruleMap);

			// Create a Contact record with only the FirstName populated
			Contact contact = new Contact();
			contact.FirstName = 'Test';
			contact.LastName = 'Contact';
			contact.Email = 'test@test.com';
			contact.Phone = '0612345678';
			insert contact;

			// Call the private method addMissingFieldsToRecord using reflection
			SObject updatedContact = validationRule.addMissingFieldsToRecord(contact);

			// Verify that the missing fields (Email and Phone) are added to the record
			System.assertEquals('test@test.com', updatedContact.get('Email'));
			System.assertEquals('0612345678', updatedContact.get('Phone'));
		}
}