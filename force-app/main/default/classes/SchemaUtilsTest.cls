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
private class SchemaUtilsTest {
    @isTest
    public static void testGetFieldDescriptionFromRelationshipName() {
        String fieldName = 'Account__r';
        String baseObjectApiName = 'Verkooprelatie__c';
        List<Schema.SObjectField> fieldResults = Schema.describeSObjects(new String[] { baseObjectApiName })[0].fields.getMap().values();
        Schema.DescribeFieldResult fieldDescription = SchemaUtils.getFieldDescriptionFromRelationshipName(fieldResults, fieldName);
        System.assertEquals('Account', fieldDescription.getReferenceTo()[0].getDescribe().getName());
    }

    @isTest
    static void testGetNameOfObjectFieldDirectlyOn1() {
        String fieldName = 'Dossier__r.Type__c';
        String baseObjectApiName = 'Dossier_item__c';

        String res = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectApiName, fieldName);
        System.assertEquals('Dossier__c', res);

        fieldName = 'Type__c';
        res = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectApiName, fieldName);
        System.assertEquals('Dossier_item__c', res);
        
        System.debug(res);
    }

    @isTest
    static void testGetNameOfObjectFieldDirectlyOn2() {
        String fieldName = 'Account.Account_Directie__r.Name';
        String baseObjectApiName = 'Contact';

        String res = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectApiName, fieldName);
        System.assertEquals('User', res);

        fieldName = 'Name';
        res = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectApiName, fieldName);
        System.assertEquals('Contact', res);
        
        System.debug(res);
    }

    @isTest
    static void testGetNameOfObjectFieldDirectlyOnSimple() {
        String fieldName = 'Dossier_item_definition__c';
        String baseObjectApiName = 'Dossier_item__c';

        String res = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectApiName, fieldName);
        System.assertEquals('Dossier_item__c', res);

        fieldName = 'Name';
        res = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectApiName, fieldName);
        System.assertEquals('Dossier_item__c', res);
    }

    @isTest
    static void testGetFieldDisplayTypeString() {
        String baseObjectApiName = 'Dossier_item__c';
        String path = 'Dossier_item_definition__r.Unique_name__c';
        Schema.DisplayType res = SchemaUtils.getFieldDisplayType(baseObjectApiName, path);
        System.assertEquals('PICKLIST', res.name());
    }

    @isTest
    static void testGetFieldDisplayTypeLookup() {
        String baseObjectApiName = 'Contact';
        String path = 'Account.Account_Directie__c';
        Schema.DisplayType res = SchemaUtils.getFieldDisplayType(baseObjectApiName, path);
        System.assertEquals('REFERENCE', res.name());
    }

    @isTest
    static void testGetFieldDisplayTypeAddress() {
        String baseObjectApiName = 'Contact';
        String path = 'Account.BillingAddress';
        Schema.DisplayType res = SchemaUtils.getFieldDisplayType(baseObjectApiName, path);
        System.assertEquals('ADDRESS', res.name());
    }

    @isTest
    static void testGetAccessibleFromObjectThroughRelationship1() {
        String baseObjectName = 'Dossier_item__c';
        String fieldName = 'Dossier_item_definition__r.Unique_name__c';
        Map<String, String> res = SchemaUtils.getAccessibleFromObjectThroughRelationship(baseObjectName, fieldName);
        System.assertEquals('Unique_name__c', res.get('Dossier_item_definition__c'));
    }

    @isTest
    static void testGetAccessibleFromObjectThroughRelationship2() {
        String baseObjectName = 'cxsrec__Placement__c';
        String fieldName = 'Verkooprelatie__r.Account__r.Name';
        Map<String, String> res = SchemaUtils.getAccessibleFromObjectThroughRelationship(baseObjectName, fieldName);
        System.assertEquals('Verkooprelatie__r.Account__r.Name', res.get('cxsrec__Placement__c'));
        System.assertEquals('Account__r.Name', res.get('Verkooprelatie__c'));
        System.assertEquals('Name', res.get('Account'));
    }

    @isTest
    static void testGetFieldLabel() {
        String objectName = 'Inkooprelatie__c';
        String fieldName = 'Adres__c';
        String res = SchemaUtils.getFieldLabel(objectName, fieldName);
        System.assertEquals('Adres', res);
    }

    @isTest
    static void testGetRecordTypeId() {
        Id res = SchemaUtils.getRecordTypeId('Contact', 'General contact');

        System.assert(res != null);
    }

    @isTest
    static void testGetRecordTypeName() {
        Id recordTypeId = SchemaUtils.getRecordTypeId('Contact', 'General contact');
        String res = SchemaUtils.getRecordTypeName('Contact', recordTypeId);

        System.assert(res == 'General contact');
    }
}