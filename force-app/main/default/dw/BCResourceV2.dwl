%dw 2.0
output application/json
input contact application/json
---
{
    SalesforceID: contact.Id,
    Name: contact.Name,
    Email: contact.Email,
    No: contact.Business_Central_Number__c,
}