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
private class DossierCreationServiceTest {
    @isTest
    static void testCreateDossiersAccount() {
        DossierSelectorImplMock dossierSelector = new DossierSelectorImplMock();
        DossierPhaseInfoSelectorImplMock dossierPhaseInfoSelector = new DossierPhaseInfoSelectorImplMock();
        SObjectSelectorImplMock objectSelector = new SObjectSelectorImplMock();
        DossierCreationService dossierCreationService = new DossierCreationService(dossierSelector, dossierPhaseInfoSelector, objectSelector);

        Account account = new Account(Id = fflib_IDGenerator.generate(Account.SObjectType));
        dossierCreationService.createDossiersAndUpdateDossierFields(new Map<Id, SObject>{account.Id => account}, DossierConstants.LookupType.ACCOUNT);
        
        System.assertEquals(1, dossierSelector.dmlTracker.recordsInserted, 'Expected 1 dossier to be inserted');
        System.assertEquals(4, dossierPhaseInfoSelector.dmlTracker.recordsInserted, 'Expected 4 phase infos to be inserted');
        System.assertEquals(1, objectSelector.dmlTracker.recordsUpdated, 'Expected 1 account to be updated');
    }

    @isTest
    static void testCreateDossiersContact() {
        DossierSelectorImplMock dossierSelector = new DossierSelectorImplMock();
        DossierPhaseInfoSelectorImplMock dossierPhaseInfoSelector = new DossierPhaseInfoSelectorImplMock();
        SObjectSelectorImplMock objectSelector = new SObjectSelectorImplMock();
        DossierCreationService dossierCreationService = new DossierCreationService(dossierSelector, dossierPhaseInfoSelector, objectSelector);

        Contact contact = new Contact(Id = fflib_IDGenerator.generate(Contact.SObjectType));
        dossierCreationService.createDossiersAndUpdateDossierFields(new Map<Id, SObject>{contact.Id => contact}, DossierConstants.LookupType.CONTACT);
        
        System.assertEquals(1, dossierSelector.dmlTracker.recordsInserted, 'Expected 1 dossier to be inserted');
        System.assertEquals(1, dossierPhaseInfoSelector.dmlTracker.recordsInserted, 'Expected 1 phase info to be inserted');
        System.assertEquals(1, objectSelector.dmlTracker.recordsUpdated, 'Expected 1 contact to be updated');
    }

    @isTest
    static void testCreateDossiersPlacement() {
        DossierSelectorImplMock dossierSelector = new DossierSelectorImplMock();
        DossierPhaseInfoSelectorImplMock dossierPhaseInfoSelector = new DossierPhaseInfoSelectorImplMock();
        SObjectSelectorImplMock objectSelector = new SObjectSelectorImplMock();
        DossierCreationService dossierCreationService = new DossierCreationService(dossierSelector, dossierPhaseInfoSelector, objectSelector);
        
        Placement__c placement = new Placement__c(Id = fflib_IDGenerator.generate(Placement__c.SObjectType));
        dossierCreationService.createDossiersAndUpdateDossierFields(new Map<Id, SObject>{placement.Id => placement}, DossierConstants.LookupType.PLACEMENT);
        
        System.assertEquals(1, dossierSelector.dmlTracker.recordsInserted, 'Expected 1 dossier to be inserted');
        System.assertEquals(1, dossierPhaseInfoSelector.dmlTracker.recordsInserted, 'Expected 1 phase info to be inserted');
        System.assertEquals(1, objectSelector.dmlTracker.recordsUpdated, 'Expected 1 placement to be updated'); 
    }

    @isTest
    static void testAssignAccountPhaseInfos() {
        Dossier__c dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier_phase_info__c phaseInfo1 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        Dossier_phase_info__c phaseInfo2 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        Dossier_phase_info__c phaseInfo3 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        Dossier_phase_info__c phaseInfo4 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        DossierCreationService dossierCreationService = new DossierCreationService();
        dossierCreationService.assignAccountPhaseInfos(dossier, new List<Dossier_phase_info__c>{phaseInfo1, phaseInfo2, phaseInfo3, phaseInfo4}, 0);

        System.assertEquals(phaseInfo1.Id, dossier.Dossier_phase_info_broker__c, 'Broker phase info should be assigned');
        System.assertEquals(phaseInfo2.Id, dossier.Dossier_phase_info_vendor__c, 'Vendor phase info should be assigned');
        System.assertEquals(phaseInfo3.Id, dossier.Dossier_phase_info_customer__c, 'Customer phase info should be assigned');
        System.assertEquals(phaseInfo4.Id, dossier.Dossier_phase_info_margin_only__c, 'Margin phase info should be assigned');
    }

    @isTest
    static void testAssignContactPhaseInfos() {
        Dossier__c dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
        );
        
        Dossier_phase_info__c phaseInfo = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        DossierCreationService dossierCreationService = new DossierCreationService();
        dossierCreationService.assignContactPhaseInfos(dossier, new List<Dossier_phase_info__c>{phaseInfo}, 0);

        System.assertEquals(phaseInfo.Id, dossier.Dossier_phase_info_professional__c);
    }

    @isTest
    static void testAssignPlacementPhaseInfos() {
        Dossier__c dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        Dossier_phase_info__c phaseInfo = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        DossierCreationService dossierCreationService = new DossierCreationService();
        dossierCreationService.assignPlacementPhaseInfos(dossier, new List<Dossier_phase_info__c>{phaseInfo}, 0);

        System.assertEquals(phaseInfo.Id, dossier.Dossier_phase_info_placement__c);
    }
    
    @isTest
    static void testAssignPhaseInfosToDossiers() {
        Dossier__c dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Account__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Dossier_phase_info__c phaseInfo1 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        Dossier_phase_info__c phaseInfo2 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        Dossier_phase_info__c phaseInfo3 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        Dossier_phase_info__c phaseInfo4 = new Dossier_phase_info__c(Id = fflib_IDGenerator.generate(Dossier_phase_info__c.SObjectType));
        DossierCreationService dossierCreationService = new DossierCreationService();
        dossierCreationService.assignPhaseInfosToDossiers(new List<Dossier__c>{dossier}, new List<Dossier_phase_info__c>{phaseInfo1, phaseInfo2, phaseInfo3, phaseInfo4}, DossierConstants.LookupType.ACCOUNT);

        System.assertEquals(phaseInfo1.Id, dossier.Dossier_phase_info_broker__c);
        System.assertEquals(phaseInfo2.Id, dossier.Dossier_phase_info_vendor__c);
        System.assertEquals(phaseInfo3.Id, dossier.Dossier_phase_info_customer__c);
        System.assertEquals(phaseInfo4.Id, dossier.Dossier_phase_info_margin_only__c);
        dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType)
        );

        dossierCreationService.assignPhaseInfosToDossiers(new List<Dossier__c>{dossier}, new List<Dossier_phase_info__c>{phaseInfo1}, DossierConstants.LookupType.CONTACT);
        System.assertEquals(phaseInfo1.Id, dossier.Dossier_phase_info_professional__c);

        dossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        dossierCreationService.assignPhaseInfosToDossiers(new List<Dossier__c>{dossier}, new List<Dossier_phase_info__c>{phaseInfo1}, DossierConstants.LookupType.PLACEMENT);
        System.assertEquals(phaseInfo1.Id, dossier.Dossier_phase_info_placement__c);
    }

    @isTest
    static void testGetFactor() {
        DossierCreationService dossierCreationService = new DossierCreationService();
        System.assertEquals(DossierConstants.NUM_PHASE_INFOS_PER_ACCOUNT, dossierCreationService.getFactor(DossierConstants.LookupType.ACCOUNT));
        System.assertEquals(DossierConstants.NUM_PHASE_INFOS_PER_PROFESSIONAL, dossierCreationService.getFactor(DossierConstants.LookupType.CONTACT));
        System.assertEquals(DossierConstants.NUM_PHASE_INFOS_PER_PLACEMENT, dossierCreationService.getFactor(DossierConstants.LookupType.PLACEMENT));
    }
    
    @isTest
    static void testGetDossiersToCreate() {
        DossierCreationService dossierCreationService = new DossierCreationService();
        Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
        Id contactId = fflib_IDGenerator.generate(Contact.SObjectType);
        Id placementId = fflib_IDGenerator.generate(Placement__c.SObjectType);

        List<Dossier__c> dossiers = dossierCreationService.getDossiersToCreate(new Set<Id>{accountId}, DossierConstants.LookupType.ACCOUNT);
        System.assertEquals(1, dossiers.size(), 'Expected 1 dossier to be created');
        System.assertEquals(accountId, dossiers[0].Account__c, 'Expected dossier to be created for account');

        dossiers = dossierCreationService.getDossiersToCreate(new Set<Id>{contactId}, DossierConstants.LookupType.CONTACT);
        System.assertEquals(1, dossiers.size(), 'Expected 1 dossier to be created');
        System.assertEquals(contactId, dossiers[0].Professional__c, 'Expected dossier to be created for contact');

        dossiers = dossierCreationService.getDossiersToCreate(new Set<Id>{placementId}, DossierConstants.LookupType.PLACEMENT);
        System.assertEquals(1, dossiers.size(), 'Expected 1 dossier to be created');
        System.assertEquals(placementId, dossiers[0].NPlacement__c, 'Expected dossier to be created for placement');
    }
}