@istest
public with sharing class TestDataFactory {
	public static Placement__c getNewPlacement() {
		Placement__c placement = new Placement__c();
		return placement;
	}

	public static SObject getSObject(String sObjectType, Map<String,Object> fieldValues) {
			Type sObjectTypeRef = Type.forName('Schema', sObjectType);
			SObject newSObject = (SObject) sObjectTypeRef.newInstance();
	
			for(String fieldName: fieldValues.keySet()) {
				newSObject.put(fieldName, fieldValues.get(fieldName));
			}
			
			return newSObject;
	}

    public static String getDateString(Date dateValue){
        DateTime dt = DateTime.newInstance(dateValue.year(), dateValue.month(), dateValue.day());
        return dt.format('yyyy-MM-dd');
    }
	
	public static Placement__c getFullPlacement(Boolean hasBroker, Boolean insertInDatabase){

        Map<String, Object> placementValues = new Map<String, Object>{
            'Business_Central_Number__c' => '12345',
            'Contract_Type__c' => 'SOW',
            'Type__c' => 'Interim',
            'Status__c' => 'Not started',
            'Start_date__c' => Date.today().addDays(10),
            'Expected_end_date__c' => Date.today().addDays(20),
            'Hours__c' => 40,
            'Time_registration_via__c' => 'Customer timesheet',
            'Purchase_rate__c' => 90,
            'Sales_rate__c' => 100,
            'New_purchase_rate__c' => 100,
            'New_sale_rate__c' => 110
        };

        if(!insertInDatabase){
            placementValues.put('Id', fflib_IDGenerator.generate(Placement__c.getSObjectType())); 
        }

        Placement__c placement = (Placement__c)getSObject('Placement__c', placementValues);

        Map<String, Object> contactValues = new Map<String, Object>{
            'FirstName' => 'Contact',
            'LastName' => 'Test',
            'Email' => 'test@test.nl'
        };

        if(!insertInDatabase){
            contactValues.put('Id', fflib_IDGenerator.generate(Contact.getSObjectType())); 
        }

        Contact contact = (Contact)TestDataFactory.getSObject('Contact', contactValues);

        if(insertInDatabase){
            insert contact;
            placement.Professional__c = contact.Id;
        }

        placement.Professional__r = contact;

        Map<String, Object> customerValues = new Map<String, Object>{
            'Name' => 'Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'CoC_number__c' =>'12345678',
            'VAT_registration_number__c' => 'NL123456789B01'
        };

        if(!insertInDatabase){
            customerValues.put('Id', fflib_IDGenerator.generate(Account.getSObjectType())); 
        }

        Account customer = (Account)TestDataFactory.getSObject('Account', customerValues);

        if(insertInDatabase){
            insert customer;
            placement.Customer__c = customer.Id;
        }

        placement.Customer__r = customer;

        Map<String, Object> vendorValues = new Map<String, Object>{
            'Name' => 'Vendor Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'NEN_code__c' => 'Independent contractor',
            'G_account_percentage__c' => '25%',
            'E_mail_selfbilling__c' => 'test@test.nl',
            'G_account__c' => '12345'
        };

        if(!insertInDatabase){
            vendorValues.put('Id', fflib_IDGenerator.generate(Account.getSObjectType())); 
        }

        Account vendor = (Account)TestDataFactory.getSObject('Account', vendorValues);

        if(insertInDatabase){
            insert vendor;
            placement.vendor__c = vendor.Id;
        }

        placement.vendor__r = vendor;

        Map<String, Object> purMarVendorValues = new Map<String, Object>{
            'Name' => 'Pur Mar Vendor Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'NEN_code__c' => 'Independent contractor',
            'G_account_percentage__c' => '25%',
            'E_mail_selfbilling__c' => 'test@test.nl',
            'G_account__c' => '12345'

        };

        if(!insertInDatabase){
            purMarVendorValues.put('Id', fflib_IDGenerator.generate(Account.getSObjectType())); 
        }

        Account purMarVendor = (Account)TestDataFactory.getSObject('Account', purMarVendorValues);

        if(insertInDatabase){
            insert purMarVendor;
            placement.Margin_only_vendor__c = purMarVendor.Id;
        }

        placement.Margin_only_vendor__r = purMarVendor;

        Map<String, Object> purMar2VendorValues = new Map<String, Object>{
            'Name' => 'Pur Mar 2 Vendor Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'NEN_code__c' => 'Independent contractor',
            'G_account_percentage__c' => '25%',
            'E_mail_selfbilling__c' => 'test@test.nl',
            'G_account__c' => '12345'

        };

        if(!insertInDatabase){
            purMar2VendorValues.put('Id', fflib_IDGenerator.generate(Account.getSObjectType())); 
        }

        Account purMar2Vendor = (Account)TestDataFactory.getSObject('Account', purMar2VendorValues);

        if(insertInDatabase){
            insert purMar2Vendor;
            placement.Margin_only_vendor_second__c = purMar2Vendor.Id;
        }

        placement.Margin_only_vendor_second__r = purMar2Vendor;

        Map<String, Object> administrationValues = new Map<String, Object>{
            'Business_Central_Name__c' => 'Administration Name'
        };

        if(!insertInDatabase){
            administrationValues.put('Id', fflib_IDGenerator.generate(Administration__c.getSObjectType())); 
        }

        Administration__c administration = (Administration__c)TestDataFactory.getSObject('Administration__c', administrationValues);

        if(insertInDatabase){
            insert administration;
            placement.Administration__c = administration.Id;
        }

        placement.Administration__r = administration;

        if(hasBroker){
            Map<String, Object> brokerValues = new Map<String, Object>{
                'Name' => 'Broker Account Name',
            	'BillingCity' => 'Wognum',
            	'BillingCountry' => 'NL',
            	'BillingPostalCode' => '1687 CL',
            	'BillingStreet' => 'Geert Scholtenslaan 9H',
                'CoC_number__c' =>'12345678',
                'VAT_registration_number__c' => 'NL123456789B01'
            };

            if(!insertInDatabase){
                brokerValues.put('Id', fflib_IDGenerator.generate(Account.getSObjectType())); 
            }

            Account broker = (Account)TestDataFactory.getSObject('Account', brokerValues);

            if(insertInDatabase){
                insert broker;
                placement.Broker__c = broker.Id;
            }

            placement.Broker__r = broker;
        }

        if(insertInDatabase){
             insert placement;
        }

        return placement;
    }

    public static Placement__c getFullPlacement(Boolean hasBroker){
        return TestDataFactory.getFullPlacement(hasBroker, false);
    }

	public static Placement__c getCompleteNPlacement(){
		Account customer = getAccount();
		customer.Name = 'Test Customer';
		customer.Name = 'Test Customer' + DeveloperUtils.getRandomString(8);
		insert customer;

		Account vendor = getAccount();
		vendor.Name = 'Test Vendor';
		vendor.Name = 'Test Vendor' + DeveloperUtils.getRandomString(8);
		insert vendor;

		Contact professional = getSimpleContact(vendor.Id);
		insert professional;

		Placement__c placement = new Placement__c();
		placement.Customer__c = customer.Id;
		placement.Professional__c = professional.Id;
		placement.Start_Date__c = Date.today();
		placement.End_Date__c = Date.today().addDays(30);
		placement.Vendor__c = vendor.Id;
		return placement;
	}
	

	public static Account getAccount() {
		Account acc = new Account();
		acc.Name = 'test'+ DeveloperUtils.getRandomString(12);
		return acc;
	}

	public static Account getCustomerAccount() {
		Account acc = new Account();
		acc.Name = DeveloperUtils.getRandomString(12);
		acc.Is_a_customer__c = true;
		return acc;
	}

	public static Account getVendorAccount() {
		Account acc = new Account();
		acc.Name = DeveloperUtils.getRandomString(12);
		acc.Is_a_vendor__c = true;
		insert acc;
		
		Contact contact = getSimpleContact(acc.Id);
		contact.AccountId = acc.Id;
		insert contact;
		
		acc.Point_of_contact_contracting__c = contact.Id;
		update acc;
		
		return acc;
	}

	public static Account getAccount(String name) {
		Account acc = new Account();
		acc.Name = name;

		return acc;
	}

	public static APXT_Redlining__Bundle_Clause__c getFullBundleClause(Id clauseBundleId, Double sortOrder) {
		APXT_Redlining__Clause__c clause = TestDataFactory.getClause();
		insert clause; 

		APXT_Redlining__Clause_Revision__c revisionClause = TestDataFactory.getClauseRevision();
		revisionClause.APXT_Redlining__Clause__c = clause.id;
		revisionClause.APXT_Redlining__Revision__c = 1;
		insert revisionClause;

		clause.APXT_Redlining__Latest_Revision__c = revisionClause.id;
		update clause;

		APXT_Redlining__Clause_Configuration__c config = TestDataFactory.getClauseConfig();
		config.APXT_Redlining__Clause__c = clause.id;
		insert config;

		APXT_Redlining__Bundle_Clause__c bundleClause = new APXT_Redlining__Bundle_Clause__c();
		bundleClause.APXT_Redlining__Clause_Bundle__c = clauseBundleId;
		bundleClause.APXT_Redlining__Order__c = sortOrder;
		bundleClause.APXT_Redlining__Clause__c = clause.Id;
		bundleClause.APXT_Redlining__Clause_Configuration__c = config.Id;
		insert bundleClause;
		
		return bundleClause;
	}

	public static List<APXT_Redlining__Clause_Bundle__c> getFullClauseBundleWithBundleClauses(Integer numBundles, Integer numClauses) {
		List<APXT_Redlining__Clause_Bundle__c> clauseBundles = new List<APXT_Redlining__Clause_Bundle__c>();

		for (Integer i = 0; i < numBundles; ++i) {
			APXT_Redlining__Clause_Bundle__c clauseBundle = new APXT_Redlining__Clause_Bundle__c();
			// add some stuff?
			insert clauseBundle;

			for (Integer j = 0; j < numClauses; ++j) {
				getFullBundleClause(clauseBundle.Id, j + 1);
			}

			clauseBundles.add(clauseBundle);
		}

        return clauseBundles;
    }

    public static Verkooprelatie__c getFullVerkoopRelatieNoPlacement(Integer numBundles, Integer numClauses) {
        Verkooprelatie__c verkoopRel = new Verkooprelatie__c();
    
		List<APXT_Redlining__Clause_Bundle__c> clauseBundles = getFullClauseBundleWithBundleClauses(numBundles, numClauses);
		verkoopRel.Raamovereenkomst_verkoop_clausule_set__c = clauseBundles[0].Id;
		verkoopRel.Deelovereenkomst_verkoop_clause_bundle__c = clauseBundles[1].Id;
        verkoopRel.Standaard_opzegtermijn_opdrachtgever__c = '4 weken';
        verkoopRel.Hoogte_Bedrijfsaansprakelijkheidsverz__c = 100.0;
        verkoopRel.Hoogte_Beroepsaansprakelijkheidsverz__c = 100.0;
        verkoopRel.Maximale_aansprakelijkheid__c = 100.0;
        verkoopRel.Standaard_betaaltermijn_brokering__c = '30 dagen';
        verkoopRel.Standaard_betaaltermijn_interim__c = '30 dagen';
        verkoopRel.Standaard_opzegtermijn_opdrachtgever__c = '1 week';
        verkoopRel.Standaard_opzegtermijn_opdrachtnemer__c = '0 dagen';
        verkoopRel.Urenregistratie_via__c = 'Yoobi';
        verkoopRel.Vereist_Type_Aansprakelijkheidsverz__c = 'Bedrijfs';
        verkoopRel.Specificatiemail_slottekst__c = 'Doei';
        verkoopRel.Welkomstmail_Tekst__c = 'Hallo';

        insert verkoopRel;

		return verkoopRel;
	}

	public static Inkooprelatie__c getFullInkoopRelatieNoPlacement(Integer numBundles, Integer numClauses) {
		Inkooprelatie__c inkoopRel = new Inkooprelatie__c();
		List<APXT_Redlining__Clause_Bundle__c> clauseBundles = getFullClauseBundleWithBundleClauses(numBundles, numClauses);
		inkoopRel.Modelovereenkomst_Clausule_Set__c = clauseBundles[0].Id;
		inkoopRel.Raamovereenkomst_inkoop_Clausule_Set__c = clauseBundles[1].Id;
		inkoopRel.Deelovereenkomst_inkoop_clause_bundle__c = clauseBundles[2].Id;
		inkoopRel.Leverancierstype__c = 'Onderneming';
		inkoopRel.Status__c = 'Actief';

		insert inkoopRel;

		return inkoopRel;
	}

	public static Inkooprelatie__c getFullInkoopRelatieNoPlacementNoBundles() {
		Inkooprelatie__c inkoopRel = new Inkooprelatie__c();

		insert inkoopRel;

        return inkoopRel;
    }

    public static Conga_Contract__c getInkoopContractNoContact() {
        Conga_Contract__c contract = new Conga_Contract__c();
        contract.Type__c = 'Inkoop';
        contract.Status__c = 'Concept';

		return contract;
	}

	public static Conga_Contract__c getVerkoopContractNoContact() {
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Verkoop';
		contract.Status__c = 'Concept';

		return contract;
	}

	public static Conga_Contract__c getContractNoType() {
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Status__c = 'Concept';
		return contract;
	}

	public static Conga_Contract__c getInkoopContractNoBundles() {
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Inkoop';
		contract.Status__c = 'Concept';

		contract.Inkooprelatie__c = getFullInkoopRelatieNoPlacementNoBundles().Id;
		return contract;
	}

	public static Conga_Contract__c getInkoopContractNoClauses() {
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Inkoop';
		contract.Status__c = 'Concept';

		contract.Inkooprelatie__c = getFullInkoopRelatieNoPlacement(3, 0).Id;
		return contract;
	}

	public static Conga_Contract__c getFullInkoopContractEmptyClauseBundle() {
		Integer numBundles = 3;
		Integer numClauses = 0;
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Inkoop';
		contract.Status__c = 'Concept';

		contract.Inkooprelatie__c = getFullInkoopRelatieNoPlacement(numBundles, numClauses).Id;
		return contract;
	}

	public static Conga_Contract__c getFullInkoopContractNoPlacement() {
		Integer numBundles = 3;
		Integer numClauses = 2;
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Inkoop';
		contract.Status__c = 'Concept';

		contract.Inkooprelatie__c = getFullInkoopRelatieNoPlacement(numBundles, numClauses).Id;
		return contract;
	}

	public static Conga_Contract__c getFullInkoopContractHeroPremium() {
		Conga_Contract__c contract = getFullInkoopContractNoPlacement();

		cxsrec__Placement__c p = getPlacement();
		p.Hero_premium_fee__c = 5;
		
		insert p;
		contract.Plaatsing__c = p.Id;
		return contract;
	}

    public static Conga_Contract__c getFullVerkoopContract() {
		Integer numBundles = 2;
		Integer numClauses = 2;
		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Verkoop';
		contract.Status__c = 'Concept';

		contract.Verkooprelatie__c = getFullVerkoopRelatieNoPlacement(numBundles, numClauses).Id;
		cxsrec__Placement__c p = getPlacement();
		insert p;
		contract.Plaatsing__c = p.Id;

		return contract;
	}

	public static User getVendorContactUser(String emailAddress) {
		Account account = new Account();
		account.Name = 'Test Account ' + String.valueOf(Math.random());
		insert account;

		Contact contact = new Contact();
		contact.FirstName = 'Vendor' + String.valueOf(Math.random());
		contact.LastName = 'Contact' + String.valueOf(Math.random());
		contact.AccountId = account.Id;
		insert contact;

        User user = new User();
        user.FirstName = contact.FirstName;
        user.LastName = contact.LastName;
        user.Email = emailAddress != null ? emailAddress : 'vendor.contact.user@hero.eu.invalid';
        user.Username = emailAddress != null ? emailAddress : 'vendor.contact.user@hero.eu.invalid';
        user.Alias = 'VCU';
        user.CommunityNickname = 'VendorContactUser' + String.valueOf(Math.random());
        user.ContactId = contact.Id;
        user.ProfileId = [SELECT Id FROM Profile WHERE Name = 'Vendor Contact Portal Plus' LIMIT 1].Id;
        user.TimeZoneSidKey = 'Europe/Amsterdam';
        user.LocaleSidKey = 'nl_NL';
        user.EmailEncodingKey = 'UTF-8';
        user.LanguageLocaleKey = 'nl_NL';
        
        return user;
    }

	public static User getProfessionalUser(String emailAddress) {
		Account account = new Account();
		account.Name = 'Test Account ' + String.valueOf(Math.random());
		insert account;

		Contact contact = new Contact();
		contact.FirstName = 'Professional' + String.valueOf(Math.random());
		contact.LastName = 'User' + String.valueOf(Math.random());
		contact.AccountId = account.Id;
		insert contact;

        User user = new User();
        user.FirstName = contact.FirstName;
        user.LastName = contact.LastName;
        user.Email = emailAddress != null ? emailAddress : 'professional.user@hero.eu.invalid';
        user.Username = emailAddress != null ? emailAddress : 'professional.user@hero.eu.invalid';
        user.Alias = 'PU';
        user.CommunityNickname = 'ProfessionalUser' + String.valueOf(Math.random());
        user.ContactId = contact.Id;
        user.ProfileId = [SELECT Id FROM Profile WHERE Name = 'Professional login' LIMIT 1].Id;
        user.TimeZoneSidKey = 'Europe/Amsterdam';
        user.LocaleSidKey = 'nl_NL';
        user.EmailEncodingKey = 'UTF-8';
        user.LanguageLocaleKey = 'nl_NL';
        
        return user;
    }

    public static User getProfessionalUserLogin(String emailAddress) {
        Account account = new Account();
        account.Name = 'Test Account ' + String.valueOf(Math.random());
        insert account;

		Contact contact = new Contact();
		contact.FirstName = 'Professional' + String.valueOf(Math.random());
		contact.LastName = 'User' + String.valueOf(Math.random());
		contact.AccountId = account.Id;
		insert contact;

        User user = new User();
        user.FirstName = contact.FirstName;
        user.LastName = contact.LastName;
        user.Email = emailAddress != null ? emailAddress : 'professional.user@hero.eu.invalid';
        user.Username = emailAddress != null ? emailAddress : 'professional.user@hero.eu.invalid';
        user.Alias = 'PU';
        user.CommunityNickname = 'ProfessionalUser' + String.valueOf(Math.random());
        user.ContactId = contact.Id;
        user.ProfileId = [SELECT Id FROM Profile WHERE Name = 'Professional login' LIMIT 1].Id;
        user.TimeZoneSidKey = 'Europe/Amsterdam';
        user.LocaleSidKey = 'nl_NL';
        user.EmailEncodingKey = 'UTF-8';
        user.LanguageLocaleKey = 'nl_NL';
        
        return user;
    }

    public static User getContractsUser(String emailAddress) {
		UserRole r = [SELECT Id, Name, DeveloperName FROM UserRole WHERE DeveloperName = 'Recruiter' LIMIT 1];

        User user = new User();
        user.FirstName = 'Contracts' + String.valueOf(Math.random());
		user.UserRoleId = r.Id;
        user.LastName = 'User' + String.valueOf(Math.random());
        user.Email = emailAddress != null ? emailAddress : 'contracts.user' + String.valueOf(Math.random()) + '@hero.eu.invalid';
        user.Username = emailAddress != null ? emailAddress : 'contracts.user' + String.valueOf(Math.random()) + '@hero.eu.invalid';
        user.Alias = 'CU';
        user.CommunityNickname = 'ContractsUser' + String.valueOf(Math.random());
        user.ProfileId = [SELECT Id FROM Profile WHERE Name = 'Contractmedewerker' LIMIT 1].Id;
        user.TimeZoneSidKey = 'Europe/Amsterdam';
        user.LocaleSidKey = 'nl_NL';
        user.EmailEncodingKey = 'UTF-8';
        user.LanguageLocaleKey = 'nl_NL';
		insert user;

		Group contractsGroup = [SELECT Id FROM Group WHERE DeveloperName = 'Contracts_agents' AND Type = 'Regular' LIMIT 1];
        GroupMember groupMember = new GroupMember(
            GroupId = contractsGroup.Id,
            UserOrGroupId = user.Id
        );

        insert groupMember;
        return user;
    }

	public static User getRecruiterUser(String emailAddress) {
		UserRole r = [SELECT Id, Name, DeveloperName FROM UserRole WHERE DeveloperName = 'Recruiter' LIMIT 1];
		User user = new User();
		user.UserRoleId = r.Id;
		user.FirstName = 'Recruiter' + String.valueOf(Math.random());
		user.LastName = 'User' + String.valueOf(Math.random());
		user.Email = emailAddress != null ? emailAddress : 'recruiter.user' + String.valueOf(Math.random()) + '@hero.eu.invalid';
		user.Username = emailAddress != null ? emailAddress : 'recruiter.user' + String.valueOf(Math.random()) + '@hero.eu.invalid';
		user.Alias = 'RU';
		user.CommunityNickname = 'RecruiterUser' + String.valueOf(Math.random());
		user.ProfileId = [SELECT Id FROM Profile WHERE Name = 'Recruiter Interim' LIMIT 1].Id;
		user.TimeZoneSidKey = 'Europe/Amsterdam';
		user.LocaleSidKey = 'nl_NL';
		user.EmailEncodingKey = 'UTF-8';
		user.LanguageLocaleKey = 'nl_NL';

		return user;
	}
    
    public static Administratie__c getAdministratie(){
        Administratie__c admin = new Administratie__c();
        admin.Name = 'test';
        return admin;
    }
    public static Conga_Contract__c getCongaContract(){
        Conga_Contract__c contract = new Conga_Contract__c();
        return contract;
    }
    public static APXT_CongaSign__Transaction__c getCongaSignTransaction(){
        APXT_CongaSign__Transaction__c trans = new APXT_CongaSign__Transaction__c();
        return trans;
    }
    public static APXT_Redlining__Clause_Configuration__c getClauseConfig(){
        APXT_Redlining__Clause_Configuration__c config = new APXT_Redlining__Clause_Configuration__c();
        return config;
    }
    public static APXT_Redlining__Clause_Revision__c getClauseRevision(){
        APXT_Redlining__Clause_Revision__c revision = new APXT_Redlining__Clause_Revision__c();
        return revision;
    }

    public static APXT_Redlining__Clause__c getClause(){
        APXT_Redlining__Clause__c clause = new APXT_Redlining__Clause__c();
        return clause;
    }

	public static APXT_Redlining__Bundle_Clause__c getBundleClause(){
		APXT_Redlining__Bundle_Clause__c bundleClause = new APXT_Redlining__Bundle_Clause__c();
		return bundleClause;
	}

	public static APXT_Redlining__Clause_Bundle__c getClauseBundle()
	{
		APXT_Redlining__Clause_Bundle__c bundle = new APXT_Redlining__Clause_Bundle__c();
		return bundle;
	}

	public static Verkooprelatie__c getVerkoopRelatie(){
		Verkooprelatie__c verkooprelatie = new Verkooprelatie__c();
		return verkooprelatie;
	}

	public static Inkooprelatie__c getInkooprelatie(){
		Inkooprelatie__c inkooprelatie = new Inkooprelatie__c();
		return inkooprelatie;
	}

	public static Gespreksverslag__c getGespreksverslag(){
		Gespreksverslag__c verslag = new Gespreksverslag__c();
		verslag.name = 'test';
		return verslag;
	}
	public static Opzegging__c getOpzegging(){
		Opzegging__c opzegging = new Opzegging__c();
		return opzegging;
	}

	public static Opportunity getOpportunity(){
		Opportunity opp = new Opportunity();
		opp.Name = 'test';
		opp.StageName = 'Verwacht';
		opp.CloseDate = Date.today();
		return opp;
	}

	public static Account_Interesse__c getAccountInteresse(Account acc, Interesse__c interesse){
		Account_Interesse__c ai = new Account_Interesse__c();
		ai.Account__c = acc.id;
		ai.Interesse__c = interesse.id;
		ai.Unique_Id__c = 'test';
		return ai; 
	}

	public static Interesse__c getInteresse(){
		Interesse__c interesse = new Interesse__c();
		interesse.Name = 'Test';
		return interesse;
	}

	public static cxsrec__cxsPerson_in_Talentpool__c getPersonInTalentpool(cxsrec__cxsTalentpool__c tp, cxsrec__cxsCandidate__c cd){
		cxsrec__cxsPerson_in_Talentpool__c pit = new cxsrec__cxsPerson_in_Talentpool__c();
		pit.cxsrec__Candidate__c = cd.id;
		pit.cxsrec__Talentpool__c = tp.id;
		return pit;
	}

	public static cxsrec__cxsTalentpool__c getTalentpool(){
		cxsrec__cxsTalentpool__c tp = new cxsrec__cxsTalentpool__c();
		tp.Name = 'test';
		return tp;
	}

	public static cxsrec__cxsPosition__c getPosition(){
		cxsrec__cxsPosition__c position = new cxsrec__cxsPosition__c();
		position.cxsrec__Channel_Internet__c = false;
		position.cxsrec__Position_name__c = 'test';
		position.cxsrec__Channel_Internet_start_date__c = Date.today();
		return position;
	}
	
	public static cxsrec__cxsJob_application__c getApplication(cxsrec__cxsCandidate__c candi){
		cxsrec__cxsJob_application__c application = new cxsrec__cxsJob_application__c();
		application.cxsrec__Candidate__c = candi.id;
		application.Source__c = 'Web';
		return application; 
	} 
	
	public static cxsrec__cxsCandidate__c getCandidate(){
		cxsrec__cxsCandidate__c candi = new cxsrec__cxsCandidate__c();
		candi.cxsrec__mobilePhone__c = '0612345678';
		candi.cxsrec__First_name__c = 'test';
		candi.cxsrec__Last_name__c = 'test';
		candi.cxsrec__E_mail_address__c = 'test@hero.eu.invalid';
		candi.cxsrec__Private_phone__c = '0612345678';
		return candi;
	}
	
	public static User getSimpleUser(){
		Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator' OR Name ='Systeembeheerder' LIMIT 1];
		
		User u = new User();
		u.Email = 'test@hero.eu';
		u.LastName = 'test';
		u.Username = 'testSimpleUser@hero.eu';
		u.Alias = 'test';
		u.TimeZoneSidKey ='America/Los_Angeles';
		u.LocaleSidKey='en_US';
		u.EmailEncodingKey = 'UTF-8';
		u.ProfileId = p.id;
		u.LanguageLocaleKey ='en_US';
		return u;
	}
	
	public static Account getSimpleAccount(){
		Account acc = new Account();
		acc.Name = 'test';
		return acc;
	}
	
	public static Contact getSimpleContact(String accId){
		Contact c = new Contact();
		c.AccountId = accId;
		c.FirstName = DeveloperUtils.getRandomString(8);
		c.LastName = 'Test';
		c.Phone = '+3161234678';
		c.Email = DeveloperUtils.getRandomString(8) + '@bloe.hero.eu';
		return c;
	}
	
	public static User getPortalUser(String contactId){
		Profile p = [SELECT Id FROM Profile WHERE Name='Customer Community login Hero'];
		User u = new User(
			Alias = 'standt', 
			Email='testuser@hero.eu',
			EmailEncodingKey='UTF-8', 
			LastName='Testing', 
			LanguageLocaleKey='nl_NL',
			LocaleSidKey='nl_NL', 
			ProfileId = p.Id,
			TimeZoneSidKey='America/Los_Angeles', 
			UserName= DeveloperUtils.getRandomString(8) + '@test.hero.eu',
			ContactId = contactId
		);
		return u;
	}
	
	public static User getPortalPlusUser(String contactId){
		Profile p = [SELECT Id FROM Profile WHERE Name='Customer Community Plus User'];
		User u = new User(
			Alias = 'standt', 
			Email='testuser@hero.eu',
			EmailEncodingKey='UTF-8', 
			LastName='Testing', 
			LanguageLocaleKey='nl_NL',
			LocaleSidKey='nl_NL', 
			ProfileId = p.Id,
			TimeZoneSidKey='America/Los_Angeles', 
			UserName='testuserPortal+1236854@hero.eu',
			ContactId = contactId
		);
		return u;
	}

	public static User getProfessionalPortalPlusUser(String contactId){
		Profile p = [SELECT Id FROM Profile WHERE Name='Professional Portal Plus'];
		User u = new User(
			Alias = 'standt', 
			Email='testuser@hero.eu',
			EmailEncodingKey='UTF-8', 
			LastName='Testing', 
			LanguageLocaleKey='nl_NL',
			LocaleSidKey='nl_NL', 
			ProfileId = p.Id,
			TimeZoneSidKey='America/Los_Angeles', 
			UserName='testuserPortal+1236854@hero.eu',
			ContactId = contactId
		);
		return u;
	}
	
	public static cxsrec__Placement__c getPlacement(){
		cxsrec__Placement__c pl = new cxsrec__Placement__c();
		pl.HERO_Hired_rate_per_hour_placement__c = 2;
		pl.HERO_Billed_rate_per_hour_placement__c = 3;
		pl.Profit_Project_ID__c = '000673'; 
		pl.Afgemeld_in_Profit__c = false;
		pl.Profit_Business_Date__c = Date.today();
		pl.Profit_End_Date__c = Date.today();
		pl.Profit_Planning_End_Date__c = Date.today();
		pl.Profit_Start_Date__c =  Date.today().addDays(-100);
		pl.Werkzaamheden_deskundige__c = 'test';
		return pl;
	}

	public static cxsrec__Placement__c getCompletePlacement(){
		cxsrec__Placement__c pl = new cxsrec__Placement__c();

		Administratie__c administratie = getAdministratie();
		insert administratie;

		Inkooprelatie__c inkrel = getInkooprelatie();
		inkrel.Leverancierstype__c = 'Onderneming';
		inkrel.Status__c = 'Nieuw';
		inkrel.Adres__City__s = 'Hoorn';
		inkrel.Adres__Street__s = 'Veemark 6';
		inkrel.Adres__PostalCode__s = '1655AB';
		inkrel.Adres__CountryCode__s = 'NL'; 
		inkrel.NEN_Code__c = 'Anders';
		inkrel.Waadi_check_uitgevoerd__c = true;
		inkrel.SNA_check_uitgevoerd__c = true;
		insert inkrel;

		Account acct = getSimpleAccount();
		acct.Name = 'test';
		insert acct;
	   
		Verkooprelatie__c verrel = getVerkooprelatie();
		verrel.Standaard_opzegtermijn_opdrachtgever__c = '2 maanden';
		verrel.Standaard_opzegtermijn_opdrachtnemer__c = '2 maanden';
		verrel.Standaard_betaaltermijn_brokering__c = '30 dagen';
		verrel.Standaard_betaaltermijn_interim__c = '60 Dagen';
		verrel.Urenregistratie_via__c = 'Hero Urenstaat';
		verrel.Welkomstmail_Tekst__c = '<p>Yo yo</p>';
		verrel.Status__c = 'Nieuw';
		verrel.Account__c = acct.Id;
		verrel.Specificatiemail_slottekst__c = '<p>Yo yo</p>';
		verrel.Vereist_Type_Aansprakelijkheidsverz__c = 'Bedrijfs (met bedrag)';
		verrel.Hoogte_Bedrijfsaansprakelijkheidsverz__c = 5;
		verrel.Hoogte_Beroepsaansprakelijkheidsverz__c = 6;
		verrel.Maximale_aansprakelijkheid__c = 10;
		verrel.Welkomstmail_Tekst__c = 'hoi';
		verrel.Specificatiemail_slottekst__c = 'doei';
		verrel.Adres__City__s = 'Hoorn';
		verrel.Adres__Street__s = 'Veemarkt 6';
		verrel.Adres__PostalCode__s = '1655AB';
		verrel.Adres__CountryCode__s = 'NL'; 
		insert verrel;



		cxsrec__cxsCandidate__c candidate = getCandidate();
		insert candidate;

		Contact conta = new Contact();
		conta.FirstName = 'Boris';
		conta.LastName = 'Floris';
		insert conta;
		 
		pl.Inkooprelatie__c = inkrel.id;
		pl.Verkooprelatie__c = verrel.id;
		pl.Opdrachtgever__c = verrel.id;
		pl.cxsrec__Candidate__c = candidate.id;
		pl.HERO_Supplier_contact_placement__c = conta.id;
		pl.Reiskosten__c = 'Nee';
		pl.Contact_Welkomstmail_Email__c = 'mailsdermails@hero.eu';
		pl.Contract_Manager__c = '005AZ000000cQZkYAM';
		pl.Welkomstmail_verzonden_op__c = Date.today();
		pl.HERO_Hired_rate_per_hour_placement__c = 2;
		pl.HERO_Billed_rate_per_hour_placement__c = 3;
		pl.HERO_Hours_per_week_placement__c = 5;
		pl.Administratie__c = administratie.id;
		pl.Profit_Project_ID__c = '000673'; 
		pl.Afgemeld_in_Profit__c = false;
		pl.Profit_Business_Date__c = Date.today();
		pl.Profit_End_Date__c = Date.today();
		pl.Profit_Planning_End_Date__c = Date.today();
		pl.Profit_Start_Date__c =  Date.today().addDays(-100);
		pl.Werkzaamheden_deskundige__c = 'test';
		pl.HERO_Start_date_placement__c = Date.today();
		pl.HERO_End_date_placement__c = Date.today();
		pl.Vestiging__c = 'Hoorn';
		pl.Functie_Deskundige__c = 'Tester';
		pl.HERO_Place_location_of_the_job_placement__c = 'location';
		return pl;
	}

	public static Textkernel1__ImportedCandidate__c getImportedCandidate(){
		Textkernel1__ImportedCandidate__c c = new Textkernel1__ImportedCandidate__c();
		c.Textkernel1__Status__c = 'Imported';
		return c;
	}

	public static Dossier_item_definition__c getDossierItemDefinition() {
		Dossier_item_definition__c d = new Dossier_item_definition__c();

		d.Unique_name__c = 'Persoonsgegevens';
		d.Expires__c = true;
		d.Days_before_expiration_renewal__c = 7;
		d.Prerequisite_for__c = 'Contracting';
		d.Required_for_every__c = 'Professional';
		d.Reason_requested__c = 'Ik heb dit nodig jongens';
		d.Renew_on__c = 'New placement';
		d.Review_instructions__c = 'Invullen en goedkeuren svp';
		d.Specification_required__c	= false;

		return d;
	}

	public static Dossier_item_applicability__c getDossierItemApplicabilityAll(Id dossierItemDefinitionId) {
		Dossier_item_applicability__c a = new Dossier_item_applicability__c();

		a.Applies_to__c = 'All';
		a.Dossier_item_definition__c = dossierItemDefinitionId;
		a.Generally_applicable__c = true;
		a.Required__c = true;
		a.Is_active__c = true;

		return a;
	}

	public static Dossier_item_applicability__c getDossierItemApplicabilityVendorType(Id dossierItemDefinitionId, String type) {
		Dossier_item_applicability__c a = new Dossier_item_applicability__c();

		a.Applies_to__c = 'Vendor type';
		a.Vendor_type__c = type;
		a.Dossier_item_definition__c = dossierItemDefinitionId;
		a.Generally_applicable__c = true;
		a.Required__c = true;
		a.Is_active__c = true;

		return a;
	}

	public static Dossier_item_applicability__c getDossierItemApplicabilityCustomer(Id dossierItemDefinitionId, Id customerId) {
		Dossier_item_applicability__c a = new Dossier_item_applicability__c();

		a.Applies_to__c = 'Customer';
		a.Verkooprelatie__c = customerId;
		a.Dossier_item_definition__c = dossierItemDefinitionId;
		a.Generally_applicable__c = true;
		a.Required__c = true;
		a.Is_active__c = true;
		
		return a;
	}

	public static Dossier_item__c getDossierItem(Id dossierItemDefinitionId, Id dossierItemApplicabilityId, Id dossierId) {
		Dossier_item__c d = new Dossier_item__c();

		d.Dossier_item_applicability__c = dossierItemApplicabilityId;
		d.Dossier_item_definition__c = dossierItemDefinitionId;
		d.Dossier__c = dossierId;
		d.Status__c = 'Open';

		return d;
	}

	public static Dossier__c getDossier() {
		cxsrec__cxsCandidate__c cand = TestDataFactory.getCandidate();
		insert cand;

		Dossier__c d = [SELECT Id FROM Dossier__c WHERE Candidate__c = :cand.Id];
		return d;
	}

	public static Dossier_item__c getCompleteDossierItem() {
		Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
		insert def;

		Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
		insert app;

		Verkooprelatie__c verk = TestDataFactory.getVerkoopRelatie();
		insert verk;

		Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Opdrachtgever__c = :verk.Id];

		Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
		return d;
	}

	public static Dossier_item__c getCompleteDossierItemPlacement() {
		Dossier_item_definition__c def = TestDataFactory.getDossierItemDefinition();
		insert def;

		Dossier_item_applicability__c app = TestDataFactory.getDossierItemApplicabilityAll(def.Id);
		insert app;

		cxsrec__Placement__c placement = TestDataFactory.getPlacement();
		insert placement;

		Dossier__c doss = [SELECT Id FROM Dossier__c WHERE Placement__c = :placement.Id];

		Dossier_item__c d = TestDataFactory.getDossierItem(def.Id, app.Id, doss.Id);
		return d;
	}

	public static Dossier_item__c getCompleteDossierItemNeedsRenewalOnPlacement() {
		Dossier_item__c d = TestDataFactory.getCompleteDossierItem();
		d.Expiration_date__c = Date.today().addDays(-1);

		return d;
	}

	public static EmailTemplate getContractingPhaseTemplate() {
		EmailTemplate template = new EmailTemplate(
			DeveloperName = 'Contracting_phase_complete_1736500516382',
			Name = 'Test Contracting Template',
			IsActive = true,
			FolderId = UserInfo.getUserId(),
			TemplateType = 'text',
			Subject = 'Test Subject'
		);
		return template;
	}

	public static EmailTemplate getInvoicingPhaseTemplate() {
		EmailTemplate template = new EmailTemplate(
			DeveloperName = 'TestTemplate_1736496026747',
			Name = 'Test Invoicing Template',
			IsActive = true,
			FolderId = UserInfo.getUserId(),
			TemplateType = 'text',
			Subject = 'Test Subject'
		);
		return template;
	}

	public static Contact getRecruiterContact(User recruiterUser) {
		Contact recruiterContact = new Contact(
			FirstName = 'Test',
			LastName = 'Recruiter',
			cxsrec__User__c = recruiterUser.Id
		);

		return recruiterContact;
	}

	public static Placement__c getNPlacementWithRatePercentage(){
		Account acc = getAccount();
		insert acc;

		Account accVendor = getAccount();
		insert accVendor;

		Contact c = getContact('firstnameUnique12345',  'lastnameUniquer356',accVendor);
		c.email = DeveloperUtils.getRandomString(12) + '@hero.eu';
		insert c;

		// User u = getPortalUser(c.id);
		// insert u;

		Placement__c pl = new Placement__c();
		pl.Vendor__c = accVendor.Id;
		pl.Customer__c = acc.Id;
		insert pl;

		Rate_Percentage__c ratePercentage = getRatePercentage();
		ratePercentage.Is_standard__c = true;
		ratePercentage.Account__c = acc.Id;
		insert ratePercentage;
	
		Placement_rate_percentage__c placementRatePercentage = new Placement_rate_percentage__c();
		placementRatePercentage.Placement__c = pl.Id;
		placementRatePercentage.Rate_Percentage__c = ratePercentage.Id;
		insert placementRatePercentage;

		return pl;
	}

	public static Placement__c getNPlacement(){
		Account vendor = getVendorAccount();

		Account customer = getCustomerAccount();
		insert customer;

		Contact professional = getContact();
		professional.AccountId = customer.Id;
		insert professional;

		// User u = getPortalUser(professional.id);
		// insert u;

		Contact vendorContact = getContact();
		vendorContact.AccountId = vendor.Id;
		insert vendorContact;

		Placement__c placement = new Placement__c();
		placement.Vendor__c = vendor.Id;
		placement.Customer__c = customer.Id;
		placement.Professional__c = professional.Id;
		placement.Vendor_contact__c = vendorContact.Id;
		placement.Status__c = PlacementConstants.newStatus;
		placement.Phase__c = 'New action';
		placement.Start_date__c = Date.today().addDays(-1);
		placement.Expected_end_date__c = Date.today().addDays(2);

		return placement;
	}

	public static Timesheet__c getTimesheet(){
		Timesheet__c timesheet = new Timesheet__c();
		return timesheet;
	}

	public static Timesheet_entry__c getTimesheetEntry(){
		Timesheet_entry__c timesheetEntry = new Timesheet_entry__c();
		timesheetEntry.Name = 'test';
		return timesheetEntry;
	}

	public static Timesheet_entry__c getTimesheetExpense(){
		Timesheet_entry__c timesheetEntry = new Timesheet_entry__c();
		timesheetEntry.Name = 'test';
		return timesheetEntry;
	}

	public static Timesheet_entry__c getTimesheetEntryHours(Id rpId, Id tsId, Integer h, Integer m, Boolean travelCost){
		Timesheet_entry__c timesheetEntry = new Timesheet_entry__c();
		timesheetEntry.recordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		timesheetEntry.Type__c = 'Hours';
		timesheetEntry.Name = 'test';
		timesheetEntry.Hours__c = h;
		timesheetEntry.Minutes__c = m;
		timesheetEntry.Rate_percentage__c = rpId;
		timesheetEntry.Travel_expenses__c = travelCost;
		timesheetEntry.Timesheet__c = tsId;
		timesheetEntry.Date__c = Date.today();
		return timesheetEntry;
	}

	public static Timesheet_entry__c getTimesheetEntryExpense(Id tsId, Decimal amount, String type){
		Timesheet_entry__c timesheetEntry = new Timesheet_entry__c();
		timesheetEntry.recordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Expense');
		timesheetEntry.Type__c = 'Amount';
		timesheetEntry.Expense_type__c =type;
		timesheetEntry.Amount__c = amount;
		return timesheetEntry;
	}

	public static Rate_percentage__c getRatePercentage(){
		Rate_percentage__c ratePercentage = new Rate_percentage__c();
		return ratePercentage;
	}
	
	public static Rate_percentage__c getRatePercentage(Integer perc){
		Rate_percentage__c ratePercentage = new Rate_percentage__c();

		ratePercentage.Percentage__c = perc;
		ratePercentage.Name = String.valueOf(perc);

		return ratePercentage;
	}

	public static Placement_rate_percentage__c getNPlacementRatePercentage(Id placementId, Id rateId) {
		Placement_rate_percentage__c placementRatePercentage = new Placement_rate_percentage__c();
		placementRatePercentage.Placement__c = placementId;
		placementRatePercentage.Rate_Percentage__c = rateId;

		return placementRatePercentage;
	}

	public static Timesheet__c getTimesheetComplete(Id contactId){
		Placement__c placement = TestDataFactory.getNPlacement();
		placement.Professional__c = contactId;
		insert placement;
		
		Rate_Percentage__c ratePercentage = TestDataFactory.getRatePercentage();
		insert ratePercentage;
	
		Placement_rate_percentage__c placementRatePercentage = new Placement_rate_percentage__c();
		placementRatePercentage.Placement__c = placement.Id;
		placementRatePercentage.Rate_Percentage__c = ratePercentage.Id;
		insert placementRatePercentage;
	
		Account a = getAccount();
		insert a;

		Timesheet__c timesheet = TestDataFactory.getTimesheet();
		timesheet.Account__c = a.Id;
		timesheet.Placement__c = placement.Id;
		timesheet.Professional__c = contactId;
		
		return timesheet;
	}

	
	public static List<Timesheet_entry__c> getTimesheetEntries(Id timesheetId){
		List<Timesheet_entry__c> returnList = new List<Timesheet_entry__c>();

		Timesheet_entry__c timesheetEntry = getTimesheetEntry();
		timesheetEntry.Timesheet__c = timesheetId;
		timesheetEntry.Date__c = System.today();
		timesheetEntry.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry);

		Timesheet_entry__c timesheetOnCallService = getTimesheetEntry();
		timesheetOnCallService.Timesheet__c = timesheetId;
		timesheetOnCallService.Date__c = System.today();
		timesheetOnCallService.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'On-call service');
		returnList.add(timesheetOnCallService);

		Timesheet_entry__c timesheetExpense = getTimesheetEntry();
		timesheetExpense.Timesheet__c = timesheetId;
		timesheetExpense.Date__c = System.today();
		timesheetExpense.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Expense');
		returnList.add(timesheetExpense);

		Timesheet_entry__c timesheetEntry1 = getTimesheetEntry();
		timesheetEntry1.Timesheet__c = timesheetId;
		timesheetEntry1.Date__c = System.today().addDays(1);
		timesheetEntry1.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry1);

		Timesheet_entry__c timesheetEntry2 = getTimesheetEntry();
		timesheetEntry2.Timesheet__c = timesheetId;
		timesheetEntry2.Date__c = System.today().addDays(2);
		timesheetEntry2.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry2);

		Timesheet_entry__c timesheetEntry3 = getTimesheetEntry();
		timesheetEntry3.Timesheet__c = timesheetId;
		timesheetEntry3.Date__c = System.today().addDays(3);
		timesheetEntry3.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry3);

		Timesheet_entry__c timesheetEntry4 = getTimesheetEntry();
		timesheetEntry4.Timesheet__c = timesheetId;
		timesheetEntry4.Date__c = System.today().addDays(4);
		timesheetEntry4.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry4);

		Timesheet_entry__c timesheetEntry5 = getTimesheetEntry();
		timesheetEntry5.Timesheet__c = timesheetId;
		timesheetEntry5.Date__c = System.today().addDays(5);
		timesheetEntry5.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry5);

		Timesheet_entry__c timesheetEntry6 = getTimesheetEntry();
		timesheetEntry6.Timesheet__c = timesheetId;
		timesheetEntry6.Date__c = System.today().addDays(6);
		timesheetEntry6.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Default');
		returnList.add(timesheetEntry6);

		return returnList;
	}

	public static Contact getContact(){
		Contact c = new Contact();
		c.FirstName = DeveloperUtils.getRandomString(10);
		c.LastName = 'test';
		c.Phone = '02341782673';
		c.Email = DeveloperUtils.getRandomString(8) + '@bloe.hero.eu';
		return c;
	}

	public static Contact getContact(String firstName, String lastName, Account a) {
		Contact c = new Contact();

		c.FirstName = firstName;
		c.LastName = lastName;
		c.AccountId = a.Id;
		c.Email = DeveloperUtils.getRandomString(8) + '@bloe.hero.eu';
		c.Phone = '+31612345678';
		return c;
	}
	
	public static ContentDocumentLink getContentDocumentLink(Id recordId) {
		String pdfContent = 'Hello World';
		
		ContentVersion cv = new ContentVersion();
		cv.Title = 'Test Document ' + DeveloperUtils.getRandomString(5) + '.pdf';
		cv.PathOnClient = cv.Title;
		cv.VersionData = Blob.valueOf(pdfContent);
		cv.IsMajorVersion = true;
		insert cv;
		
		Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
		
		ContentDocumentLink cdl = new ContentDocumentLink();
		cdl.ContentDocumentId = contentDocumentId;
		cdl.LinkedEntityId = recordId;
		cdl.ShareType = 'V';
		cdl.Visibility = 'AllUsers';

		return cdl;
	}

	public static Premium_service__c getPremiumService() {
		Premium_service__c premiumService = new Premium_service__c();
		premiumService.Name = 'Selfbilling';
		return premiumService;
	}

	public static Placement_premium_services__c getPlacementPremiumService() {
		Placement_premium_services__c premiumService = new Placement_premium_services__c();
		premiumService.Name = 'Selfbilling';
		premiumService.Price__c = 100;
		return premiumService;
	}

	public static Placement_premium_services__c getPlacementPremiumService(Id placementId, Id premiumServiceId) {
		Placement_premium_services__c premiumService = new Placement_premium_services__c();
		premiumService.Placement__c = placementId;
		premiumService.Premium_service__c = premiumServiceId;
		premiumService.Price__c = 100;
		return premiumService;
	}

	public static Documentation_Template__c getDocumentationTemplate() {
		Documentation_Template__c template = new Documentation_Template__c();
		template.Name = 'Test Template';
		template.Content__c = 'Test Content';
		template.Type__c = 'Richtext';
		template.Category__c = 'Customer specific information';
		template.Item__c = 'Customer information';
		template.Url__c = 'https://test.com';
		return template;
	}

	public static Administration__c getAdministration() {
		Administration__c administration = new Administration__c();
		administration.Name = 'Test Administration';
		return administration;
	}
}