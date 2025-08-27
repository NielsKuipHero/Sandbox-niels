@isTest
public with sharing class PlacementEmailServiceTest {
    @TestSetup 
    static void setupUser() {
        TestDataFactory.getContractsUser('contracts@hero.eu.invalid');
    }

    @isTest
    static void testSelectTemplate() {
        PlacementEmailService service = new PlacementEmailService();
        System.assertEquals(service.selectTemplate(true, 'Vendor'), 'Welcome_email_known_vendor_1747202791088', 'Should return known vendor template');
        System.assertEquals(service.selectTemplate(false, 'Vendor'), 'Welcome_email_new_vendor_1747202769665', 'Should return new vendor template');
        System.assertEquals(service.selectTemplate(true, PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR), 'Welcome_email_known_professional_1747202708299', 'Should return known professional template');
        System.assertEquals(service.selectTemplate(false, PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR), 'Welcome_email_new_professional_1747203007785', 'Should return new professional template');
    }

    @isTest
    static void testGetWelcomeEmailConfigurations() {
        Map<String, EmailTemplate> templatesByDeveloperName = new Map<String, EmailTemplate>{
            'Welcome_email_known_vendor_1747202791088' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_known_vendor_1747202791088'),
            'Welcome_email_new_vendor_1747202769665' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_new_vendor_1747202769665'),
            'Welcome_email_known_professional_1747202708299' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_known_professional_1747202708299'),
            'Welcome_email_new_professional_1747203007785' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_new_professional_1747203007785')
        };

        Id orgWideEmailAddressId = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType);
        Map<String, OrgWideEmailAddress> orgWideEmailsByAddress = new Map<String, OrgWideEmailAddress>{
            'contacts@hero.com' => new OrgWideEmailAddress(Id = orgWideEmailAddressId, Address = 'contacts@hero.com')
        };
        EmailSelector emailSelector = new EmailSelectorImplMock(templatesByDeveloperName, orgWideEmailsByAddress);

        PortalSelectorImplMock portalSelectorMock = new PortalSelectorImplMock();
        portalSelectorMock.setActivePortalContactIds(new Set<Id>());

        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor_contact__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Placement_vendor_relation__c = PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR,
            Timestamp_welcome_email_sent__c = null
        );

        PlacementSelector placementSelectorInstance = new PlacementSelectorImplMock(new List<Placement__c>{placement});

        PlacementEmailService service = new PlacementEmailService(placementSelectorInstance, emailSelector, portalSelectorMock);

        List<EmailService.EmailConfiguration> configurations = service.getWelcomeEmailConfigurations(new List<Placement__c>{placement}, new OrgWideEmailAddress(Id = orgWideEmailAddressId, Address = 'contacts@hero.com'));
        System.assertEquals(configurations.size(), 1);

        System.assertEquals(configurations[0].templateDeveloperName, 'Welcome_email_new_professional_1747203007785');
        System.assertEquals(configurations[0].toContactId, placement.Vendor_contact__c);
        System.assertEquals(configurations[0].orgWideEmail.Id, orgWideEmailAddressId);
    }

    @isTest
    static void testSendWelcomeEmail() {
        User u = [SELECT Id FROM User WHERE Email = 'contracts@hero.eu.invalid'];

        Map<String, EmailTemplate> templatesByDeveloperName = new Map<String, EmailTemplate>{
            'Welcome_email_known_vendor_1747202791088' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_known_vendor_1747202791088'),
            'Welcome_email_new_vendor_1747202769665' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_new_vendor_1747202769665'),
            'Welcome_email_known_professional_1747202708299' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_known_professional_1747202708299'),
            'Welcome_email_new_professional_1747203007785' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Welcome_email_new_professional_1747203007785')
        };

        Id orgWideEmailAddressId = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType);
        Map<String, OrgWideEmailAddress> orgWideEmailsByAddress = new Map<String, OrgWideEmailAddress>{
            'contacts@hero.com' => new OrgWideEmailAddress(Id = orgWideEmailAddressId, Address = 'contacts@hero.com')
        };
        EmailSelector emailSelector = new EmailSelectorImplMock(templatesByDeveloperName, orgWideEmailsByAddress);

        PortalSelectorImplMock portalSelectorMock = new PortalSelectorImplMock();
        Id vendorContactId = fflib_IDGenerator.generate(Contact.SObjectType);
        portalSelectorMock.setActivePortalContactIds(new Set<Id>());

        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor_contact__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Placement_vendor_relation__c = 'Vendor',
            Timestamp_welcome_email_sent__c = null
        );

        PlacementSelector placementSelectorInstance = new PlacementSelectorImplMock(new List<Placement__c>{placement});

        PlacementEmailService service = new PlacementEmailService(placementSelectorInstance, emailSelector, portalSelectorMock);

        System.runAs(u) {
            service.sendWelcomeEmail(new List<Placement__c>{placement});
        }

        System.assertEquals(service.emailService.emailInvocations, 1, 'Email should be sent');
    }

    @isTest
    static void testGetUpdatedPlacements() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor_contact__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Placement_vendor_relation__c = 'Vendor',
            Timestamp_welcome_email_sent__c = null
        );

        List<Placement__c> placements = new List<Placement__c>{placement};
        PlacementEmailService service = new PlacementEmailService();

        Test.startTest();
        List<Placement__c> updatedPlacements = service.getPlacementsToUpdate(placements);
        Test.stopTest();

        System.assertEquals(updatedPlacements.size(), 1);
        System.assertNotEquals(updatedPlacements[0].Timestamp_welcome_email_sent__c, null);
    }
}