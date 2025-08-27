/**
 * This class contains unit tests for validating the behavior of the FlexipageConfigurationController.
 *
 * Unit tests are essential for verifying the functionality of Apex classes and ensuring that code changes
 * do not introduce regressions. These tests are executed whenever Apex code is deployed to a production org
 * to confirm correctness and ensure code coverage.
 *
 * The @isTest class annotation indicates this class only contains test methods. Classes defined with the
 * @isTest annotation do not count against the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */


@isTest
private class FlexipageConfigurationControllerTest {
    static FlexiPageConfigurationController.Configuration getConfiguration(){
        List<FlexiPageConfigurationController.FieldConfiguration> fieldConfigurations = new List<FlexiPageConfigurationController.FieldConfiguration>();
        fieldConfigurations.add(new FlexiPageConfigurationController.FieldConfiguration());
        fieldConfigurations.get(0).id = 'Status__c';
        fieldConfigurations.get(0).isRequired = true;
        fieldConfigurations.get(0).isReadOnly = false;
        
        fieldConfigurations.add(new FlexiPageConfigurationController.FieldConfiguration());
        fieldConfigurations.get(1).id = 'Dossier_item_definition__r.Unique_name__c';
        fieldConfigurations.get(1).isRequired = true;
        fieldConfigurations.get(1).isReadOnly = false;

        fieldConfigurations.add(new FlexiPageConfigurationController.FieldConfiguration());
        fieldConfigurations.get(2).id = 'Dossier__r.Candidate__r.Adres__c';
        fieldConfigurations.get(2).isRequired = true;
        fieldConfigurations.get(2).isReadOnly = false;
        
        List<FlexiPageConfigurationController.ColumnConfiguration> columnConfigurations = new List<FlexiPageConfigurationController.ColumnConfiguration>();
        columnConfigurations.add(new FlexiPageConfigurationController.ColumnConfiguration());
        columnConfigurations.get(0).id = 'column';
        columnConfigurations.get(0).fields = fieldConfigurations;
        columnConfigurations.get(0).fieldNames = new List<String>{'Dossier__r.Candidate__r.Adres__c', 'Dossier_item_definition__r.Unique_name__c', 'Status__c'};
            
        FlexiPageConfigurationController.VisibilityRule visibilityRule = new FlexiPageConfigurationController.VisibilityRule();
        visibilityRule.booleanFilter = null;
        visibilityRule.criteria = new List<FlexiPageConfigurationController.Criterion>{
            new FlexiPageConfigurationController.Criterion(
                '{!Record.Dossier__r.Type__c}',
                'EQUAL',
                'Vendor'
            )
        };

        List<FlexiPageConfigurationController.SectionConfiguration> sectionConfigurations = new List<FlexiPageConfigurationController.SectionConfiguration>();
        sectionConfigurations.add(new FlexiPageConfigurationController.SectionConfiguration());
        sectionConfigurations.get(0).id = 'section';
        sectionConfigurations.get(0).label = '{!$Label.Save}';
        sectionConfigurations.get(0).visibilityRule = visibilityRule;
        sectionConfigurations.get(0).columns = columnConfigurations;
        
        FlexiPageConfigurationController.Configuration configuration = new FlexiPageConfigurationController.Configuration();
        configuration.parsedConfig = sectionConfigurations;
        configuration.sobjectType = 'Dossier_item__c';

        configuration.fieldWrappers = new Map<String, FlexiPageConfigurationController.FieldWrapper>();
        configuration.fieldWrappers.put('Dossier__r.Candidate__r.Adres__c', new FlexiPageConfigurationController.FieldWrapper());
        configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').isAddress = true;
        configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').onOtherObject = true;
        configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').objectName = 'cxsrec__cxsCandidate__c';
        configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').objectRelativeFieldName = 'Adres__c';

        configuration.fieldWrappers.put('Dossier_item_definition__r.Unique_name__c', new FlexiPageConfigurationController.FieldWrapper());
        configuration.fieldWrappers.get('Dossier_item_definition__r.Unique_name__c').isAddress = false;
        configuration.fieldWrappers.get('Dossier_item_definition__r.Unique_name__c').onOtherObject = true;
        configuration.fieldWrappers.get('Dossier_item_definition__r.Unique_name__c').objectName = 'Dossier_item_definition__c';
        configuration.fieldWrappers.get('Dossier_item_definition__r.Unique_name__c').objectRelativeFieldName = 'Unique_name__c';

        configuration.fieldWrappers.put('Status__c', new FlexiPageConfigurationController.FieldWrapper());
        configuration.fieldWrappers.get('Status__c').isAddress = false;
        configuration.fieldWrappers.get('Status__c').onOtherObject = false;
        configuration.fieldWrappers.get('Status__c').objectName = 'Dossier_item__c';
        configuration.fieldWrappers.get('Status__c').objectRelativeFieldName = 'Status__c';

        return configuration;
    }

    @isTest
    static void testVisibilityRuleSetTokensNoFilter() {
        FlexiPageConfigurationController.VisibilityRule visibilityRule = new FlexiPageConfigurationController.VisibilityRule();
        
        visibilityRule.booleanFilter = null;
        visibilityRule.criteria = new List<FlexiPageConfigurationController.Criterion>{
            new FlexiPageConfigurationController.Criterion(
                '{!Record.Dossier__r.Type__c}',
                'EQUAL',
                'Vendor'
            ),
            new FlexiPageConfigurationController.Criterion(
                '{!Record.Dossier__r.Type__c}',
                'EQUAL',
                'Customer'
            )
        };
        
        visibilityRule.setTokens();
        
        System.assertNotEquals(null, visibilityRule.tokens);
        System.assertEquals(3, visibilityRule.tokens.size());
        
        FormulaParser.ParsingToken token1 = visibilityRule.tokens[0];
        System.assertEquals('LOGIC', String.valueOf(token1.type));
        System.assertEquals('EQUAL', String.valueOf(token1.eq.operator));
        System.assertEquals('RECORD', String.valueOf(token1.eq.lhs.sideType));
        System.assertEquals('dossier__r.type__c', String.valueOf(token1.eq.lhs.fieldName).toLowerCase());
        System.assertEquals('record', String.valueOf(token1.eq.lhs.equationKey));
        System.assertEquals('VALUE', String.valueOf(token1.eq.rhs.sideType));
        System.assertEquals('Vendor', String.valueOf(token1.eq.rhs.value));
        
        FormulaParser.ParsingToken token2 = visibilityRule.tokens[1];
        System.assertEquals('LOGIC', String.valueOf(token2.type));
        System.assertEquals('EQUAL', String.valueOf(token2.eq.operator));
        System.assertEquals('RECORD', String.valueOf(token2.eq.lhs.sideType));
        System.assertEquals('dossier__r.type__c', String.valueOf(token2.eq.lhs.fieldName).toLowerCase());
        System.assertEquals('record', String.valueOf(token2.eq.lhs.equationKey));
        System.assertEquals('VALUE', String.valueOf(token2.eq.rhs.sideType));
        System.assertEquals('Customer', String.valueOf(token2.eq.rhs.value));
        
        FormulaParser.ParsingToken token3 = visibilityRule.tokens[2];
        System.assertEquals('OPERATOR', String.valueOf(token3.type));
        System.assertEquals('AND', String.valueOf(token3.value));
    }

    @isTest
    static void testVisibilityRuleSetTokensWithFilter() {
        FlexiPageConfigurationController.VisibilityRule visibilityRule = new FlexiPageConfigurationController.VisibilityRule();
        
        visibilityRule.booleanFilter = '(1 AND 2) OR 3';
        visibilityRule.criteria = new List<FlexiPageConfigurationController.Criterion>{
            new FlexiPageConfigurationController.Criterion(
                '{!Record.Type__c}',
                'EQUAL',
                'One'
            ),
            new FlexiPageConfigurationController.Criterion(
                '{!Record.Dossier__r.Type__c}',
                'EQUAL',
                'Customer'
            ),
            new FlexiPageConfigurationController.Criterion(
                '{!Record.Thing__c}',
                'EQUAL',
                'Three'
            )
        };
        
        visibilityRule.setTokens();
        
        System.assertNotEquals(null, visibilityRule.tokens);
        System.assertEquals(5, visibilityRule.tokens.size());
        
        FormulaParser.ParsingToken token1 = visibilityRule.tokens[0];
        System.assertEquals('LOGIC', String.valueOf(token1.type));
        System.assertEquals('EQUAL', String.valueOf(token1.eq.operator));
        System.assertEquals('RECORD', String.valueOf(token1.eq.lhs.sideType));
        System.assertEquals('type__c', String.valueOf(token1.eq.lhs.fieldName).toLowerCase());
        System.assertEquals('record', String.valueOf(token1.eq.lhs.equationKey));
        System.assertEquals('VALUE', String.valueOf(token1.eq.rhs.sideType));
        System.assertEquals('One', String.valueOf(token1.eq.rhs.value));
        
        FormulaParser.ParsingToken token2 = visibilityRule.tokens[1];
        System.assertEquals('LOGIC', String.valueOf(token2.type));
        System.assertEquals('EQUAL', String.valueOf(token2.eq.operator));
        System.assertEquals('RECORD', String.valueOf(token2.eq.lhs.sideType));
        System.assertEquals('dossier__r.type__c', String.valueOf(token2.eq.lhs.fieldName).toLowerCase());
        System.assertEquals('record', String.valueOf(token2.eq.lhs.equationKey));
        System.assertEquals('VALUE', String.valueOf(token2.eq.rhs.sideType));
        System.assertEquals('Customer', String.valueOf(token2.eq.rhs.value));
        
        FormulaParser.ParsingToken token3 = visibilityRule.tokens[2];
        System.assertEquals('OPERATOR', String.valueOf(token3.type));
        System.assertEquals('AND', String.valueOf(token3.value));
        
        FormulaParser.ParsingToken token4 = visibilityRule.tokens[3];
        System.assertEquals('LOGIC', String.valueOf(token4.type));
        System.assertEquals('EQUAL', String.valueOf(token4.eq.operator));
        System.assertEquals('RECORD', String.valueOf(token4.eq.lhs.sideType));
        System.assertEquals('thing__c', String.valueOf(token4.eq.lhs.fieldName).toLowerCase());
        System.assertEquals('record', String.valueOf(token4.eq.lhs.equationKey));
        System.assertEquals('VALUE', String.valueOf(token4.eq.rhs.sideType));
        System.assertEquals('Three', String.valueOf(token4.eq.rhs.value));
        
        FormulaParser.ParsingToken token5 = visibilityRule.tokens[4];
        System.assertEquals('OPERATOR', String.valueOf(token5.type));
        System.assertEquals('OR', String.valueOf(token5.value));
    }

    @isTest
    static void testParseSectionConfigurationFromJson() {
        // JSON structure representing a flexipage configuration
        String jsonString = '{'
            + '"visibilityRule": {'
                + '"tokens": ['
                    + '{'
                        + '"value": "{!Record.Dossier_item_definition__r.Unique_name__c}==BIG-registratienummer",'
                        + '"type": "LOGIC",'
                        + '"eq": {'
                            + '"type": "LOGIC",'
                            + '"rhs": {'
                                + '"value": "BIG-registratienummer",'
                                + '"sideType": "VALUE",'
                                + '"fieldName": null,'
                                + '"equationKey": null'
                            + '},'
                            + '"operator": "EQUAL",'
                            + '"lhs": {'
                                + '"value": null,'
                                + '"sideType": "RECORD",'
                                + '"fieldName": "Dossier_item_definition__r.Unique_name__c",'
                                + '"equationKey": "Record"'
                            + '}'
                        + '}'
                    + '}'
                + '],'
                + '"criteria": null,'
                + '"booleanFilter": null'
            + '},'
            + '"numCols": 1,'
            + '"label": "BIG-registratienummer",'
            + '"id": "Facet-577effd9-e491-4d42-8b73-7295987d9616",'
            + '"columns": ['
                + '{'
                    + '"side": "left",'
                    + '"id": "Facet-11903ba6-519f-40c5-8812-6a31bc5ebaf9",'
                    + '"fields": ['
                        + '{'
                            + '"visibilityRule": null,'
                            + '"isRequired": true,'
                            + '"isReadOnly": false,'
                            + '"id": "BIG_registration_number__c"'
                        + '}'
                    + '],'
                    + '"fieldNames": ['
                        + '"BIG_registration_number__c"'
                    + ']'
                + '}'
            + ']'
        + '}';
        // Deserialize JSON string to SectionConfiguration object
        FlexiPageConfigurationController.SectionConfiguration section = 
            (FlexiPageConfigurationController.SectionConfiguration)JSON.deserialize(jsonString, FlexiPageConfigurationController.SectionConfiguration.class);
    

        System.assertNotEquals(null, section);
        System.assertEquals('BIG-registratienummer', section.label);
        System.assertEquals(1, section.numCols);
        
        System.assertNotEquals(null, section.visibilityRule);
        System.assertNotEquals(null, section.visibilityRule.tokens);
        System.assertEquals(1, section.visibilityRule.tokens.size());
        
        System.assertNotEquals(null, section.columns);
        FlexiPageConfigurationController.ColumnConfiguration column = section.columns[0];
        System.assertNotEquals(null, column);
        System.assertEquals('left', column.side);
        
        System.assertNotEquals(null, column.fields);
        FlexiPageConfigurationController.FieldConfiguration field = column.fields[0];
        System.assertNotEquals(null, field);
        System.assertEquals(true, field.isRequired);
        System.assertEquals(false, field.isReadOnly);
        System.assertEquals('BIG_registration_number__c', field.id);
    }
    
    @isTest
    static void testGetFieldTypes() {
        // Setup test data
        String objectName = 'Dossier_item__c';
        List<String> fieldNames = new List<String>{'Expiration_date__c', 'Status__c', 'Dossier_item_definition__r.Unique_name__c'};
        

        Test.startTest();
        // Call the method under test
        Map<String, String> fieldTypes = FlexiPageConfigurationController.getFieldTypes(objectName, fieldNames);

        Test.stopTest();

        // Validate field types
        System.assertNotEquals(null, fieldTypes);
        System.assertEquals(3, fieldTypes.size());
        System.assertEquals('DATE', fieldTypes.get('Expiration_date__c'), 'Expiration_date__c should be a date field');
        System.assertEquals('PICKLIST', fieldTypes.get('Status__c'), 'Status__c should be a picklist field');
        System.assertEquals('PICKLIST', fieldTypes.get('Dossier_item_definition__r.Unique_name__c'), 'Dossier_item_definition__r.Unique_name__c should be a picklist field');
    }

    @isTest
    static void testGetFieldWrappers() {
        String objectName = 'Dossier_item__c';
        Map<String, FlexiPageConfigurationController.FieldConfiguration> fieldConfigurations = new Map<String, FlexiPageConfigurationController.FieldConfiguration>();
        fieldConfigurations.put('Expiration_date__c', new FlexiPageConfigurationController.FieldConfiguration());
        fieldConfigurations.get('Expiration_date__c').isRequired = true;
        fieldConfigurations.get('Expiration_date__c').isReadOnly = false;
        fieldConfigurations.get('Expiration_date__c').id = 'Expiration_date__c';

        fieldConfigurations.put('Status__c', new FlexiPageConfigurationController.FieldConfiguration());
        fieldConfigurations.get('Status__c').isRequired = true;
        fieldConfigurations.get('Status__c').isReadOnly = false;
        fieldConfigurations.get('Status__c').id = 'Status__c';

        fieldConfigurations.put('Dossier_item_definition__r.Unique_name__c', new FlexiPageConfigurationController.FieldConfiguration());
        fieldConfigurations.get('Dossier_item_definition__r.Unique_name__c').isRequired = true;
        fieldConfigurations.get('Dossier_item_definition__r.Unique_name__c').isReadOnly = false;
        fieldConfigurations.get('Dossier_item_definition__r.Unique_name__c').id = 'Dossier_item_definition__r.Unique_name__c';

        Map<String, String> fieldTypes = new Map<String, String>();
        fieldTypes.put('Expiration_date__c', 'DATE');
        fieldTypes.put('Status__c', 'PICKLIST');
        fieldTypes.put('Dossier_item_definition__r.Unique_name__c', 'PICKLIST');
        
        Test.startTest();
        Map<String, FlexiPageConfigurationController.FieldWrapper> fieldWrappers = FlexiPageConfigurationController.getFieldWrappers(objectName, fieldConfigurations, fieldTypes);
        Test.stopTest();

        System.debug('fieldWrappers: ' + fieldWrappers);

        // Validate field wrappers
        System.assertNotEquals(null, fieldWrappers);
        System.assertEquals(3, fieldWrappers.size());

        FlexiPageConfigurationController.FieldWrapper expirationDateWrapper = fieldWrappers.get('Expiration_date__c');
        System.assertNotEquals(null, expirationDateWrapper);
        System.assertEquals(false, expirationDateWrapper.onOtherObject);
        System.assertEquals('Dossier_item__c', expirationDateWrapper.objectName);
        System.assertEquals('Expiration_date__c', expirationDateWrapper.objectRelativeFieldName);

        FlexiPageConfigurationController.FieldWrapper statusWrapper = fieldWrappers.get('Status__c');
        System.assertNotEquals(null, statusWrapper);
        System.assertEquals(false, statusWrapper.onOtherObject);
        System.assertEquals('Dossier_item__c', statusWrapper.objectName);
        System.assertEquals('Status__c', statusWrapper.objectRelativeFieldName);

        FlexiPageConfigurationController.FieldWrapper dossierItemDefinitionWrapper = fieldWrappers.get('Dossier_item_definition__r.Unique_name__c');
        System.assertNotEquals(null, dossierItemDefinitionWrapper);
        System.assertEquals(true, dossierItemDefinitionWrapper.onOtherObject);
        System.assertEquals('Dossier_item_definition__r.Id', dossierItemDefinitionWrapper.relationshipFromBaseObject);
        System.assertEquals('Dossier_item_definition__c', dossierItemDefinitionWrapper.objectName);
        System.assertEquals('Unique_name__c', dossierItemDefinitionWrapper.objectRelativeFieldName);
    }

    @isTest
    static void testSetAddressFields() {
        FlexiPageConfigurationController.Configuration configuration = getConfiguration();

        Test.startTest();
        FlexiPageConfigurationController.setAddressFields(configuration);
        Test.stopTest();

        System.assert(configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').isAddress);
        System.assert(configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').usePicklistValues);
        System.assert(configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').countryPicklistValues != null);
        System.assert(configuration.fieldWrappers.get('Dossier__r.Candidate__r.Adres__c').provincePicklistValues != null);
    }

    @isTest
    static void testTranslateSectionLabels() {
        FlexiPageConfigurationController.Configuration configuration = getConfiguration();

        Test.startTest();
        FlexiPageConfigurationController.translateSectionLabels(configuration);
        Test.stopTest();

        System.assertNotEquals('{!$Label.Save}', configuration.parsedConfig[0].label);
    }   

    @isTest
    static void testParseVisibilityRules() {
        FlexiPageConfigurationController.Configuration configuration = getConfiguration();

        Test.startTest();
        FlexiPageConfigurationController.parseVisibilityRules(configuration);
        Test.stopTest();

        System.assertNotEquals(null, configuration.parsedConfig[0].visibilityRule);
        System.assertNotEquals(null, configuration.parsedConfig[0].visibilityRule.tokens);
        System.debug('configuration.parsedConfig[0].visibilityRule.tokens: ' + configuration.parsedConfig[0].visibilityRule.tokens);
        System.assertEquals(1, configuration.parsedConfig[0].visibilityRule.tokens.size());
    }

    @isTest
    static void testGetOperator() {
        FlexiPageConfigurationController.Criterion criterion = new FlexiPageConfigurationController.Criterion('Dossier__r.Candidate__r.Adres__c', 'EQUAL', 'BIG-registratienummer');
        String operator = criterion.getOperator();
        System.assertEquals('==', operator);

        criterion = new FlexiPageConfigurationController.Criterion('Dossier__r.Candidate__r.Adres__c', 'NE', 'BIG-registratienummer');
        operator = criterion.getOperator();
        System.assertEquals('!=', operator);

        criterion = new FlexiPageConfigurationController.Criterion('Dossier__r.Candidate__r.Adres__c', 'LT', 'BIG-registratienummer');
        operator = criterion.getOperator();
        System.assertEquals('<', operator);

        criterion = new FlexiPageConfigurationController.Criterion('Dossier__r.Candidate__r.Adres__c', 'GT', 'BIG-registratienummer');
        operator = criterion.getOperator();
        System.assertEquals('>', operator);

        criterion = new FlexiPageConfigurationController.Criterion('Dossier__r.Candidate__r.Adres__c', 'LE', 'BIG-registratienummer');
        operator = criterion.getOperator();
        System.assertEquals('<=', operator);

        criterion = new FlexiPageConfigurationController.Criterion('Dossier__r.Candidate__r.Adres__c', 'GE', 'BIG-registratienummer');
        operator = criterion.getOperator();
        System.assertEquals('>=', operator);
    }

    @isTest
    static void testGetConfiguration() {
        String response = '{'
            + '"sections": ['
            + '{'
            + '"id": "Facet-658b7801-af90-485e-86e3-eb6aae40b211",'
            + '"label": "Section",'
            + '"columns": ['
            + '{'
            + '"id": "Facet-5ef3f7e0-16a9-4bc0-b3f9-930254c121f0",'
            + '"sectionId": "Facet-658b7801-af90-485e-86e3-eb6aae40b211",'
            + '"side": "left",'
            + '"fields": ['
            + '{'
            + '"id": "Reason_rejected__c",'
            + '"columnId": "Facet-5ef3f7e0-16a9-4bc0-b3f9-930254c121f0",'
            + '"isRequired": true,'
            + '"isReadOnly": false,'
            + '"visibilityRule": null'
            + '},'
            + '{'
            + '"id": "Reason_rejected_other__c",'
            + '"columnId": "Facet-5ef3f7e0-16a9-4bc0-b3f9-930254c121f0",'
            + '"isRequired": true,'
            + '"isReadOnly": false,'
            + '"visibilityRule": {'
            + '"criteria": ['
            + '{'
            + '"rightValue": "Other",'
            + '"operator": "EQUAL",'
            + '"leftValue": "{!Record.Reason_rejected__c}"'
            + '}'
            + '],'
            + '"booleanFilter": null'
            + '}'
            + '},'
            + '{'
            + '"id": "Reason_rejected_clarification__c",'
            + '"columnId": "Facet-5ef3f7e0-16a9-4bc0-b3f9-930254c121f0",'
            + '"isRequired": true,'
            + '"isReadOnly": false,'
            + '"visibilityRule": null'
            + '}'
            + ']'
            + '}'
            + '],'
            + '"numCols": 1,'
            + '"visibilityRule": null'
            + '}'
            + '],'
            + '"fieldsForVisibility": ['
            + '"Reason_rejected__c"'
            + '],'
            + '"regularFields": ['
            + '"Reason_rejected__c",'
            + '"Reason_rejected_other__c",'
            + '"Reason_rejected_clarification__c"'
            + '],'
            + '"fields": ['
            + '"Reason_rejected__c",'
            + '"Reason_rejected_other__c",'
            + '"Reason_rejected_clarification__c"'
            + '],'
            + '"sobjectType": "Dossier_item__c"'
            + '}';
          

        FlexiPageConfigurationController.Configuration configuration = FlexiPageConfigurationController.getConfigurationFromJson(response);
        System.debug('configuration: ' + configuration);

        System.assertNotEquals(null, configuration);
        System.assertEquals('Dossier_item__c', configuration.sobjectType);
        System.assertEquals(1, configuration.parsedConfig.size());
        System.assertEquals(1, configuration.parsedConfig[0].columns.size(), 'Expected 1 column');
        System.assertEquals(3, configuration.parsedConfig[0].columns[0].fields.size(), 'Expected 3 fields');

        System.assertEquals('Reason_rejected__c', configuration.parsedConfig[0].columns[0].fields[0].id);
        System.assertEquals('Reason_rejected_other__c', configuration.parsedConfig[0].columns[0].fields[1].id);
        System.assertEquals('Reason_rejected_clarification__c', configuration.fieldWrappers.get('Reason_rejected_clarification__c').objectRelativeFieldName);
        System.assertEquals('Dossier_item__c', configuration.fieldWrappers.get('Reason_rejected_clarification__c').objectName);
        System.assertEquals(false, configuration.fieldWrappers.get('Reason_rejected_clarification__c').onOtherObject);
        System.assertEquals(false, configuration.fieldWrappers.get('Reason_rejected_clarification__c').isAddress);
        System.assertEquals('TEXTAREA', configuration.fieldWrappers.get('Reason_rejected_clarification__c').fieldType);

        System.assertEquals('Reason_rejected_other__c', configuration.fieldWrappers.get('Reason_rejected_other__c').objectRelativeFieldName);
        System.assertEquals('Dossier_item__c', configuration.fieldWrappers.get('Reason_rejected_other__c').objectName);
        System.assertEquals(false, configuration.fieldWrappers.get('Reason_rejected_other__c').onOtherObject);
        System.assertEquals(false, configuration.fieldWrappers.get('Reason_rejected_other__c').isAddress);
        System.assertEquals('STRING', configuration.fieldWrappers.get('Reason_rejected_other__c').fieldType);    
    }
}