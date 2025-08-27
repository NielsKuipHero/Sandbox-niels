@istest
public class CongaContractTriggerTest {

	@istest
	public static void testSetTimestamp(){
		Conga_Contract__c contract = TestDataFactory.getFullInkoopContractNoPlacement();
		contract.Status__c = 'Concept';
		contract.Verwerkingsstatus__c = 'Nieuwe actie';
		insert contract;

		contract.Verwerkingsstatus__c = 'Valideren';
		
		Test.startTest();
		update contract;
		Test.stopTest();

		Conga_Contract__c contractAssert = [SELECT id, Timestamp_valideren__c FROM Conga_Contract__c WHERE id = :contract.Id];
		Assert.isNotNull(contractAssert.Timestamp_valideren__c);
	}

	@istest
	public static void testPlacementVerwerkingsstatus(){
		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		p.Actie__c = 'Gereed maken';
		insert p;

		Conga_Contract__c contract = TestDataFactory.getFullInkoopContractNoPlacement();
		contract.Plaatsing__c = p.id;
		contract.Status__c = 'Concept';
		contract.Verwerkingsstatus__c = 'Nieuwe actie';

		insert contract;

		Conga_Contract__c contract1 = TestDataFactory.getFullInkoopContractNoPlacement();
		contract1.Plaatsing__c = p.id;
		contract1.Verwerkingsstatus__c = 'In behandeling';
		
		insert contract1;

		test.startTest();
		contract.Verwerkingsstatus__c = 'In behandeling';
		update contract;
		test.stopTest();

		cxsrec__Placement__c returnP = [SELECT id, Verwerkingsstatus__c FROM cxsrec__Placement__c LIMIT 1];
		System.assert(returnP.Verwerkingsstatus__c == 'In Behandeling');  
	}

	@istest
    static public void testFillLookup() {
		cxsrec__Placement__c plaatsing = TestDataFactory.getPlacement();
        insert plaatsing;

		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Type__c = 'Inkoop';
		contract.Plaatsing__c = plaatsing.id;
		insert contract;

        List<Conga_Contract__c> contractsList = new List<Conga_Contract__c>();
        contractsList.add(contract);

        Test.startTest();
        CongaContractTriggerHandler.FillLookup(contractsList);
        Test.stopTest();

        cxsrec__Placement__c updatedPlacement = [SELECT Id, Conga_Contract_Inkoop__c FROM cxsrec__Placement__c WHERE Id = :plaatsing.Id];

        System.assertEquals(contract.Id, updatedPlacement.Conga_Contract_Inkoop__c);
    }

	@istest
	public static void testClauseBundleSelection(){
		Conga_Contract__c contract = TestDataFactory.getFullInkoopContractNoPlacement();

		cxsrec__Placement__c plaatsing = TestDataFactory.getPlacement();
		plaatsing.Inkooprelatie__c = contract.Inkooprelatie__c;
		insert plaatsing;

		test.startTest();
		contract.Plaatsing__c = plaatsing.id;
		insert contract;
		test.stopTest();

		List<APXT_Redlining__Managed_Clause__c> managedClauses = [SELECT id FROM APXT_Redlining__Managed_Clause__c];
		System.assert(managedClauses.size() == 6);
	}

	@istest
	public static void testClauseBundleSelectionVerlenging(){
		APXT_Redlining__Clause_Bundle__c clauseBundle = TestDataFactory.getClauseBundle();
		insert clauseBundle;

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

		APXT_Redlining__Bundle_Clause__c bundleClause = TestDataFactory.getBundleClause();
		bundleClause.APXT_Redlining__Clause_Bundle__c = clauseBundle.id;
		bundleClause.APXT_Redlining__Clause__c = clause.id;
		bundleClause.APXT_Redlining__Clause_Configuration__c = config.id;
		bundleClause.APXT_Redlining__Order__c = 1;
		insert bundleClause;

		Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkoopRelatie();
		verkooprelatie.Raamovereenkomst_verkoop_clausule_set__c = clauseBundle.id;
		insert verkooprelatie;

		Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
		inkooprelatie.Modelovereenkomst_Clausule_Set__c = clauseBundle.id;
		insert inkooprelatie;

		cxsrec__Placement__c plaatsing = TestDataFactory.getPlacement();
		plaatsing.Inkooprelatie__c = inkooprelatie.id;
		insert plaatsing;

		Conga_Contract__c contract = new Conga_Contract__c();
		contract.Inkooprelatie__c = inkooprelatie.id;
		contract.Verkooprelatie__c = verkooprelatie.id;
		contract.Type__c = 'Inkoop';
		contract.Plaatsing__c = plaatsing.id;
		insert contract;

		Test.startTest();
		Conga_Contract__c contractVerlenging = new Conga_Contract__c();
		contractVerlenging.Inkooprelatie__c = inkooprelatie.id;
		contractVerlenging.Verkooprelatie__c = verkooprelatie.id;
		contractVerlenging.Type__c = 'Inkoop';
		contractVerlenging.Plaatsing__c = plaatsing.id;
		contractVerlenging.Verlenging_van__c = contract.Id;
		insert contractVerlenging;
		Test.stopTest();

		List<APXT_Redlining__Managed_Clause__c> managedClauses = [SELECT id FROM APXT_Redlining__Managed_Clause__c WHERE Parent_a2S__c = :contractVerlenging.Id];

		System.assert(managedClauses.size() > 0);
	}

	@istest
	public static void TestUpdateAllowSignature()
	{
		List<String> placementIdArray = new List<String>();

		cxsrec__Placement__c placement = TestDataFactory.getPlacement();
		insert placement;

		// Conga_Contract__c inkoopContract = TestDataFactory.getCongaContract();
		Conga_Contract__c inkoopContract = TestDataFactory.getFullInkoopContractNoPlacement();
		inkoopContract.Plaatsing__c = placement.Id;
		// inkoopContract.Type__c = 'Inkoop';
		insert inkoopContract;
		
		// Conga_Contract__c verkoopContract = TestDataFactory.getCongaContract();
		Conga_Contract__c verkoopContract = TestDataFactory.getFullVerkoopContract();
		verkoopContract.Plaatsing__c = placement.Id;
		placementIdArray.add(verkoopContract.Plaatsing__c);
		insert verkoopContract;

		verkoopContract.Verwerkingsstatus__c = 'Gereed';
		verkoopContract.Type__c = 'Verkoop';

		Test.startTest();
		update verkoopContract;
		Test.stopTest();

		//QUERY INKOOPCONTRACT
		Conga_Contract__c updatedInkoopContract = [
			SELECT
				Id, Sta_ondertekening_toe__c
			FROM
				Conga_Contract__c
			WHERE
				Id = :inkoopcontract.Id
		];
		
		System.assert(updatedInkoopContract.Sta_ondertekening_toe__c == true);
	}

	@istest
	static void				emptyClauseBundle() {
		Boolean ex = false;
		try {
			Conga_Contract__c contract = TestDataFactory.getFullInkoopContractEmptyClauseBundle();

			Test.startTest();
			insert contract;
			Test.stopTest();
		}
		catch (Exception e) {
			ex = true;
		}

		System.assert(ex == false);
	}

	@istest
	static void				noClauseBundle() {
		Boolean ex = false;
		try {
			Conga_Contract__c contract = TestDataFactory.getInkoopContractNoClauses();

			Test.startTest();
			insert contract;
			Test.stopTest();
		}
		catch (Exception e) {
			ex = true;
		}
		System.assert(ex == false);
	}
}
// @istest
// public class CongaContractTriggerTest {

// 	@istest
// 	public static void testPlacementVerwerkingsstatus(){
// 		cxsrec__Placement__c p = TestDataFactory.getPlacement();
// 		p.Actie__c = 'Gereed maken';
// 		insert p;

// 		Conga_Contract__c contract = new Conga_Contract__c();
// 		contract.Type__c = 'Inkoop';
// 		contract.Plaatsing__c = p.id;
// 		contract.Status__c = 'Concept';
// 		contract.Verwerkingsstatus__c = 'Nieuwe actie';
// 		insert contract;

// 		Conga_Contract__c contract1 = new Conga_Contract__c();
// 		contract1.Type__c = 'Inkoop';
// 		contract1.Plaatsing__c = p.id;
// 		contract1.Status__c = 'Concept';
// 		contract1.Verwerkingsstatus__c = 'In behandeling';
// 		insert contract1;

// 		test.startTest();
// 		contract.Verwerkingsstatus__c = 'In behandeling';
// 		update contract;
// 		test.stopTest();

// 		cxsrec__Placement__c returnP = [SELECT id, Verwerkingsstatus__c FROM cxsrec__Placement__c LIMIT 1];
// 		System.assert(returnP.Verwerkingsstatus__c == 'In Behandeling');        
// 	}

// 	@istest
// 	public static void testClauseBundleSelection(){
// 		APXT_Redlining__Clause_Bundle__c clauseBundle = TestDataFactory.getClauseBundle();
// 		insert clauseBundle;

// 		APXT_Redlining__Clause__c clause = TestDataFactory.getClause();
// 		insert clause;

// 		APXT_Redlining__Clause_Revision__c revisionClause = TestDataFactory.getClauseRevision();
// 		revisionClause.APXT_Redlining__Clause__c = clause.id;
// 		revisionClause.APXT_Redlining__Revision__c = 1;
// 		insert revisionClause;

// 		clause.APXT_Redlining__Latest_Revision__c = revisionClause.id;
// 		update clause;

// 		APXT_Redlining__Clause_Configuration__c config = TestDataFactory.getClauseConfig();
// 		config.APXT_Redlining__Clause__c = clause.id;
// 		insert config;

// 		APXT_Redlining__Bundle_Clause__c bundleClause = TestDataFactory.getBundleClause();
// 		bundleClause.APXT_Redlining__Clause_Bundle__c = clauseBundle.id;
// 		bundleClause.APXT_Redlining__Clause__c = clause.id;
// 		bundleClause.APXT_Redlining__Clause_Configuration__c = config.id;
// 		insert bundleClause;

// 		Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkoopRelatie();
// 		verkooprelatie.Raamovereenkomst_verkoop_clausule_set__c = clauseBundle.id;
// 		insert verkooprelatie;

// 		Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
// 		inkooprelatie.Modelovereenkomst_Clausule_Set__c = clauseBundle.id;
// 		insert inkooprelatie;

// 		cxsrec__Placement__c plaatsing = TestDataFactory.getPlacement();
// 		plaatsing.Inkooprelatie__c = inkooprelatie.id;
// 		insert plaatsing;

// 		test.startTest();
// 		Conga_Contract__c contract = new Conga_Contract__c();
// 		contract.Inkooprelatie__c = inkooprelatie.id;
// 		contract.Verkooprelatie__c = verkooprelatie.id;
// 		contract.Type__c = 'Inkoop';
// 		contract.Plaatsing__c = plaatsing.id;
// 		insert contract;
// 		test.stopTest();

// 		List<APXT_Redlining__Managed_Clause__c> managedClauses = [SELECT id FROM APXT_Redlining__Managed_Clause__c];
// 		System.assert(managedClauses.size() > 0);
// 	}

// 	@istest
// 	public static void testClauseBundleSelectionVerlenging(){
// 		APXT_Redlining__Clause_Bundle__c clauseBundle = TestDataFactory.getClauseBundle();
// 		insert clauseBundle;

// 		APXT_Redlining__Clause__c clause = TestDataFactory.getClause();
// 		insert clause;

// 		APXT_Redlining__Clause_Revision__c revisionClause = TestDataFactory.getClauseRevision();
// 		revisionClause.APXT_Redlining__Clause__c = clause.id;
// 		revisionClause.APXT_Redlining__Revision__c = 1;
// 		insert revisionClause;

// 		clause.APXT_Redlining__Latest_Revision__c = revisionClause.id;
// 		update clause;

// 		APXT_Redlining__Clause_Configuration__c config = TestDataFactory.getClauseConfig();
// 		config.APXT_Redlining__Clause__c = clause.id;
// 		insert config;

// 		APXT_Redlining__Bundle_Clause__c bundleClause = TestDataFactory.getBundleClause();
// 		bundleClause.APXT_Redlining__Clause_Bundle__c = clauseBundle.id;
// 		bundleClause.APXT_Redlining__Clause__c = clause.id;
// 		bundleClause.APXT_Redlining__Clause_Configuration__c = config.id;
// 		insert bundleClause;

// 		Verkooprelatie__c verkooprelatie = TestDataFactory.getVerkoopRelatie();
// 		verkooprelatie.Raamovereenkomst_verkoop_clausule_set__c = clauseBundle.id;
// 		insert verkooprelatie;

// 		Inkooprelatie__c inkooprelatie = TestDataFactory.getInkooprelatie();
// 		inkooprelatie.Modelovereenkomst_Clausule_Set__c = clauseBundle.id;
// 		insert inkooprelatie;

// 		cxsrec__Placement__c plaatsing = TestDataFactory.getPlacement();
// 		plaatsing.Inkooprelatie__c = inkooprelatie.id;
// 		insert plaatsing;

// 		Conga_Contract__c contract = new Conga_Contract__c();
// 		contract.Inkooprelatie__c = inkooprelatie.id;
// 		contract.Verkooprelatie__c = verkooprelatie.id;
// 		contract.Type__c = 'Inkoop';
// 		contract.Plaatsing__c = plaatsing.id;
// 		insert contract;

// 		Test.startTest();
// 		Conga_Contract__c contractVerlenging = new Conga_Contract__c();
// 		contractVerlenging.Inkooprelatie__c = inkooprelatie.id;
// 		contractVerlenging.Verkooprelatie__c = verkooprelatie.id;
// 		contractVerlenging.Type__c = 'Inkoop';
// 		contractVerlenging.Plaatsing__c = plaatsing.id;
// 		contractVerlenging.Verlenging_van__c = contract.Id;
// 		insert contractVerlenging;
// 		Test.stopTest();

// 		List<APXT_Redlining__Managed_Clause__c> managedClauses = [SELECT id FROM APXT_Redlining__Managed_Clause__c WHERE Parent_a2S__c = :contractVerlenging.Id];

// 		System.assert(managedClauses.size() > 0);
// 	}

// 	@isTest
// 	public static void TestUpdateAllowSignature()
// 	{
// 		List<String> placementIdArray = new List<String>();

// 		cxsrec__Placement__c placement = TestDataFactory.getPlacement();
// 		insert placement;

// 		Conga_Contract__c inkoopContract = TestDataFactory.getCongaContract();
// 		inkoopContract.Plaatsing__c = placement.Id;
// 		inkoopContract.Type__c = 'Inkoop';
// 		insert inkoopContract;
		
// 		Conga_Contract__c verkoopContract = TestDataFactory.getCongaContract();
// 		verkoopContract.Plaatsing__c = placement.Id;
// 		placementIdArray.add(verkoopContract.Plaatsing__c);
// 		insert verkoopContract;

// 		verkoopContract.Verwerkingsstatus__c = 'Gereed';
// 		verkoopContract.Type__c = 'Verkoop';

// 		Test.startTest();
// 		update verkoopContract;
// 		Test.stopTest();

// 		//QUERY INKOOPCONTRACT
// 		Conga_Contract__c updatedInkoopContract = [
// 			SELECT
// 				Id, Sta_ondertekening_toe__c
// 			FROM
// 				Conga_Contract__c
// 			WHERE
// 				Id = :inkoopcontract.Id
// 		];
		
// 		System.assert(updatedInkoopContract.Sta_ondertekening_toe__c == true);
// 	}
// }