@istest
public class QueueableHandlerTest {

	@istest
	public static void testUnknownRequestType(){
		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		insert p;

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'Unknowntype';
		newRequest.Record_Id__c = p.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Error__c, Error_Message__c FROM Async_Request__c];

		Assert.areEqual('Unknown Async type: Unknowntype', request.Error_Message__c, 'Expected unknown type error.');
		Assert.isTrue(request.Error__c = true, 'Expected Error__c to be true but was: ' + request.Error__c);
	}

	@istest
	public static void testWebsiteJobRequest(){
		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		insert p;

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'WebsiteJobRequest';
		newRequest.Record_Id__c = p.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Error__c, Error_Message__c FROM Async_Request__c];

		Assert.isNull(request.Error_Message__c, 'Expected error message to be null.');
		Assert.isTrue(request.Error__c = true, 'Expected Error__c to be true but was: ' + request.Error__c);
	}

	@istest
	public static void testMailControllerError(){
		cxsrec__Placement__c p = TestDataFactory.getPlacement();
		insert p;

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'MailControllerError';
		newRequest.Record_Id__c = p.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Error__c, Error_Message__c FROM Async_Request__c];

		Assert.isNotNull(request.Error_Message__c, 'Expected Error_Message__c to be not null');
		Assert.areEqual('Attempt to de-reference a null object', request.Error_Message__c, 'Expected error message to be "Attempt to de-reference a null object", was: ' + request.Error_Message__c);
		Assert.isTrue(request.Error__c = true, 'Expected Error__c to be true but was: ' + request.Error__c);
	}

	@istest
	public static void testBCUpsertProjectRequest(){
		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		Placement__c p = (Placement__c)TestDataFactory.getSObject('Placement__c', new Map<String, Object>());
		insert p;

		Assert.isNotNull(p.Id, 'Id should be set after insert.');

		delete [select id from Async_Request__c];

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'BCUpsertProject';
		newRequest.Record_Id__c = p.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Status__c, Error__c, Error_Message__c FROM Async_Request__c where Id = :newRequest.Id];
		Assert.isTrue(request.Status__c == 'Executed', 'Expected status Executed, but was: ' + request.Status__c);
	}

	@istest
	public static void testBCUpsertNewProjectRequest(){
		List<HttpResponse> responseList = new List<HttpResponse>();

        HttpResponse resourceResponse = new HttpResponse();
        resourceResponse.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/resources/$entity", "@odata.etag": "E5OzkwOTAzNzAxMzI0MDEyMTk0MjcxOzAwOyc=", "Id": "79bce260-2a22-ee11-8f6e-000d3ade7032", "No": "R0000006", "Name": "name", "DossierComplete": false, "SearchName": "NAME" }');
        resourceResponse.setStatusCode(200);
        responseList.add(resourceResponse);

        HttpResponse customerResponse = new HttpResponse();
        customerResponse.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/customers/$entity", "@odata.etag": "2MjQyOTI4NTQzNTY1Mjk4MTAxOzAwOyc=", "id": "2c2cc392-2a22-ee11-8f6e-000d3ade7032", "No": "1000103", "displayName": "Sprint review verkooprelatie", "type": "Company", "addressLine1": "Teststraat 1", "addressLine2": "", "city": "Wognum", "state": "", "country": "NL", "postalCode": "1234AB", "phoneNumber": "", "email": "", "website": "", "salespersonCode": "", "balanceDue": 0, "creditLimit": 0, "taxLiable": false, "taxAreaId": "00000000-0000-0000-0000-000000000000", "taxAreaDisplayName": "", "taxRegistrationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "shipmentMethodId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "blocked": "_x0020_", "lastModifiedDateTime": "2023-07-14T09:41:17.977Z" }');
        customerResponse.setStatusCode(200);
        responseList.add(customerResponse);

        HttpResponse brokerRepsonse = new HttpResponse();
        brokerRepsonse.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/customers/$entity", "@odata.etag": "2MjQyOTI4NTQzNTY1Mjk4MTAxOzAwOyc=", "id": "2c2cc392-2a22-ee11-8f6e-000d3ade7032", "No": "1000103", "displayName": "Sprint review verkooprelatie", "type": "Company", "addressLine1": "Teststraat 1", "addressLine2": "", "city": "Wognum", "state": "", "country": "NL", "postalCode": "1234AB", "phoneNumber": "", "email": "", "website": "", "salespersonCode": "", "balanceDue": 0, "creditLimit": 0, "taxLiable": false, "taxAreaId": "00000000-0000-0000-0000-000000000000", "taxAreaDisplayName": "", "taxRegistrationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "shipmentMethodId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "blocked": "_x0020_", "lastModifiedDateTime": "2023-07-14T09:41:17.977Z" }');
        brokerRepsonse.setStatusCode(200);
        responseList.add(brokerRepsonse);

        HttpResponse vendorResponse = new HttpResponse();
        vendorResponse.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/vendors/$entity", "@odata.etag": "zI5MDkwMzQ5NDk2OTEzMTc4MTswMDsn", "id": "367e292e-2a22-ee11-8f6e-000d3ade7032", "No": "5062786", "displayName": "name", "addressLine1": "", "addressLine2": "", "city": "", "state": "", "country": "", "postalCode": "", "phoneNumber": "", "email": "", "website": "", "taxRegistrationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "irs1099Code": "", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "taxLiable": false, "blocked": "_x0020_", "balance": 0, "lastModifiedDateTime": "2023-07-14T09:38:34.417Z" }');
        vendorResponse.setStatusCode(200);
        responseList.add(vendorResponse);

        HttpResponse purMarResponse = new HttpResponse();
        purMarResponse.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/vendors/$entity", "@odata.etag": "zI5MDkwMzQ5NDk2OTEzMTc4MTswMDsn", "id": "367e292e-2a22-ee11-8f6e-000d3ade7032", "No": "5062786", "displayName": "name", "addressLine1": "", "addressLine2": "", "city": "", "state": "", "country": "", "postalCode": "", "phoneNumber": "", "email": "", "website": "", "taxRegistrationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "irs1099Code": "", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "taxLiable": false, "blocked": "_x0020_", "balance": 0, "lastModifiedDateTime": "2023-07-14T09:38:34.417Z" }');
        purMarResponse.setStatusCode(200);
        responseList.add(purMarResponse);

        HttpResponse purMar2Response = new HttpResponse();
        purMar2Response.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/vendors/$entity", "@odata.etag": "zI5MDkwMzQ5NDk2OTEzMTc4MTswMDsn", "id": "367e292e-2a22-ee11-8f6e-000d3ade7032", "No": "5062786", "displayName": "name", "addressLine1": "", "addressLine2": "", "city": "", "state": "", "country": "", "postalCode": "", "phoneNumber": "", "email": "", "website": "", "taxRegistrationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "irs1099Code": "", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "taxLiable": false, "blocked": "_x0020_", "balance": 0, "lastModifiedDateTime": "2023-07-14T09:38:34.417Z" }');
        purMar2Response.setStatusCode(200);
        responseList.add(purMar2Response);

        HttpResponse projectResponse = new HttpResponse();
        projectResponse.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/jobs/$entity", "@odata.etag": "5OzMxMzc5MTc1NDM4NzgzNTg3NjgxOzAwOyc=", "Id": "9391d346-2a22-ee11-8f6e-000d3ade7032", "No": "P0000128", "Name": "Test test", "SellToCustomerNo": "1000102", "SellToCustomerName": "Sprint review verkooprelatie", "VendorNo": "5062785", "VendorName": "Sprint review inkooprelatie", "StartDate": "2023-02-01", "EndDate": "2023-09-30", "DossierObjectTasksCreatedOn": "0001-01-01T00:00:00Z", "ResourceName": "Niels Kuiper", "ResourceNo": "R0000005", "VendorContactNameDossier": "", "VendorContactMailDossier": "", "CompanyAccounting": "", "AutomaticReminder": false, "ContractManager": "", "CreationDate": "2023-07-14", "DossierComplete": false, "SearchDescription": "Test TEst", "UnitCost": 90, "UnitPrice": 100, "BillToCustomerNo": "", "CompanyContract": "", "InitialEndDate": "0001-01-01", "ExpectedEndDate": "0001-01-01" }');
        projectResponse.setStatusCode(200);
        responseList.add(projectResponse);

        HttpResponse pricesResponse = new HttpResponse();
        pricesResponse.setBody('{ }');
        pricesResponse.setStatusCode(200);
        responseList.add(pricesResponse);

        SimpleHttpCalloutMock mock = new SimpleHttpCalloutMock(responseList);

        Test.setMock(HttpCalloutMock.class, mock);

		Placement__c p = TestDataFactory.getFullPlacement(true, true);

		Assert.isNotNull(p.Id, 'Id should be set after insert.');

		delete [select id from Async_Request__c];

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'BCNewProjectRequest';
		newRequest.Record_Id__c = p.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Status__c, Error__c, Error_Message__c FROM Async_Request__c where Id = :newRequest.Id];
		Assert.isTrue(request.Status__c == 'Executed', 'Expected status Executed, but was: ' + request.Status__c + ' Error: ' + request.Error_Message__c);
	}

	@istest
	public static void testBCUpsertCustomerRequest(){
		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		Map<String, Object> customerValues = new Map<String, Object>{
            'Name' => 'Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'CoC_number__c' =>'12345678',
            'VAT_registration_number__c' => 'NL123456789B01'
        };

		Account a = (Account)TestDataFactory.getSObject('Account', customerValues);
		insert a;

		Assert.isNotNull(a.Id, 'Id should be set after insert.');

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'BCUpsertCustomer';
		newRequest.Record_Id__c = a.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Status__c, Error__c, Error_Message__c FROM Async_Request__c];
		Assert.isTrue(request.Status__c == 'Executed', 'Expected status Executed, but was: ' + request.Status__c + ' Error: ' + request.Error_Message__c);
	}

	@istest
	public static void testBCUpsertVendorRequest(){
		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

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

		Account a = (Account)TestDataFactory.getSObject('Account', vendorValues);
		insert a;

		Assert.isNotNull(a.Id, 'Id should be set after insert.');

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'BCUpsertVendor';
		newRequest.Record_Id__c = a.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Status__c, Error__c, Error_Message__c FROM Async_Request__c];
		Assert.isTrue(request.Status__c == 'Executed', 'Expected status Executed, but was: ' + request.Status__c);
	}

	@istest
	public static void testBCUpsertResourceRequest(){
		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		Map<String, Object> contactValues = new Map<String, Object>{
            'FirstName' => 'Contact',
            'LastName' => 'Test',
            'Email' => 'test@test.nl'
        };

		Contact c = (Contact)TestDataFactory.getSObject('Contact', contactValues);
		insert c;

		Assert.isNotNull(c.Id, 'Id should be set after insert.');

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'BCUpsertResource';
		newRequest.Record_Id__c = c.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Status__c, Error__c, Error_Message__c FROM Async_Request__c];
		Assert.isTrue(request.Status__c == 'Executed', 'Expected status Executed, but was: ' + request.Status__c);
	}

	@istest
	public static void testBCUpsertJobPricesRequest(){
		Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

		Placement__c p = (Placement__c)TestDataFactory.getSObject('Placement__c', new Map<String, Object>());
		insert p;

		Assert.isNotNull(p.Id, 'Id should be set after insert.');

		delete [select id from Async_Request__c];

		Async_Request__c newRequest = new Async_Request__c();
		newRequest.Type__c = 'BCUpsertJobPrices';
		newRequest.Record_Id__c = p.Id;
		insert newRequest;

		Test.startTest();
		QueueableHandler.enqueueRecords(null);
		Test.stopTest();

		Async_Request__c request = [SELECT id, Status__c, Error__c, Error_Message__c FROM Async_Request__c where Id = :newRequest.Id];
		Assert.isTrue(request.Status__c == 'Executed', 'Expected status Executed, but was: ' + request.Status__c);
	}
}