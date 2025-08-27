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
private class ToolingApiServiceRestTest {

    @isTest
    static void testGetFlexiPageMetadata() {
        Test.setMock(HttpCalloutMock.class, new ToolingApiMock());
        // String res = ToolingApiServiceRest.getFlexiPageMetadata('Contact_Record_Page1');
        ToolingApiServiceRest.ToolingFlexiPage toolingFlexiPage = new ToolingApiServiceRest.ToolingFlexiPage('Contact_Record_Page1');
        String res = toolingFlexiPage.getRecord();
        System.assert(res.contains('"masterLabel":"Dossier item test"'));
    }

    // @isTest
    // static void testGetCaseSafeId() {
    //     Test.setMock(HttpCalloutMock.class, new ToolingApiMock());
    //     ToolingApiServiceRest.ToolingLayout toolingLayout = new ToolingApiServiceRest.ToolingLayout('Contact_Record_Page1', 'Dossier_item__c');
    //     String res = toolingLayout.getCaseSafeId('Dossier_item__c');
    //     System.assertEquals('0M0bg0000001WInCAM', res);
    // }

    @IsTest
    static void testGetLayout() {
        Test.setMock(HttpCalloutMock.class, new ToolingApiMock());
        ToolingApiServiceRest.ToolingLayout toolingLayout = new ToolingApiServiceRest.ToolingLayout('Contact_Record_Page1', 'Dossier_item__c');
        String res = toolingLayout.getRecord();
        System.assert(res.contains('"layoutSections":[]'));
    }
}