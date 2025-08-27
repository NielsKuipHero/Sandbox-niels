%dw 2.6
output application/json
input customer application/json
---
{
		SalesforceID: customer.Id,
		Name: customer.Name,
		City: customer.BillingCity,
		Country: if (customer.BillingCountry == 'Nederland' or customer.BillingCountry == 'Netherlands') 'NL' else customer.BillingCountry,
		PostalCode: customer.BillingPostalCode,
		Address: customer.BillingStreet,
		Type: 'Company',
		No: customer.Customer_business_central_number__c,
		ChamberOfCommerceNo: customer.CoC_number__c,
		VATRegistrationNo: customer.VAT_registration_number__c
	}