%dw 2.0
output application/json
input candidate application/json
---
{
    SalesforceID: candidate.Id,
    Name: candidate.cxsrec__Nice_name__c,
    Email: candidate.cxsrec__E_mail_address__c,
    No: candidate.Business_Central_Nummer__c default ('R' ++ candidate.Profit_Id__c),
}