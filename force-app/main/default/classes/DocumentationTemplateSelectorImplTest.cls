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
private class DocumentationTemplateSelectorImplTest {

    @TestSetup
    static void setupTestData() {
        Account customer = TestDataFactory.getCustomerAccount();
        insert customer;

        Account customer2 = TestDataFactory.getCustomerAccount();
        insert customer2;

        Administration__c administration = TestDataFactory.getAdministration();
        insert administration;

        Administration__c administration2 = TestDataFactory.getAdministration();
        insert administration2;

        Documentation_Template__c template = TestDataFactory.getDocumentationTemplate();
        template.Account__c = customer.Id;
        insert template;

        Documentation_Template__c template2 = TestDataFactory.getDocumentationTemplate();
        template2.Account__c = customer2.Id;
        insert template2;

        Documentation_Template__c template3 = TestDataFactory.getDocumentationTemplate();
        template3.Administration__c = administration.Id;
        insert template3;

        Documentation_Template__c template4 = TestDataFactory.getDocumentationTemplate();
        template4.Administration__c = administration2.Id;
        insert template4;

        Documentation_Template__c template5 = TestDataFactory.getDocumentationTemplate();
        template5.Time_registration_via__c = 'Hero portal';
        insert template5;
    }

    @isTest
    static void testGetCustomerDocumentationTemplatesByCustomerId() {
        Set<Id> customerIds = new Set<Id>{[SELECT Id FROM Account LIMIT 1].Id};
        DocumentationTemplateSelectorImpl selector = new DocumentationTemplateSelectorImpl();
        Map<Id, List<Documentation_Template__c>> templatesByCustomerId = selector.getCustomerDocumentationTemplatesByCustomerId(customerIds);
        System.assertEquals(1, templatesByCustomerId.size());
        System.assertEquals(1, templatesByCustomerId.get(customerIds.iterator().next()).size());
    }

    @isTest
    static void testGetAdministrationDocumentationTemplatesByAdministrationId() {
        Set<Id> administrationIds = new Set<Id>{[SELECT Id FROM Administration__c LIMIT 1].Id};
        DocumentationTemplateSelectorImpl selector = new DocumentationTemplateSelectorImpl();
        Map<Id, List<Documentation_Template__c>> templatesByAdministrationId = selector.getAdministrationDocumentationTemplatesByAdministrationId(administrationIds);
        System.assertEquals(1, templatesByAdministrationId.size());
        System.assertEquals(1, templatesByAdministrationId.get(administrationIds.iterator().next()).size());
    }

    @isTest
    static void testGetTimeregistrationDocumentationTemplatesByTimeRegistrationTypes() {
        Set<String> timeRegistrationTypes = new Set<String>{'Hero portal'};
        DocumentationTemplateSelectorImpl selector = new DocumentationTemplateSelectorImpl();
        Map<String, List<Documentation_Template__c>> templatesByTimeRegistrationType = selector.getTimeregistrationDocumentationTemplatesByTimeRegistrationTypes(timeRegistrationTypes);
        System.assertEquals(1, templatesByTimeRegistrationType.size());
        System.assertEquals(1, templatesByTimeRegistrationType.get('Hero portal').size());
    }
    
}