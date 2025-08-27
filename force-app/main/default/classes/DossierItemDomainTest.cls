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
private class DossierItemDomainTest {

    @isTest
    static void testIsDeactivated() {
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Status__c = 'Submitted';
        newItem.Most_recent__c = false;

        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Status__c = 'Submitted';
        oldItem.Most_recent__c = true;

        System.assertEquals(true, DossierItemDomain.isDeactivated(oldItem, newItem), 'Expected true when old item is deactivated');

        oldItem.Most_recent__c = false;
        newItem.Most_recent__c = true;

        System.assertEquals(false, DossierItemDomain.isDeactivated(oldItem, newItem), 'Expected false when new item is not most recent');
    }

    @isTest
    static void testIsActivated() {
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Status__c = 'Submitted';
        newItem.Most_recent__c = true;

        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Status__c = 'Submitted';
        oldItem.Most_recent__c = false;

        System.assertEquals(true, DossierItemDomain.isActivated(oldItem, newItem), 'Expected true when new item is activated');

        newItem.Most_recent__c = false;
        oldItem.Most_recent__c = true;

        System.assertEquals(false, DossierItemDomain.isActivated(oldItem, newItem), 'Expected false when new item is not most recent');
    }

    @isTest
    static void testIsStatusChange() {
        Dossier_item__c newItem = new Dossier_item__c();
        newItem.Status__c = 'Submitted';
        newItem.Most_recent__c = true;

        Dossier_item__c oldItem = new Dossier_item__c();
        oldItem.Status__c = 'Open';
        oldItem.Most_recent__c = true;

        System.assertEquals(true, DossierItemDomain.isStatusChange(oldItem, newItem));

        oldItem.Status__c = 'Submitted';

        System.assertEquals(false, DossierItemDomain.isStatusChange(oldItem, newItem));

        newItem.Most_recent__c = false;
        oldItem.Most_recent__c = false;

        System.assertEquals(false, DossierItemDomain.isStatusChange(oldItem, newItem));
    }

    @isTest
    static void testRejectDossierItem() {
        Dossier_item__c dossierItem = new Dossier_item__c();
        dossierItem.Status__c = 'Submitted';
        dossierItem.Most_recent__c = true;

        DossierItemDomain.rejectDossierItemWithReason(dossierItem, 'Reason', 'Other Reason', 'Clarification');

        System.assertEquals(DossierConstants.REJECTED_STATUS, dossierItem.Status__c);
        System.assertEquals('Reason', dossierItem.Reason_rejected__c);
        System.assertEquals('Other Reason', dossierItem.Reason_rejected_other__c);
        System.assertEquals('Clarification', dossierItem.Reason_rejected_clarification__c);
    }

    @isTest
    static void testRejectDossierItemWithReasonAndClarification() {
        Dossier_item__c dossierItem = new Dossier_item__c();
        dossierItem.Status__c = 'Submitted';
        dossierItem.Most_recent__c = true;

        DossierItemDomain.rejectDossierItemWithReason(dossierItem, 'Reason', 'Clarification');

        System.assertEquals(DossierConstants.REJECTED_STATUS, dossierItem.Status__c);
        System.assertEquals('Reason', dossierItem.Reason_rejected__c);
        System.assertEquals('Clarification', dossierItem.Reason_rejected_clarification__c);
    }

    @isTest
    static void testRejectDossierItemStatusOnly() {
        Dossier_item__c dossierItem = new Dossier_item__c();
        dossierItem.Status__c = 'Submitted';
        dossierItem.Most_recent__c = true;
        dossierItem.Reason_rejected__c = 'Reason';
        dossierItem.Reason_rejected_other__c = 'Other Reason';
        dossierItem.Reason_rejected_clarification__c = 'Clarification';

        DossierItemDomain.rejectDossierItem(dossierItem);

        System.assertEquals(DossierConstants.REJECTED_STATUS, dossierItem.Status__c);
        System.assertEquals('Reason', dossierItem.Reason_rejected__c);
        System.assertEquals('Other Reason', dossierItem.Reason_rejected_other__c);
        System.assertEquals('Clarification', dossierItem.Reason_rejected_clarification__c);
    }

    @isTest
    static void testApproveDossierItem() {
        Dossier_item__c dossierItem = new Dossier_item__c();
        dossierItem.Status__c = 'Submitted';
        dossierItem.Most_recent__c = true;

        DossierItemDomain.approveDossierItem(dossierItem);

        System.assertEquals(DossierConstants.APPROVED_STATUS, dossierItem.Status__c);
    }

    @isTest
    static void testOpenDossierItemsFromPendingSpecification() {
        Dossier_item__c dossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Status__c = DossierConstants.PENDING_SPECIFICATION_STATUS,
            Specification__c = 'Test specification',
            Most_recent__c = true
        );

        DossierItemDomain.openDossierItemsFromPendingSpecification(new List<Dossier_item__c>{dossierItem});

        System.assertEquals(DossierConstants.OPEN_STATUS, dossierItem.Status__c);
    }

    @isTest
    static void testCloneDossierItem() {
        Dossier_item__c dossierItem = new Dossier_item__c();
        dossierItem.Status__c = DossierConstants.SUBMITTED_STATUS;
        dossierItem.Dossier__c = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        dossierItem.Dossier_item_definition__c = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType);
        dossierItem.Dossier_item_applicability__c = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType);

        Dossier_item__c clonedItem = DossierItemDomain.cloneDossierItem(dossierItem);

        System.assertEquals(dossierItem.Dossier__c, clonedItem.Dossier__c);
        System.assertEquals(dossierItem.Dossier_item_definition__c, clonedItem.Dossier_item_definition__c);
        System.assertEquals(dossierItem.Dossier_item_applicability__c, clonedItem.Dossier_item_applicability__c);
        System.assertEquals(DossierConstants.OPEN_STATUS, clonedItem.Status__c);
    }
}