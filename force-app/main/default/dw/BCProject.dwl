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

fun getNote(pl) = (
    "Inkoopprijs: " ++ (pl.HERO_Hired_rate_per_hour_placement__c as String default "Geen") ++ " EUR"
    ++ " \Verkoopprijs: " ++ (pl.HERO_Billed_rate_per_hour_placement__c as String default "Geen") ++ " EUR"
    ++ " \SOW?: " ++ (getYesNoFromBoolean(pl.SOW__c) as String default "Nee")
    ++ " \Warme stoel?: " ++ (getYesNoFromBoolean(pl.HERO_Job_placement__r.Warme_stoel__c) as String default "Nee")
    ++ " \Upselling totaal: " ++ (pl.Hero_premium_fee__c as String default "0") ++ " EUR"
    ++ " \Upselling items: " ++ (pl.Hero_Premium_items__c as String default "")
    ++ " \Nieuwe prijzen > Inkoop: " ++ (pl.Nieuw_tarief_inkoop__c as String default "0") ++ " EUR"
    ++ " \Start nieuw tarief inkoop: " ++ ((pl.Datum_start_nieuw_inkooptarief__c  as Date {format: "yyyy-MM-dd"}) default "Geen")
    ++ " \Nieuwe prijzen > Verkoop: " ++ (pl.Nieuw_tarief_verkoop__c as String default "0") ++ " EUR"
    ++ " \Start nieuw tarief verkoop: " ++ ((pl.Datum_start_nieuw_verkooptarief__c as Date {format: "yyyy-MM-dd"}) default "Geen")
    ++ " \Reiskosten: " ++ (pl.Reiskosten__c as String default "") ++ ', ' ++ (pl.Reiskosten_bedrag__c as String default "")
    ++ " \Overige vergoedingen: " ++ (pl.Overige_vergoedingen__c as String default "Geen")
    ++ " \Facturatievereisten: " ++ (pl.Facturatievereisten__c default  "Geen")
    ++ " \Grootboekrekening: " ++ (pl.Grootboekrekening__c as String default "Geen")
    ++ " \Kostenplaats: " ++ (pl.Kostenplaats__c as String default "Geen")
    ++ " \Bankrekeningnummer leverancier: " ++ (pl.Inkooprelatie__r.Bank_account_number__c as String default "Geen")
    ++ " \Crediteurenadministratie klant: " ++ (pl.Verkooprelatie__r.Crediteurenadministratie__c as String default "Geen")

)

fun getSalesInvoiceOrigin(uv) = (
    uv match{
        case literalMatch: 'Hero Urenstaat' -> 'Hero timesheet'
        case literalMatch: 'Yoobi' -> 'Yoobi'
        case literalMatch: 'Urenstaat van klant' -> 'External timesheet'
        case literalMatch: 'Hero VMS-systeem' -> 'VMS'
        case literalMatch: 'Reversed Selfbilling' -> 'Reversed Selfbilling'
        else -> 'External timesheet'
    }
)

fun getJobPostingGroup(placement) = (
    if(placement.SOW__c == true) "SOW"
    else if (placement.HERO_Job_placement__r.Warme_stoel__c == true) "HOTSEAT"
    else if(placement.RecordType.DeveloperName == 'Staffing_placement') "INTERIM" 
    else if(placement.RecordType.DeveloperName == 'Broker_Plaatsing') "MSP"
    else "INTERIM"
)

---
{
    No: placement.Business_Central_Nummer__c default ('P' ++ placement.Profit_Id__c),
    JobPostingGroup: getJobPostingGroup(placement),
    SalesforceID: placement.Id,
    Name: placement.cxsrec__Candidate__r.cxsrec__Nice_name__c default "",
    (if(placement.Status__c == 'Nieuwe plaatsing' or placement.Business_Central_Nummer__c == null) {
        SellToCustomerNo: getBCNummer(placement.Opdrachtgever__r.Business_Central_Nummer__c, 'Opdrachtgever') default "",
        BillToCustomerNo: getBCNummer(placement.Verkooprelatie__r.Business_Central_Nummer__c, 'Verkooprelatie') default "",
    } else {}),
    VendorNo: getBCNummer(placement.Inkooprelatie__r.Business_Central_Nummer__c, 'vendor') default "",
    ResourceNo: getBCNummer(placement.cxsrec__Candidate__r.Business_Central_Nummer__c, 'candidate') default "",
    ThresholdHours: placement.Drempelwaarde_uren__c as Number default 0,
    StartDate: placement.HERO_Start_date_placement__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    EndDate: placement.Werkelijke_einddatum__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    ExpectedEndDate: placement.Verwachte_einddatum__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    InitialEndDate: placement.HERO_End_date_placement__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
    // ContractManager: placement.Contract_manager__r.Business_Central_Name__c default "",
    CompanyAccounting: bcValues[placement.Vestiging__c].Value__c default "",
    CompanyContract: placement.Administratie__r.Business_Central_Name__c default "",
    HoursPerWeek: placement.HERO_Hours_per_week_placement__c as Number default null,
    SalesInvoiceOrigin: getSalesInvoiceOrigin(placement.Urenregistratie_via__c) default "Hero timesheet",
    purchaseMarginFee: placement.Inkoopmarge_fee__c as Boolean default false,
    vendorNoMarginFee: getBCNummer(placement.InkMarFeeLeverancier__r.Business_Central_Nummer__c, 'InkMarFeeLeverancier') default "",
    vendorMarginFeeAmount: placement.Fee_leverancier__c default null,
    secondVendorNoMarginFee: getBCNummer(placement.InkMarFee2Leverancier__r.Business_Central_Nummer__c, 'InkMarFee2Leverancier') default "",
    secondVendorMarginFeeAmount: placement.Fee_tweede_leverancier__c default null,
    noVatOnHours: placement.Geen_btw_op_uren__c as Boolean default false,
    salesMarginFeeOnly: placement.Alleen_verkoopmarge_fee__c as Boolean default false,
	internalSettlement: placement.Interne_verrekening__c as Boolean default false,
	marginInCompany: placement.Marge_interne_verrekening__c default null,   
	companyInternalSettlement: placement.Administratie_interne_verrekening__r.Business_Central_Name__c default null,
    note: getNote(placement)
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
