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
private class DossierItemPhaseStatusComparatorTest {

    @isTest
    static void testCompare() {
        Map<String, Integer> phaseOrder = new Map<String, Integer>{
            'Contracting' => 1,
            'Invoicing' => 2,
            'Other' => 3
        };
        
        Map<String, Integer> statusOrder = new Map<String, Integer>{
            'Open' => 1,
            'Rejected' => 2,
            'Submitted' => 3,
            'Approved' => 4,
            'Cancelled' => 5
        };

        Dossier_item_definition__c def1 = new Dossier_item_definition__c(
            Prerequisite_for__c = 'Contracting',
            Unique_name__c = 'BIG-registratienummer	'
        );

        Dossier_item_definition__c def2 = new Dossier_item_definition__c(
            Prerequisite_for__c = 'Invoicing',
            Unique_name__c = 'Code of conduct'
        );
        Dossier_item_definition__c def3 = new Dossier_item_definition__c(
            Prerequisite_for__c = 'Other',
            Unique_name__c = 'Overeenkomst G-rekening'
        );

        Dossier_item_definition__c def4 = new Dossier_item_definition__c(
            Prerequisite_for__c = 'Contracting',
            Unique_name__c = 'Verklaring Externe akkoord documenten	'
        );

        Dossier_item_definition__c def5 = new Dossier_item_definition__c(
            Prerequisite_for__c = 'Invoicing',
            Unique_name__c = 'Bedrijfsgegevens'
        );

        Dossier_item__c item1 = new Dossier_item__c();
        item1.Dossier_item_definition__r = def1;
        item1.Status__c = 'Open';

        Dossier_item__c item2 = new Dossier_item__c();
        item2.Dossier_item_definition__r = def2;
        item2.Status__c = 'Submitted';

        Dossier_item__c item3 = new Dossier_item__c();
        item3.Dossier_item_definition__r = def4;
        item3.Status__c = 'Approved';

        Dossier_item__c item4 = new Dossier_item__c();
        item4.Dossier_item_definition__r = def5;
        item4.Status__c = 'Approved';

        Dossier_item__c item5 = new Dossier_item__c();
        item5.Dossier_item_definition__r = def3;
        item5.Status__c = 'Rejected';

        Dossier_item__c item6 = new Dossier_item__c();
        item6.Dossier_item_definition__r = def3;
        item6.Status__c = 'Cancelled';

        DossierItemPhaseStatusComparator comparator = new DossierItemPhaseStatusComparator(phaseOrder, statusOrder);

        System.assertEquals(0, comparator.compare(null, null), 'Comparing null with null should return 0');
        System.assertEquals(-1, comparator.compare(null, item1), 'Comparing null with non-null should return -1');
        System.assertEquals(1, comparator.compare(item1, null), 'Comparing non-null with null should return 1');

        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>{item1, item2, item3, item4, item5, item6};
        dossierItems.sort(comparator);

        System.assertEquals('Contracting', dossierItems[0].Dossier_item_definition__r.Prerequisite_for__c);
        System.assertEquals('Open', dossierItems[0].Status__c);

        System.assertEquals('Contracting', dossierItems[1].Dossier_item_definition__r.Prerequisite_for__c); 
        System.assertEquals('Approved', dossierItems[1].Status__c);

        System.assertEquals('Invoicing', dossierItems[2].Dossier_item_definition__r.Prerequisite_for__c);
        System.assertEquals('Submitted', dossierItems[2].Status__c);

        System.assertEquals('Invoicing', dossierItems[3].Dossier_item_definition__r.Prerequisite_for__c);
        System.assertEquals('Approved', dossierItems[3].Status__c);

        System.assertEquals('Other', dossierItems[4].Dossier_item_definition__r.Prerequisite_for__c);
        System.assertEquals('Rejected', dossierItems[4].Status__c);

        System.assertEquals('Other', dossierItems[5].Dossier_item_definition__r.Prerequisite_for__c);
        System.assertEquals('Cancelled', dossierItems[5].Status__c);
    }
}