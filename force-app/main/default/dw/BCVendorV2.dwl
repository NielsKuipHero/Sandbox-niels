%dw 2.0
output application/json
import remove from dw::core::Strings

input vendor application/json

fun getVendorType(vendortype) =
  vendortype match{
    case literalMatch: 'Vendor' -> 'Company'
	case literalMatch: 'Company' -> 'Company'
    case literalMatch: 'Independent contractor' -> 'Independent contractor'
    else -> 'Other'
  }

---
{
	salesforceID: vendor.Id,
	name: vendor.Name,
	city: vendor.BillingCity,
	country: if (vendor.BillingCountry == null or vendor.BillingCountry == 'Nederland' or vendor.BillingCountry == 'Netherlands') 'NL' else vendor.BillingCountry,
	postalCode: vendor.BillingPostalCode,
	address: vendor.BillingStreet,
	number: vendor.Vendor_business_central_number__c,
	vendorType: getVendorType(vendor.Vendor_type__c),
  	nenCode: vendor.NEN_code__c,
	gaccountPercentage: (vendor.G_account_percentage__c remove '%') as Number default null, 
	selfbillingEmail : vendor.E_mail_selfbilling__c default null,
	accountNo: vendor.Bank_account_number__c remove ' ',
	gaccountNo: vendor.G_account__c remove ' ',
	registrationNumber: vendor.CoC_number__c,
	vatRegistrationNo: vendor.VAT_registration_number__c
}
