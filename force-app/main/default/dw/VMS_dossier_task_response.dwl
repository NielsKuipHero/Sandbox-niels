%dw 2.0
input res application/json
output application/json
---
res reduce ((item, accumulator = []) -> (
    accumulator + {
        "createdId": item.id,
        "referenceId": item.referenceId
    }
))
