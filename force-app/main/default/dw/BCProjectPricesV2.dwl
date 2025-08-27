%dw 2.0
output application/json
input placement application/json
input useDatedPrices text	
input recordsNoMap application/json

---

if(useDatedPrices == "false"){
	jobNo: placement.Business_Central_Number__c default recordsNoMap.placement,
	unitCost: placement.Purchase_rate__c,
	unitPrice: placement.Sales_rate__c,
	startDate: placement.Start_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
	endDate: placement.End_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
	workType: "100"
} else {
	jobNo: placement.Business_Central_Number__c default recordsNoMap.placement,
	unitCost: placement.New_purchase_rate__c,
	unitPrice: placement.New_sale_rate__c,
	startDate: placement.Date_start_new_rates__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
	endDate: placement.End_date__c as Date {format: "yyyy-MM-dd"} default "0001-01-01",
	workType: "100"
}
