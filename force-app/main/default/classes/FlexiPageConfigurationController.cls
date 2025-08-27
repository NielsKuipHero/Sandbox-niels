public with sharing class FlexiPageConfigurationController {
    public static String archiveName = 'Flexipage_layouts';
    public static String pathInArchive = 'Layouts';
    private static final String CACHE_PARTITION = 'FlexiPageConfig';
    private static final Integer CACHE_TTL = 28800; // 8 hours in seconds (max allowed)
    private static final Integer MAX_CACHE_VALUE_SIZE = 102400; // 100KB in bytes

    @TestVisible
    private static Map<String, String> getFieldTypes(String objectName, List<String> fieldNames) {
        Map<String, String> fieldTypes = new Map<String, String>();
        for (String fieldName: fieldNames) {
            String fieldType = SchemaUtils.getFieldDisplayType(objectName, fieldName).name();
            fieldTypes.put(fieldName, fieldType);
        }

        return fieldTypes;
    }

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

    public class FieldWrapper {
        @AuraEnabled
        public String isVisible;
        @AuraEnabled
        public Boolean isRequired;
        @AuraEnabled
        public Boolean isReadOnly;
        @AuraEnabled
        public Boolean onOtherObject;
        @AuraEnabled
        public String relationshipFromBaseObject;
        @AuraEnabled
        public String objectName;
        @AuraEnabled
        public String objectRelativeFieldName;
        @AuraEnabled
        public VisibilityRule visibilityRule;
        @AuraEnabled
        public String fieldType;
        @AuraEnabled
        public String label;
        @AuraEnabled
        public Boolean isAddress = false;
        @AuraEnabled
        public String addressLabel;
        @AuraEnabled
        public Boolean usePicklistValues;
        @AuraEnabled
        public List<PicklistEntryWrapper> countryPicklistValues { get; set; }
        @AuraEnabled
        public List<PicklistEntryWrapper> provincePicklistValues { get; set; }

        public FieldWrapper copy(FieldWrapper fieldWrapper) {
            FieldWrapper copy = new FieldWrapper();
            copy.isVisible = fieldWrapper.isVisible;
            copy.isRequired = fieldWrapper.isRequired;
            copy.isReadOnly = fieldWrapper.isReadOnly;
            copy.onOtherObject = fieldWrapper.onOtherObject;
            copy.relationshipFromBaseObject = fieldWrapper.relationshipFromBaseObject;
            copy.objectName = fieldWrapper.objectName;
            copy.objectRelativeFieldName = fieldWrapper.objectRelativeFieldName;
            copy.fieldType = fieldWrapper.fieldType;
            copy.label = fieldWrapper.label;
            return copy;
        }
    }

    @TestVisible
    private static Map<String, FieldWrapper> getFieldWrappers(
        String baseObjectName, 
        Map<String, FieldConfiguration> fieldConfigurations, 
        Map<String, String> fieldTypes) {

        Map<String, FieldWrapper> fieldWrappers = new Map<String, FieldWrapper>();
        for (String fieldName: fieldTypes.keySet()) {
            String objectName = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectName, fieldName);
            System.assert(!String.isBlank(objectName), 'Object name is blank for field: ' + fieldName);
            FieldWrapper fieldWrapper = new FieldWrapper();
            Boolean onOtherObject = fieldName.contains('.');
            fieldWrapper.onOtherObject = onOtherObject;
            fieldWrapper.relationshipFromBaseObject = onOtherObject ? fieldName.substringBeforeLast('.') + '.Id' : null;
            fieldWrapper.objectName = objectName;   
            fieldWrapper.objectRelativeFieldName = getFieldName(fieldName);
            fieldWrapper.fieldType = fieldTypes.get(fieldName);
            fieldWrapper.isAddress = fieldTypes.get(fieldName) == 'ADDRESS';

            FieldConfiguration fieldConfiguration = fieldConfigurations.get(fieldName);
            if (fieldConfiguration != null) {
                fieldWrapper.isRequired = fieldConfiguration.isRequired;
                fieldWrapper.isReadOnly = fieldConfiguration.isReadOnly;
                if (fieldConfiguration.visibilityRule != null) {
                    fieldWrapper.visibilityRule = new VisibilityRule();
                    fieldWrapper.visibilityRule.tokens = fieldConfiguration.visibilityRule.tokens;
                }
            }
            fieldWrappers.put(fieldName, fieldWrapper);
        }

        return fieldWrappers;
    }

    private static String getFieldName(String fieldName) {
        if (fieldName.contains('.')) {
            List<String> pathComponents = fieldName.split('\\.');
            return pathComponents[pathComponents.size() - 1];
        }
        return fieldName;
    }

    public class Configuration {
        @AuraEnabled
        public String sobjectType;
        @AuraEnabled
        public Map<String, FieldWrapper> fieldWrappers;
        @AuraEnabled
        public List<SectionConfiguration> parsedConfig;
    }

    public class SectionConfiguration {
        @AuraEnabled
        public VisibilityRule visibilityRule;
        @AuraEnabled
        public Integer numCols;
        @AuraEnabled
        public List<ColumnConfiguration> columns;
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String id;

        public void parseVisibilityRules() {
            if (visibilityRule != null) {
                visibilityRule.setTokens();
            }

            for (ColumnConfiguration column : columns) {
                for (FieldConfiguration field : column.fields) {
                    if (field?.visibilityRule != null) {
                        field.visibilityRule.setTokens();
                    }
                }
            }
        }
    }

    public class ColumnConfiguration {
        @AuraEnabled
        public List<FieldConfiguration> fields;
        @AuraEnabled
        public List<String> fieldNames;
        @AuraEnabled
        public String side;
        @AuraEnabled
        public String id;
    }

    public class FieldConfiguration {
        @AuraEnabled
        public Boolean isReadOnly;
        @AuraEnabled
        public Boolean isRequired;
        @AuraEnabled
        public String id;
        @AuraEnabled
        public VisibilityRule visibilityRule;
    }

    public class VisibilityRule {
        @AuraEnabled
        public String booleanFilter;
        @AuraEnabled
        public List<Criterion> criteria;
        @AuraEnabled
        public List<FormulaParser.ParsingToken> tokens;

        public void setTokens() {
            if (String.isBlank(booleanFilter) && (criteria == null || criteria.isEmpty())) {
                return;
            }
            
            String formula;
            FormulaParser formulaParser;

            if (!String.isBlank(booleanFilter)) {
                formula = getParsedBooleanFilter();
                formulaParser = new FormulaParser(formula);
                tokens = formulaParser.getTokens();
            }
            else {
                formula = createExplicitFormula();
                formulaParser = new FormulaParser(formula);
                tokens = formulaParser.getTokens();
            }

            criteria = null;
            booleanFilter = null;
        }

        public String getParsedBooleanFilter() {
            if (String.isBlank(booleanFilter) || criteria == null || criteria.isEmpty()) {
                return '';
            }
            
            String parsedFilter = booleanFilter;
            for (Integer i = 0; i < criteria.size(); i++) {
                Criterion criterion = criteria[i];
                parsedFilter = parsedFilter.replace(String.valueOf(i + 1), criterion.asString());
            }

            return parsedFilter;
        }

        public String createExplicitFormula() {
            if (criteria == null || criteria.isEmpty()) {
                return '';
            }

            String formula = '';
            for (Integer i = 0; i < criteria.size(); i++) {
                Criterion criterion = criteria[i];
                formula += criterion.asString();
                if (i < criteria.size() - 1) {
                    formula += ' AND ';
                }
            }

            return formula;
        }
    }

    public class Criterion {
        @AuraEnabled
        public String leftValue;
        @AuraEnabled
        public String operator;
        @AuraEnabled
        public String rightValue;

        public Criterion(String leftValue, String operator, String rightValue) {
            this.leftValue = leftValue;
            this.operator = operator;
            this.rightValue = rightValue;
        }

        private String getLeftValue() {
            return leftValue.contains(' ') ? '"' + leftValue + '"' : leftValue;
        }

        private String getRightValue() {
            return (rightValue != null && rightValue.contains(' ')) ? '"' + rightValue + '"' : rightValue;
        }

        @TestVisible
        private String getOperator() {
            switch on operator {
                when 'EQUAL' {
                    return '==';
                }
                when 'NE' {
                    return '!=';
                }
                when 'LT' {
                    return '<';
                }
                when 'GT' {
                    return '>';
                }
                when 'LE' {
                    return '<=';
                }
                when 'GE' {
                    return '>=';
                }
                when else {
                    return operator;
                }
            }
        }

        public String asString() {
            return getLeftValue() + ' ' + getOperator() + ' ' + getRightValue();
        }
    }

    private static String getConfigurationJson(String layoutName) {
        String response = new ToolingApiServiceRest.ToolingFlexiPage(layoutName).getRecord();
        
        String parsedConfig = new DataWeaveScriptResource.FlexiPageParser()
            .execute(new Map<String, Object>{'payload' => response})
            .getValueAsString();

        return parsedConfig;
    }

    @TestVisible
    private static Configuration getConfigurationFromJson(String layoutJson) {
        Map<String, Object> results = (Map<String, Object>)JSON.deserializeUntyped(layoutJson);

        List<Object> rawFieldNames = (List<Object>)results.get('fields');
        List<String> fieldNames = new List<String>();
        for(Object field : rawFieldNames) {
            fieldNames.add((String)field);
        }
        rawFieldNames = null;

        String sectionsJson = JSON.serialize(results.get('sections'));
        List<SectionConfiguration> config = (List<SectionConfiguration>) JSON.deserialize(sectionsJson, List<SectionConfiguration>.class);
        
        for (SectionConfiguration section : config) {
            for (ColumnConfiguration column : section.columns) {
                column.fieldNames = new List<String>();
                for (FieldConfiguration field : column.fields) {
                    column.fieldNames.add(field.id);
                }
            }
        }

        String objectName = (String)results.get('sobjectType');
        Map<String, String> fieldTypes = getFieldTypes(objectName, fieldNames);
        Map<String, FieldConfiguration> fieldConfigurations = new Map<String, FieldConfiguration>();
        for (SectionConfiguration section : config) {
            for (ColumnConfiguration column : section.columns) {
                for (FieldConfiguration field : column.fields) {
                    fieldConfigurations.put(field.id, field);
                }
            }
        }
        Map<String, FieldWrapper> fieldWrappers = getFieldWrappers(objectName, fieldConfigurations, fieldTypes);

        Configuration configuration = new Configuration();
        configuration.sobjectType = objectName;
        configuration.fieldWrappers = fieldWrappers;
        configuration.parsedConfig = config;

        return configuration;
    }

    /* This method is used to get the configuration of a FlexiPage and pre-parse it for use in the LWC */
    public static Configuration getConfiguration(String layoutName) {
        if (String.isBlank(layoutName)) {
            return null;
        }

        String layoutJson = getConfigurationJson(layoutName);
        return getConfigurationFromJson(layoutJson);
    }

    @future(callout=true)
    public static void upsertFlexiPage(String layoutName) {
        FlexiPageConfigurationQueueable queueable = new FlexiPageConfigurationQueueable(layoutName);
        System.enqueueJob(queueable);
    }

    @AuraEnabled
    public static void upsertFlexiPageFromLWC(String objectName, String layoutName) {
        upsertFlexiPage(layoutName);
    }
    
    private static String generateCacheKey(String layoutName) {
        // Ensure key is max 50 chars: 
        // 'FP' (2) + truncated layoutName + language (5) = 50 chars max
        String userLanguage = UserInfo.getLanguage().replaceAll('[^a-zA-Z0-9]', '');
        String sanitizedLayout = layoutName.replaceAll('[^a-zA-Z0-9]', '');
        // Max layout name length = 43 chars (50 - 2 - 5)
        if (sanitizedLayout.length() > 43) {
            sanitizedLayout = sanitizedLayout.substring(0, 43);
        }
        return 'FP' + sanitizedLayout + userLanguage;
    }

    @AuraEnabled
    public static String loadLayout(String layoutName) {
        if (String.isBlank(layoutName)) {
            return null;
        }

        // Try to get language-specific configuration from org cache
        Cache.OrgPartition orgPart = Cache.Org.getPartition(CACHE_PARTITION);
        String cacheKey = generateCacheKey(layoutName);
        String cachedConfig = (String)orgPart.get(cacheKey);
        if (cachedConfig != null) {
            return cachedConfig;
        }

        // If not in cache, load and process including translations
        PageReference pageRef = PageReference.forResource('Flexipage_layouts', 'Layouts/' + layoutName + '.json');
        PageReference contentRef = new PageReference(pageRef.getUrl().split('\\?')[0]);
        
        Blob content = contentRef.getContent();
        Configuration configuration = (Configuration)JSON.deserialize(content.toString(), Configuration.class);
        
        // Process everything including translations
        setAddressFields(configuration);
        translateSectionLabels(configuration);
        parseVisibilityRules(configuration);
        setObjectNames(configuration);
        setContactNameFields(configuration);
        setFieldLabels(configuration);

        String serializedConfig = JSON.serialize(configuration);
        
        // Only cache if serialized config is under 100KB
        try {
            Blob serializedBlob = Blob.valueOf(serializedConfig);
            if (serializedBlob.size() <= MAX_CACHE_VALUE_SIZE) {
                orgPart.put(cacheKey, serializedConfig, CACHE_TTL);
            } else {
                System.debug(LoggingLevel.WARN, 'Configuration too large to cache: ' + serializedBlob.size() + ' bytes (max ' + MAX_CACHE_VALUE_SIZE + ' bytes)');
            }
        } catch(Exception e) {
            // Log cache error but don't fail the operation
            System.debug(LoggingLevel.WARN, 'Failed to cache FlexiPage configuration: ' + e.getMessage());
        }

        return serializedConfig;
    }

    private static void setFieldLabels(Configuration configuration) {
        for (SectionConfiguration section : configuration.parsedConfig) {
            for (ColumnConfiguration column : section.columns) {
                for (FieldConfiguration field : column.fields) {
                    FieldWrapper fieldWrapper = configuration.fieldWrappers.get(field.id);
                    fieldWrapper.label = SchemaUtils.getFieldLabel(fieldWrapper.objectName, fieldWrapper.objectRelativeFieldName);
                }
            }
        }
    }

    private static void setObjectNames(Configuration configuration) {
        for (SectionConfiguration section : configuration.parsedConfig) {
            for (ColumnConfiguration column : section.columns) {
                for (FieldConfiguration field : column.fields) {
                    FieldWrapper fieldWrapper = configuration.fieldWrappers.get(field.id);
                    fieldWrapper.objectName = SchemaUtils.getNameOfObjectFieldDirectlyOn(configuration.sobjectType, field.id);
                }
            }
        }
    }

    @TestVisible
    private static void setContactNameFields(Configuration configuration) {
        for (SectionConfiguration section : configuration.parsedConfig) {
            for (ColumnConfiguration column : section.columns) {
                // Create maps to store fields by their insertion index
                Map<Integer, List<FieldConfiguration>> fieldsToAddByIndex = new Map<Integer, List<FieldConfiguration>>();
                Map<Integer, List<String>> fieldNamesToAddByIndex = new Map<Integer, List<String>>();
                
                // Find Contact Name fields and prepare replacements
                for (Integer i = 0; i < column.fields.size(); i++) {
                    FieldConfiguration field = column.fields[i];
                    FieldWrapper fieldWrapper = configuration.fieldWrappers.get(field.id);
                    if (fieldWrapper.objectName == 'Contact' && fieldWrapper.objectRelativeFieldName == 'Name') {
                        // Create FirstName field
                        FieldConfiguration firstNameField = new FieldConfiguration();
                        firstNameField.id = field.id.replace('.Name', '.FirstName');
                        firstNameField.isRequired = field.isRequired;
                        firstNameField.isReadOnly = field.isReadOnly;
                        firstNameField.visibilityRule = field.visibilityRule;
                        
                        // Create LastName field
                        FieldConfiguration lastNameField = new FieldConfiguration();
                        lastNameField.id = field.id.replace('.Name', '.LastName');
                        lastNameField.isRequired = field.isRequired;
                        lastNameField.isReadOnly = field.isReadOnly;
                        lastNameField.visibilityRule = field.visibilityRule;
                        
                        // Create field wrappers for FirstName and LastName
                        FieldWrapper firstNameWrapper = fieldWrapper.copy(fieldWrapper);
                        firstNameWrapper.objectRelativeFieldName = 'FirstName';
                        firstNameWrapper.label = 'First name';
                        configuration.fieldWrappers.put(firstNameField.id, firstNameWrapper);
                        
                        FieldWrapper lastNameWrapper = fieldWrapper.copy(fieldWrapper);
                        lastNameWrapper.objectRelativeFieldName = 'LastName';
                        lastNameWrapper.label = 'Last name';
                        configuration.fieldWrappers.put(lastNameField.id, lastNameWrapper);
                        
                        // Store new fields by their insertion index
                        fieldsToAddByIndex.put(i, new List<FieldConfiguration>{firstNameField, lastNameField});
                        fieldNamesToAddByIndex.put(i, new List<String>{firstNameField.id, lastNameField.id});
                        
                        // Remove original field wrapper
                        configuration.fieldWrappers.remove(field.id);
                    }
                }
                
                // Remove fields and insert new ones at the same indices
                // Process in reverse order to maintain correct indices
                List<Integer> indicesToProcess = new List<Integer>(fieldsToAddByIndex.keySet());
                indicesToProcess.sort();
                for (Integer i = indicesToProcess.size() - 1; i >= 0; i--) {
                    Integer index = indicesToProcess[i];
                    column.fields.remove(index);
                    column.fieldNames.remove(index);
                    
                    // Insert new fields at the same index, in reverse order so they end up in correct order
                    List<FieldConfiguration> fieldsToAdd = fieldsToAddByIndex.get(index);
                    List<String> fieldNamesToAdd = fieldNamesToAddByIndex.get(index);
                    
                    // Add fields in reverse order so they end up in the correct order
                    for (Integer j = fieldsToAdd.size() - 1; j >= 0; j--) {
                        column.fields.add(index, fieldsToAdd[j]);
                        column.fieldNames.add(index, fieldNamesToAdd[j]);
                    }
                }
            }
        }
    }

    @TestVisible
    private static void parseVisibilityRules(Configuration configuration) {
        for (SectionConfiguration section : configuration.parsedConfig) {
            section.parseVisibilityRules();
        }
    }

    @TestVisible
    private static void setAddressFields(Configuration configuration) {
        for (SectionConfiguration section : configuration.parsedConfig) {
            for (ColumnConfiguration column : section.columns) {
                for (String fieldPath : column.fieldNames) {
                    FieldWrapper fieldWrapper = configuration.fieldWrappers.get(fieldPath);
                    if (fieldWrapper != null && fieldWrapper.isAddress) {
                        fieldWrapper.addressLabel = SchemaUtils.getFieldLabel(fieldWrapper.objectName, fieldWrapper.objectRelativeFieldName);
                        fieldWrapper.countryPicklistValues = getCountryPicklistEntries(fieldWrapper.objectName, fieldWrapper.objectRelativeFieldName);
                        fieldWrapper.provincePicklistValues = getProvincePicklistEntries(fieldWrapper.objectName, fieldWrapper.objectRelativeFieldName);
                        if (fieldWrapper.countryPicklistValues == null || fieldWrapper.provincePicklistValues == null) {
                            fieldWrapper.usePicklistValues = false;
                        }
                        else {
                            fieldWrapper.usePicklistValues = true;
                        }
                    }
                }
            }
        }
    }

    @TestVisible
    private static void translateSectionLabels(Configuration configuration) {
        for (SectionConfiguration section : configuration.parsedConfig) {
            if (section.label.startsWith('{!$Label.')) {
                String labelName = section.label.substring(9, section.label.length() - 1);
                section.label = System.Label.get('', labelName);
            }
        }
    }

    @TestVisible
    private static List<PicklistEntryWrapper> getCountryPicklistEntries(String objectName, String fieldName) {
        String countryFieldName = (fieldName.endsWith('__c') ? 
            fieldName.replace('__c', '__') + 'CountryCode' + '__s' : 
            fieldName.replace('Address', '') + 'CountryCode');
        Schema.SObjectField fieldResult = SchemaUtils.getSObjectField(objectName, countryFieldName);
        
        if (fieldResult == null) {
            return null;
        }

        List<Schema.PicklistEntry> picklistEntries = SchemaUtils.getPicklistEntries(fieldResult);
        List<PicklistEntryWrapper> picklistEntryWrappers = new List<PicklistEntryWrapper>();
        for (Schema.PicklistEntry picklistEntry : picklistEntries) {
            picklistEntryWrappers.add(new PicklistEntryWrapper(picklistEntry.getLabel(), picklistEntry.getValue()));
        }
        return picklistEntryWrappers;
    }

    @TestVisible
    private static List<PicklistEntryWrapper> getProvincePicklistEntries(String objectName, String fieldName) {
        String provinceFieldName = (fieldName.endsWith('__c') ? 
            fieldName.replace('__c', '__') + 'StateCode' + '__s' : 
            fieldName.replace('Address', '') + 'StateCode');
        Schema.SObjectField fieldResult = SchemaUtils.getSObjectField(objectName, provinceFieldName);
        
        if (fieldResult == null) {
            return null;
        }

        List<Schema.PicklistEntry> picklistEntries = SchemaUtils.getPicklistEntries(fieldResult);
        List<PicklistEntryWrapper> picklistEntryWrappers = new List<PicklistEntryWrapper>();
        for (Schema.PicklistEntry picklistEntry : picklistEntries) {
            picklistEntryWrappers.add(new PicklistEntryWrapper(picklistEntry.getLabel(), picklistEntry.getValue()));
        }
        return picklistEntryWrappers;
    }
}