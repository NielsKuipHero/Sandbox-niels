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
private class DossierItemContextControllerTest {

    @isTest
    static void testGetDossierItemDefinitionName() {
        Dossier_item_definition__c definition1 = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Unique_name__c = 'Kandidaatgegevens'
        );

        Dossier_item__c item = new Dossier_item__c(
        Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
        Dossier_item_definition__c = definition1.Id,
        Dossier_item_definition__r = definition1);

        DossierItemSelectorImplMock mock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{item});
        SelectorManager.getInstance().setDossierItemSelector(mock);
        String definitionName = DossierItemContextController.getDefinitionName(item.Id);
        System.assertEquals(definition1.Unique_name__c, definitionName);
    }
}