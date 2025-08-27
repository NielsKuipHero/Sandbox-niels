%dw 2.0
output application/json
input placement application/json
input useDatedPrices text	
input recordsNoMap application/json
var getPriceFields = (placement, useDatedPrices) -> 
    if(placement.Datum_start_nieuwe_tarieven__c != null and placement.Datum_start_nieuwe_tarieven__c != "") {
        unitCost: placement.Nieuw_tarief_inkoop__c,
        unitPrice: placement.Nieuw_tarief_verkoop__c,
        startDate: placement.Datum_start_nieuwe_tarieven__c as Date {format: "yyyy-MM-dd"} default "0001-01-01"
    } else {
        unitCost: placement.HERO_Hired_rate_per_hour_placement__c,
        unitPrice: placement.HERO_Billed_rate_per_hour_placement__c,
        startDate: placement.HERO_Start_date_placement__c as Date {format: "yyyy-MM-dd"} default "0001-01-01"
    }
---

{
	jobNo: placement.Business_Central_Nummer__c default recordsNoMap.placement,
	(getPriceFields(placement, useDatedPrices)),
	endDate: placement.Werkelijke_einddatum__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
	workType: "100"
}