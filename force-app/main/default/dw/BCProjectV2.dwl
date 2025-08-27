%dw 2.0
output application/json
input placement application/json
input bcValues application/json
input insertedRecordsMap application/json

fun getBCNummer(field, inputType) = (
    if (field == null) 
        insertedRecordsMap[inputType] 
    else field
)

fun getYesNoFromBoolean(boolean) = (
    if (boolean == null) "Nee" else if (boolean) "Ja" else "Nee"
)

fun isSOW(contractType) = (
    if (contractType == 'SOW')
        'Ja'
    else 'Nee'
)

fun getNote(pl) = (
    "Inkoopprijs: " ++ (pl.Purchase_rate__c as String default "Geen") ++ " EUR"
    ++ " \Verkoopprijs: " ++ (pl.Sales_rate__c as String default "Geen") ++ " EUR"
    ++ " \SOW?: " ++ (isSOW(pl.Contract_type__c) as String default "Nee")
    ++ " \Warme stoel?: " ++ (getYesNoFromBoolean(pl.Job__r.Warme_stoel__c) as String default "Nee")
    ++ " \Upselling totaal: " ++ (pl.Hero_Premium_fee__c as String default "0") ++ " EUR"
    ++ " \Upselling items: " ++ (pl.Hero_Premium_services__c as String default "")
    ++ " \Nieuwe prijzen > Inkoop: " ++ (pl.New_purchase_rate__c as String default "0") ++ " EUR"
    ++ " \Start nieuw tarief inkoop: " ++ ((pl.Date_start_new_rates__c  as Date {format: "yyyy-MM-dd"}) default "Geen")
    ++ " \Nieuwe prijzen > Verkoop: " ++ (pl.New_sale_rate__c as String default "0") ++ " EUR"
    ++ " \Start nieuw tarief verkoop: " ++ ((pl.Date_start_new_rates__c as Date {format: "yyyy-MM-dd"}) default "Geen")
    ++ " \Reiskosten: " ++ (getYesNoFromBoolean(pl.Travel_expenses__c) as String default "Nee") ++ ', ' ++ (pl.Travel_expenses_amount__c as String default "")
    ++ " \Overige vergoedingen: " ++ (pl.Other_compensation__c as String default "Geen")
//    ++ " \Facturatievereisten: " ++ (pl.Facturatievereisten__c default  "Geen")
    ++ " \Grootboekrekening: " ++ (pl.General_ledger_account__c as String default "Geen")
    ++ " \Kostenplaats: " ++ (pl.Cost_center__c as String default "Geen")
    ++ " \Bankrekeningnummer leverancier: " ++ (pl.Vendor__r.Bank_account_number__c as String default "Geen")
//    ++ " \Crediteurenadministratie klant: " ++ (pl.Customer__r.Crediteurenadministratie__c as String default "Geen")

)

fun getSalesInvoiceOrigin(uv) = (
    uv match{
        case literalMatch: 'Hero timesheet' -> 'Hero timesheet'
        case literalMatch: 'Yoobi' -> 'Yoobi'
        case literalMatch: 'Customer timesheet' -> 'External timesheet'
        case literalMatch: 'Hero VMS' -> 'VMS'
        case literalMatch: 'Reversed selfbilling' -> 'Reversed Selfbilling'
        else -> 'Hero timesheet'
    }
)

fun getJobPostingGroup(placement) = (
    if(placement.Contract_type__c == "SOW") "SOW"
    else if (placement.Job__r.Warme_stoel__c == true) "HOTSEAT"
    else if(placement.Type__c == 'Interim') "INTERIM" 
    else if(placement.Type__c == 'Broker') "MSP"
    else "INTERIM"
)

fun getJobStatus(placement) = (
    placement.Status__c match {
        case "Not started" -> "New"
        case "Active" -> "Open"
        case "Cancelled" -> "Cancelled"
        case "New" -> "New"
        else -> "New"
    }
)

fun getBillToCustomerNo(placement) = (
    if (placement.Broker__r != null) 
        getBCNummer(placement.Broker__r.Customer_business_central_number__c, 'broker')
    else if (placement.Customer__r.ParentId != null)
        getBCNummer(placement.Customer__r.Parent.Customer_business_central_number__c, 'parentCustomer')
    else 
        getBCNummer(placement.Customer__r.Customer_business_central_number__c, 'customer')
)

---
{
    No: placement.Business_Central_Number__c,
    (if(placement.Status__c == "Not started" or placement.Status__c == "Active" or placement.Status__c == "Cancelled" or placement.Status__c == "New") {
        JobStatus: getJobStatus(placement)
    } else {}),
    JobPostingGroup: getJobPostingGroup(placement),
    SalesforceID: placement.Id,
    Name: placement.Professional__r.Name default "",
    (if(placement.Status__c == 'New' or placement.Status__c == 'Not started' or placement.Business_Central_Number__c == null) {
        SellToCustomerNo: getBCNummer(placement.Customer__r.Customer_business_central_number__c, 'customer') default "",
        BillToCustomerNo: getBillToCustomerNo(placement),
    } else {}),
    VendorNo: getBCNummer(placement.Vendor__r.Vendor_business_central_number__c, 'vendor') default "",
    ResourceNo: getBCNummer(placement.Professional__r.Business_Central_Number__c, 'candidate') default "",
    StartDate: placement.Start_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    EndDate: placement.End_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    ExpectedEndDate: placement.Expected_end_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    InitialEndDate: placement.End_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    // ContractManager: placement.Contract_manager__r.Business_Central_Name__c default "",
    CompanyAccounting: bcValues[placement.Office__c].Value__c default "",
    CompanyContract: placement.Administration__r.Business_Central_Name__c default "",
    HoursPerWeek: placement.Hours__c as Number default null,
    SalesInvoiceOrigin: getSalesInvoiceOrigin(placement.Time_registration_via__c) default "Hero timesheet",
    purchaseMarginFee: placement.Purchase_margin_fee__c as Boolean default false,
    vendorNoMarginFee: getBCNummer(placement.Margin_only_vendor__r.Vendor_business_central_number__c, 'PurMarFeeVendor') default "",
    vendorMarginFeeAmount: placement.Fee_Vendor__c default null,
    secondVendorNoMarginFee: getBCNummer(placement.Margin_only_vendor_second__r.Vendor_business_central_number__c, 'PurMarFee2Vendor') default "",
    secondVendorMarginFeeAmount: placement.Fee_second_vendor__c default null,
    noVatOnHours: placement.No_VAT_on_hours__c as Boolean default false,
    salesMarginFeeOnly: placement.Only_use_salesmargin_fee__c as Boolean default false,
	internalSettlement: placement.Internal_settlement__c as Boolean default false,
	marginInCompany: placement.Margin_internal_settlement__c default null,   
	companyInternalSettlement: placement.Administration_internal_settlement__r.Business_Central_Name__c default null,
    note: getNote(placement),
    JobFunction: placement.Function_professional__c
}

// {
//   "No": "P000288",
//   "Name": "Peter Heibrink",
//   "SellToCustomerNo": "1009040",
//   "SellToCustomerName": "Unipat B.V.",
//   "VendorNo": "5010329",
//   "VendorName": "Macaw Nederland B.V.",
//   "StartDate": "2013-04-02",
//   "EndDate": "0001-01-01",
//   "DossierObjectTasksCreatedOn": "2023-04-03T12:47:45Z",
//   "ResourceName": "Peter Heibrink",
//   "ResourceNo": "R001451",
//   "JobFunction": "",
//   "VendorContactNameDossier": "Haim Levin",
//   "VendorContactMailDossier": "Haim.Levin@macaw.nl",
//   "CompanyAccounting": "Hero Hoorn B.V.",
//   "AutomaticReminder": false,
//   "ContractManager": "TABITHA.KAREL",
//   "CreationDate": "2023-04-03",
//   "DossierComplete": true,
//   "SearchDescription": "V",
//   "BillToCustomerNo": "1009040",
//   "CompanyContract": "Hero Interim Professionals B.V.",
//   "InitialEndDate": "2021-12-31",
//   "ExpectedEndDate": "2024-12-31",
//   "SalesforceID": "",
//   "JobStatus": "New",
//   "ThresholdHoursOption": "_x0020_",
//   "ThresholdHours": 0,
//   "ThresholdHoursAmount": 0,
//   "HoursPerWeek": 2,
//   "SalesMarginFeeOnly": false,
//   "NoVatOnHours": false,
//   "SalesInvoiceOrigin": "HeroTimesheet",
//   "PurchaseMarginFee": false,
//   "VendorNoMarginFee": "",
//   "VendorMarginFeeAmount": 0,
//   "SecondVendorNoMarginFee": "",
//   "SecondVendorMarginFeeAmount": 0,
//   "Note": "",
//   "jobPrices": [],
//   "jobAdditionalInformations": [],
//   "projectContacts": [],
//   "hourlyRates": [],
//   "upsellingItems": []
// }
