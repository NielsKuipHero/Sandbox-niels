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
private class DossierItemStatusComparatorTest {

    @isTest
    static void testDossierItemStatusComparator() {
        Map<String, Integer> statusOrder = new Map<String, Integer>();
        statusOrder.put('Submitted', 1);
        statusOrder.put('Open', 2);
        statusOrder.put('Approved', 3);
        statusOrder.put('Rejected', 4);
        statusOrder.put('Cancelled', 5);

        DossierItemStatusComparator comparator = new DossierItemStatusComparator(statusOrder);

        Dossier_item__c d1 = new Dossier_item__c(Name = 'beta', Status__c = 'Submitted');
        Dossier_item__c d2 = new Dossier_item__c(Name = 'beta', Status__c = 'Open');
        Dossier_item__c d3 = new Dossier_item__c(Name = 'alpha', Status__c = 'Approved');
        Dossier_item__c d4 = new Dossier_item__c(Name = 'charlie', Status__c = 'Submitted');
        Dossier_item__c d5 = new Dossier_item__c(Name = 'beta', Status__c = 'Approved');
        Dossier_item__c d6 = new Dossier_item__c(Name = 'alpha', Status__c = 'Submitted');

        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>{d1, d2, d3, d4, d5, d6};
        dossierItems.sort(comparator);
        
        DeveloperUtils.printList(dossierItems);

        System.assertEquals('alpha', dossierItems[0].Name);
        System.assertEquals('Submitted', dossierItems[0].Status__c);

        System.assertEquals('beta', dossierItems[1].Name);
        System.assertEquals('Submitted', dossierItems[1].Status__c);
        
        System.assertEquals('charlie', dossierItems[2].Name);
        System.assertEquals('Submitted', dossierItems[2].Status__c);

        System.assertEquals('beta', dossierItems[3].Name);
        System.assertEquals('Open', dossierItems[3].Status__c);

        System.assertEquals('alpha', dossierItems[4].Name);
        System.assertEquals('Approved', dossierItems[4].Status__c);

        System.assertEquals('beta', dossierItems[5].Name);
        System.assertEquals('Approved', dossierItems[5].Status__c);
    }
}