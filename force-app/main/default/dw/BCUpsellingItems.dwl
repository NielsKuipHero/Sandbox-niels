%dw 2.0
output application/json
input premiumService application/json
---
{
    "jobNo": premiumService.Placement__r.Business_Central_Number__c,
    "itemNo": premiumService.Premium_service__r.Business_central_article_number__c,
    "customerNo": premiumService.Placement__r.Customer__r.Customer_business_central_number__c,
    "price": premiumService.Price__c,
    "vendorNo": premiumService.Placement__r.Vendor__r.Vendor_business_central_number__c,
    "startDate": premiumService.Placement__r.Start_date__c,
    "utilize": true
}
