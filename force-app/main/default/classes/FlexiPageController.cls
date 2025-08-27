public without sharing class FlexiPageController {
    @TestVisible
    class PicklistEntryWrapper {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;

        public PicklistEntryWrapper(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    @TestVisible
    class FieldValueWrapper {
        @AuraEnabled 
        public Id recordId;
        @AuraEnabled 
        public Object value;
        @AuraEnabled
        public String objectName;
        @AuraEnabled
        public Boolean readAccess;
        @AuraEnabled
        public Boolean writeAccess;
    }

    public class FieldsConfiguration {
        @AuraEnabled
        public String baseObjectName { get; set; }
        @AuraEnabled
        public Id baseRecordId { get; set; }
        @AuraEnabled
        public Map<String, FlexiPageConfigurationController.FieldWrapper> fieldConfigurations { get; set; }
        @AuraEnabled
        public String fieldConfigurationsString { get; set; }
        @AuraEnabled
        public Map<String, String> recordIdsByRelationshipToBaseObject { get; set; }
        @AuraEnabled
        public Map<String, String> fieldNamesByRelationshipToBaseObject { get; set; }
    }

    public class UpdateResultWrapper {
        @AuraEnabled
        public Boolean success;
        @AuraEnabled
        public List<Id> recordIds;

        public UpdateResultWrapper(Boolean success, Set<Id> recordIds) {
            this.success = success;
            this.recordIds = new List<Id>(recordIds);
        }
    }

    public class CreateResultWrapper {
        @AuraEnabled
        public Boolean success;
        @AuraEnabled
        public Id recordId;

        public CreateResultWrapper(Boolean success, Id createdRecordId) {
            this.success = success;
            this.recordId = createdRecordId;
        }
    }
    
    @TestVisible
    class MutationRequestResult {
        @AuraEnabled
        public Boolean success;
        @AuraEnabled
        public Id recordId;

        public MutationRequestResult(Boolean success, Id recordId) {
            this.success = success;
            this.recordId = recordId;
        }
    }
    
    class ValidationResult {
        @AuraEnabled
        public Boolean success;
        @AuraEnabled
        public List<ValidationRule.ValidationError> validationErrors;

        public ValidationResult(Boolean success, List<ValidationRule.ValidationError> validationErrors) {
            this.success = success;
            this.validationErrors = validationErrors;
        }
    }
    
    @TestVisible
    private class FieldConfigurationMaps {
        public Map<String, Set<String>> fieldNamesByRelationshipToBaseObject = new Map<String, Set<String>>();
        public Map<String, String> objectNameByRelationshipName = new Map<String, String>();
        public Set<String> fieldNamesOnBaseObject = new Set<String>();
        public Set<String> addressFieldNames = new Set<String>();
        public Map<String, Map<String, String>> fieldKeyByObjectRelativeFieldNameByObjectName = new Map<String, Map<String, String>>();
    }

    @TestVisible
    private static Map<String, List<ValidationRule>> getValidationRulesByObjectName(Set<String> objectNames) {
        Map<String, List<ValidationRule>> validationRulesByObjectName = new Map<String, List<ValidationRule>>();
    
        for (String objectName : objectNames) {
            try {
                PageReference pageRef = PageReference.forResource('Validation_rules', 'Rules/' + objectName + '.json');
                PageReference contentRef = new PageReference(pageRef.getUrl().split('\\?')[0]);
                
                Blob content = contentRef.getContent();
                String contentString = content.toString();
                List<ValidationRule> validationRules = ValidationRule.parseJson(contentString);
                validationRulesByObjectName.put(objectName, validationRules);
            }
            catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'No validation rules found for object: ' + objectName);
                validationRulesByObjectName.put(objectName, new List<ValidationRule>());
            }
        }
    
        return validationRulesByObjectName;
    }

    @AuraEnabled
    public static List<ValidationRule.ValidationError> validateFieldValuesByObjectName(String objectName, Map<String, Object> recordFieldValuesMap) {
        SObject record = getObject(objectName, recordFieldValuesMap);

        System.debug('record: ' + record);
        
        List<ValidationRule.ValidationError> validationErrors = new List<ValidationRule.ValidationError>();
        List<ValidationRule> validationRules = getValidationRulesByObjectName(new Set<String>{objectName}).get(objectName);

        System.debug('validationRules: ' + validationRules);

        for (ValidationRule validationRule : validationRules) {
            Boolean hasErrors = validationRule.hasValidationError(record);
            if (hasErrors) {
                validationErrors.add(validationRule.getValidationError());
            }
        }

        System.debug('validationErrors: ' + validationErrors);
        return validationErrors;
    }

    @AuraEnabled
    public static Map<Id, List<ValidationRule.ValidationError>> validateRecordsForUpdate(Map<Id, Map<String, Object>> recordFieldValuesMap) {
        List<SObject> records = new List<SObject>();

        for (Id recordId : recordFieldValuesMap.keySet()) {
            Map<String, Object> fieldValues = recordFieldValuesMap.get(recordId);
            String objectName = recordId.getSobjectType().getDescribe().getName();
            if (fieldValues != null && !fieldValues.isEmpty()) {
                fieldValues.put('Id', recordId);
                SObject record = getObject(objectName, fieldValues);
                records.add(record);
            }
        }

        System.debug('Records to validate: ' + records);

        Set<String> objectNames = new Set<String>();
        Map<Id, List<ValidationRule.ValidationError>> validationErrorsByRecordId = new Map<Id, List<ValidationRule.ValidationError>>();
        for (SObject record : records) {
            objectNames.add(record.Id.getSobjectType().getDescribe().getName());
        }

        System.debug('Objectnames to get validation rules for: ' + objectNames);

        Map<String, List<ValidationRule>> validationRulesByObjectName = getValidationRulesByObjectName(objectNames);

        System.debug('validationRulesByObjectName: ' + validationRulesByObjectName);
        
        for (SObject record : records) {
            String objectName = record.Id.getSobjectType().getDescribe().getName();

            List<ValidationRule> validationRules = validationRulesByObjectName.get(objectName);
            
            for (ValidationRule validationRule : validationRules) {
                System.debug('validationRule: ' + validationRule);
                System.debug('formula: ' + validationRule.formula);
                System.debug('record: ' + record);

                Boolean hasErrors = validationRule.hasValidationError(record);
                if (hasErrors) {
                    if (!validationErrorsByRecordId.containsKey(record.Id)) {
                        validationErrorsByRecordId.put(record.Id, new List<ValidationRule.ValidationError>());
                    }

                    validationErrorsByRecordId.get(record.Id).add(validationRule.getValidationError());
                }
            }
        }

        return validationErrorsByRecordId;
    }

    @AuraEnabled
    public static CreateResultWrapper createRecord(String objectName, Map<String, Object> recordFieldValuesMap){
        try {
            SObject objectToCreate = getObject(objectName, recordFieldValuesMap);

            Database.insert(objectToCreate);

            return new CreateResultWrapper(true, objectToCreate.Id);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error creating record: ' + e.getMessage());
            return new CreateResultWrapper(false, null);
        }
    }

    @AuraEnabled
    public static UpdateResultWrapper updateFieldValues(Map<Id, Map<String, Object>> recordFieldValuesMap) {
        if (recordFieldValuesMap == null || recordFieldValuesMap.isEmpty()) {
            return new UpdateResultWrapper(true, null);
        }

        List<SObject> objectsToUpdate = new List<SObject>();

        for (Id recordId : recordFieldValuesMap.keySet()) {
            Map<String, Object> fieldValues = recordFieldValuesMap.get(recordId);
            String objectName = recordId.getSobjectType().getDescribe().getName();
            if (fieldValues != null && !fieldValues.isEmpty()) {
                fieldValues.put('Id', recordId);
                SObject recordToUpdate = getObject(objectName, fieldValues);
                objectsToUpdate.add(recordToUpdate);
            }
        }

        try {
            Database.update(objectsToUpdate);
            return new UpdateResultWrapper(true, recordFieldValuesMap.keySet());

        } catch (System.DmlException e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static MutationRequestResult createMutationRequest(String objectName, String layoutName, String recordId, String valuesJson){
        Mutation_request__c mutationRequest = new Mutation_request__c(
            Object_name__c = objectName,
            Layout_name__c = layoutName,
            Proposed_data__c = valuesJson,
            Record_id__c = recordId
        );

        insert mutationRequest;
        return new MutationRequestResult(true, mutationRequest.Id);
    }

    @TestVisible
    private static SObject getObject(String objectName, Map<String, Object> fieldValues) {
        System.debug('getObject in controller');
        System.debug('objectName: ' + objectName);
        System.debug('fieldValues: ' + fieldValues);
        Type rType = Type.forName(objectName);

        String objectString = JSON.serialize(fieldValues);
        System.debug('objectString: ' + objectString);
        SObject objectToUpdate = (SObject)JSON.deserialize(objectString, rType);

        return objectToUpdate;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, FieldValueWrapper> getFieldValues(
        FieldsConfiguration fieldsConfiguration) {
        if (fieldsConfiguration == null || String.isBlank(fieldsConfiguration.baseObjectName) || String.isBlank(fieldsConfiguration.baseRecordId)) {
            return null;
        }

        if (String.isNotBlank(fieldsConfiguration.fieldConfigurationsString)) {
            fieldsConfiguration.fieldConfigurations = (Map<String, FlexiPageConfigurationController.FieldWrapper>)JSON.deserialize(fieldsConfiguration.fieldConfigurationsString, Map<String, FlexiPageConfigurationController.FieldWrapper>.class);
        }

        System.debug('fieldConfigurationsString: ' + fieldsConfiguration.fieldConfigurations);
        System.debug('baseObjectName: ' + fieldsConfiguration.baseObjectName);
        System.debug('baseRecordId: ' + fieldsConfiguration.baseRecordId);

        if (fieldsConfiguration.fieldConfigurations == null || String.isBlank(fieldsConfiguration.baseObjectName) || String.isBlank(fieldsConfiguration.baseRecordId)) {
            System.debug('fieldsConfiguration is null or baseObjectName or baseRecordId is blank');
            return null;
        }

        Map<String, FieldValueWrapper> fieldValuesByFieldName = getFieldValuesInner(
            fieldsConfiguration.baseObjectName,
            fieldsConfiguration.baseRecordId,
            fieldsConfiguration.recordIdsByRelationshipToBaseObject,
            fieldsConfiguration.fieldConfigurations);

        System.debug('fieldValuesByFieldName: ' + fieldValuesByFieldName);
        return fieldValuesByFieldName;
    }

    public class MutationRequestWrapper {
        @AuraEnabled public Id recordId { get; set; }
        @AuraEnabled public String objectName { get; set; }
        @AuraEnabled public String layoutName { get; set; }
        @AuraEnabled public Map<String, Object> recordIdsByRelationshipToBaseObject { get; set; }
        @AuraEnabled public Map<String, FieldValueWrapper> fieldValuesByFieldId { get; set; }
        @AuraEnabled public List<String> changedFields { get; set; }
    }

    @AuraEnabled
    public static MutationRequestWrapper loadMutationRequestForEdit(String mutationRequestId) {
        if (String.isBlank(mutationRequestId)) {
            throw new AuraHandledException('Mutation request ID is required');
        }

        Mutation_request__c mutationRequest = [SELECT Proposed_data__c, Record_id__c, Object_name__c, Layout_name__c FROM Mutation_request__c WHERE Id = :mutationRequestId];
        // First deserialize to a generic Map<String, Object>
        Map<String, Object> rawMap = (Map<String, Object>)JSON.deserializeUntyped(mutationRequest.Proposed_data__c);
        
        System.debug('rawMap: ' + rawMap);
        // Then convert to the specific type we need
        MutationRequestWrapper result = new MutationRequestWrapper();
        result.recordId = (Id)mutationRequest.Record_id__c;
        result.objectName = mutationRequest.Object_name__c;
        result.layoutName = mutationRequest.Layout_name__c;

        List<Object> changedFields = (List<Object>)rawMap.get('changedFields');
        result.changedFields = new List<String>();
        for (Object field : changedFields) {
            result.changedFields.add((String)field);
        }
        result.fieldValuesByFieldId = new Map<String, FieldValueWrapper>();

        Map<String, Object> fieldInfoByFieldId = (Map<String, Object>)rawMap.get('fieldValues');

        for (String fieldId : fieldInfoByFieldId.keySet()) {
            System.debug('fieldId: ' + fieldId);
            System.debug('fieldInfoByFieldId.get(fieldId): ' + fieldInfoByFieldId.get(fieldId));

            Map<String, Object> fieldInfo = (Map<String, Object>)fieldInfoByFieldId.get(fieldId);

            System.debug('fieldInfo: ' + fieldInfo);

            FieldValueWrapper wrapper = new FieldValueWrapper();
            wrapper.objectName = (String)fieldInfo.get('objectName');
            wrapper.recordId = (Id)fieldInfo.get('recordId');
            wrapper.value = fieldInfo.get('value');

            result.fieldValuesByFieldId.put(fieldId, wrapper);
        }

        // Update access fields for all wrappers at once
        updateAccessFieldsForAllWrappers(result.fieldValuesByFieldId);

        return result;
    }

    @TestVisible
    private static void updateAccessFieldsForAllWrappers(Map<String, FieldValueWrapper> fieldValuesByFieldName) {
        // Collect all unique record IDs
        Set<Id> allRecordIds = new Set<Id>();
        for (FieldValueWrapper wrapper : fieldValuesByFieldName.values()) {
            if (wrapper.recordId != null) {
                allRecordIds.add(wrapper.recordId);
            }
        }
        
        if (allRecordIds.isEmpty()) {
            return;
        }
        
        // Get user access for all records at once
        Map<String, Boolean> accessByRecordId = getUserAccessToRecords(allRecordIds);
        
        // Update all wrappers with access information
        for (FieldValueWrapper wrapper : fieldValuesByFieldName.values()) {
            if (wrapper.recordId != null) {
                wrapper.readAccess = accessByRecordId.get(wrapper.recordId) != null ? accessByRecordId.get(wrapper.recordId) : false;
                wrapper.writeAccess = accessByRecordId.get(wrapper.recordId + '_write') != null ? accessByRecordId.get(wrapper.recordId + '_write') : false;
            } else {
                wrapper.readAccess = false;
                wrapper.writeAccess = false;
            }
        }
    }

    @TestVisible
    private static Map<String, Boolean> getUserAccessToRecords(Set<Id> recordIds) {
        Map<String, Boolean> accessByRecordId = new Map<String, Boolean>();
        
        if (recordIds == null || recordIds.isEmpty()) {
            return accessByRecordId;
        }
        
        try {
            List<UserRecordAccess> userAccessList = [
                SELECT RecordId, HasReadAccess, HasEditAccess 
                FROM UserRecordAccess 
                WHERE UserId = :UserInfo.getUserId() 
                AND RecordId IN :recordIds
            ];
            
            for (UserRecordAccess access : userAccessList) {
                accessByRecordId.put(access.RecordId, access.HasReadAccess);
                accessByRecordId.put(access.RecordId + '_write', access.HasEditAccess);
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'Error checking user access to records: ' + e.getMessage());
            // If we can't check access, assume no access for security
            for (Id recordId : recordIds) {
                accessByRecordId.put(recordId, false);
                accessByRecordId.put(recordId + '_write', false);
            }
        }
        
        return accessByRecordId;
    }

    private static Map<String, FieldValueWrapper> getFieldValuesInner(
        String baseObjectName,
        Id baseRecordId,
        Map<String, String> recordIdsByRelationshipToBaseObject, 
        Map<String, FlexiPageConfigurationController.FieldWrapper> fieldConfigurations) {

        // Process field configurations and organize them by object
        FieldConfigurationMaps configMaps = processFieldConfigurations(fieldConfigurations);
        System.debug('configMaps: ' + configMaps);
        
        // Get record IDs for related objects
        Map<String, Id> recordIdByRelationshipName = getRelatedRecordIds(
            configMaps.objectNameByRelationshipName, 
            recordIdsByRelationshipToBaseObject, 
            baseObjectName, 
            baseRecordId);

        System.debug('recordIdByRelationshipName: ' + recordIdByRelationshipName);

        // Create result map
        Map<String, FieldValueWrapper> fieldValuesByFieldName = new Map<String, FieldValueWrapper>();
        
        System.debug('fieldValuesByFieldName: ' + fieldValuesByFieldName);
        // Add base object field values
        addBaseObjectFieldValues(
            fieldValuesByFieldName, 
            configMaps.fieldNamesOnBaseObject, 
            baseObjectName, 
            baseRecordId);

        System.debug('fieldValuesByFieldName after addBaseObjectFieldValues: ' + fieldValuesByFieldName);
        
        // Add related object field values
        addRelatedObjectFieldValues(
            fieldValuesByFieldName,
            configMaps.fieldNamesByRelationshipToBaseObject,
            configMaps.objectNameByRelationshipName,
            recordIdByRelationshipName);
        
        System.debug('fieldValuesByFieldName after addRelatedObjectFieldValues: ' + fieldValuesByFieldName);

        // Update access fields for all wrappers at once
        updateAccessFieldsForAllWrappers(fieldValuesByFieldName);

        return fieldValuesByFieldName;
    }

    private static FieldConfigurationMaps processFieldConfigurations(
        Map<String, FlexiPageConfigurationController.FieldWrapper> fieldConfigurations) {
        
        FieldConfigurationMaps result = new FieldConfigurationMaps();
        
        for (String fieldPath : fieldConfigurations.keySet()) {
            FlexiPageConfigurationController.FieldWrapper configWrapper = fieldConfigurations.get(fieldPath);
            
            if (configWrapper.isAddress) {
                result.addressFieldNames.add(fieldPath);
            }

            if (configWrapper.onOtherObject) {
                processRelatedObjectField(result, fieldPath, configWrapper);
            } else {
                result.fieldNamesOnBaseObject.add(fieldPath);
            }
        }
        
        return result;
    }

    private static void processRelatedObjectField(
        FieldConfigurationMaps configMaps,
        String fieldPath, 
        FlexiPageConfigurationController.FieldWrapper configWrapper) {
        
        if (!configMaps.fieldKeyByObjectRelativeFieldNameByObjectName.containsKey(configWrapper.objectName)) {
            configMaps.fieldKeyByObjectRelativeFieldNameByObjectName.put(
                configWrapper.objectName, new Map<String, String>());
        }

        String objectRelativeFieldName = configWrapper.objectRelativeFieldName;
        String relationshipName = configWrapper.relationshipFromBaseObject.removeEnd('.Id');
        
        configMaps.fieldKeyByObjectRelativeFieldNameByObjectName.get(configWrapper.objectName)
            .put(objectRelativeFieldName, fieldPath);
        
        relationshipName = relationshipName.endsWith('__r') ? 
            relationshipName.removeEnd('r') + 'c' : relationshipName;

        if (configMaps.fieldNamesByRelationshipToBaseObject.containsKey(relationshipName)) {
            configMaps.fieldNamesByRelationshipToBaseObject.get(relationshipName).add(objectRelativeFieldName);
        } else {
            configMaps.fieldNamesByRelationshipToBaseObject.put(
                relationshipName, new Set<String>{objectRelativeFieldName});
        }

        configMaps.objectNameByRelationshipName.put(relationshipName, configWrapper.objectName);
    }

    private static Map<String, Id> getRelatedRecordIds(
        Map<String, String> objectNameByRelationshipName,
        Map<String, String> recordIdsByRelationshipToBaseObject,
        String baseObjectName,
        Id baseRecordId) {
        
        System.debug('objectNameByRelationshipName: ' + objectNameByRelationshipName);
        System.debug('recordIdsByRelationshipToBaseObject: ' + recordIdsByRelationshipToBaseObject);
        System.debug('baseObjectName: ' + baseObjectName);
        System.debug('baseRecordId: ' + baseRecordId);

        return getRelations(
            objectNameByRelationshipName, 
            recordIdsByRelationshipToBaseObject, 
            baseObjectName, 
            baseRecordId);
    }

    private static void addBaseObjectFieldValues(
        Map<String, FieldValueWrapper> fieldValuesByFieldName,
        Set<String> fieldNamesOnBaseObject,
        String baseObjectName,
        Id baseRecordId) {

        System.debug('fieldNamesOnBaseObject: ' + fieldNamesOnBaseObject);
        System.debug('baseObjectName: ' + baseObjectName);
        System.debug('baseRecordId: ' + baseRecordId);
        
        SObject baseRecord = getRecord(
            fieldNamesOnBaseObject, 
            baseObjectName, 
            baseRecordId);

        System.debug('baseRecord: ' + baseRecord);

        if (baseRecord != null) {
            for (String fieldName : fieldNamesOnBaseObject) {
                FieldValueWrapper wrapper = new FieldValueWrapper();

                wrapper.recordId = baseRecordId;
                wrapper.value = baseRecord.get(fieldName);
                wrapper.objectName = baseObjectName;
                fieldValuesByFieldName.put(fieldName, wrapper);
            }
        }
    }

    private static void addRelatedObjectFieldValues(
        Map<String, FieldValueWrapper> fieldValuesByFieldName,
        Map<String, Set<String>> fieldNamesByRelationshipToBaseObject,
        Map<String, String> objectNameByRelationshipName,
        Map<String, Id> recordIdByRelationshipName) {
        
        for (String relationshipName : recordIdByRelationshipName.keySet()) {
            Set<String> fieldNames = fieldNamesByRelationshipToBaseObject.get(relationshipName);
            String objectName = objectNameByRelationshipName.get(relationshipName);
            Id relatedRecordId = recordIdByRelationshipName.get(relationshipName);
            
            SObject record = getRecord(fieldNames, objectName, relatedRecordId);

            if (record != null) {
                for (String fieldName : fieldNames) {
                    String fieldKey = formatFieldKey(relationshipName, fieldName);
                    FieldValueWrapper wrapper = new FieldValueWrapper();
                    wrapper.recordId = relatedRecordId;
                    wrapper.value = record.get(fieldName);
                    wrapper.objectName = objectName;
                    fieldValuesByFieldName.put(fieldKey, wrapper);
                }
            }
        }
    }

    private static String formatFieldKey(String relationshipName, String fieldName) {
        return relationshipName.endsWith('__c') ? 
            relationshipName.removeEnd('c') + 'r.' + fieldName : 
            relationshipName + '.' + fieldName;
    }

    @TestVisible
    private static SObject getRecord(Set<String> fieldNames, String objectName, Id recordId) {
        System.debug('fieldNames: ' + fieldNames);
        System.debug('objectName: ' + objectName);
        System.debug('recordId: ' + recordId);  
        if (fieldNames == null || fieldNames.size() == 0) {
            return null;
        }

        if (objectName == 'Account') {
            System.debug('fieldNames: ' + fieldNames);
            AccountSelector accountSelector = SelectorManager.getInstance().getAccountSelector();
            AccountDomain domain = new AccountDomain(new Set<Id>{recordId}, accountSelector);
            return domain.getAccountsWithInheritance(fieldNames).get(recordId);
        }
        else {
            String query = 'SELECT ' + String.join(fieldNames, ', ') + ' FROM ' + objectName + ' WHERE Id = :recordId';
            List<SObject> records = Database.query(query);
            return records.size() > 0 ? records[0] : null;

        }
    }

    private static Map<String, Id> getRelations(Map<String, String> objectNameByRelationshipName, Map<String, String> recordIdsByRelationshipToBaseObject, String baseObjectName, Id baseRecordId) {
        Map<String, Id> recordIdByRelationshipName = new Map<String, Id>();
        Set<String> relationshipsToQuery = new Set<String>();

        System.debug('getRelations');
        System.debug('objectNameByRelationshipName: ' + objectNameByRelationshipName);
        System.debug('recordIdsByRelationshipToBaseObject: ' + recordIdsByRelationshipToBaseObject);
        System.debug('baseObjectName: ' + baseObjectName);
        System.debug('baseRecordId: ' + baseRecordId);

        for (String relationshipName : objectNameByRelationshipName.keySet()) {
            if (recordIdsByRelationshipToBaseObject != null && recordIdsByRelationshipToBaseObject.containsKey(relationshipName)) {
                recordIdByRelationshipName.put(relationshipName, recordIdsByRelationshipToBaseObject.get(relationshipName));
            }
            else {
                relationshipsToQuery.add(relationshipName);
            }
        }

        System.debug('relationshipsToQuery: ' + relationshipsToQuery);
        if (relationshipsToQuery.size() > 0) {
            recordIdByRelationshipName.putAll(queryRelations(baseObjectName, baseRecordId, recordIdsByRelationshipToBaseObject, relationshipsToQuery));
        }

        System.debug('recordIdByRelationshipName: ' + recordIdByRelationshipName);

        return recordIdByRelationshipName;
    }

    private static Map<String, Id> queryRelations(
        String baseObjectName, 
        Id baseRecordId, 
        Map<String, String> recordIdsByRelationshipToBaseObject, 
        Set<String> relationshipsToQuery) {
        Map<String, Id> recordIdByRelationshipName = new Map<String, Id>();
        String query = 'SELECT Id, ' + String.join(new List<String>(relationshipsToQuery), ', ') + ' FROM ' + baseObjectName + ' WHERE Id = :baseRecordId';
        System.debug('query in queryRelations: ' + query);
        List<SObject> records = Database.query(query);
        System.debug('records in queryRelations: ' + records);
        for (SObject record: records) {
            for (String relationshipName : relationshipsToQuery) {
                recordIdByRelationshipName.put(relationshipName, (Id)DeveloperUtils.getFieldFromFieldName(record, relationshipName));
            }
        }

        return recordIdByRelationshipName;
    }
}