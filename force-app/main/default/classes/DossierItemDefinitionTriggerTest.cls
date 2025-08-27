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
private class DossierItemDefinitionTriggerTest {

    @isTest
    static void testSetName() {
        Dossier_item_definition__c d = TestDataFactory.getDossierItemDefinition();
        d.Name = null;
        
        Test.startTest();
        insert d;
        Test.stopTest();

        Dossier_item_definition__c res = [SELECT Name, Unique_name__c FROM Dossier_item_definition__c WHERE Id = :d.Id];

        System.assert(!String.isBlank(res.Unique_name__c));
        System.assertEquals(res.Unique_name__c, res.Name);
    }

    @isTest
    static void testDontOverwriteName() {
        Dossier_item_definition__c d = TestDataFactory.getDossierItemDefinition();
        d.Name = 'Don\'t touch me';
        
        Test.startTest();
        insert d;
        Test.stopTest();

        Dossier_item_definition__c res = [SELECT Name, Unique_name__c FROM Dossier_item_definition__c WHERE Id = :d.Id];

        System.assertEquals(res.Name, 'Don\'t touch me');
    }
}