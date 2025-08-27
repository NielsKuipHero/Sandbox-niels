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
private class SelectorManagerTest {

    @isTest
    static void testGetInstance() {
        // Test singleton pattern
        SelectorManager instance1 = SelectorManager.getInstance();
        SelectorManager instance2 = SelectorManager.getInstance();
        
        System.assertNotEquals(null, instance1, 'Instance should not be null');
        System.assertEquals(instance1, instance2, 'Should return the same instance');
    }

    @isTest
    static void testGetAccountSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        AccountSelector selector1 = manager.getAccountSelector();
        AccountSelector selector2 = manager.getAccountSelector();
        
        System.assertNotEquals(null, selector1, 'AccountSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof AccountSelectorImpl, 'Should return AccountSelectorImpl');
    }

    @isTest
    static void testGetPlacementSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        PlacementSelector selector1 = manager.getPlacementSelector();
        PlacementSelector selector2 = manager.getPlacementSelector();
        
        System.assertNotEquals(null, selector1, 'PlacementSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof PlacementSelectorImpl, 'Should return PlacementSelectorImpl');
    }

    @isTest
    static void testGetDossierSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        DossierSelector selector1 = manager.getDossierSelector();
        DossierSelector selector2 = manager.getDossierSelector();
        
        System.assertNotEquals(null, selector1, 'DossierSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof DossierSelectorImpl, 'Should return DossierSelectorImpl');
    }

    @isTest
    static void testGetDossierPhaseInfoSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        DossierPhaseInfoSelector selector1 = manager.getDossierPhaseInfoSelector();
        DossierPhaseInfoSelector selector2 = manager.getDossierPhaseInfoSelector();
        
        System.assertNotEquals(null, selector1, 'DossierPhaseInfoSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof DossierPhaseInfoSelectorImpl, 'Should return DossierPhaseInfoSelectorImpl');
    }

    @isTest
    static void testGetDossierItemSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        DossierItemSelector selector1 = manager.getDossierItemSelector();
        DossierItemSelector selector2 = manager.getDossierItemSelector();
        
        System.assertNotEquals(null, selector1, 'DossierItemSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof DossierItemSelectorImpl, 'Should return DossierItemSelectorImpl');
    }

    @isTest
    static void testGetDossierItemDefinitionSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        DossierItemDefinitionSelector selector1 = manager.getDossierItemDefinitionSelector();
        DossierItemDefinitionSelector selector2 = manager.getDossierItemDefinitionSelector();
        
        System.assertNotEquals(null, selector1, 'DossierItemDefinitionSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof DossierItemDefinitionSelectorImpl, 'Should return DossierItemDefinitionSelectorImpl');
    }

    @isTest
    static void testGetDossierItemApplicabilitySelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        DossierItemApplicabilitySelector selector1 = manager.getDossierItemApplicabilitySelector();
        DossierItemApplicabilitySelector selector2 = manager.getDossierItemApplicabilitySelector();
        
        System.assertNotEquals(null, selector1, 'DossierItemApplicabilitySelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof DossierItemApplicabilitySelectorImpl, 'Should return DossierItemApplicabilitySelectorImpl');
    }

    @isTest
    static void testGetSObjectSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        SObjectSelector selector1 = manager.getSObjectSelector();
        SObjectSelector selector2 = manager.getSObjectSelector();
        
        System.assertNotEquals(null, selector1, 'SObjectSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof SObjectSelectorImpl, 'Should return SObjectSelectorImpl');
    }

    @isTest
    static void testGetEmailSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        EmailSelector selector1 = manager.getEmailSelector();
        EmailSelector selector2 = manager.getEmailSelector();
        
        System.assertNotEquals(null, selector1, 'EmailSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof EmailSelectorImpl, 'Should return EmailSelectorImpl');
    }

    @isTest
    static void testGetUserSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        UserSelector selector1 = manager.getUserSelector();
        UserSelector selector2 = manager.getUserSelector();
        
        System.assertNotEquals(null, selector1, 'UserSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof UserSelectorImpl, 'Should return UserSelectorImpl');
    }

    @isTest
    static void testGetContactSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        ContactSelector selector1 = manager.getContactSelector();
        ContactSelector selector2 = manager.getContactSelector();
        
        System.assertNotEquals(null, selector1, 'ContactSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof ContactSelectorImpl, 'Should return ContactSelectorImpl');
    }

    @isTest
    static void testGetPortalSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        PortalSelector selector1 = manager.getPortalSelector();
        PortalSelector selector2 = manager.getPortalSelector();
        
        System.assertNotEquals(null, selector1, 'PortalSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof PortalSelectorImpl, 'Should return PortalSelectorImpl');
    }

    @isTest
    static void testGetApprovalSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        ApprovalSelector selector1 = manager.getApprovalSelector();
        ApprovalSelector selector2 = manager.getApprovalSelector();
        
        System.assertNotEquals(null, selector1, 'ApprovalSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof ApprovalSelectorImpl, 'Should return ApprovalSelectorImpl');
    }

    @isTest
    static void testGetAgreementSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        AgreementSelector selector1 = manager.getAgreementSelector();
        AgreementSelector selector2 = manager.getAgreementSelector();
        
        System.assertNotEquals(null, selector1, 'AgreementSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof AgreementSelectorImpl, 'Should return AgreementSelectorImpl');
    }

    @isTest
    static void testGetPlacementPremiumServiceSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        
        PlacementPremiumServiceSelector selector1 = manager.getPlacementPremiumServiceSelector();
        PlacementPremiumServiceSelector selector2 = manager.getPlacementPremiumServiceSelector();
        
        System.assertNotEquals(null, selector1, 'PlacementPremiumServiceSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
        System.assert(selector1 instanceof PlacementPremiumServiceSelectorImpl, 'Should return PlacementPremiumServiceSelectorImpl');
    }

    // Setter tests for coverage
    @isTest
    static void testSetPlacementPremiumServiceSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setPlacementPremiumServiceSelector(null);
    }

    @isTest
    static void testSetAccountSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setAccountSelector(null);
    }

    @isTest
    static void testSetPlacementSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setPlacementSelector(null);
    }

    @isTest
    static void testSetDossierSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDossierSelector(null);
    }

    @isTest
    static void testSetDossierPhaseInfoSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDossierPhaseInfoSelector(null);
    }

    @isTest
    static void testSetDossierItemSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDossierItemSelector(null);
    }

    @isTest
    static void testSetDossierItemDefinitionSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDossierItemDefinitionSelector(null);
    }

    @isTest
    static void testSetDossierItemApplicabilitySelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDossierItemApplicabilitySelector(null);
    }

    @isTest
    static void testSetSObjectSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setSObjectSelector(null);
    }

    @isTest
    static void testSetEmailSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setEmailSelector(null);
    }

    @isTest
    static void testSetUserSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setUserSelector(null);
    }

    @isTest
    static void testSetContactSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setContactSelector(null);
    }

    @isTest
    static void testSetPortalSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setPortalSelector(null);
    }

    @isTest
    static void testSetApprovalSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setApprovalSelector(null);
    }

    @isTest
    static void testSetAgreementSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setAgreementSelector(null);
    }

    @isTest
    static void testGetDocumentationTemplateSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        DocumentationTemplateSelector selector1 = manager.getDocumentationTemplateSelector();
        DocumentationTemplateSelector selector2 = manager.getDocumentationTemplateSelector();
        System.assertNotEquals(null, selector1, 'DocumentationTemplateSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
    }

    @isTest
    static void testGetDocumentationSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        DocumentationSelector selector1 = manager.getDocumentationSelector();
        DocumentationSelector selector2 = manager.getDocumentationSelector();
        System.assertNotEquals(null, selector1, 'DocumentationSelector should not be null');
        System.assertEquals(selector1, selector2, 'Should return the same selector instance');
    }

    @isTest
    static void testSetDocumentationTemplateSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDocumentationTemplateSelector(null);
    }

    @isTest
    static void testSetDocumentationSelector() {
        SelectorManager manager = SelectorManager.getInstance();
        manager.setDocumentationSelector(null);
    }
}