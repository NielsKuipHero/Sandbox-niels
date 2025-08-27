@istest
public class PlacementTriggerTest {
	@TestSetup
    public static void setup() {
        insert TestDataFactory.getContractingPhaseTemplate();
		insert TestDataFactory.getInvoicingPhaseTemplate();
    }

	@IsTest
	static void testSetBasicFields() {
		cxsrec__Placement__c pl = TestDataFactory.getPlacement();

        insert pl;
	}

	// @IsTest
    // public static void testCreateDossier() {
    //     cxsrec__Placement__c pl = TestDataFactory.getPlacement();

    //     insert pl;

    //     List<Dossier__c> dossiers = [SELECT Id FROM Dossier__c WHERE Placement__c = :pl.Id];

    //     System.assertEquals(1, dossiers.size());
    // }
	
	// @IsTest
	// public static void testDeleteDossier() {
	// 	cxsrec__Placement__c pl = TestDataFactory.getPlacement();
	// 	insert pl;

	// 	Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Placement__c = :pl.Id];

	// 	List<Dossier__c> dossiersBeforeDelete = [SELECT Id FROM Dossier__c WHERE Placement__c = :pl.Id];
	// 	System.assertEquals(1, dossiersBeforeDelete.size(), 'One dossier should be created');

	// 	Test.startTest();
	// 	delete pl;
	// 	Test.stopTest();

	// 	List<Dossier__c> dossiersAfterDelete = [SELECT Id FROM Dossier__c WHERE Placement__c = :pl.Id];
	// 	System.assertEquals(0, dossiersAfterDelete.size(), 'Dossier should be deleted');
	// }

	// @istest
	// public static void testSendToProfitUpdate(){
	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	p.Profit_Id__c = '1';
	// 	insert p;

	// 	Test.startTest();
	// 	AntiRecursionCheck.firstRunPlacement = true;
	// 	p.Werkzaamheden_deskundige__c = 'test1';
	// 	update p;
	// 	Test.stopTest();

	// 	List<Async_Request__c> asyncRequests = [SELECT Id FROM Async_Request__c];
	// 	System.assert(asyncRequests.size() > 0);
	// }

	// @istest
	// public static void testSetTimestamp(){
	// 	cxsrec__Placement__c pl = TestDataFactory.getCompletePlacement();
	// 	insert pl;

	// 	pl.Verwerkingsstatus__c = 'Valideren';
		
	// 	Test.startTest();
	// 	update pl;
	// 	Test.stopTest();

	// 	cxsrec__Placement__c pl1 = [SELECT id, Timestamp_valideren__c FROM cxsrec__Placement__c WHERE id = :pl.Id];
	// 	System.assert(pl1.Timestamp_valideren__c != null);
	// }

	// @istest
	// public static void testSendToProfit(){
	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	insert p;

	// 	Test.startTest();
	// 	delete p;
	// 	Test.stopTest();
	// }

	// @istest
	// public static void testNewActie(){
	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Status__c = 'Nieuwe plaatsing';
	// 	P.Actie__c = 'Geen';
	// 	insert p;

	// 	p.Actie__c = 'Gereed maken';
	// 	test.startTest();
	// 	update p;
	// 	test.stopTest();

	// 	cxsrec__Placement__c returnP = [SELECT id, Verwerkingsstatus__c FROM cxsrec__Placement__c LIMIT 1];
	// 	System.assert(returnP.Verwerkingsstatus__c == 'Nieuwe actie');
	// }

	// @istest
	// public static void testWordtBeeindigdEinddatum(){
	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Status__c = 'Actieve plaatsing';
	// 	P.Actie__c = 'Wordt Beëindigd';
	// 	p.Verwerkingsstatus__c = 'Nieuwe actie';
	// 	insert p;

	// 	p.Verwerkingsstatus__c = 'Gereed';
	// 	p.Werkelijke_einddatum__c = Date.today().addDays(-3);
	// 	test.startTest();
	// 	update p;
	// 	test.stopTest();

	// 	cxsrec__Placement__c returnP = [SELECT id, Verwerkingsstatus__c, Status__c FROM cxsrec__Placement__c LIMIT 1];
	// 	System.assert(returnP.Status__c == 'Beëindigd');
	// }
	// @istest
	// public static void testUpdateVerkooprelatieData(){
	// 	Verkooprelatie__c vrkRel = TestDataFactory.getVerkoopRelatie();
	// 	vrkRel.Facturatievereisten__c = 'Test1';
	// 	insert vrkRel;
	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Facturatievereisten__c = 'Test';
	// 	p.Verkooprelatie__c = vrkRel.Id;
	// 	insert p;

	// 	Verkooprelatie__c VrkRel2 = TestDataFactory.getVerkoopRelatie();
	// 	VrkRel2.Facturatievereisten__c = 'Test2';
	// 	insert Vrkrel2;

	// 	test.startTest();
	// 	p.Verkooprelatie__c = VrkRel2.Id;
	// 	update p;
	// 	test.stopTest();

	// 	cxsrec__Placement__c PFV = [SELECT Facturatievereisten__c FROM cxsrec__Placement__c WHERE Id = : p.Id];
	// 	System.assert(PFV.Facturatievereisten__c == 'Test2');

	// }

	// @istest
	// public static void testWordtBeeindigd(){
	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Status__c = 'Actieve plaatsing';
	// 	P.Actie__c = 'Wordt Beëindigd';
	// 	p.Verwerkingsstatus__c = 'Nieuwe actie';
	// 	insert p;

	// 	p.Verwerkingsstatus__c = 'Gereed';
	// 	test.startTest();
	// 	update p;
	// 	test.stopTest();

	// 	cxsrec__Placement__c returnP = [SELECT id, Verwerkingsstatus__c FROM cxsrec__Placement__c LIMIT 1];
	// 	System.assert(returnP.Verwerkingsstatus__c == 'Gereed');
	// }
 
	// @istest
	// public static void testUpdateCandidateStatus(){
	// 	cxsrec__cxsCandidate__c c = TestDataFactory.getCandidate();
	// 	insert c;

	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.cxsrec__Candidate__c = c.id;

	// 	test.startTest();
	// 	insert p;
	// 	test.stopTest();

	// 	cxsrec__cxsCandidate__c returnC = [SELECT Id, Actief_project_in_profit__c FROM cxsrec__cxsCandidate__c LIMIT 1];
	// 	System.assert(returnC.Actief_project_in_profit__c == true);
	// }

	// @istest
	// public static void testAddHunterId(){
	// 	Account acc = TestDataFactory.getSimpleAccount();
	// 	acc.Name = 'Hero Interim Professionals';
	// 	insert acc;
		
	// 	User u = TestDataFactory.getSimpleUser();
	// 	u.FirstName = 'Test';
	// 	u.LastName = 'Test';
	// 	insert u;

	// 	Contact c = TestDataFactory.getSimpleContact(acc.id);
	// 	c.FirstName = 'Test';
	// 	c.LastName = 'Test';
	// 	c.Related_To_User__c = u.id;
	// 	insert c;

	// 	cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
	// 	job.cxsrec__HR_advisor__c = c.id;
	// 	insert job;

	// 	//kandidaat maken;
	// 	cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
	// 	insert candi;

	// 	cxsrec__cxsJob_application__c application = TestDataFactory.getApplication(candi);
	// 	application.HERO_Candidate_found_by__c = c.Id;
	// 	insert application;

	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.HERO_Job_placement__c = job.id;
	// 	p.inschrijving__c = application.Id;

	// 	Test.startTest();
	// 	insert p;
	// 	Test.stopTest();

	// 	cxsrec__Placement__c returnP = [SELECT id, Hunter__c FROM cxsrec__Placement__c LIMIT 1];
	// 	System.assert(returnP.Hunter__c == u.Id);
	// }

	// @istest
	// public static void testGenerateVerlengingContract(){
	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Inkoopcontract_genereren__c = true;
	// 	p.Verkoopcontract_genereren__c = true;
	// 	insert p;

	// 	APXT_Redlining__Clause_Bundle__c clauseBundle = TestDataFactory.getClauseBundle();
	// 	insert clauseBundle;

	// 	APXT_Redlining__Clause__c clause = TestDataFactory.getClause();
	// 	insert clause;

	// 	APXT_Redlining__Clause_Revision__c revisionClause = TestDataFactory.getClauseRevision();
	// 	revisionClause.APXT_Redlining__Clause__c = clause.id;
	// 	revisionClause.APXT_Redlining__Revision__c = 1;
	// 	insert revisionClause;

	// 	clause.APXT_Redlining__Latest_Revision__c = revisionClause.id;
	// 	update clause;

	// 	APXT_Redlining__Clause_Configuration__c config = TestDataFactory.getClauseConfig();
	// 	config.APXT_Redlining__Clause__c = clause.id;
	// 	insert config;

	// 	APXT_Redlining__Bundle_Clause__c bundleClause = TestDataFactory.getBundleClause();
	// 	bundleClause.APXT_Redlining__Clause_Bundle__c = clauseBundle.id;
	// 	bundleClause.APXT_Redlining__Clause__c = clause.id;
	// 	bundleClause.APXT_Redlining__Clause_Configuration__c = config.id;
	// 	bundleClause.APXT_Redlining__Order__c = 0;
	// 	insert bundleClause;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkoopRelatie();
	// 	verkooprelatie.Raamovereenkomst_verkoop_clausule_set__c = clauseBundle.id;
	// 	insert verkooprelatie;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	inkooprelatie.Modelovereenkomst_Clausule_Set__c = clauseBundle.id;
	// 	insert inkooprelatie;

	// 	Conga_Contract__c contract = new Conga_Contract__c();
	// 	contract.Type__c = 'Inkoop';
	// 	contract.Inkooprelatie__c = inkooprelatie.id;
	// 	contract.Verkooprelatie__c = verkooprelatie.id;
	// 	contract.Plaatsing__c = p.id;
	// 	contract.Status__c = 'Actief';
	// 	contract.Verwerkingsstatus__c = 'Gereed';
	// 	insert contract;

	// 	Test.startTest();
	// 	AntiRecursionCheck.firstRunPlacement = true;
	// 	p.Nieuwe_Startdatum__c = Date.today();
	// 	update p;
	// 	Test.stopTest();
		
	// 	List<Conga_contract__c> contracts = [SELECT Id FROM Conga_contract__c WHERE Verlenging_van__c = :contract.id];
	// 	System.assertEquals(true, contracts.size() > 0);
	// }

	// @istest
	// public static void testGenerateContract(){
	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	p.Inkoopcontract_genereren__c = true;
	// 	p.Verkoopcontract_genereren__c = true;
	// 	insert p;

	// 	APXT_Redlining__Clause_Bundle__c clauseBundle = TestDataFactory.getClauseBundle();
	// 	insert clauseBundle;

	// 	APXT_Redlining__Clause__c clause = TestDataFactory.getClause();
	// 	insert clause;

	// 	APXT_Redlining__Clause_Revision__c revisionClause = TestDataFactory.getClauseRevision();
	// 	revisionClause.APXT_Redlining__Clause__c = clause.id;
	// 	revisionClause.APXT_Redlining__Revision__c = 1;
	// 	insert revisionClause;

	// 	clause.APXT_Redlining__Latest_Revision__c = revisionClause.id;
	// 	update clause;

	// 	APXT_Redlining__Clause_Configuration__c config = TestDataFactory.getClauseConfig();
	// 	config.APXT_Redlining__Clause__c = clause.id;
	// 	insert config;

	// 	APXT_Redlining__Bundle_Clause__c bundleClause = TestDataFactory.getBundleClause();
	// 	bundleClause.APXT_Redlining__Clause_Bundle__c = clauseBundle.id;
	// 	bundleClause.APXT_Redlining__Clause__c = clause.id;
	// 	bundleClause.APXT_Redlining__Clause_Configuration__c = config.id;
	// 	bundleClause.APXT_Redlining__Order__c = 0;
	// 	insert bundleClause;

	// 	Test.startTest();
	// 	AntiRecursionCheck.firstRunPlacement = true;
	// 	p.Gevalideerd_door_contracts_op__c = Date.today();
	// 	update p;
	// 	Test.stopTest();
		
	// 	List<Conga_contract__c> contracts = [SELECT Id FROM Conga_contract__c];
	// 	System.assertEquals(true, contracts.size() > 0);
	// }

	// @istest
	// public static void testTriggerQueueable(){
	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	insert p;


	// 	Test.startTest();
	// 	p.Werkzaamheden_deskundige__c = 'test1';
	// 	p.Profit_Id__c = '1';
	// 	AntiRecursionCheck.firstRunPlacement = true;
	// 	update p;
	// 	Test.stopTest();
		
	// 	List<Async_Request__c> requests = [SELECT Id FROM Async_Request__c];
	// 	System.assertEquals(true, requests.size() > 0);
	// }

	// @istest
	// public static void testUpdateContractOnPremiumFeeAddWrongStatus() {
	// 	/* Tests whether, if we update a placement to add a Hero Premium fee but the
	// 	contract status is not 'concept', we should not add the clause */
	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	Conga_Contract__c contract = TestDataFactory.getFullInkoopContractNoPlacement();

	// 	placement.Hero_premium_fee__c = 0;
	// 	insert placement;

	// 	contract.Plaatsing__c = placement.id;
	// 	contract.Status__c = 'Geannuleerd';
	// 	contract.Type__c = 'Inkoop';
	// 	contract.Verwerkingsstatus__c = 'Gereed';
	// 	insert contract;

	// 	placement.Hero_premium_fee__c = 10;
	// 	Test.startTest();
	// 	update placement;
	// 	Test.stopTest();

	// 	List<APXT_Redlining__Managed_Clause__c> managedClauses = [ SELECT id 
	// 																FROM APXT_Redlining__Managed_Clause__c 
	// 																WHERE Parent_a2S__r.Id = :contract.Id
	// 															];
	// 	System.assertEquals(6, managedClauses.size());
	// }

	// @istest
	// public static void testUpdateContractOnPremiumFeeWrongContractType() {
	// 	/* Tests whether, if we update a placement to add a Hero Premium fee AND
	// 	the contract status is concept, but contract type is 'verkoop', 
	// 	nothing should happen. */
	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	Conga_Contract__c contract = TestDataFactory.getFullVerkoopContract();

	// 	placement.Hero_premium_fee__c = 0;
	// 	insert placement;

	// 	contract.Plaatsing__c = placement.id;
	// 	contract.Status__c = 'Concept';
	// 	contract.Type__c = 'Verkoop';
	// 	insert contract;

	// 	placement.Hero_premium_fee__c = 10;
	// 	Test.startTest();
	// 	update placement;
	// 	Test.stopTest();

	// 	List<APXT_Redlining__Managed_Clause__c> managedClauses = [ SELECT id 
	// 																FROM APXT_Redlining__Managed_Clause__c 
	// 																WHERE Parent_a2S__r.Id = :contract.Id
	// 															];
	// 	System.assertEquals(4, managedClauses.size());
	// }

	// @istest
	// static void welcomeEmailFromContact() {
	// 	String mailAddr = 'test@test.nl';
		
	// 	Contact c = new Contact();
	// 	c.Email = mailAddr;
	// 	c.LastName = 'Test';
	// 	c.FirstName = 'Test';

	// 	insert c;

	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Contactpersoon_inhuur__c = c.Id;

	// 	insert p;

	// 	List<cxsrec__Placement__c> res = [SELECT Id, Contact_Welkomstmail_Email__c FROM cxsrec__Placement__c WHERE Id = :p.Id];

	// 	System.assert(res[0].Contact_Welkomstmail_Email__c == mailAddr);
	// }

	// @istest
	// static void welcomeEmailFromContactDontOverwrite() {
	// 	String contMailAddr = 'test@test.nl';
	// 	String plMailAdds = 'test2@nooverwrite.com';
		
	// 	Contact c = new Contact();
	// 	c.Email = contMailAddr;
	// 	c.LastName = 'Test';
	// 	c.FirstName = 'Test';

	// 	insert c;

	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Contactpersoon_inhuur__c = c.Id;
	// 	p.Contact_Welkomstmail_Email__c = plMailAdds;

	// 	insert p;

	// 	List<cxsrec__Placement__c> res = [SELECT Id, Contact_Welkomstmail_Email__c FROM cxsrec__Placement__c WHERE Id = :p.Id];

	// 	System.assert(res[0].Contact_Welkomstmail_Email__c == plMailAdds);
	// }

	// @istest
	// static void welcomeEmailNoAddress() {
	// 	Boolean err = false;
	// 	try {
	// 		Contact c = new Contact();
	// 		c.LastName = 'Test';
	// 		c.FirstName = 'Test';
	
	// 		insert c;
	
	// 		cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 		p.Contactpersoon_inhuur__c = c.Id;
	
	// 		insert p;
	// 	} 
	// 	catch (Exception e) {
	// 		err = true;
	// 	}

	// 	System.Assert(err == false);
	// }

	// @istest
	// static void welcomeEmailUpdateContact() {
	// 	String contMailAddr = 'test@test.nl';
	// 	String contMailAddr2 = 'test2@test.com';
		
	// 	Contact c = new Contact();
	// 	c.Email = contMailAddr;
	// 	c.LastName = 'Test';
	// 	c.FirstName = 'Test';

	// 	insert c;

	// 	Contact c2 = new Contact();
	// 	c2.Email = contMailAddr2;
	// 	c2.LastName = 'Test';
	// 	c2.FirstName = 'Test';

	// 	insert c2;

	// 	cxsrec__Placement__c p = TestDataFactory.getPlacement();
	// 	p.Contactpersoon_inhuur__c = c.Id;

	// 	insert p;

	// 	p.Contactpersoon_inhuur__c = c2.Id;

	// 	update p;

	// 	List<cxsrec__Placement__c> res = [SELECT Id, Contact_Welkomstmail_Email__c FROM cxsrec__Placement__c WHERE Id = :p.Id];

	// 	System.assert(res[0].Contact_Welkomstmail_Email__c == contMailAddr2);
	// }
	
	// @istest
	// static void checkCreatePlatformEventOnCreateTest() {
	// 	cxsrec__cxsCandidate__c c = new cxsrec__cxsCandidate__c(
	// 		cxsrec__Address_line_1__c = 'Wallstreet',
	// 		cxsrec__First_name__c = 'geen',
	// 		cxsrec__Last_name__c = 'geen',
	// 		cxsrec__Last_name_prefix__c = 'geen',
	// 		cxsrec__Town_city__c = 'geen',
	// 		cxsrec__Country__c = 'NL',
	// 		cxsrec__Date_of_birth__c = Date.today().addDays(-50),
	// 		cxsrec__Gender__c = 'geen',
	// 		cxsrec__Postcode__c = '1824EG',
	// 		cxsrec__mobilePhone__c = '0612345678',
	// 		cxsrec__E_mail_address__c = 'test@test.com'
	// 	);

	// 	insert c;


	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	p.Actie__c = 'Gereed maken';
	// 	p.Verwerkingsstatus__c = 'Nieuwe actie';
	// 	p.cxsrec__Candidate__c = c.Id;
	// 	p.HERO_Extra_portal_information__c = 'test';
	// 	p.HERO_Billed_rate_per_hour_placement__c = 50.00;
	// 	p.HERO_Hired_rate_per_hour_placement__c = 48.00;
	// 	p.Kostenplaats__c = 'geen';
	// 	p.Werkelijke_einddatum__c = Date.today().addDays(50);
	// 	p.Verwachte_einddatum__c = Date.today().addDays(50);
	// 	p.Grootboekrekening__c = 'geen';
	// 	p.HERO_Notice_period_placement__c = '1 month';
	// 	p.Overige_vergoedingen__c = 'geen';
	// 	p.HERO_Other_relevant_details_placement__c = 'geen';
	// 	p.Betaaltermijn_Tekst__c = '1 dag';
	// 	p.Tariefsbijzonderheden__c = 'Margin only';
	// 	p.cxsrec__Start_date__c = Date.today().addDays(1);
	// 	p.Reiskosten_bedrag__c = 50;
	// 	insert p;
		
	// 	p.Actie__c = 'Gereed maken';
	// 	p.Verwerkingsstatus__c = 'Gereed';
	// 	p.Status__c = 'Nieuwe plaatsing';
		
	// 	Test.startTest();
	// 	AntiRecursionCheck.firstRunPlacement = true;

	// 	update p;
	// 	Test.stopTest();
		
	// 	cxsrec__Placement__c placementAfterTest = [SELECT Platform_Event_Last_Publish_DateTime__c FROM cxsrec__Placement__c WHERE Id = :p.Id LIMIT 1];
	// 	Assert.isTrue(placementAfterTest.Platform_Event_Last_Publish_DateTime__c != null);
	// }

	// @istest
	// static void checkCreatePlatformEventOnCompleteTest() {
	// 	cxsrec__cxsCandidate__c c = new cxsrec__cxsCandidate__c(
	// 		cxsrec__Address_line_1__c = 'Wallstreet',
	// 		cxsrec__First_name__c = 'geen',
	// 		cxsrec__Last_name__c = 'geen',
	// 		cxsrec__Last_name_prefix__c = 'geen',
	// 		cxsrec__Town_city__c = 'geen',
	// 		cxsrec__Country__c = 'NL',
	// 		cxsrec__Date_of_birth__c = Date.today().addDays(-50),
	// 		cxsrec__Gender__c = 'geen',
	// 		cxsrec__Postcode__c = '1824EG',
	// 		cxsrec__mobilePhone__c = '0612345678',
	// 		cxsrec__E_mail_address__c = 'test@test.com'
	// 	);

	// 	insert c;


	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	p.Actie__c = 'Gereed maken';
	// 	p.Verwerkingsstatus__c = 'Nieuwe actie';
	// 	p.cxsrec__Candidate__c = c.Id;
	// 	p.HERO_Extra_portal_information__c = 'test';
	// 	p.HERO_Billed_rate_per_hour_placement__c = 50.00;
	// 	p.HERO_Hired_rate_per_hour_placement__c = 48.00;
	// 	p.Kostenplaats__c = 'geen';
	// 	p.Werkelijke_einddatum__c = Date.today().addDays(50);
	// 	p.Verwachte_einddatum__c = Date.today().addDays(50);
	// 	p.Grootboekrekening__c = 'geen';
	// 	p.HERO_Notice_period_placement__c = '1 month';
	// 	p.Overige_vergoedingen__c = 'geen';
	// 	p.HERO_Other_relevant_details_placement__c = 'geen';
	// 	p.Betaaltermijn_Tekst__c = '1 dag';
	// 	p.Tariefsbijzonderheden__c = 'Margin only';
	// 	p.cxsrec__Start_date__c = Date.today().addDays(1);
	// 	p.Reiskosten_bedrag__c = 50;
	// 	insert p;
		
	// 	p.Actie__c = 'Wordt beëindigd';
	// 	p.Verwerkingsstatus__c = 'Gereed';
	// 	p.Status__c = 'Actieve plaatsing';
	// 	p.Werkelijke_einddatum__c = Date.today().addDays(-1);

	// 	Test.startTest();
	// 	AntiRecursionCheck.firstRunPlacement = true;

	// 	update p;
	// 	Test.stopTest();

	// 	cxsrec__Placement__c placementAfterTest = [SELECT Platform_Event_Last_Publish_DateTime__c FROM cxsrec__Placement__c WHERE Id = :p.Id LIMIT 1];
	// 	Assert.isTrue(placementAfterTest.Platform_Event_Last_Publish_DateTime__c != null);
	// }

	// @istest
	// static void checkCreatePlatformEventOnRenewTest() {
	// 	cxsrec__cxsCandidate__c c = new cxsrec__cxsCandidate__c(
	// 		cxsrec__Address_line_1__c = 'Wallstreet',
	// 		cxsrec__First_name__c = 'geen',
	// 		cxsrec__Last_name__c = 'geen',
	// 		cxsrec__Last_name_prefix__c = 'geen',
	// 		cxsrec__Town_city__c = 'geen',
	// 		cxsrec__Country__c = 'NL',
	// 		cxsrec__Date_of_birth__c = Date.today().addDays(-50),
	// 		cxsrec__Gender__c = 'geen',
	// 		cxsrec__Postcode__c = '1824EG',
	// 		cxsrec__mobilePhone__c = '0612345678',
	// 		cxsrec__E_mail_address__c = 'test@test.com'
	// 	);
		
	// 	insert c;

	// 	cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
	// 	p.Actie__c = 'Gereed maken';
	// 	p.Verwerkingsstatus__c = 'Nieuwe actie';
	// 	p.cxsrec__Candidate__c = c.Id;
	// 	p.HERO_Extra_portal_information__c = 'test';
	// 	p.HERO_Billed_rate_per_hour_placement__c = 50.00;
	// 	p.HERO_Hired_rate_per_hour_placement__c = 48.00;
	// 	p.Kostenplaats__c = 'geen';
	// 	p.Werkelijke_einddatum__c = Date.today().addDays(50);
	// 	p.Verwachte_einddatum__c = Date.today().addDays(50);
	// 	p.Grootboekrekening__c = 'geen';
	// 	p.HERO_Notice_period_placement__c = '1 month';
	// 	p.Overige_vergoedingen__c = 'geen';
	// 	p.HERO_Other_relevant_details_placement__c = 'geen';
	// 	p.Betaaltermijn_Tekst__c = '1 dag';
	// 	p.Tariefsbijzonderheden__c = 'Margin only';
	// 	p.cxsrec__Start_date__c = Date.today().addDays(1);
	// 	p.Reiskosten_bedrag__c = 50;
	// 	insert p;
		
	// 	p.Actie__c = 'Wordt verlengd';
	// 	p.Verwerkingsstatus__c = 'Gereed';
	// 	p.Status__c = 'Actieve plaatsing';

	// 	Test.startTest();
	// 	AntiRecursionCheck.firstRunPlacement = true;
	// 	update p;
	// 	Test.stopTest();

	// 	cxsrec__Placement__c placementAfterTest = [SELECT Platform_Event_Last_Publish_DateTime__c FROM cxsrec__Placement__c WHERE Id = :p.Id LIMIT 1];
	// 	Assert.isTrue(placementAfterTest.Platform_Event_Last_Publish_DateTime__c != null);
	// }

	// @isTest
	// static void testContractingPhaseEmail() {
	// 	User professionalUser = TestDataFactory.getSimpleUser();
	// 	professionalUser.FirstName = 'Test';
	// 	professionalUser.LastName = 'Professional';
	// 	insert professionalUser;
		
	// 	System.runAs(professionalUser) {
	// 		cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 		placement.Contracting_phase_complete__c = false;
	// 		insert placement;
	
	// 		Test.startTest();
	// 		try {
	// 			placement.Contracting_phase_complete__c = true;
	// 			update placement;
	// 		} catch (Exception e) {
	// 			System.debug(e);
	// 		}
	// 		Test.stopTest();
	// 	}
	// }
	
	// @isTest
	// static void testAddOrRemovePlacementDossiers() {
	// 	cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
	// 	insert placement;

	// 	System.debug('placement: ' + placement);
	// 	System.debug('placement.cxsrec__Candidate__c: ' + placement.cxsrec__Candidate__c);
	// 	System.debug('placement.Inkooprelatie__c: ' + placement.Inkooprelatie__c);
	// 	System.debug('placement.Verkooprelatie__c: ' + placement.Verkooprelatie__c);
	// 	System.debug('placement.Opdrachtgever__c: ' + placement.Opdrachtgever__c);

	// 	List<Dossier__c> dossiers = [SELECT Id, Active_or_future_placements_count__c, Entity_has_active_or_future_placements__c
	// 								FROM Dossier__c 
	// 								WHERE Candidate__c = :placement.cxsrec__Candidate__c
	// 								OR Inkooprelatie__c = :placement.Inkooprelatie__c
	// 								OR Opdrachtgever__c = :placement.Opdrachtgever__c];
		
	// 	System.assertNotEquals(0, dossiers.size(), 'Dossiers should have been created');
	// 	for(Dossier__c dossier : dossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c, 
	// 						'Active placement count should be 1 after insert');
	// 		System.assertEquals(true, dossier.Entity_has_active_or_future_placements__c, 
	// 						'Has active or future placement should be true after insert');
	// 	}

	// 	Test.startTest();
	// 	delete placement;
	// 	Test.stopTest();

	// 	dossiers = [SELECT Id, Active_or_future_placements_count__c , Entity_has_active_or_future_placements__c
	// 				FROM Dossier__c 
	// 				WHERE Candidate__c = :placement.cxsrec__Candidate__c
	// 				OR Inkooprelatie__c = :placement.Inkooprelatie__c
	// 				OR Opdrachtgever__c = :placement.Opdrachtgever__c];
		
	// 	for(Dossier__c dossier : dossiers) {
	// 		System.assertEquals(0, dossier.Active_or_future_placements_count__c, 
	// 						'Active placement count should be 0 after delete');
	// 		System.assertEquals(false, dossier.Entity_has_active_or_future_placements__c, 
	// 						'Has active or future placement should be false after delete');
	// 	}
	// }

	// @IsTest
	// static void testAddOrRemovePlacementDossiersWithMultiplePlacements() {
	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__cxsCandidate__c candidate1 = TestDataFactory.getCandidate();
	// 	insert candidate1;

	// 	cxsrec__cxsCandidate__c candidate2 = TestDataFactory.getCandidate();
	// 	insert candidate2;

	// 	cxsrec__Placement__c placement1 = TestDataFactory.getPlacement();
	// 	placement1.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement1.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement1.cxsrec__Candidate__c = candidate1.Id;

	// 	cxsrec__Placement__c placement2 = TestDataFactory.getPlacement();
	// 	placement2.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement2.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement2.cxsrec__Candidate__c = candidate2.Id;

	// 	insert new List<cxsrec__Placement__c>{placement1, placement2};

	// 	List<Dossier__c> dossiers = [SELECT Id, Active_or_future_placements_count__c, 
	// 								Entity_has_active_or_future_placements__c,
	// 								Candidate__c,
	// 								Inkooprelatie__c,
	// 								Opdrachtgever__c
	// 								FROM Dossier__c 
	// 								WHERE 
	// 								(Candidate__c = :candidate1.Id
	// 								OR Candidate__c = :candidate2.Id
	// 								OR Inkooprelatie__c = :inkooprelatie.Id
	// 								OR Opdrachtgever__c = :verkooprelatie.Id)];

	// 	System.assertEquals(4, dossiers.size(), 'Dossiers should have been created');
	// 	for(Dossier__c dossier : dossiers) {
	// 		if (dossier.Candidate__c == candidate1.Id || dossier.Candidate__c == candidate2.Id) {
	// 			System.assertEquals(1, dossier.Active_or_future_placements_count__c, 
	// 							'Active placement count should be 1 after insert');
	// 			System.assertEquals(true, dossier.Entity_has_active_or_future_placements__c, 
	// 							'Has active or future placement should be true after insert');
	// 		} else {
	// 			System.assertEquals(2, dossier.Active_or_future_placements_count__c, 
	// 							'Active placement count should be 2 after insert');
	// 			System.assertEquals(true, dossier.Entity_has_active_or_future_placements__c, 
	// 							'Has active or future placement should be true after insert');
	// 		}
	// 	}

	// 	delete placement1;

	// 	dossiers = [SELECT Id, 
	// 				Candidate__c,
	// 				Inkooprelatie__c,
	// 				Opdrachtgever__c,
	// 				Active_or_future_placements_count__c, 
	// 				Entity_has_active_or_future_placements__c
	// 				FROM Dossier__c 
	// 				WHERE Candidate__c = :candidate1.Id
	// 				OR Candidate__c = :candidate2.Id
	// 				OR Inkooprelatie__c = :inkooprelatie.Id
	// 				OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : dossiers) {
	// 		if (dossier.Candidate__c == candidate1.Id) {
	// 			System.assertEquals(0, dossier.Active_or_future_placements_count__c, 
	// 							'Active placement count should be 0 after delete');
	// 			System.assertEquals(false, dossier.Entity_has_active_or_future_placements__c, 
	// 							'Has active or future placement should be false after delete');
	// 		}
	// 		else {
	// 			System.assertEquals(1, dossier.Active_or_future_placements_count__c, 
	// 							'Active placement count should be 1 after delete');
	// 			System.assertEquals(true, dossier.Entity_has_active_or_future_placements__c, 
	// 							'Has active or future placement should be true after delete');
	// 		}
	// 	}
	// }

	// @isTest
	// static void testChangingRelationshipOnPlacement() {
	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie(); 
	// 	insert verkooprelatie;

	// 	Inkooprelatie__c newInkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert newInkooprelatie;

	// 	Verkooprelatie__c newVerkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert newVerkooprelatie;

	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	cxsrec__cxsCandidate__c newCandidate = TestDataFactory.getCandidate();
	// 	insert newCandidate;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = candidate.Id;
	// 	insert placement;

	// 	List<Dossier__c> initialDossiers = [SELECT Id, Active_or_future_placements_count__c 
	// 									   FROM Dossier__c 
	// 									   WHERE Candidate__c = :candidate.Id
	// 									   OR Inkooprelatie__c = :inkooprelatie.Id
	// 									   OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : initialDossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c,
	// 						  'Initial active placement count should be 1');
	// 	}

	// 	Test.startTest();
	// 	placement.Inkooprelatie__c = newInkooprelatie.Id;
	// 	placement.Verkooprelatie__c = newVerkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = newCandidate.Id;
	// 	update placement;
	// 	Test.stopTest();

	// 	List<Dossier__c> oldDossiers = [SELECT Id, Active_or_future_placements_count__c
	// 								   FROM Dossier__c 
	// 								   WHERE Candidate__c = :candidate.Id
	// 								   OR Inkooprelatie__c = :inkooprelatie.Id
	// 								   OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : oldDossiers) {
	// 		System.assertEquals(0, dossier.Active_or_future_placements_count__c,
	// 						  'Old relationships should have count of 0');
	// 	}

	// 	List<Dossier__c> newDossiers = [SELECT Id, Active_or_future_placements_count__c
	// 								   FROM Dossier__c
	// 								   WHERE Candidate__c = :newCandidate.Id
	// 								   OR Inkooprelatie__c = :newInkooprelatie.Id
	// 								   OR Opdrachtgever__c = :newVerkooprelatie.Id];

	// 	for(Dossier__c dossier : newDossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c,
	// 						  'New relationships should have count of 1');
	// 	}
	// }

	// @isTest
	// static void testUncancelPlacementActivePlacements() {
	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = candidate.Id;
	// 	placement.Status__c = 'Actieve plaatsing';
	// 	placement.Verwerkingsstatus__c = 'Gereed';
	// 	placement.Actie__c = 'Geen';
	// 	insert placement;

	// 	List<Dossier__c> initialDossiers = [SELECT Id, Active_or_future_placements_count__c 
	// 									   FROM Dossier__c 
	// 									   WHERE Candidate__c = :candidate.Id
	// 									   OR Inkooprelatie__c = :inkooprelatie.Id
	// 									   OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : initialDossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c,
	// 						  'Initial active placement count should be 1');
	// 	}

	// 	Test.startTest();
	// 	placement.Status__c = 'Geannuleerd';
	// 	update placement;

	// 	List<Dossier__c> cancelledDossiers = [SELECT Id, Active_or_future_placements_count__c
	// 										 FROM Dossier__c 
	// 										 WHERE Candidate__c = :candidate.Id
	// 										 OR Inkooprelatie__c = :inkooprelatie.Id
	// 										 OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : cancelledDossiers) {
	// 		System.assertEquals(0, dossier.Active_or_future_placements_count__c,
	// 						  'Cancelled placement should have count of 0');
	// 	}

	// 	placement.Status__c = 'Actieve plaatsing';
	// 	update placement;
	// 	Test.stopTest();

	// 	List<Dossier__c> uncancelledDossiers = [SELECT Id, Active_or_future_placements_count__c
	// 										   FROM Dossier__c 
	// 										   WHERE Candidate__c = :candidate.Id
	// 										   OR Inkooprelatie__c = :inkooprelatie.Id
	// 										   OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : uncancelledDossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c,
	// 						  'Uncancelled placement should have count of 1');
	// 	}
	// }

	// @isTest
	// static void testEndedOrCancelledPlacement() {
	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = candidate.Id;
	// 	placement.Status__c = 'Actieve plaatsing';
	// 	placement.Verwerkingsstatus__c = 'Gereed';
	// 	placement.Actie__c = 'Geen';	
	// 	insert placement;

	// 	List<Dossier__c> initialDossiers = [SELECT Id, Active_or_future_placements_count__c 
	// 									   FROM Dossier__c 
	// 									   WHERE Candidate__c = :candidate.Id
	// 									   OR Inkooprelatie__c = :inkooprelatie.Id
	// 									   OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : initialDossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c,
	// 						  'Initial active placement count should be 1');
	// 	}

	// 	Test.startTest();
	// 	placement.Status__c = 'Beëindigd';
	// 	update placement;

	// 	List<Dossier__c> endedDossiers = [SELECT Id, Active_or_future_placements_count__c
	// 									 FROM Dossier__c 
	// 									 WHERE Candidate__c = :candidate.Id
	// 									 OR Inkooprelatie__c = :inkooprelatie.Id
	// 									 OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : endedDossiers) {
	// 		System.assertEquals(0, dossier.Active_or_future_placements_count__c,
	// 						  'Ended placement should have count of 0');
	// 	}

	// 	placement.Status__c = 'Actieve plaatsing';
	// 	update placement;
	// 	Test.stopTest();

	// 	List<Dossier__c> unendedDossiers = [SELECT Id, Active_or_future_placements_count__c
	// 									   FROM Dossier__c 
	// 									   WHERE Candidate__c = :candidate.Id
	// 									   OR Inkooprelatie__c = :inkooprelatie.Id
	// 									   OR Opdrachtgever__c = :verkooprelatie.Id];

	// 	for(Dossier__c dossier : unendedDossiers) {
	// 		System.assertEquals(1, dossier.Active_or_future_placements_count__c,
	// 						  'Unended placement should have count of 1');
	// 	}
	// }

	// @isTest
	// static void testCalculateHighestRequirements() {
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement1 = TestDataFactory.getPlacement();
	// 	placement1.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement1.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement1.cxsrec__Candidate__c = candidate.Id;
	// 	placement1.Status__c = 'Actieve plaatsing';
	// 	placement1.Verwerkingsstatus__c = 'Gereed';
	// 	placement1.Actie__c = 'Geen';
	// 	placement1.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement1.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement1.Business_liability_min_incident_coverage__c = 200000;
	// 	placement1.Business_liability_min_yearly_coverage__c = 2500000;
	// 	placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement1.Business_liability_insurance_required__c = 'No';

	// 	cxsrec__Placement__c placement2 = TestDataFactory.getPlacement();
	// 	placement2.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement2.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement2.cxsrec__Candidate__c = candidate.Id;
	// 	placement2.Status__c = 'Actieve plaatsing';
	// 	placement2.Verwerkingsstatus__c = 'Gereed';
	// 	placement2.Actie__c = 'Geen';
	// 	placement2.Prof_liability_min_incident_coverage__c = 150000;
	// 	placement2.Prof_liability_min_yearly_coverage__c = 1200000;
	// 	placement2.Business_liability_min_incident_coverage__c = 250000;
	// 	placement2.Business_liability_min_yearly_coverage__c = 3000000;
	// 	placement2.Prof_liability_insurance_required__c = 'Yes (adequate)';
	// 	placement2.Business_liability_insurance_required__c = 'Yes (minimum coverage)';

	// 	List<cxsrec__Placement__c> placements = new List<cxsrec__Placement__c>{placement1, placement2};

	// 	Dossier__c dossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 						   Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 						   Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						   FROM Dossier__c 
	// 						   WHERE Candidate__c = :candidate.Id];

	// 	PlacementTriggerHandler handler = new PlacementTriggerHandler();
	// 	PlacementTriggerHandler.InsuranceRequirements requirements = handler.calculateHighestRequirements(dossier, placements);

	// 	System.assertEquals('Yes (minimum coverage)', requirements.highestProfessionalInsuranceRequirement, 'Highest professional insurance requirement is not expected value');
	// 	System.assertEquals('Yes (minimum coverage)', requirements.highestBusinessInsuranceRequirement, 'Highest business insurance requirement is not expected value');
	// 	System.assertEquals(250000, requirements.highestBusinessMinIncidentCoverage, 'Highest business min incident coverage is not expected value');
	// 	System.assertEquals(3000000, requirements.highestBusinessMinYearlyCoverage, 'Highest business min yearly coverage is not expected value');
	// 	System.assertEquals(150000, requirements.highestProfessionalMinIncidentCoverage, 'Highest professional min incident coverage is not expected value');
	// 	System.assertEquals(1200000, requirements.highestProfessionalMinYearlyCoverage, 'Highest professional min yearly coverage is not expected value');
	// }

	// @isTest
	// static void testUpdateVendorDossierInsuranceAdded() {
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE Inkooprelatie__c = :inkooprelatie.Id];
	// 	dossier.Prof_liability_insurance_required__c = 'No';
	// 	dossier.Business_liability_insurance_required__c = 'No';
	// 	dossier.Business_liability_min_incident_coverage__c = 0;
	// 	dossier.Business_liability_min_yearly_coverage__c = 0;
	// 	dossier.Prof_liability_min_incident_coverage__c = 0;
	// 	dossier.Prof_liability_min_yearly_coverage__c = 0;

	// 	update dossier;

	// 	cxsrec__Placement__c placement1 = TestDataFactory.getPlacement();
	// 	placement1.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement1.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement1.cxsrec__Candidate__c = candidate.Id;
	// 	placement1.Status__c = 'Actieve plaatsing';
	// 	placement1.Verwerkingsstatus__c = 'Gereed';
	// 	placement1.Actie__c = 'Geen';
	// 	placement1.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement1.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement1.Business_liability_min_incident_coverage__c = 200000;
	// 	placement1.Business_liability_min_yearly_coverage__c = 2500000;
	// 	placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement1.Business_liability_insurance_required__c = 'No';
		
	// 	Test.startTest();
	// 	insert placement1;

	// 	Dossier__c updatedDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 					  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 					  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 			   FROM Dossier__c 
	// 			   WHERE Id = :dossier.Id];

	// 	System.assertEquals('Yes (minimum coverage)', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should be required');
	// 	System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance is not expected value');
	// 	System.assertEquals(200000, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage is not expected value ' + updatedDossier.Business_liability_min_incident_coverage__c);
	// 	System.assertEquals(2500000, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage is not expected value ' + updatedDossier.Business_liability_min_yearly_coverage__c);
	// 	System.assertEquals(100000, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage is not expected value ' + updatedDossier.Prof_liability_min_incident_coverage__c);
	// 	System.assertEquals(1000000, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage is not expected value ' + updatedDossier.Prof_liability_min_yearly_coverage__c);
	// 	dossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 					  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 					  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 			   FROM Dossier__c 
	// 			   WHERE Id = :dossier.Id];

	// 	cxsrec__Placement__c placement2 = TestDataFactory.getPlacement();
	// 	placement2.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement2.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement2.cxsrec__Candidate__c = candidate.Id;
	// 	placement2.Status__c = 'Actieve plaatsing';
	// 	placement2.Verwerkingsstatus__c = 'Gereed';
	// 	placement2.Actie__c = 'Geen';
	// 	placement2.Prof_liability_min_incident_coverage__c = 200000;
	// 	placement2.Prof_liability_min_yearly_coverage__c = 900000;
	// 	placement2.Business_liability_min_incident_coverage__c = 100000;
	// 	placement2.Business_liability_min_yearly_coverage__c = 5000000;
	// 	placement2.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement2.Business_liability_insurance_required__c = 'Yes (adequate)';

	// 	insert placement2;
	// 	Test.stopTest();

	// 	updatedDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 					  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 					  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 			   FROM Dossier__c 
	// 			   WHERE Id = :dossier.Id];	

	// 	System.assertEquals('Yes (minimum coverage)', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should be required');
	// 	System.assertEquals('Yes (adequate)', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance is not expected value');
	// 	System.assertEquals(200000, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage is not expected value ' + updatedDossier.Business_liability_min_incident_coverage__c);
	// 	System.assertEquals(5000000, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage is not expected value ' + updatedDossier.Business_liability_min_yearly_coverage__c);
	// 	System.assertEquals(200000, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage is not expected value ' + updatedDossier.Prof_liability_min_incident_coverage__c);
	// 	System.assertEquals(1000000, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage is not expected value ' + updatedDossier.Prof_liability_min_yearly_coverage__c);
	// }

	// @isTest
	// static void testLastPlacementDeletion() {
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;
	// 	System.debug('inkooprelatie: ' + inkooprelatie.Id);

	// 	System.assertEquals(1, [SELECT COUNT() FROM Dossier__c WHERE Inkooprelatie__c = :inkooprelatie.Id], 'Dossier should exist');

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = candidate.Id;
	// 	placement.Status__c = 'Actieve plaatsing';
	// 	placement.Verwerkingsstatus__c = 'Gereed';
	// 	placement.Actie__c = 'Geen';
	// 	placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement.Business_liability_insurance_required__c = 'No';
	// 	placement.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement.Business_liability_min_incident_coverage__c = 200000;
	// 	placement.Business_liability_min_yearly_coverage__c = 2500000;
	// 	insert placement;

	// 	cxsrec__Placement__c insertedPlacement = [SELECT Id, Status__c FROM cxsrec__Placement__c WHERE Id = :placement.Id];
	// 	System.assertNotEquals(null, insertedPlacement, 'Placement should be inserted');
	// 	System.assertEquals('Actieve plaatsing', insertedPlacement.Status__c, 'Placement status should be Actieve plaatsing');

	// 	Test.startTest();
	// 	delete placement;
	// 	Test.stopTest();

	// 	Integer countPlacements = [SELECT COUNT() FROM cxsrec__Placement__c WHERE Id = :placement.Id];
	// 	System.assertEquals(0, countPlacements, 'Placement should be deleted');

	// 	List<Dossier__c> updatedDossiers = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 								  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 								  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						   FROM Dossier__c 
	// 						   WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals(1, updatedDossiers.size(), 'Dossier should exist');
	// 	Dossier__c updatedDossier = updatedDossiers[0];
	// 	System.assertEquals('No', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should not be required');
	// 	System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance should not be required');
	// 	System.assertEquals(0, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 0');
	// 	System.assertEquals(0, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 0');
	// 	System.assertEquals(0, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 0');
	// 	System.assertEquals(0, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 0');
	// }

	// @isTest
	// static void testPlacementDeletion() {
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	System.assertEquals(1, [SELECT COUNT() FROM Dossier__c WHERE Inkooprelatie__c = :inkooprelatie.Id], 'Dossier should not exist');

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement1 = TestDataFactory.getPlacement();
	// 	placement1.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement1.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement1.cxsrec__Candidate__c = candidate.Id;
	// 	placement1.Status__c = 'Actieve plaatsing';
	// 	placement1.Verwerkingsstatus__c = 'Gereed';
	// 	placement1.Actie__c = 'Geen';
	// 	placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement1.Business_liability_insurance_required__c = 'No';
	// 	placement1.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement1.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement1.Business_liability_min_incident_coverage__c = 200000;
	// 	placement1.Business_liability_min_yearly_coverage__c = 2500000;
	// 	insert placement1;

	// 	cxsrec__Placement__c placement2 = TestDataFactory.getPlacement();
	// 	placement2.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement2.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement2.cxsrec__Candidate__c = candidate.Id;
	// 	placement2.Status__c = 'Actieve plaatsing';
	// 	placement2.Verwerkingsstatus__c = 'Gereed';
	// 	placement2.Actie__c = 'Geen';
	// 	placement2.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement2.Business_liability_insurance_required__c = 'No';
	// 	placement2.Prof_liability_min_incident_coverage__c = 10000;
	// 	placement2.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement2.Business_liability_min_incident_coverage__c = 20000;
	// 	placement2.Business_liability_min_yearly_coverage__c = 500000;
	// 	insert placement2;

	// 	Test.startTest();
	// 	delete placement1;
	// 	Test.stopTest();

	// 	Dossier__c updatedDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 								  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 								  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						   FROM Dossier__c 
	// 						   WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals('Yes (minimum coverage)', updatedDossier.Prof_liability_insurance_required__c, 'Professional liability insurance should be required');
	// 	System.assertEquals('No', updatedDossier.Business_liability_insurance_required__c, 'Business liability insurance should not be required');
	// 	System.assertEquals(20000, updatedDossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 20000');
	// 	System.assertEquals(500000, updatedDossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 500000');
	// 	System.assertEquals(10000, updatedDossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 10000');
	// 	System.assertEquals(1000000, updatedDossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 1000000');
	// }

	// @isTest
	// static void testUpdateVendorDossierInsuranceOnVendorChange() {
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie2 = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie2;

	// 	Inkooprelatie__c inkooprelatie1 = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie1;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Inkooprelatie__c = inkooprelatie1.Id;
	// 	placement.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = candidate.Id;
	// 	placement.Status__c = 'Actieve plaatsing';
	// 	placement.Verwerkingsstatus__c = 'Gereed';
	// 	placement.Actie__c = 'Geen';
	// 	placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement.Business_liability_min_incident_coverage__c = 200000;
	// 	placement.Business_liability_min_yearly_coverage__c = 2500000;
	// 	insert placement;

	// 	Test.startTest();
	// 	placement.Inkooprelatie__c = inkooprelatie2.Id;
	// 	update placement;
	// 	Test.stopTest();

	// 	Dossier__c dossier1 = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 						  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 						  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						  FROM Dossier__c 
	// 						  WHERE Inkooprelatie__c = :inkooprelatie1.Id];

	// 	System.assertEquals('No', dossier1.Prof_liability_insurance_required__c, 'Professional liability insurance should not be required for first candidate');
	// 	System.assertEquals('No', dossier1.Business_liability_insurance_required__c, 'Business liability insurance should not be required for first candidate');
	// 	System.assertEquals(0, dossier1.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 0 for first candidate');
	// 	System.assertEquals(0, dossier1.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 0 for first candidate');
	// 	System.assertEquals(0, dossier1.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 0 for first candidate');
	// 	System.assertEquals(0, dossier1.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 0 for first candidate');

	// 	Dossier__c dossier2 = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 						  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 						  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						  FROM Dossier__c 
	// 						  WHERE Inkooprelatie__c = :inkooprelatie2.Id];

	// 	System.assertEquals('Yes (minimum coverage)', dossier2.Prof_liability_insurance_required__c, 'Professional liability insurance should be required for second candidate');
	// 	System.assertEquals('Yes (minimum coverage)', dossier2.Business_liability_insurance_required__c, 'Business liability insurance should be required for second candidate');
	// 	System.assertEquals(200000, dossier2.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be 200000 for second candidate');
	// 	System.assertEquals(2500000, dossier2.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be 2500000 for second candidate');
	// 	System.assertEquals(100000, dossier2.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be 100000 for second candidate');
	// 	System.assertEquals(1000000, dossier2.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be 1000000 for second candidate');
	// }

	// @isTest
	// static void testPlacementInsuranceRequirementsChange() {
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement.cxsrec__Candidate__c = candidate.Id;
	// 	placement.Status__c = 'Actieve plaatsing';
	// 	placement.Verwerkingsstatus__c = 'Gereed';
	// 	placement.Actie__c = 'Geen';
	// 	placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	placement.Business_liability_min_incident_coverage__c = 200000;
	// 	placement.Business_liability_min_yearly_coverage__c = 2500000;
	// 	insert placement;

	// 	Test.startTest();
	// 	placement.Prof_liability_insurance_required__c = 'Yes (adequate)';
	// 	placement.Business_liability_insurance_required__c = 'Yes (adequate)';
	// 	placement.Prof_liability_min_incident_coverage__c = 500000;
	// 	placement.Prof_liability_min_yearly_coverage__c = 5000000;
	// 	placement.Business_liability_min_incident_coverage__c = 1000000;
	// 	placement.Business_liability_min_yearly_coverage__c = 10000000;
	// 	update placement;
	// 	Test.stopTest();

	// 	Dossier__c dossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 						 Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 						 Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						 FROM Dossier__c 
	// 						 WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals('Yes (adequate)', dossier.Prof_liability_insurance_required__c, 'Professional liability insurance requirement should be updated');
	// 	System.assertEquals('Yes (adequate)', dossier.Business_liability_insurance_required__c, 'Business liability insurance requirement should be updated');
	// 	System.assertEquals(1000000, dossier.Business_liability_min_incident_coverage__c, 'Business liability min incident coverage should be updated');
	// 	System.assertEquals(10000000, dossier.Business_liability_min_yearly_coverage__c, 'Business liability min yearly coverage should be updated');
	// 	System.assertEquals(500000, dossier.Prof_liability_min_incident_coverage__c, 'Professional liability min incident coverage should be updated');
	// 	System.assertEquals(5000000, dossier.Prof_liability_min_yearly_coverage__c, 'Professional liability min yearly coverage should be updated');
	// }

	// @isTest
	// static void testPlacementAdditionsDeletionsUncancellingWithInsuranceUpdate() {
	// 	// Setup test data
	// 	cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
	// 	insert candidate;

	// 	Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
	// 	insert inkooprelatie;

	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	insert verkooprelatie;

	// 	Test.startTest();
	// 	// Create and insert placements
	// 	cxsrec__Placement__c placement1 = TestDataFactory.getPlacement();
	// 	placement1.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement1.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement1.Opdrachtgever__c = verkooprelatie.Id;
	// 	placement1.cxsrec__Candidate__c = candidate.Id;
	// 	placement1.Status__c = 'Actieve plaatsing';
	// 	placement1.Verwerkingsstatus__c = 'Gereed';
	// 	placement1.Actie__c = 'Geen';
	// 	placement1.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement1.Business_liability_insurance_required__c = 'No';
	// 	placement1.Prof_liability_min_incident_coverage__c = 100000;
	// 	placement1.Prof_liability_min_yearly_coverage__c = 25000000;
	// 	placement1.Business_liability_min_incident_coverage__c = 200000;
	// 	placement1.Business_liability_min_yearly_coverage__c = 2500000;
	// 	insert placement1;

	// 	cxsrec__Placement__c placement2 = TestDataFactory.getPlacement();
	// 	placement2.Inkooprelatie__c = inkooprelatie.Id;
	// 	placement2.Verkooprelatie__c = verkooprelatie.Id;
	// 	placement2.Opdrachtgever__c = verkooprelatie.Id;
	// 	placement2.cxsrec__Candidate__c = candidate.Id;
	// 	placement2.Status__c = 'Actieve plaatsing';
	// 	placement2.Verwerkingsstatus__c = 'Gereed';
	// 	placement2.Actie__c = 'Geen';
	// 	placement2.Prof_liability_insurance_required__c = 'Yes (adequate)';
	// 	placement2.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement2.Prof_liability_min_incident_coverage__c = 150000;
	// 	placement2.Prof_liability_min_yearly_coverage__c = 1200000;
	// 	placement2.Business_liability_min_incident_coverage__c = 250000;
	// 	placement2.Business_liability_min_yearly_coverage__c = 3000000;
	// 	insert placement2;

	// 	Dossier__c initialDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 								  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 								  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 						   FROM Dossier__c 
	// 						   WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals('Yes (minimum coverage)', initialDossier.Business_liability_insurance_required__c, 'Initial business liability insurance should be required');
	// 	System.assertEquals('Yes (minimum coverage)', initialDossier.Prof_liability_insurance_required__c, 'Initial professional liability insurance should be required');
	// 	System.assertEquals(250000, initialDossier.Business_liability_min_incident_coverage__c, 'Initial business liability min incident coverage should be 250000');
	// 	System.assertEquals(3000000, initialDossier.Business_liability_min_yearly_coverage__c, 'Initial business liability min yearly coverage should be 3000000');
	// 	System.assertEquals(150000, initialDossier.Prof_liability_min_incident_coverage__c, 'Initial professional liability min incident coverage should be 150000');
	// 	System.assertEquals(25000000, initialDossier.Prof_liability_min_yearly_coverage__c, 'Initial professional liability min yearly coverage should be 1200000');

	// 	// Test deletion of a placement
	// 	delete placement1;

	// 	Dossier__c afterDeletionDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 										Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 										Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 									 FROM Dossier__c 
	// 									 WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals('Yes (adequate)', afterDeletionDossier.Prof_liability_insurance_required__c, 'After deletion, professional liability insurance should be adequate');
	// 	System.assertEquals('Yes (minimum coverage)', afterDeletionDossier.Business_liability_insurance_required__c, 'After deletion, business liability insurance should be required');
	// 	System.assertEquals(250000, afterDeletionDossier.Business_liability_min_incident_coverage__c, 'After deletion, business liability min incident coverage should be 250000');
	// 	System.assertEquals(3000000, afterDeletionDossier.Business_liability_min_yearly_coverage__c, 'After deletion, business liability min yearly coverage should be 3000000');
	// 	System.assertEquals(150000, afterDeletionDossier.Prof_liability_min_incident_coverage__c, 'After deletion, professional liability min incident coverage should be 150000');
	// 	System.assertEquals(1200000, afterDeletionDossier.Prof_liability_min_yearly_coverage__c, 'After deletion, professional liability min yearly coverage should be 1200000');

	// 	// Test cancelling and uncancelling a placement
	// 	placement2.Status__c = 'Geannuleerd';
	// 	update placement2;

	// 	Dossier__c afterCancellationDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 											Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 											Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 										 FROM Dossier__c 
	// 										 WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals('No', afterCancellationDossier.Prof_liability_insurance_required__c, 'After cancellation, professional liability insurance should not be required');
	// 	System.assertEquals('No', afterCancellationDossier.Business_liability_insurance_required__c, 'After cancellation, business liability insurance should not be required');
	// 	System.assertEquals(0, afterCancellationDossier.Business_liability_min_incident_coverage__c, 'After cancellation, business liability min incident coverage should be 0');
	// 	System.assertEquals(0, afterCancellationDossier.Business_liability_min_yearly_coverage__c, 'After cancellation, business liability min yearly coverage should be 0');
	// 	System.assertEquals(0, afterCancellationDossier.Prof_liability_min_incident_coverage__c, 'After cancellation, professional liability min incident coverage should be 0');
	// 	System.assertEquals(0, afterCancellationDossier.Prof_liability_min_yearly_coverage__c, 'After cancellation, professional liability min yearly coverage should be 0');

	// 	placement2.Status__c = 'Actieve plaatsing';
	// 	update placement2;
	// 	Test.stopTest();

	// 	Dossier__c afterUncancellationDossier = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 											  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c,
	// 											  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c
	// 										   FROM Dossier__c 
	// 										   WHERE Inkooprelatie__c = :inkooprelatie.Id];

	// 	System.assertEquals('Yes (adequate)', afterUncancellationDossier.Prof_liability_insurance_required__c, 'After uncancellation, professional liability insurance should be adequate');
	// 	System.assertEquals('Yes (minimum coverage)', afterUncancellationDossier.Business_liability_insurance_required__c, 'After uncancellation, business liability insurance should be required');
	// 	System.assertEquals(250000, afterUncancellationDossier.Business_liability_min_incident_coverage__c, 'After uncancellation, business liability min incident coverage should be 250000');
	// 	System.assertEquals(3000000, afterUncancellationDossier.Business_liability_min_yearly_coverage__c, 'After uncancellation, business liability min yearly coverage should be 3000000');
	// 	System.assertEquals(150000, afterUncancellationDossier.Prof_liability_min_incident_coverage__c, 'After uncancellation, professional liability min incident coverage should be 150000');
	// 	System.assertEquals(1200000, afterUncancellationDossier.Prof_liability_min_yearly_coverage__c, 'After uncancellation, professional liability min yearly coverage should be 1200000');
	// }

	// @isTest
	// static void testGetInsuranceRequirementsFromCustomer() {
	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	verkooprelatie.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	verkooprelatie.Business_liability_insurance_required__c = 'Yes (adequate)';
	// 	verkooprelatie.Prof_liability_min_incident_coverage__c = 100000;
	// 	verkooprelatie.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	verkooprelatie.Business_liability_min_incident_coverage__c = 200000;
	// 	verkooprelatie.Business_liability_min_yearly_coverage__c = 2000000;
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Opdrachtgever__c = verkooprelatie.Id;
	// 	insert placement;

	// 	Test.startTest();
	// 	List<cxsrec__Placement__c> placements = new List<cxsrec__Placement__c>{placement};
	// 	PlacementTriggerHandler handler = new PlacementTriggerHandler();
	// 	handler.getInsuranceRequirementsFromCustomer(placements);
	// 	Test.stopTest();

	// 	placement = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 				  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c,
	// 				  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c
	// 				  FROM cxsrec__Placement__c WHERE Id = :placement.Id];

	// 	System.assertEquals('Yes (minimum coverage)', placement.Prof_liability_insurance_required__c, 
	// 		'Professional liability requirement should match verkooprelatie');
	// 	System.assertEquals('Yes (adequate)', placement.Business_liability_insurance_required__c,
	// 		'Business liability requirement should match verkooprelatie');
	// 	System.assertEquals(100000, placement.Prof_liability_min_incident_coverage__c,
	// 		'Professional liability incident coverage should match verkooprelatie');
	// 	System.assertEquals(1000000, placement.Prof_liability_min_yearly_coverage__c,
	// 		'Professional liability yearly coverage should match verkooprelatie');
	// 	System.assertEquals(200000, placement.Business_liability_min_incident_coverage__c,
	// 		'Business liability incident coverage should match verkooprelatie');
	// 	System.assertEquals(2000000, placement.Business_liability_min_yearly_coverage__c,
	// 		'Business liability yearly coverage should match verkooprelatie');
	// }

	// @isTest
	// static void testGetInsuranceRequirementsFromCustomerWhenAlreadySet() {
	// 	Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkooprelatie();
	// 	verkooprelatie.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	verkooprelatie.Business_liability_insurance_required__c = 'Yes (adequate)';
	// 	verkooprelatie.Prof_liability_min_incident_coverage__c = 100000;
	// 	verkooprelatie.Prof_liability_min_yearly_coverage__c = 1000000;
	// 	verkooprelatie.Business_liability_min_incident_coverage__c = 200000;
	// 	insert verkooprelatie;

	// 	cxsrec__Placement__c placement = TestDataFactory.getPlacement();
	// 	placement.Opdrachtgever__c = verkooprelatie.Id;
	// 	placement.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
	// 	placement.Business_liability_insurance_required__c = 'No';
	// 	placement.Prof_liability_min_incident_coverage__c = 0;
	// 	insert placement;

	// 	Test.startTest();
	// 	List<cxsrec__Placement__c> placements = new List<cxsrec__Placement__c>{placement};
	// 	PlacementTriggerHandler handler = new PlacementTriggerHandler();
	// 	handler.getInsuranceRequirementsFromCustomer(placements);
	// 	Test.stopTest();

	// 	placement = [SELECT Id, Prof_liability_insurance_required__c, Business_liability_insurance_required__c,
	// 				  Prof_liability_min_incident_coverage__c, Prof_liability_min_yearly_coverage__c,
	// 				  Business_liability_min_incident_coverage__c, Business_liability_min_yearly_coverage__c
	// 				  FROM cxsrec__Placement__c WHERE Id = :placement.Id];

	// 	System.assertEquals('Yes (minimum coverage)', placement.Prof_liability_insurance_required__c, 
	// 		'Professional liability requirement should not be updated');
	// 	System.assertEquals('No', placement.Business_liability_insurance_required__c,
	// 		'Business liability requirement should not be updated');
	// 	System.assertEquals(0, placement.Prof_liability_min_incident_coverage__c,
	// 		'Professional liability incident coverage should not be updated');
	// 	System.assertEquals(1000000, placement.Prof_liability_min_yearly_coverage__c,
	// 		'Professional liability yearly coverage should match opdrachtgever');
	// 	System.assertEquals(200000, placement.Business_liability_min_incident_coverage__c,
	// 		'Business liability incident coverage should match verkooprelatie');
	// 	System.assertEquals(0, placement.Business_liability_min_yearly_coverage__c,
	// 		'Business liability yearly coverage should match verkooprelatie');
	// }
}