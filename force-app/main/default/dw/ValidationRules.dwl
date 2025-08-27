%dw 2.6
output application/json

input validationRuleMetadata application/json
input payload application/json

---
payload.validationRules.records map (rule) -> {
    name: rule.ValidationName,
    id: rule.Id,
    object: payload.objectName,
    errorMessage: rule.ErrorMessage,
    errorDisplayLocation: if (rule.ErrorDisplayField == 'Top of Page') 'Top' else 'Field', 
    formula: payload.validationRulesMetadata[rule.Id].errorConditionFormula,
    errorDisplayField: payload.validationRulesMetadata[rule.Id].errorDisplayField
}