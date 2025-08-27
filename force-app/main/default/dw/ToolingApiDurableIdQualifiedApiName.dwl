%dw 2.0
input payload application/json
output application/json
---
payload.records map ((item, index) -> {
    'Name': item.QualifiedApiName,
    'Id': item.DurableId
})
