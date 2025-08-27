@isTest
private class BusinessCentralConnectorV2Test {


    @IsTest
    private static void getBCNumberFromResponseSuccessTest(){
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/jobs/$entity", "@odata.etag": "5OzMxMzc5MTc1NDM4NzgzNTg3NjgxOzAwOyc=", "Id": "9391d346-2a22-ee11-8f6e-000d3ade7032", "No": "P0000128", "Name": "Test test", "SellToCustomerNo": "1000102", "SellToCustomerName": "Sprint review verkooprelatie", "VendorNo": "5062785", "VendorName": "Sprint review inkooprelatie", "StartDate": "2023-02-01", "EndDate": "2023-09-30", "DossierObjectTasksCreatedOn": "0001-01-01T00:00:00Z", "ResourceName": "Niels Kuiper", "ResourceNo": "R0000005", "VendorContactNameDossier": "", "VendorContactMailDossier": "", "CompanyAccounting": "", "AutomaticReminder": false, "ContractManager": "", "CreationDate": "2023-07-14", "DossierComplete": false, "SearchDescription": "Test TEst", "UnitCost": 90, "UnitPrice": 100, "BillToCustomerNo": "", "CompanyContract": "", "InitialEndDate": "0001-01-01", "ExpectedEndDate": "0001-01-01" }');
        Map<String, String> responseMap = new BusinessCentralConnectorV2(null, null, null).getBCNumberFromResponse(response);
        System.assertEquals('P0000128', responseMap.get('No'));
        System.assertEquals('9391d346-2a22-ee11-8f6e-000d3ade7032', responseMap.get('Id'));
    }

    @isTest
    private static void getBCNumberFromResponseErrorTest(){
        HttpResponse response = new HttpResponse();
        response.setStatusCode(400);
        response.setBody('{ "error": { "code": "Application_DialogException", "message": "{\\"Error\\":{\\"Message\\":\\"SalesforceID already exists.\\",\\"No\\":\\"1000097\\",\\"Id\\":\\"6ea3030b-5add-ee11-904c-000d3a2968ce\\",\\"Value\\":\\"a5FAW0000009ogj2A\\"}}  CorrelationId:  bf3239ee-5f19-4320-a25d-92e45b85da97." } }');
        Map<String, String> responseMap = new BusinessCentralConnectorV2(null, null, null).getBCNumberFromResponse(response);
        System.assertEquals('1000097', responseMap.get('No'));
        System.assertEquals('6ea3030b-5add-ee11-904c-000d3a2968ce', responseMap.get('Id'));
    }

    @isTest
    private static void getBCNumberFromResponseOtherStatusCodeTest(){
        HttpResponse response = new HttpResponse();
        response.setStatusCode(500);
        response.setBody('{ body }');
        try{
            Map<String, String> responseMap = new BusinessCentralConnectorV2(null, null, null).getBCNumberFromResponse(response);
        }catch(Exception ex){
            System.assertEquals('BusinessCentralService.BusinessCentralErrorException', ex.getTypeName(), 'Expected: BusinessCentralService.BusinessCentralErrorException, Actual: ' + ex.getTypeName());
            System.assertEquals('500: { body }', ex.getMessage(), 'Expected: 500: { body }, Actual: ' + ex.getMessage());
        }
    }

    @IsTest
    private static void upsertResourceSuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Contact candidate = (Contact)TestDataFactory.getSObject('Contact', new Map<String, Object>{});

        ContactSelector contactSelector = new ContactSelectorImplMock(candidate);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, contactSelector, null);

        Test.startTest();
        connector.upsertResource(candidate, false);
        Test.stopTest();

        Assert.areEqual(1, connector.contactsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.contactsToUpdate.size());
        Assert.areEqual(1, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(connector.recordsNoMap.containsKey('candidate'), 'Key candidate was expected but not found');
        Assert.areEqual('R0000006', candidate.Business_Central_Number__c, 'Expected R0000006 , Actual: ' + candidate.Business_Central_Number__c);
        Assert.areEqual('79bce260-2a22-ee11-8f6e-000d3ade7032', candidate.Business_Central_Id__c, 'Expected 79bce260-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + candidate.Business_Central_Id__c);
        Assert.isFalse(((ContactSelectorImplMock)contactSelector).calledMethods.containsKey('updateContact'), 'Key updateContact was not expected in Map');
    }

    @IsTest
    private static void upsertResourceErrorTest(){
        List<HttpResponse> responseList = new List<HttpResponse>();

        HttpResponse resourceResponse = new HttpResponse();
        resourceResponse.setBody('{ }');
        resourceResponse.setStatusCode(400);
        responseList.add(resourceResponse);


        Test.setMock(HttpCalloutMock.class, new SimpleHttpCalloutMock(responseList));

        Contact candidate = (Contact)TestDataFactory.getSObject('Contact', new Map<String, Object>{});

        ContactSelector contactSelector = new ContactSelectorImplMock(candidate);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, contactSelector, null);

        Test.startTest();
        try{
            connector.upsertResource(candidate, false);
        } catch (Exception ex){
            Assert.isTrue(ex.getMessage().contains('Error upserting candidate'), 'Message should contain Error upserting candidate, message: ' + ex.getMessage());
        }
        Test.stopTest();

        Assert.areEqual(0, connector.contactsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.contactsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isFalse(((ContactSelectorImplMock)contactSelector).calledMethods.containsKey('updateContact'), 'Key updateContact was not expected in Map');
    }

    @IsTest
    private static void upsertResourceImmediatlySuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Contact candidate = (Contact)TestDataFactory.getSObject('Contact', new Map<String, Object>{'Id' => fflib_IDGenerator.generate(Contact.getSObjectType())});

        ContactSelector contactSelector = new ContactSelectorImplMock(candidate);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, contactSelector, null);

        Test.startTest();
        connector.upsertResource(candidate, true);
        Test.stopTest();

        Assert.areEqual(0, connector.contactsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.contactsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(!connector.recordsNoMap.containsKey('candidate'), 'Key candidate was not expected but found');
        Assert.areEqual('R0000006', candidate.Business_Central_Number__c, 'Expected R0000006 , Actual: ' + candidate.Business_Central_Number__c);
        Assert.areEqual('79bce260-2a22-ee11-8f6e-000d3ade7032', candidate.Business_Central_Id__c, 'Expected 79bce260-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + candidate.Business_Central_Id__c);
        Assert.areEqual(1, ((ContactSelectorImplMock)contactSelector).calledMethods.get('updateContact'), 'Expected 1, Actual: ' + ((ContactSelectorImplMock)contactSelector).calledMethods.get('updateContact'));
    }

    @IsTest
    private static void upsertCustomerSuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Account customer = (Account)TestDataFactory.getSObject('Account', new Map<String, Object>{});

        AccountSelector accountSelector = new AccountSelectorImplMock(customer);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, accountSelector);

        Test.startTest();
        connector.upsertCustomer(customer, false, 'type');
        Test.stopTest();

        Assert.areEqual(1, connector.accountsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.accountsToUpdate.size());
        Assert.areEqual(1, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(connector.recordsNoMap.containsKey('type'), 'Key type was expected but not found');
        Assert.areEqual('1000103', customer.Customer_business_central_number__c, 'Expected 1000103 , Actual: ' + customer.Customer_business_central_number__c);
        Assert.areEqual('2c2cc392-2a22-ee11-8f6e-000d3ade7032', customer.Customer_business_central_id__c, 'Expected 2c2cc392-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + customer.Customer_business_central_id__c);
        Assert.isFalse(((AccountSelectorImplMock)accountSelector).calledMethods.containsKey('updateAccount'), 'Key updateAccount was not expected in Map');
    }

    @IsTest
    private static void upsertCustomerErrorTest(){
        List<HttpResponse> responseList = new List<HttpResponse>();

        HttpResponse resourceResponse = new HttpResponse();
        resourceResponse.setBody('{ }');
        resourceResponse.setStatusCode(400);
        responseList.add(resourceResponse);

        Test.setMock(HttpCalloutMock.class, new SimpleHttpCalloutMock(responseList));

        Account customer = (Account)TestDataFactory.getSObject('Account', new Map<String, Object>{});

        AccountSelector accountSelector = new AccountSelectorImplMock(customer);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, accountSelector);

        Test.startTest();
        try{
            connector.upsertCustomer(customer, false, 'type');
        } catch (Exception ex){
            Assert.isTrue(ex.getMessage().contains('Error upserting customer'), 'Message should contain Error upserting customer, message: ' + ex.getMessage());
        }
        Test.stopTest();

        Assert.areEqual(0, connector.accountsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.accountsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
    }

    @IsTest
    private static void upsertCustomerImmediatlySuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Account customer = (Account)TestDataFactory.getSObject('Account', new Map<String, Object>{'Id' => fflib_IDGenerator.generate(Account.getSObjectType())});

        AccountSelector accountSelector = new AccountSelectorImplMock(customer);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, accountSelector);

        Test.startTest();
        connector.upsertCustomer(customer, true, 'type');
        Test.stopTest();

        Assert.areEqual(0, connector.accountsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.accountsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(!connector.recordsNoMap.containsKey('type'), 'Key candidate was not expected but found');
        Assert.areEqual('1000103', customer.Customer_business_central_number__c, 'Expected 1000103 , Actual: ' + customer.Customer_business_central_number__c);
        Assert.areEqual('2c2cc392-2a22-ee11-8f6e-000d3ade7032', customer.Customer_business_central_id__c, 'Expected 2c2cc392-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + customer.Customer_business_central_id__c);
        Assert.areEqual(1, ((AccountSelectorImplMock)accountSelector).calledMethods.get('updateAccount'), 'Expected 1, Actual: ' + ((AccountSelectorImplMock)accountSelector).calledMethods.get('updateAccount'));
    }

    @IsTest
    private static void upsertVendorSuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Account vendor = (Account)TestDataFactory.getSObject('Account', new Map<String, Object>{});

        AccountSelector accountSelector = new AccountSelectorImplMock(vendor);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, accountSelector);

        Test.startTest();
        connector.upsertVendor(vendor, false, 'vendor');
        Test.stopTest();

        Assert.areEqual(1, connector.accountsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.accountsToUpdate.size());
        Assert.areEqual(1, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(connector.recordsNoMap.containsKey('vendor'), 'Key vendor was expected but not found');
        Assert.areEqual('5062786', vendor.Vendor_business_central_number__c, 'Expected 5062786 , Actual: ' + vendor.Vendor_business_central_number__c);
        Assert.areEqual('367e292e-2a22-ee11-8f6e-000d3ade7032', vendor.Vendor_business_central_id__c, 'Expected 367e292e-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + vendor.Vendor_business_central_id__c);
        Assert.isFalse(((AccountSelectorImplMock)accountSelector).calledMethods.containsKey('updateAccount'), 'Key updateAccount was not expected in Map');
    }

    @IsTest
    private static void upsertVendorErrorTest(){
        List<HttpResponse> responseList = new List<HttpResponse>();

        HttpResponse resourceResponse = new HttpResponse();
        resourceResponse.setBody('{ }');
        resourceResponse.setStatusCode(400);
        responseList.add(resourceResponse);

        Test.setMock(HttpCalloutMock.class, new SimpleHttpCalloutMock(responseList));

        Account vendor = (Account)TestDataFactory.getSObject('Account', new Map<String, Object>{});

        AccountSelector accountSelector = new AccountSelectorImplMock(vendor);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, accountSelector);

        Test.startTest();
        try{
            connector.upsertVendor(vendor, false, 'vendor');
        } catch (Exception ex){
            Assert.isTrue(ex.getMessage().contains('Error upserting vendor'), 'Message should contain Error upserting vendor, message: ' + ex.getMessage());
        }
        Test.stopTest();

        Assert.areEqual(0, connector.accountsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.accountsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
    }

    @IsTest
    private static void upsertVendorImmediatlySuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Account vendor = (Account)TestDataFactory.getSObject('Account', new Map<String, Object>{'Id' => fflib_IDGenerator.generate(Account.getSObjectType())});

        AccountSelector accountSelector = new AccountSelectorImplMock(vendor);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, accountSelector);

        Test.startTest();
        connector.upsertVendor(vendor, true, 'vendor');
        Test.stopTest();

        Assert.areEqual(0, connector.accountsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.accountsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(!connector.recordsNoMap.containsKey('vendor'), 'Key vendor was not expected but found');
        Assert.areEqual('5062786', vendor.Vendor_business_central_number__c, 'Expected 5062786 , Actual: ' + vendor.Vendor_business_central_number__c);
        Assert.areEqual('367e292e-2a22-ee11-8f6e-000d3ade7032', vendor.Vendor_business_central_id__c, 'Expected 367e292e-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + vendor.Vendor_business_central_id__c);
        Assert.areEqual(1, ((AccountSelectorImplMock)accountSelector).calledMethods.get('updateAccount'), 'Expected 1, Actual: ' + ((AccountSelectorImplMock)accountSelector).calledMethods.get('updateAccount'));
    }

    @IsTest
    private static void upsertProjectSuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Placement__c placement = TestDataFactory.getFullPlacement(false);

        PlacementSelector placementSelector = new PlacementSelectorImplMock(placement);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(placementSelector, null, null);

        Test.startTest();
        connector.upsertProject(placement, false);
        Test.stopTest();

        Assert.areEqual(1, connector.placementsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.placementsToUpdate.size());
        Assert.areEqual(1, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(connector.recordsNoMap.containsKey('placement'), 'Key placement was expected but not found');
        Assert.areEqual('P0000128', placement.Business_Central_Number__c, 'Expected P0000128 , Actual: ' + placement.Business_Central_Number__c);
        Assert.areEqual('9391d346-2a22-ee11-8f6e-000d3ade7032', placement.Business_Central_Id__c, 'Expected 9391d346-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + placement.Business_Central_Id__c);
        Assert.isFalse(((PlacementSelectorImplMock)placementSelector).calledMethods.containsKey('updatePlacement'), 'Key updatePlacement was not expected in Map');
    }

    @IsTest
    private static void upsertProjectErrorTest(){
        List<HttpResponse> responseList = new List<HttpResponse>();

        HttpResponse resourceResponse = new HttpResponse();
        resourceResponse.setBody('{ }');
        resourceResponse.setStatusCode(400);
        responseList.add(resourceResponse);

        Test.setMock(HttpCalloutMock.class, new SimpleHttpCalloutMock(responseList));

        Placement__c placement = TestDataFactory.getFullPlacement(false);

        PlacementSelector placementSelector = new PlacementSelectorImplMock(placement);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(placementSelector, null, null);

        Test.startTest();
        try{
            connector.upsertProject(placement, false);
        } catch (Exception ex){
            Assert.isTrue(ex.getMessage().contains('Error upserting project'), 'Message should contain Error upserting project, message: ' + ex.getMessage());
        }
        Test.stopTest();

        Assert.areEqual(0, connector.placementsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.placementsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
    }

    @IsTest
    private static void upsertProjectImmediatlySuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Placement__c placement = TestDataFactory.getFullPlacement(false);

        PlacementSelector placementSelector = new PlacementSelectorImplMock(placement);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(placementSelector, null, null);

        Test.startTest();
        connector.upsertProject(placement, true);
        Test.stopTest();

        Assert.areEqual(0, connector.placementsToUpdate.size(), 'Expected 1 record in recordsToUpdate, Actual: ' + connector.placementsToUpdate.size());
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 1 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.isTrue(!connector.recordsNoMap.containsKey('placement'), 'Key placement was not expected but found');
        Assert.areEqual('P0000128', placement.Business_Central_Number__c, 'Expected P0000128 , Actual: ' + placement.Business_Central_Number__c);
        Assert.areEqual('9391d346-2a22-ee11-8f6e-000d3ade7032', placement.Business_Central_Id__c, 'Expected 9391d346-2a22-ee11-8f6e-000d3ade7032 , Actual: ' + placement.Business_Central_Id__c);
        Assert.areEqual(1, ((PlacementSelectorImplMock)placementSelector).calledMethods.get('updatePlacement'), 'Expected 1, Actual: ' + ((PlacementSelectorImplMock)placementSelector).calledMethods.get('updatePlacement'));
    }

    @IsTest
    private static void upsertJobPricesSuccessTest(){
        Test.setMock(HttpCalloutMock.class, new BusinessCentralServiceMock());

        Placement__c placement = TestDataFactory.getFullPlacement(false);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);

        Test.startTest();
        connector.upsertJobPrices(placement, false, false);
        Test.stopTest();

        //TODO: no actual test
        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 0 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
    }

    @IsTest
    private static void upsertJobPricesErrorTest(){
        List<HttpResponse> responseList = new List<HttpResponse>();

        HttpResponse resourceResponse = new HttpResponse();
        resourceResponse.setBody('{ }');
        resourceResponse.setStatusCode(400);
        responseList.add(resourceResponse);

        Test.setMock(HttpCalloutMock.class, new SimpleHttpCalloutMock(responseList));

        Placement__c placement = TestDataFactory.getFullPlacement(false);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);

        Test.startTest();
        try{
            connector.upsertJobPrices(placement, false, false);
        } catch (Exception ex){
            Assert.isTrue(ex.getMessage().contains('Error upserting job prices Standard'), 'Message should contain Error upserting job prices Standard, message: ' + ex.getMessage());
        }
        Test.stopTest();

        Assert.areEqual(0, connector.recordsNoMap.size(), 'Expected 0 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
    }

    @IsTest
    private static void upsertProjectRelatedRecordsSuccessTest(){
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

        Placement__c placement = TestDataFactory.getFullPlacement(true);

        PlacementSelector placementSelector = new PlacementSelectorImplMock(placement);

        Contact candidate = placement.Professional__r;

        ContactSelector contactSelector = new ContactSelectorImplMock(candidate);

        Account customer = placement.Customer__r;

        AccountSelector accountSelector = new AccountSelectorImplMock(customer);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(placementSelector, contactSelector, accountSelector);

        Test.startTest();
        connector.insertProjectRelatedRecords(placement.Id);
        Test.stopTest();

        Assert.areEqual(7, connector.recordsNoMap.size(), 'Expected 7 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
    }

    @IsTest
    private static void upsertProjectRelatedRecordsErrorTest(){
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
        purMarResponse.setBody('{ }');
        purMarResponse.setStatusCode(400);
        responseList.add(purMarResponse);


        SimpleHttpCalloutMock mock = new SimpleHttpCalloutMock(responseList);

        Test.setMock(HttpCalloutMock.class, mock);

        Placement__c placement = TestDataFactory.getFullPlacement(true);

        PlacementSelector placementSelector = new PlacementSelectorImplMock(placement);

        Contact candidate = placement.Professional__r;

        ContactSelector contactSelector = new ContactSelectorImplMock(candidate);

        Account customer = placement.Customer__r;

        AccountSelector accountSelector = new AccountSelectorImplMock(customer);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(placementSelector, contactSelector, accountSelector);

        Test.startTest();
        try{
            connector.insertProjectRelatedRecords(placement.Id);
        } catch (Exception ex){
            Assert.isTrue(ex.getMessage().contains('Error inserting project related records'), 'Message should contain Error inserting project related records, message: ' + ex.getMessage());
        }
        Test.stopTest();

        Assert.areEqual(4, connector.recordsNoMap.size(), 'Expected 4 record in recordsNoMap, Actual: ' + connector.recordsNoMap.size());
        Assert.areEqual(1, connector.contactsToUpdate.size(), 'Expected 1 record in contactsToUpdate, Actual: ' + connector.contactsToUpdate.size());
        Assert.areEqual(3, connector.accountsToUpdate.size(), 'Expected 3 record in accountsToUpdate, Actual: ' + connector.accountsToUpdate.size());
    }

    @IsTest
    private static void executeDataWeaveScriptBCResourceV2Test(){
        Map<String, Object> fieldValues = new Map<String, Object>{
            'Id' => fflib_IDGenerator.generate(Contact.getSObjectType()),
            'FirstName' => 'Contact',
            'LastName' => 'Test',
            'Email' => 'test@test.nl',
            'Business_Central_Number__c' => '12345'
        };
        Contact contact = (Contact)TestDataFactory.getSObject('Contact', fieldValues);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'contact' => JSON.serialize(contact)
        };
        
        DataWeave.Result result = connector.executeDataWeaveScript('BCResourceV2', inputMap);

        Assert.areEqual('{  "SalesforceID": "003000000000001AAA",  "Name": null,  "Email": "test@test.nl",  "No": "12345"}', result.getValueAsString().replaceAll('[\r\n]+', ''), 'Expected: {  "SalesforceID": "003000000000001AAA",  "Name": null,  "Email": "test@test.nl",  "No": "12345"}, Actual: ' + result.getValueAsString().replaceAll('[\r\n]+', ''));
    }

    @IsTest
    private static void executeDataWeaveScriptBCCustomerV2Test(){
        Map<String, Object> fieldValues = new Map<String, Object>{
            'Id' => fflib_IDGenerator.generate(Account.getSObjectType()),
            'Name' => 'Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'Customer_business_central_number__c' => '12345',
            'CoC_number__c' =>'12345678',
            'VAT_registration_number__c' => '543321'
        };
        Account account = (Account)TestDataFactory.getSObject('Account', fieldValues);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'customer' => JSON.serialize(account)
        };
        
        DataWeave.Result result = connector.executeDataWeaveScript('BCCustomerV2', inputMap);

        Assert.areEqual('{  "SalesforceID": "001000000000001AAA",  "Name": "Account Name",  "City": "Wognum",  "Country": "NL",  "PostalCode": "1687 CL",  "Address": "Geert Scholtenslaan 9H",  "Type": "Company",  "No": "12345",  "ChamberOfCommerceNo": "12345678",  "VATRegistrationNo": "543321"}', result.getValueAsString().replaceAll('[\r\n]+', ''), 'Expected: {  "SalesforceID": "003000000000001AAA",  "Name": "Account Name",  "City": "Wognum",  "Country": "NL",  "PostalCode": "1687 CL",  "Address": "Geert Scholtenslaan 9H",  "Type": "Company",  "No": "12345",  "ChamberOfCommerceNo": "12345678",  "VATRegistrationNo": "543321"}, Actual: ' + result.getValueAsString().replaceAll('[\r\n]+', ''));
    }

    @IsTest
    private static void executeDataWeaveScriptBCVendorV2Test(){
        Map<String, Object> fieldValues = new Map<String, Object>{
            'Id' => fflib_IDGenerator.generate(Account.getSObjectType()),
            'Name' => 'Account Name',
            'BillingCity' => 'Wognum',
            'BillingCountry' => 'NL',
            'BillingPostalCode' => '1687 CL',
            'BillingStreet' => 'Geert Scholtenslaan 9H',
            'Vendor_business_central_number__c' => '12345',
            'Vendor_type__c' =>'Company',
            'NEN_code__c' => 'Independent contractor',
            'G_account_percentage__c' => '25%',
            'E_mail_selfbilling__c' => 'test@test.nl',
            'G_account__c' => '12345'

        };
        Account account = (Account)TestDataFactory.getSObject('Account', fieldValues);

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'vendor' => JSON.serialize(account)
        };
        
        DataWeave.Result result = connector.executeDataWeaveScript('BCVendorV2', inputMap);

        Assert.areEqual('{  "salesforceID": "001000000000001AAA",  "name": "Account Name",  "city": "Wognum",  "country": "NL",  "postalCode": "1687 CL",  "address": "Geert Scholtenslaan 9H",  "number": "12345",  "vendorType": "Company",  "nenCode": "Independent contractor",  "gaccountPercentage": 25,  "selfbillingEmail": "test@test.nl",  "accountNo": null,  "gaccountNo": "12345",  "registrationNumber": null,  "vatRegistrationNo": null}', result.getValueAsString().replaceAll('[\r\n]+', ''), 'Expected: {  "salesforceID": "003000000000001AAA",  "name": "Account Name",  "city": "Wognum",  "country": "NL",  "postalCode": "1687 CL",  "address": "Geert Scholtenslaan 9H",  "number": "12345",  "vendorType": "Company",  "nenCode": "Independent contractor",  "gaccountPercentage": 25,  "selfbillingEmail": "test@test.nl",  "accountNo": null,  "gaccountNo": "12345",  "registrationNumber": null,  "vatRegistrationNo": null}, Actual: ' + result.getValueAsString().replaceAll('[\r\n]+', ''));
    }

    @IsTest
    private static void executeDataWeaveScriptBCProjectV2Test(){
        Placement__c placement = TestDataFactory.getFullPlacement(true);

        Map<String, Object> bcValuesMdtValues = new Map<String, Object>{
            'DeveloperName' => 'Hoorn',
            'Value__c' => 'Hero Hoorn B.V.'
        };
        Business_Central_Value__mdt bcValuesMdt = (Business_Central_Value__mdt)TestDataFactory.getSObject('Business_Central_Value__mdt', bcValuesMdtValues);

        Map<String, String> recordsNoMap = new Map<String, String>{
            'vendor' => 'vendor12345',
            'customer' => '12345',
            'broker' => 'broker12345',
            'candidate' => '12345'
        };

        Map<String, Business_Central_Value__mdt> bcValues = new Map<String, Business_Central_Value__mdt>{
            'Hoorn' => bcValuesMdt
        };

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'placement' => JSON.serialize(placement),
            'bcValues' => JSON.serialize(bcValues), 
            'insertedRecordsMap' => JSON.serialize(recordsNoMap)
        };
        
        DataWeave.Result result = connector.executeDataWeaveScript('BCProjectV2', inputMap);

        Assert.areEqual('{  "No": "12345",  "JobStatus": "New",  "JobPostingGroup": "SOW",  "SalesforceID": "a5N000000000001EAA",  "Name": "",  "SellToCustomerNo": "12345",  "BillToCustomerNo": "broker12345",  "VendorNo": "vendor12345",  "ResourceNo": "12345",  "StartDate": "' + TestDataFactory.getDateString(placement.Start_date__c) + '",  "EndDate": "0001-01-01",  "ExpectedEndDate": "' + TestDataFactory.getDateString(placement.Expected_end_date__c) + '",  "InitialEndDate": "0001-01-01",  "CompanyAccounting": "",  "CompanyContract": "Administration Name",  "HoursPerWeek": 40,  "SalesInvoiceOrigin": "External timesheet",  "purchaseMarginFee": false,  "vendorNoMarginFee": "",  "vendorMarginFeeAmount": null,  "secondVendorNoMarginFee": "",  "secondVendorMarginFeeAmount": null,  "noVatOnHours": false,  "salesMarginFeeOnly": false,  "internalSettlement": false,  "marginInCompany": null,  "companyInternalSettlement": null,  "note": "Inkoopprijs: 90 EUR \\\\Verkoopprijs: 100 EUR \\\\SOW?: Ja \\\\Warme stoel?: Nee \\\\Upselling totaal: 0 EUR \\\\Upselling items:  \\\\Nieuwe prijzen > Inkoop: 100 EUR \\\\Start nieuw tarief inkoop: Geen \\\\Nieuwe prijzen > Verkoop: 110 EUR \\\\Start nieuw tarief verkoop: Geen \\\\Reiskosten: Nee,  \\\\Overige vergoedingen: Geen \\\\Grootboekrekening: Geen \\\\Kostenplaats: Geen \\\\Bankrekeningnummer leverancier: Geen",  "JobFunction": null}', result.getValueAsString().replaceAll('[\r\n]+', ''));
    }

    @IsTest
    private static void executeDataWeaveScriptBCProjectPricesV2Test(){
        Placement__c placement = TestDataFactory.getFullPlacement(true);

        Map<String, String> recordsNoMap = new Map<String, String>{
            'placement' => '001'
        };

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'placement' => JSON.serialize(placement),
            'useDatedPrices' => 'false', 
            'insertedRecordsMap' => JSON.serialize(recordsNoMap)
        };
        
        DataWeave.Result result = connector.executeDataWeaveScript('BCProjectPricesV2', inputMap);

        Assert.areEqual('{  "jobNo": "12345",  "unitCost": 90,  "unitPrice": 100,  "startDate": "' + TestDataFactory.getDateString(placement.Start_date__c) + '",  "endDate": "0001-01-01",  "workType": "100"}', result.getValueAsString().replaceAll('[\r\n]+', ''));
    }

    @IsTest
    private static void executeDataWeaveScriptBCProjectPricesV2DatedPricesTest(){
        Placement__c placement = TestDataFactory.getFullPlacement(true);

        Map<String, String> recordsNoMap = new Map<String, String>{
            'placement' => '001'
        };

        BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(null, null, null);
        
        Map<String, Object> inputMap = new Map<String, Object>{
            'placement' => JSON.serialize(placement),
            'useDatedPrices' => 'true', 
            'insertedRecordsMap' => JSON.serialize(recordsNoMap)
        };
        
        DataWeave.Result result = connector.executeDataWeaveScript('BCProjectPricesV2', inputMap);

        Assert.areEqual('{  "jobNo": "12345",  "unitCost": 100,  "unitPrice": 110,  "startDate": "' + TestDataFactory.getDateString(placement.Start_date__c) + '",  "endDate": "0001-01-01",  "workType": "100"}', result.getValueAsString().replaceAll('[\r\n]+', ''));
    }
}