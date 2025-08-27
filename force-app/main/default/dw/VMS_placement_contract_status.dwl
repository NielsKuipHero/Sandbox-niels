%dw 2.0
output application/json
input contract application/json

var status = contract.Verwerkingsstatus__c match {
    case "Ter ondertekening" -> "Sent for signature"
    case "Gereed" -> "Signed"
}

var contrType = contract.Type__c match {
    case "Inkoop" -> "Purchase_contract_status__c"
    case "Verkoop" -> "Sales_contract_status__c"
}
---

{
    (contrType): (status)
}
