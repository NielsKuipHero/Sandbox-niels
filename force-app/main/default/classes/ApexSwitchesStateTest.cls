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
private class ApexSwitchesStateTest {
    
    @isTest
    static void testDefaultValues() {
        Test.startTest();
        // Verify values exist
        System.assertNotEquals(null, ApexSwitchesState.accountTriggerEnabled, 'Account trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.agreementTriggerEnabled, 'Agreement trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.placementTriggerEnabled, 'Placement trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.oldPlacementTriggerEnabled, 'Old placement trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.dossierItemTriggerEnabled, 'Dossier item trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.dossierTriggerEnabled, 'Dossier trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.userTriggerEnabled, 'User trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.congaSignTransactionTriggerEnabled, 'Conga sign transaction trigger should not be null');
        System.assertNotEquals(null, ApexSwitchesState.contactTriggerEnabled, 'Contact trigger should not be null');
        Test.stopTest();
    }

    @isTest
    static void testSetterOverride() {
        Test.startTest();
        Boolean testValue = false;
        
        // Set and verify false
        ApexSwitchesState.accountTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.accountTriggerEnabled, 'Account trigger should match set value');
        
        ApexSwitchesState.agreementTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.agreementTriggerEnabled, 'Agreement trigger should match set value');
        
        ApexSwitchesState.placementTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.placementTriggerEnabled, 'Placement trigger should match set value');
        
        ApexSwitchesState.oldPlacementTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.oldPlacementTriggerEnabled, 'Old placement trigger should match set value');
        
        ApexSwitchesState.dossierItemTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.dossierItemTriggerEnabled, 'Dossier item trigger should match set value');
        
        ApexSwitchesState.dossierTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.dossierTriggerEnabled, 'Dossier trigger should match set value');
        
        ApexSwitchesState.userTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.userTriggerEnabled, 'User trigger should match set value');
        
        ApexSwitchesState.congaSignTransactionTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.congaSignTransactionTriggerEnabled, 'Conga sign transaction trigger should match set value');
        
        ApexSwitchesState.contactTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.contactTriggerEnabled, 'Contact trigger should match set value');

        // Set and verify true
        testValue = true;
        
        ApexSwitchesState.accountTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.accountTriggerEnabled, 'Account trigger should match set value');
        
        ApexSwitchesState.agreementTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.agreementTriggerEnabled, 'Agreement trigger should match set value');
        
        ApexSwitchesState.placementTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.placementTriggerEnabled, 'Placement trigger should match set value');
        
        ApexSwitchesState.oldPlacementTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.oldPlacementTriggerEnabled, 'Old placement trigger should match set value');
        
        ApexSwitchesState.dossierItemTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.dossierItemTriggerEnabled, 'Dossier item trigger should match set value');
        
        ApexSwitchesState.dossierTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.dossierTriggerEnabled, 'Dossier trigger should match set value');
        
        ApexSwitchesState.userTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.userTriggerEnabled, 'User trigger should match set value');
        
        ApexSwitchesState.congaSignTransactionTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.congaSignTransactionTriggerEnabled, 'Conga sign transaction trigger should match set value');
        
        ApexSwitchesState.contactTriggerEnabled = testValue;
        System.assertEquals(testValue, ApexSwitchesState.contactTriggerEnabled, 'Contact trigger should match set value');
        
        Test.stopTest();
    }

    @isTest
    static void testTestContext() {
        Test.startTest();
        // Verify values exist in test context
        System.assertNotEquals(null, ApexSwitchesState.accountTriggerEnabled, 'Account trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.agreementTriggerEnabled, 'Agreement trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.placementTriggerEnabled, 'Placement trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.oldPlacementTriggerEnabled, 'Old placement trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.dossierItemTriggerEnabled, 'Dossier item trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.dossierTriggerEnabled, 'Dossier trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.userTriggerEnabled, 'User trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.congaSignTransactionTriggerEnabled, 'Conga sign transaction trigger should not be null in test context');
        System.assertNotEquals(null, ApexSwitchesState.contactTriggerEnabled, 'Contact trigger should not be null in test context');
        Test.stopTest();
    }
}