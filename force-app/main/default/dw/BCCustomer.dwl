%dw 2.6
output application/json
input customer application/json
---
{
		SalesforceID: customer.Id,
		Name: customer.Name,
		City: customer.Adres__City__s,
		Country: customer.Adres__CountryCode__s,
		PostalCode: customer.Adres__PostalCode__s,
		Address: customer.Adres__Street__s,
		ThresholdHours: customer.Drempelwaarde_uren__c as Number default 0,
		Type: 'Company',
		No: customer.Business_Central_Nummer__c default ('10' ++ customer.Profit_Id__c),
		ChamberOfCommerceNo: customer.KVK_nummer__c,
		VATRegistrationNo: customer.BTW_nummer__c
	}