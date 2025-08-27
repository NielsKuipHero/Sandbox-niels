/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class FlexiPageControllerTest {

    @isTest
    static void testCreateRecord() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        Map<String, Object> recordFieldValuesMap = (Map<String, Object>)JSON.deserializeUntyped(JSON.serialize(candidate));

        Test.startTest();
        FlexiPageController.CreateResultWrapper result = FlexiPageController.createRecord('cxsrec__cxsCandidate__c', recordFieldValuesMap);
        Test.stopTest();

        System.assert(result.success, 'Record should be created');
        System.assert(result.recordId != null, 'Record ID should not be null');
    }

    @isTest
    static void testUpdateFieldValues() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        insert candidate;

        candidate.cxsrec__mobilePhone__c = '0612345678';
        Map<String, Object> recordFieldValuesMap = (Map<String, Object>)JSON.deserializeUntyped(JSON.serialize(candidate));
        Map<Id, Map<String, Object>> recordFieldValuesMapById = new Map<Id, Map<String, Object>>{
            candidate.Id => recordFieldValuesMap
        };

        Test.startTest();
        FlexiPageController.UpdateResultWrapper result = FlexiPageController.updateFieldValues(recordFieldValuesMapById);
        Test.stopTest();

        System.assert(result.success, 'Record should be updated');
        System.assert(result.recordIds.contains(candidate.Id), 'Record ID should be in the result');
        System.assertEquals([SELECT cxsrec__mobilePhone__c FROM cxsrec__cxsCandidate__c WHERE Id = :candidate.Id].cxsrec__mobilePhone__c, '0612345678', 'Mobile phone should be updated');
    }

    @isTest
    static void testCreateMutationRequest() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        insert candidate;

        Map<String, Object> recordFieldValuesMap = (Map<String, Object>)JSON.deserializeUntyped(JSON.serialize(candidate));
        String valuesJson = JSON.serialize(recordFieldValuesMap);

        Test.startTest();
        FlexiPageController.MutationRequestResult result = FlexiPageController.createMutationRequest('cxsrec__cxsCandidate__c', 'cxsrec__cxsCandidate', candidate.Id, valuesJson);
        Test.stopTest();

        System.assert(result.success, 'Mutation request should be created');
        System.assert(result.recordId != null, 'Mutation request ID should not be null');
        Mutation_request__c mutationRequest = [SELECT Id, Record_id__c, Layout_name__c, Object_name__c, Proposed_data__c FROM Mutation_request__c WHERE Id = :result.recordId];
        System.assertEquals(mutationRequest.Record_id__c, candidate.Id, 'Mutation request ID should be the same as the record ID');
        System.assertEquals(mutationRequest.Layout_name__c, 'cxsrec__cxsCandidate', 'Layout name should be cxsrec__cxsCandidate');
        System.assertEquals(mutationRequest.Object_name__c, 'cxsrec__cxsCandidate__c', 'Object name should be cxsrec__cxsCandidate__c');
        System.assertEquals(mutationRequest.Proposed_data__c, valuesJson, 'Proposed data should be the same as the record field values');
    }

    @isTest
    static void testGetObject() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        candidate.cxsrec__mobilePhone__c = '0612345678';
        candidate.cxsrec__Initials__c = 'J.D.';
        candidate.cxsrec__First_name__c = 'John';
        candidate.cxsrec__Last_name_prefix__c = 'van';
        candidate.cxsrec__Last_name__c = 'Doe';
        candidate.cxsrec__E_mail_address__c = 'john.doe@test.com';
        candidate.cxsrec__mobilePhone__c = '0612345678';
        insert candidate;

        Map<String, Object> recordFieldValuesMap = (Map<String, Object>)JSON.deserializeUntyped(JSON.serialize(candidate));

        Test.startTest();
        cxsrec__cxsCandidate__c objectToUpdate = (cxsrec__cxsCandidate__c)FlexiPageController.getObject('cxsrec__cxsCandidate__c', recordFieldValuesMap);
        Test.stopTest();

        System.assert(objectToUpdate != null, 'Object should not be null');
        System.assertEquals(objectToUpdate.Id, candidate.Id, 'Object ID should be the same as the record ID');
        System.assertEquals(objectToUpdate.cxsrec__mobilePhone__c, '0612345678', 'Mobile phone should be the same as the record field value');
        System.assertEquals(objectToUpdate.cxsrec__Initials__c, 'J.D.', 'Initials should be the same as the record field value');
        System.assertEquals(objectToUpdate.cxsrec__First_name__c, 'John', 'First name should be the same as the record field value');
        System.assertEquals(objectToUpdate.cxsrec__Last_name_prefix__c, 'van', 'Last name prefix should be the same as the record field value');
        System.assertEquals(objectToUpdate.cxsrec__Last_name__c, 'Doe', 'Last name should be the same as the record field value');
        System.assertEquals(objectToUpdate.cxsrec__E_mail_address__c, 'john.doe@test.com', 'Email address should be the same as the record field value');
    }

    @isTest
    static void testGetFieldValuesSimple() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        candidate.cxsrec__mobilePhone__c = '0612345678';
        candidate.cxsrec__Initials__c = 'J.D.';
        candidate.cxsrec__First_name__c = 'John';
        candidate.cxsrec__Last_name_prefix__c = 'van';
        candidate.cxsrec__Last_name__c = 'Doe';
        candidate.cxsrec__E_mail_address__c = 'john.doe@test.com';
        candidate.cxsrec__mobilePhone__c = '0612345678';
        insert candidate;

        Map<String, FlexiPageConfigurationController.FieldWrapper> recordFieldValuesMap = new Map<String, FlexiPageConfigurationController.FieldWrapper>();
        recordFieldValuesMap.put('cxsrec__mobilePhone__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.put('cxsrec__Initials__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.put('cxsrec__First_name__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.put('cxsrec__Last_name_prefix__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.put('cxsrec__Last_name__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.put('cxsrec__E_mail_address__c', new FlexiPageConfigurationController.FieldWrapper());

        recordFieldValuesMap.get('cxsrec__mobilePhone__c').onOtherObject = false;
        recordFieldValuesMap.get('cxsrec__mobilePhone__c').objectName = 'cxsrec__cxsCandidate__c';
        recordFieldValuesMap.get('cxsrec__mobilePhone__c').objectRelativeFieldName = 'cxsrec__mobilePhone__c';

        recordFieldValuesMap.get('cxsrec__Initials__c').onOtherObject = false;
        recordFieldValuesMap.get('cxsrec__Initials__c').objectName = 'cxsrec__cxsCandidate__c';
        recordFieldValuesMap.get('cxsrec__Initials__c').objectRelativeFieldName = 'cxsrec__Initials__c';

        recordFieldValuesMap.get('cxsrec__First_name__c').onOtherObject = false;
        recordFieldValuesMap.get('cxsrec__First_name__c').objectName = 'cxsrec__cxsCandidate__c';
        recordFieldValuesMap.get('cxsrec__First_name__c').objectRelativeFieldName = 'cxsrec__First_name__c';

        recordFieldValuesMap.get('cxsrec__Last_name_prefix__c').onOtherObject = false;
        recordFieldValuesMap.get('cxsrec__Last_name_prefix__c').objectName = 'cxsrec__cxsCandidate__c';
        recordFieldValuesMap.get('cxsrec__Last_name_prefix__c').objectRelativeFieldName = 'cxsrec__Last_name_prefix__c';

        recordFieldValuesMap.get('cxsrec__Last_name__c').onOtherObject = false;
        recordFieldValuesMap.get('cxsrec__E_mail_address__c').onOtherObject = false;

        FlexiPageController.FieldsConfiguration fieldsConfiguration = new FlexiPageController.FieldsConfiguration();
        fieldsConfiguration.baseObjectName = 'cxsrec__cxsCandidate__c';
        fieldsConfiguration.baseRecordId = candidate.Id;
        fieldsConfiguration.fieldConfigurationsString = JSON.serialize(recordFieldValuesMap);

        Test.startTest();
        Map<String, FlexiPageController.FieldValueWrapper> fieldValues = FlexiPageController.getFieldValues(fieldsConfiguration);
        Test.stopTest();

        System.debug('fieldValues: ' + JSON.serialize(fieldValues));

        System.assert(fieldValues != null, 'Field values should not be null');
        System.assertEquals(fieldValues.size(), 6, 'Field values should contain 6 field values');

        System.assertEquals('0612345678', fieldValues.get('cxsrec__mobilePhone__c').value, 'Mobile phone should match');
        System.assertEquals('J.D.', fieldValues.get('cxsrec__Initials__c').value, 'Initials should match');
        System.assertEquals('John', fieldValues.get('cxsrec__First_name__c').value, 'First name should match');
        System.assertEquals('van', fieldValues.get('cxsrec__Last_name_prefix__c').value, 'Last name prefix should match');
        System.assertEquals('Doe', fieldValues.get('cxsrec__Last_name__c').value, 'Last name should match');
        System.assertEquals('john.doe@test.com', fieldValues.get('cxsrec__E_mail_address__c').value, 'Email should match');
    
        for (String key : fieldValues.keySet()) {
            System.debug('key: ' + key);
            System.debug('value: ' + JSON.serialize(fieldValues.get(key)));

            System.assertEquals(candidate.Id, fieldValues.get(key).recordId, 'Record ID should match');
            System.assertEquals('cxsrec__cxsCandidate__c', fieldValues.get(key).objectName, 'Object name should match');
        }
    }

    @isTest
    static void testGetFieldValuesWithRelatedRecordIds() {
        Account vendor = TestDataFactory.getVendorAccount();
        vendor.Name = 'Test Entity';
        update vendor;

        Account customer = TestDataFactory.getCustomerAccount();
        customer.Name = 'Test Entity 2';
        insert customer;

        Placement__c placement = TestDataFactory.getNPlacement();
        placement.Maximum_liability__c = 100000;
        placement.Vendor__c = vendor.Id;
        insert placement;

        Dossier__c dossier = [SELECT Id FROM Dossier__c WHERE NPlacement__c = :placement.Id LIMIT 1];
       
        Dossier_item__c dossierItem = TestDataFactory.getCompleteDossierItem();
        dossierItem.Dossier__c = dossier.Id;
        insert dossierItem;

        Map<String, FlexiPageConfigurationController.FieldWrapper> recordFieldValuesMap = new Map<String, FlexiPageConfigurationController.FieldWrapper>();
        recordFieldValuesMap.put('Dossier__r.NPlacement__r.Name', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Name').onOtherObject = true;
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Name').objectName = 'Placement__c';
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Name').objectRelativeFieldName = 'Name';
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Name').relationshipFromBaseObject = 'Dossier__r.NPlacement__r.Id';

        recordFieldValuesMap.put('Dossier__r.NPlacement__r.Maximum_liability__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Maximum_liability__c').onOtherObject = true;
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Maximum_liability__c').objectName = 'Placement__c';
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Maximum_liability__c').objectRelativeFieldName = 'Maximum_liability__c';
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Maximum_liability__c').relationshipFromBaseObject = 'Dossier__r.NPlacement__r.Id';
        
        recordFieldValuesMap.put('Dossier__r.Account__c.Name', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.get('Dossier__r.Account__c.Name').onOtherObject = true;
        recordFieldValuesMap.get('Dossier__r.Account__c.Name').objectName = 'Account';
        recordFieldValuesMap.get('Dossier__r.Account__c.Name').objectRelativeFieldName = 'Name';
        recordFieldValuesMap.get('Dossier__r.Account__c.Name').relationshipFromBaseObject = 'Dossier__r.Account__c.Id';
        
        recordFieldValuesMap.put('Dossier__r.NPlacement__r.Vendor__c', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Vendor__c').onOtherObject = true;
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Vendor__c').objectName = 'Placement__c';
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Vendor__c').objectRelativeFieldName = 'Vendor__c';
        recordFieldValuesMap.get('Dossier__r.NPlacement__r.Vendor__c').relationshipFromBaseObject = 'Dossier__r.NPlacement__r.Id';

        FlexiPageController.FieldsConfiguration fieldsConfiguration = new FlexiPageController.FieldsConfiguration();
        fieldsConfiguration.baseObjectName = 'Dossier_item__c';
        fieldsConfiguration.baseRecordId = dossierItem.Id;
        fieldsConfiguration.fieldConfigurationsString = JSON.serialize(recordFieldValuesMap);
        fieldsConfiguration.recordIdsByRelationshipToBaseObject = new Map<String, String>{
            'Dossier__r.Account__c' => vendor.Id
        };

        Test.startTest();
        Map<String, FlexiPageController.FieldValueWrapper> fieldValues = FlexiPageController.getFieldValues(fieldsConfiguration);
        Test.stopTest();

        System.debug('fieldValues: ' + JSON.serialize(fieldValues));
        System.assertEquals(4, fieldValues.keySet().size(), 'Field values should contain 4 field values');

        System.assertEquals('Test Entity', fieldValues.get('Dossier__r.Account__r.Name').value, 'Account name should match');
        System.assertEquals(100000, fieldValues.get('Dossier__r.NPlacement__r.Maximum_liability__c').value, 'Maximum liability should match');
        System.assertEquals(vendor.Id, fieldValues.get('Dossier__r.NPlacement__r.Vendor__c').value, 'Vendor should match');
    }

    @isTest
    static void testLoadMutationRequestForEdit() {
        Dossier_item__c dossierItem = TestDataFactory.getCompleteDossierItem();
        insert dossierItem;

        Mutation_request__c mutationRequest = new Mutation_request__c();
        mutationRequest.Layout_name__c = 'Layout name';
        mutationRequest.Object_name__c = 'Dossier_item__c';
        mutationRequest.Record_id__c = dossierItem.Id;

        mutationRequest.Proposed_data__c = JSON.serialize(new Map<String, Object>{
            'fieldValues' => new Map<String, Object>{
                'Dossier_item_definition__r.Unique_name__c' => new Map<String, Object>{
                    'objectName' => 'Dossier_item_definition__c',
                    'recordId' => dossierItem.Dossier_item_definition__r.Id,
                    'value' => 'Test'
                },
                'Dossier__r.Placement__r.Maximale_aansprakelijkheid_bedrag__c' => new Map<String, Object>{
                    'objectName' => 'cxsrec__Placement__c',
                    'recordId' => dossierItem.Dossier__r.Placement__r.Id,
                    'value' => 100000
                },
                'Dossier__r.Inkooprelatie__r.Name' => new Map<String, Object>{
                    'objectName' => 'Inkooprelatie__c',
                    'recordId' => dossierItem.Dossier__r.Inkooprelatie__r.Id,
                    'value' => 'Test Entity'
                }
            },
            'changedFields' => new List<String>{
                'Dossier_item_definition__r.Unique_name__c',
                'Dossier__r.Placement__r.Maximale_aansprakelijkheid_bedrag__c',
                'Dossier__r.Inkooprelatie__r.Name'
            }
        });

        insert mutationRequest;

        Test.startTest();
        FlexiPageController.MutationRequestWrapper mutationRequestWrapper = FlexiPageController.loadMutationRequestForEdit(mutationRequest.Id);
        Test.stopTest();

        System.debug('mutationRequestWrapper: ' + JSON.serialize(mutationRequestWrapper));
        System.assertEquals(3, mutationRequestWrapper.changedFields.size(), 'Changed fields should contain 3 field values');
        System.assertEquals(dossierItem.Id, mutationRequestWrapper.recordId, 'Record ID should match');
        System.assertEquals('Dossier_item__c', mutationRequestWrapper.objectName, 'Object name should match');
        System.assertEquals('Layout name', mutationRequestWrapper.layoutName, 'Layout name should match');
        System.assertEquals('Test', mutationRequestWrapper.fieldValuesByFieldId.get('Dossier_item_definition__r.Unique_name__c').value, 'Unique name should match');
        System.assertEquals(100000, mutationRequestWrapper.fieldValuesByFieldId.get('Dossier__r.Placement__r.Maximale_aansprakelijkheid_bedrag__c').value, 'Maximale aansprakelijkheid bedrag should match');
        System.assertEquals('Test Entity', mutationRequestWrapper.fieldValuesByFieldId.get('Dossier__r.Inkooprelatie__r.Name').value, 'Inkooprelatie name should match');
    }

    @isTest(seeAllData=true)
    static void testGetValidationRulesByObjectName() {
        Test.startTest();
        Map<String, List<ValidationRule>> validationRules = FlexiPageController.getValidationRulesByObjectName(new Set<String>{'cxsrec__cxsCandidate__c'});
        Test.stopTest();

        System.debug('validationRules: ' + JSON.serialize(validationRules));
    }

    @isTest(SeeAllData=true)
    static void testValidateFieldValues() {
        Test.startTest();
        List<ValidationRule.ValidationError> validationErrors = FlexiPageController.validateFieldValuesByObjectName('cxsrec__cxsCandidate__c', new Map<String, Object>{
            'cxsrec__mobilePhone__c' => '0612345678'
        });
        Test.stopTest();

        System.debug('validationErrors: ' + JSON.serialize(validationErrors));
    }

    @isTest(SeeAllData=true)
    static void testValidateRecordsForUpdate() {
        cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
        insert candidate;

        Test.startTest();
        Map<Id, List<ValidationRule.ValidationError>> validationErrors = FlexiPageController.validateRecordsForUpdate(new Map<Id, Map<String, Object>>{
            candidate.Id => new Map<String, Object>{
                'cxsrec__mobilePhone__c' => '0612345678'
            }
        });
        Test.stopTest();

        System.debug('validationErrors: ' + JSON.serialize(validationErrors));
    }

    @isTest
    static void testFieldValueWrapperAccessFields() {
        // Create a test account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        // Create field configuration
        Map<String, FlexiPageConfigurationController.FieldWrapper> recordFieldValuesMap = new Map<String, FlexiPageConfigurationController.FieldWrapper>();
        recordFieldValuesMap.put('Name', new FlexiPageConfigurationController.FieldWrapper());
        recordFieldValuesMap.get('Name').onOtherObject = false;
        recordFieldValuesMap.get('Name').objectName = 'Account';
        recordFieldValuesMap.get('Name').objectRelativeFieldName = 'Name';

        FlexiPageController.FieldsConfiguration fieldsConfiguration = new FlexiPageController.FieldsConfiguration();
        fieldsConfiguration.baseObjectName = 'Account';
        fieldsConfiguration.baseRecordId = testAccount.Id;
        fieldsConfiguration.fieldConfigurationsString = JSON.serialize(recordFieldValuesMap);

        Test.startTest();
        Map<String, FlexiPageController.FieldValueWrapper> fieldValues = FlexiPageController.getFieldValues(fieldsConfiguration);
        Test.stopTest();

        System.assertNotEquals(null, fieldValues, 'Field values should not be null');
        System.assertEquals(1, fieldValues.keySet().size(), 'Should have one field value');
        
        FlexiPageController.FieldValueWrapper nameField = fieldValues.get('Name');
        System.assertNotEquals(null, nameField, 'Name field should exist');
        System.assertEquals(testAccount.Id, nameField.recordId, 'Record ID should match');
        System.assertEquals('Account', nameField.objectName, 'Object name should match');
        System.assertEquals('Test Account', nameField.value, 'Value should match');
        
        // Verify access fields are populated
        System.assertNotEquals(null, nameField.readAccess, 'readAccess should not be null');
        System.assertNotEquals(null, nameField.writeAccess, 'writeAccess should not be null');
        
        // Since we're running as the current user who created the record, they should have access
        System.assertEquals(true, nameField.readAccess, 'Current user should have read access to own record');
        System.assertEquals(true, nameField.writeAccess, 'Current user should have write access to own record');
    }
}