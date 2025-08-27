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
private class PortalEmailServiceTest {

    @isTest
    static void testGetVendorActivationEmailConfigurations() {
        Map<String, EmailTemplate> templatesByDeveloperName = new Map<String, EmailTemplate>{
            'Portal_activation_welcome_email_vendor_1746538037347' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Portal_activation_welcome_email_vendor_1746538037347')
        };

        Id orgWideEmailAddressId = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType);
        Map<String, OrgWideEmailAddress> orgWideEmailsByAddress = new Map<String, OrgWideEmailAddress>{
            'contracts@hero.eu' => new OrgWideEmailAddress(Id = orgWideEmailAddressId, Address = 'contracts@hero.eu')
        };
        EmailSelector emailSelector = new EmailSelectorImplMock(templatesByDeveloperName, orgWideEmailsByAddress);

        Account account = new Account(Name = 'Test Account', Id = fflib_IDGenerator.generate(Account.SObjectType));
        account.Point_of_contact_contracting__c = fflib_IDGenerator.generate(Contact.SObjectType);

        PortalEmailService service = new PortalEmailService(emailSelector);

        List<EmailService.EmailConfiguration> configurations = service.getVendorActivationEmailConfigurations(new List<Account>{account});
        System.assertEquals(configurations.size(), 1);

        System.assertEquals(configurations[0].templateDeveloperName, 'Portal_activation_welcome_email_vendor_1746538037347');
        System.assertEquals(configurations[0].toContactId, account.Point_of_contact_contracting__c);
        System.assertEquals(configurations[0].orgWideEmail.Id, orgWideEmailAddressId);
    }

    @isTest
    static void testSendVendorActivationEmail() {
        Map<String, EmailTemplate> templatesByDeveloperName = new Map<String, EmailTemplate>{
            'Portal_activation_welcome_email_vendor_1746538037347' => new EmailTemplate(Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType), DeveloperName = 'Portal_activation_welcome_email_vendor_1746538037347')
        };

        Id orgWideEmailAddressId = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType);
        Map<String, OrgWideEmailAddress> orgWideEmailsByAddress = new Map<String, OrgWideEmailAddress>{
            'contracts@hero.eu' => new OrgWideEmailAddress(Id = orgWideEmailAddressId, Address = 'contracts@hero.eu')
        };
        EmailSelector emailSelector = new EmailSelectorImplMock(templatesByDeveloperName, orgWideEmailsByAddress);

        Account account = new Account(Name = 'Test Account', Id = fflib_IDGenerator.generate(Account.SObjectType));
        account.Point_of_contact_contracting__c = fflib_IDGenerator.generate(Contact.SObjectType);

        PortalEmailService service = new PortalEmailService(emailSelector);

        Test.startTest();
        service.sendVendorActivationEmail(new List<Account>{account});
        Test.stopTest();

        System.assertEquals(service.emailService.emailInvocations, 1, 'Email should be sent');
    }

}