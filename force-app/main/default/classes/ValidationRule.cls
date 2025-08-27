public with sharing class ValidationRule {
    public String validationName { get; set; }
    public String id { get; set; }
    public String objectName { get; set; }
    public String errorMessage { get; set; }
    public String errorDisplayLocation { get; set; }
    public String errorDisplayField { get; set; }
    public String formula { get; set; }
    private FormulaEval.FormulaInstance formulaInstance;
    private ValidationError validationError = null;

    public class ValidationError {
        @AuraEnabled
        public String field { get; set; }
        @AuraEnabled
        public String errorMessage { get; set; }
        @AuraEnabled
        public String errorDisplayLocation { get; set; }

        public ValidationError(String field, String errorMessage, String errorDisplayLocation) {
            this.field = field;
            this.errorMessage = errorMessage;
            this.errorDisplayLocation = errorDisplayLocation;
        }
    }

    @TestVisible
    ValidationRule(Map<String, Object> ruleMap) {
        this.validationName = (String)ruleMap.get('name');
        this.id = (String)ruleMap.get('id');
        this.objectName = (String)ruleMap.get('object');
        this.errorMessage = getErrorMessageFromLabel((String)ruleMap.get('errorMessage'));
        this.errorDisplayLocation = (String)ruleMap.get('errorDisplayLocation');
        this.errorDisplayField = (String)ruleMap.get('errorDisplayField');
        String formula = (String)ruleMap.get('formula');
        this.formula = sanitize(formula);

        this.formulaInstance = System.Formula.builder()
            .withReturnType(FormulaEval.FormulaReturnType.Boolean)
            .withType(SchemaUtils.getSObjectFromObjectName(this.objectName).getSObjectType())
            .withGlobalVariables(new List<formulaEval.FormulaGlobal>{
                FormulaEval.FormulaGlobal.USER, 
                FormulaEval.FormulaGlobal.SYSTEM, 
                FormulaEval.FormulaGlobal.PROFILE,
                FormulaEval.FormulaGlobal.CUSTOM_METADATA,
                FormulaEval.FormulaGlobal.LABEL,
                FormulaEval.FormulaGlobal.ORGANIZATION,
                FormulaEval.FormulaGlobal.PERMISSION,
                FormulaEval.FormulaGlobal.SETUP,
                FormulaEval.FormulaGlobal.USER_ROLE
            })
            .withFormula(this.formula)
            .build();
    }

    private String getErrorMessageFromLabel(String errorMessage) {
        String label = '';

        if (!String.isBlank(errorMessage)) {
            try {
                label = System.Label.get('', errorMessage);
            }
            catch (Exception e) {
                label = '';
            }
        }

        return label;
    }

    public Boolean hasValidationError(SObject record) {
        Sobject tmp = record.clone(true, true, true, true);
        if (!String.isBlank(record.Id)) {
            tmp = addMissingFieldsToRecord(tmp);
        }

        Boolean hasError = (Boolean)this.formulaInstance.evaluate(tmp);

        if (hasError) {
            this.validationError = new ValidationError(
                this.errorDisplayField,
                this.errorMessage,
                this.errorDisplayLocation
            );
        }
        else {
            this.validationError = null;
        }

        return hasError;
    }

    public ValidationError getValidationError() {
        return this.validationError;
    }

    @TestVisible
    private SObject addMissingFieldsToRecord(SObject record) {
        Set<String> missingFields = new Set<String>();
        Set<String> referencedFields = this.formulaInstance.getReferencedFields();

        for (String field : referencedFields) {
            if (!record.getPopulatedFieldsAsMap().containsKey(field) && !field.startsWith('$')) {
                missingFields.add(field);
            }
        }

        if (missingFields.size() > 0) {
            String recordId = record.Id;
            String query = 'SELECT Id, ' + String.join(new List<String>(missingFields), ',') + ' FROM ' + this.objectName + ' WHERE Id = :recordId';
            SObject additionalFields = Database.query(query);
            
            for (String field : missingFields) {
                setFieldValue(record, field, additionalFields);
            }
        }

        return record;
    }

    private void setFieldValue(SObject record, String fieldPath, SObject additionalFields) {
        if (String.isBlank(fieldPath) || record == null) {
            return;
        }
        
        try {
            // Check if it's a nested relationship (contains dots)
            if (fieldPath.contains('.')) {
                List<String> fieldParts = fieldPath.split('\\.');
                
                // Get the value from the field path in additionalFields
                Object fieldValue = DeveloperUtils.getFieldFromFieldName(additionalFields, fieldPath);
                
                // Start from the base record
                SObject currentObject = record;
                
                // Create objects for each part of the path except the last
                for (Integer i = 0; i < fieldParts.size() - 1; i++) {
                    String relationshipName = fieldParts[i];
                    String relationshipApiName = getRelationshipApiName(relationshipName);

                    
                    // Get the relationship object type from Schema
                    Schema.SObjectType currentObjectType = currentObject.getSObjectType();
                    System.debug('currentObjectType: ' + currentObjectType);
                    System.debug('relationshipName: ' + relationshipName);
                    Schema.SObjectField relationshipField = currentObjectType.getDescribe().fields.getMap().get(relationshipApiName);
                    System.debug('relationshipField: ' + relationshipField);
                    if (relationshipField == null) {
                        System.debug(LoggingLevel.ERROR, 'Relationship field not found: ' + relationshipName);
                        return;
                    }
                    
                    Schema.SObjectType relationshipObjectType = relationshipField.getDescribe().getReferenceTo()[0];
                    SObject relationshipObject = relationshipObjectType.newSObject();
                    
                    // Set the relationship object on the current object
                    currentObject.putSObject(relationshipName, relationshipObject);
                    
                    // Move to the next object in the path
                    currentObject = relationshipObject;
                }
                
                // Set the final field value on the last object
                String finalFieldName = fieldParts[fieldParts.size() - 1];
                currentObject.put(finalFieldName, fieldValue);
                
            } else {
                // Simple field, set directly
                record.put(fieldPath, additionalFields.get(fieldPath));
            }
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error setting field value for path: ' + fieldPath + ' - ' + e.getMessage());
        }
    }

    private String getRelationshipApiName(String relationshipName) {

        if (relationshipName.endsWith('__r')) {
            return relationshipName.replace('__r', '__c');
        }
        else {
            return relationshipName + 'Id';
        }
    }

    private static String replaceBackslashesInQuotes(String inputString) {
        List<String> parts = new List<String>();
        Integer startIndex = 0;
        Boolean inQuotes = false;
        
        for (Integer i = 0; i < inputString.length(); i++) {
            if (inputString.substring(i, i + 1) == '"') {
                // Add the part before this quote
                parts.add(inputString.substring(startIndex, i + 1));
                startIndex = i + 1;
                inQuotes = !inQuotes;
            } else if (i == inputString.length() - 1) {
                // Add the final part
                parts.add(inputString.substring(startIndex));
            }
        }
        
        // Process each part
        for (Integer i = 0; i < parts.size(); i++) {
            // Only replace backslashes in quoted sections (odd-numbered parts)
            if (Math.mod(i, 2) == 1) {
                parts[i] = parts[i].replace('\\\\', '\\\\\\\\');
            }
        }
        
        return String.join(parts, '');
    }

    private String sanitize(String formula) {
        String res = formula.replaceAll('\\s+', ' ');
        // return replaceBackslashesInQuotes(res);
        return res;
    }

    public static List<ValidationRule> parseJson(String jsonString) {
        List<Object> rawRules = (List<Object>)JSON.deserializeUntyped(jsonString);
        List<ValidationRule> validationRules = new List<ValidationRule>();
        for (Object rawRule : rawRules) {
            ValidationRule validationRule = new ValidationRule((Map<String, Object>)rawRule);
            
            validationRules.add(validationRule);
        }
        return validationRules;
    }

    @AuraEnabled
    public static void enqueueValidationRuleProcessing(String objectApiName) {
        System.enqueueJob(new ValidationRuleQueueable(objectApiName));
    }
}