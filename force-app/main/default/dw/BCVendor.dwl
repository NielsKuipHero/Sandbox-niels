%dw 2.0
output application/json
import remove from dw::core::Strings

input vendor application/json

fun getNenCode(nencode) =
  nencode match{
    case literalMatch: 'ZZP-er' -> 'Independent contractor'
    case literalMatch: 'Uitzender' -> 'Staffing agency'
    case literalMatch: 'Onderneming met NEN certificering' -> 'Company with NEN certificate'
    case literalMatch: 'Onderneming zonder NEN certificering' -> 'Company without NEN certificate'
    case literalMatch: 'In loondienst bij Hero' -> 'Employed by Hero'
    else -> 'Other'
  }
---
{
	SalesforceID: vendor.Id,
	Name: vendor.Name,
	City: vendor.Adres__City__s,
	Country: vendor.Adres__CountryCode__s,
	PostalCode: vendor.Adres__PostalCode__s,
	Address: vendor.Adres__Street__s,
	No: vendor.Business_Central_Nummer__c default ('50' ++ vendor.Profit_Id__c),
	VendorType: if(vendor.Leverancierstype__c == 'Onderneming') 'Company' else 'Independent contractor',
	GAccountPercentage: (vendor.G_rekening_percentage__c remove '%') as Number default null, 
	SelfbillingEmail : vendor.SelfBilling_email__c default null,
  NenCode: getNenCode(vendor.NEN_Code__c),
	vendorBankAccounts: if (vendor.G_rekening__c != null) [
        {
            IBAN: vendor.G_rekening__c
        }
    ] else []
}
