@istest
global class ToolinApiMock implements HttpCalloutMock {

    global HTTPResponse respond(HTTPRequest req) {
		HttpResponse res = new HttpResponse();
		res.setBody('');

		String endpoint = req.getEndpoint();
        switch on req.getMethod() {
            when 'POST' {
                if (endpoint.contains('jobs')) {
                    res.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/jobs/$entity", "@odata.etag": "5OzMxMzc5MTc1NDM4NzgzNTg3NjgxOzAwOyc=", "Id": "9391d346-2a22-ee11-8f6e-000d3ade7032", "No": "P0000128", "Name": "Test test", "SellToCustomerNo": "1000102", "SellToCustomerName": "Sprint review verkooprelatie", "VendorNo": "5062785", "VendorName": "Sprint review inkooprelatie", "StartDate": "2023-02-01", "EndDate": "2023-09-30", "DossierObjectTasksCreatedOn": "0001-01-01T00:00:00Z", "ResourceName": "Niels Kuiper", "ResourceNo": "R0000005", "VendorContactNameDossier": "", "VendorContactMailDossier": "", "CompanyAccounting": "", "AutomaticReminder": false, "ContractManager": "", "CreationDate": "2023-07-14", "DossierComplete": false, "SearchDescription": "Test TEst", "UnitCost": 90, "UnitPrice": 100, "BillToCustomerNo": "", "CompanyContract": "", "InitialEndDate": "0001-01-01", "ExpectedEndDate": "0001-01-01" }');
                } else if (endpoint.contains('resources')) {
                    res.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/resources/$entity", "@odata.etag": "E5OzkwOTAzNzAxMzI0MDEyMTk0MjcxOzAwOyc=", "Id": "79bce260-2a22-ee11-8f6e-000d3ade7032", "No": "R0000006", "Name": "name", "DossierComplete": false, "SearchName": "NAME" }');
                } else if (endpoint.contains('customers')) {
                    res.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/customers/$entity", "@odata.etag": "2MjQyOTI4NTQzNTY1Mjk4MTAxOzAwOyc=", "id": "2c2cc392-2a22-ee11-8f6e-000d3ade7032", "number": "1000103", "displayName": "Sprint review verkooprelatie", "type": "Company", "addressLine1": "Testendpointaat 1", "addressLine2": "", "city": "Wognum", "state": "", "country": "NL", "postalCode": "1234AB", "phoneNumber": "", "email": "", "website": "", "salespersonCode": "", "balanceDue": 0, "creditLimit": 0, "taxLiable": false, "taxAreaId": "00000000-0000-0000-0000-000000000000", "taxAreaDisplayName": "", "taxRegiendpointationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "shipmentMethodId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "blocked": "_x0020_", "lastModifiedDateTime": "2023-07-14T09:41:17.977Z" }');
                } else if (endpoint.contains('vendors')) {
                    res.setBody('{ "@odata.context": "https://api.businesscentral.dynamics.com/v2.0/DEV/api/v2.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/vendors/$entity", "@odata.etag": "zI5MDkwMzQ5NDk2OTEzMTc4MTswMDsn", "id": "367e292e-2a22-ee11-8f6e-000d3ade7032", "number": "5062786", "displayName": "name", "addressLine1": "", "addressLine2": "", "city": "", "state": "", "country": "", "postalCode": "", "phoneNumber": "", "email": "", "website": "", "taxRegiendpointationNumber": "", "currencyId": "00000000-0000-0000-0000-000000000000", "currencyCode": "EUR", "irs1099Code": "", "paymentTermsId": "00000000-0000-0000-0000-000000000000", "paymentMethodId": "00000000-0000-0000-0000-000000000000", "taxLiable": false, "blocked": "_x0020_", "balance": 0, "lastModifiedDateTime": "2023-07-14T09:38:34.417Z" }');
                } else if (endpoint.contains('resource=https://api.businesscentral.dynamics.com')) {
                    res.setBody('{"token_type":"Bearer","expires_in":3599,"ext_expires_in":3599,"access_token":"eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsIng1dCI6IlQxU3QtZExUdnlXUmd4Ql82NzZ1OGtyWFMtSSIsImtpZCI6IlQxU3QtZExUdnlXUmd4Ql82NzZ1OGtyWFMtSSJ9.eyJhdWQiOiJodHRwczovL2FwaS5idXNpbmVzc2NlbnRyYWwuZHluYW1pY3MuY29tIiwiaXNzIjoiaHR0cHM6Ly9zdHMud2luZG93cy5uZXQvMDAzOTI0YjktZThlZi00MzE2LTlhNTQtYzE5Y2UyYmZkY2E0LyIsImlhdCI6MTcwMTM0OTg0MywibmJmIjoxNzAxMzQ5ODQzLCJleHAiOjE3MDEzNTM3NDMsImFpbyI6IkUyVmdZUEJjUHFINDlwMzlGOWIrY1R6NEpNemtHUUE9IiwiYXBwaWQiOiI2YWJmMmI3Ny02ZDRiLTQ5MzYtYTIwZC1kMTFlMDZmZWM3ZmYiLCJhcHBpZGFjciI6IjEiLCJpZHAiOiJodHRwczovL3N0cy53aW5kb3dzLm5ldC8wMDM5MjRiOS1lOGVmLTQzMTYtOWE1NC1jMTljZTJiZmRjYTQvIiwiaWR0eXAiOiJhcHAiLCJvaWQiOiIxMDgyMTgzYy0yNWZiLTQ0YjgtYWQ5MC00OWU1OWE2MWQ3YjIiLCJyaCI6IjAuQVZ3QXVTUTVBT19vRmtPYVZNR2M0cl9jcEQzdmJabHNzMU5CaGdlbV9Ud0J1SjljQUFBLiIsInJvbGVzIjpbIkFQSS5SZWFkV3JpdGUuQWxsIl0sInN1YiI6IjEwODIxODNjLTI1ZmItNDRiOC1hZDkwLTQ5ZTU5YTYxZDdiMiIsInRpZCI6IjAwMzkyNGI5LWU4ZWYtNDMxNi05YTU0LWMxOWNlMmJmZGNhNCIsInV0aSI6InhiTFVmal9Fc1VPdDltSlBPdXdxQUEiLCJ2ZXIiOiIxLjAifQ.hI-ZXDFeNY14JGG7oa0dY0hNrS4_lTCYelggAp5WnEHy4CoKkQc1aXsk8cQFgkn40oFpEwNVggvzbHN7cwE9_V4w6hh3J6PrL4NcoQO_d0SHCrjhQ3_nx5B6qjtqAmB167gTNwBv7_hVKBJrcpWJ9aGCrSd-hcsQ98FG3K4NBy1rAOfM06nI5XHSdzio80Y60cIJd-EcoEyuN8AUt1TFYf5LtCoREJC6BvflkDPs9y3bjDUAfYG2dU2RL8CyTbneFVxBDb5fBOB9E4yKzrwQj21OCwqMq3nLmZ3YldxaT8XmS-BJkBeqMTTECcw2U7GGO6hjHvdJq1qkGHrGLK7jVA"}');
                }

                res.setStatusCode(201);
            }
            when 'PATCH' {
                // This value must be the same as p.Business_Central_Id__c from BusinessCentralConnectorTest.testBusinessCentralConnectorUpdate()
                if(endpoint.contains('39b11786-a89d-ee11-be36-6045bd9d35c0')) {
                    res.setBody('{"@odata.context":"https://api.businesscentral.dynamics.com/v2.0/Genesis/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/jobs/$entity","@odata.etag":"5OzMxMzc5MTc1NDM4NzgzNTg3NjgxOzAwOyc=","Id":"9391d346-2a22-ee11-8f6e-000d3ade7032","No":"R0000003","Name":"Vasco van der Eng","SellToCustomerNo":"1000100","SellToCustomerName":"Wilson Fisk","VendorNo":"5062790","VendorName":"","StartDate":"2023-12-01","EndDate":"2024-02-07","DossierObjectTasksCreatedOn":"0001-01-01T00:00:00Z","ResourceName":"Vasco van der Eng","ResourceNo":"R0000003","VendorContactNameDossier":"","VendorContactMailDossier":"","CompanyAccounting":"","AutomaticReminder":false,"ContractManager":"","CreationDate":"2023-11-29","DossierComplete":false,"SearchDescription":"VASCO VAN DER ENG","UnitCost":50,"UnitPrice":20,"BillToCustomerNo":"","CompanyContract":"","InitialEndDate":"2024-02-07","ExpectedEndDate":"2024-02-07"}');
                }

                res.setStatusCode(201);
            }
            when 'GET' {
                if(endpoint.contains('jobs(')) {
                    res.setBody('{"@odata.context":"https://api.businesscentral.dynamics.com/v2.0/DEV/api/hero/hero/v1.0/$metadata#companies(18eef3e4-cf6f-ed11-8c34-000d3a23ee52)/jobs/$entity","@odata.etag":"WJzIwOzEwMzM2NjE0OTc4OTk5MzQxNzA0MTswMDsn","Id":"39b11786-a89d-ee11-be36-6045bd9d35c0","No":"P1520","Name":"Candidate 2 last name","SellToCustomerNo":"1518","SellToCustomerName":"Verkooprelatie 2","VendorNo":"1518","VendorName":"Inkooprelatie 2","StartDate":"2024-03-01","EndDate":"2024-04-12","DossierObjectTasksCreatedOn":"0001-01-01T00:00:00Z","ResourceName":"Candidate 2 last name","ResourceNo":"R1518","VendorContactNameDossier":"","VendorContactMailDossier":"","CompanyAccounting":"","AutomaticReminder":false,"ContractManager":"","CreationDate":"2023-12-18","DossierComplete":false,"SearchDescription":"CANDIDATE 2 LAST NAME","UnitCost":17,"UnitPrice":14,"BillToCustomerNo":"1518","CompanyContract":"","InitialEndDate":"2024-04-12","ExpectedEndDate":"2024-04-12"}');
                }

                res.setStatusCode(200);
            }
        }
        
        res.setStatus('Success');
        
        return res;
    }
}