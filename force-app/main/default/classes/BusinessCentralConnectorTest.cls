@istest
public class BusinessCentralConnectorTest
{
	@istest
	public static void testBusinessCentralConnectorCode400(){
		Account acc = TestDataFactory.getSimpleAccount();
		acc.Name = 'Test Account 400';
		insert acc;

		cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
		candi.Profit_Id__c = '111 400';
		insert candi;

		Verkooprelatie__c verkoopRelatie = TestDataFactory.getVerkoopRelatie();
		verkoopRelatie.Profit_Id__c = '111 400';
		verkoopRelatie.Name = 'test name 400';
		insert verkoopRelatie;

		Verkooprelatie__c opdrachtgever = TestDataFactory.getVerkoopRelatie();
		opdrachtgever.Profit_Id__c = '1112 400';
		opdrachtgever.Name = 'test name 400';
		insert opdrachtgever;

		Inkooprelatie__c inkoopRelatie = TestDataFactory.getInkooprelatie();
		inkoopRelatie.Profit_Id__c = '111 400';
		inkoopRelatie.Name = 'Test inkoop Name 400';
		insert inkoopRelatie;

		Administratie__c admin = TestDataFactory.getAdministratie();
		insert admin;

		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		p.Inkooprelatie__c = inkoopRelatie.Id;
		p.Verkooprelatie__c = verkoopRelatie.Id;
		p.HERO_Billed_rate_per_hour_placement__c = 100;
		p.HERO_Hired_rate_per_hour_placement__c = 90;
		p.HERO_Hours_per_week_placement__c = 40;
		p.Opdrachtgever__c = opdrachtgever.Id;
		p.cxsrec__Candidate__c = candi.Id; 
		p.Vestiging__c = 'Alkmaar';
		p.Administratie__c = admin.Id;
		p.Profit_Id__c = '54320 400';
		insert p;

		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		Async_Request__c ar = new Async_Request__c();
		ar.Type__c = 'BCNewProjectRequest';
		ar.Status__c = 'Todo';
		ar.Record_Id__c = p.Id;
		insert ar;

		Test.startTest();
		System.enqueueJob(new QueueableHandler());
		Test.stopTest();

		ar = [SELECT Status__c FROM Async_Request__c WHERE Id = :ar.Id];
		Assert.areEqual('Error', ar.Status__c );
	}

	@istest
	public static void testBusinessCentralConnectorInsert(){
		Account acc = TestDataFactory.getSimpleAccount();
		acc.Name = 'Test Account';
		insert acc;

		//kandidaat maken;
		cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
		candi.Profit_Id__c = '111';
		insert candi;

		Verkooprelatie__c verkoopRelatie = TestDataFactory.getVerkoopRelatie();
		verkoopRelatie.Profit_Id__c = '111';
		verkoopRelatie.Name = 'test name';
		insert verkoopRelatie;

		Verkooprelatie__c opdrachtgever = TestDataFactory.getVerkoopRelatie();
		opdrachtgever.Profit_Id__c = '1112';
		opdrachtgever.Name = 'test name';
		insert opdrachtgever;

		Inkooprelatie__c inkoopRelatie = TestDataFactory.getInkooprelatie();
		inkoopRelatie.Profit_Id__c = '111';
		inkoopRelatie.Name = 'Test inkoop Name';
		insert inkoopRelatie;

		Administratie__c admin = TestDataFactory.getAdministratie();
		insert admin;

		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		p.Inkooprelatie__c = inkoopRelatie.Id;
		p.Verkooprelatie__c = verkoopRelatie.Id;
		p.HERO_Billed_rate_per_hour_placement__c = 100;
		p.HERO_Hired_rate_per_hour_placement__c = 90;
		p.HERO_Hours_per_week_placement__c = 40;
		p.Opdrachtgever__c = opdrachtgever.Id;
		p.cxsrec__Candidate__c = candi.Id;
		p.Vestiging__c = 'Alkmaar';
		p.Administratie__c = admin.Id;
		p.Profit_Id__c = '54320';
		insert p;

		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		Async_Request__c ar = new Async_Request__c();
		ar.Type__c = 'BCNewProjectRequest';
		ar.Status__c = 'Todo';
		ar.Record_Id__c = p.Id;
		insert ar;

		Test.startTest();
		System.enqueueJob(new QueueableHandler());
		Test.stopTest();

		ar = [SELECT Status__c FROM Async_Request__c WHERE Id = :ar.Id];
		Assert.areEqual('Executed', ar.Status__c);
	}

	@istest
	public static void testBusinessCentralConnectorUpdate(){
		Account acc = TestDataFactory.getSimpleAccount();
		acc.Name = 'Test Account';
		insert acc;

		//kandidaat maken;
		cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
		candi.Profit_Id__c = '111';
		insert candi;

		Verkooprelatie__c verkoopRelatie = TestDataFactory.getVerkoopRelatie();
		verkoopRelatie.Profit_Id__c = '1112';
		verkoopRelatie.Name = 'test name';
		insert verkoopRelatie;

		Verkooprelatie__c opdrachtgever = TestDataFactory.getVerkoopRelatie();
		opdrachtgever.Profit_Id__c = '111';
		opdrachtgever.Name = 'test name';
		insert opdrachtgever;

		Inkooprelatie__c inkoopRelatie = TestDataFactory.getInkooprelatie();
		inkoopRelatie.Name = 'Test inkoop Name';
		inkoopRelatie.Profit_Id__c = '111';
		insert inkoopRelatie;

		Administratie__c admin = TestDataFactory.getAdministratie();
		insert admin;

		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		p.Inkooprelatie__c = inkoopRelatie.Id;
		p.Verkooprelatie__c = verkoopRelatie.Id;
		p.HERO_Billed_rate_per_hour_placement__c = 100;
		p.HERO_Hired_rate_per_hour_placement__c = 90;
		p.HERO_Hours_per_week_placement__c = 40;
		p.Opdrachtgever__c = opdrachtgever.Id;
		p.cxsrec__Candidate__c = candi.Id;
		p.Vestiging__c = 'Alkmaar';
		p.Administratie__c = admin.Id;
		p.Business_Central_Nummer__c = 'P420';
		p.Profit_Id__c = '54320';
		p.Business_Central_Id__c = '39b11786-a89d-ee11-be36-6045bd9d35c0';
		p.HERO_Hired_rate_per_hour_placement__c = 91;
		insert p;

		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		
		Async_Request__c ar = new Async_Request__c();
		ar.Type__c = 'UpsertProject';
		ar.Status__c = 'Todo';
		ar.Record_Id__c = p.Id;
		insert ar;

		Test.startTest();
		System.enqueueJob(new QueueableHandler());
		Test.stopTest();

		ar = [SELECT Status__c FROM Async_Request__c WHERE Id = :ar.Id];
		Assert.areNotEqual(ar.Status__c, 'Todo');
	}
}