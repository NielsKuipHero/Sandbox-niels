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
/**
 * Test class for EmailService
 */
@isTest
private class EmailServiceTest {
    @isTest(SeeAllData=true)
    static void testSendSingleEmail() {
        // Create test data
        Contact testContact = TestDataFactory.getContact();
        insert testContact;
        Account testAccount = new Account();
        testAccount.Name = 'Test Account' + String.valueOf(Math.random());
        insert testAccount;
        EmailTemplate testTemplate = [SELECT DeveloperName FROM EmailTemplate WHERE Name = 'Welcome email' LIMIT 1];
        
        // Create email configuration
        EmailService.EmailAttachment attachment = new EmailService.EmailAttachment(
            'test.txt', 
            Blob.valueOf('Test attachment content'), 
            'text/plain'
        );
        
        EmailService.EmailConfiguration config = 
            new EmailService.EmailConfiguration(testTemplate.DeveloperName, testContact.Id, testAccount.Id);
        config.addAttachment(attachment);

        EmailSelector selector = new EmailSelectorImpl();
        EmailService service = new EmailService(selector);

        Integer sentEmails = 0;
        Test.startTest();

        service.sendEmail(config);

        sentEmails = service.emailInvocations;
        Test.stopTest();

        System.assertEquals(1, sentEmails, 'Email should be sent');
    }
    
    @isTest(SeeAllData=true)
    static void testSendMultipleEmails() {
        // Create test contacts and accounts
        Contact contact1 = TestDataFactory.getContact();
        Contact contact2 = TestDataFactory.getContact();
        insert contact1;
        insert contact2;
        
        Account account1 = new Account();
        account1.Name = 'Test Account 1' + String.valueOf(Math.random());
        Account account2 = new Account();
        account2.Name = 'Test Account 2' + String.valueOf(Math.random());
        insert account1;
        insert account2;
        
        EmailTemplate testTemplate = [SELECT DeveloperName FROM EmailTemplate WHERE Name = 'Welcome email' LIMIT 1];
        
        // Create email configurations
        EmailService.EmailConfiguration config1 = 
            new EmailService.EmailConfiguration(testTemplate.DeveloperName, contact1.Id, account1.Id);
            
        EmailService.EmailConfiguration config2 = 
            new EmailService.EmailConfiguration(testTemplate.DeveloperName, contact2.Id, account2.Id);
        
        // Add an attachment to one config
        EmailService.EmailAttachment attachment = new EmailService.EmailAttachment(
            'test.txt', 
            Blob.valueOf('Test attachment content'), 
            'text/plain'
        );
        config1.addAttachment(attachment);
        
        // Add multiple attachments to the other config
        List<EmailService.EmailAttachment> attachments = new List<EmailService.EmailAttachment>{
            new EmailService.EmailAttachment(
                'test2.txt', 
                Blob.valueOf('Another test attachment'), 
                'text/plain'
            ),
            new EmailService.EmailAttachment(
                'test3.pdf', 
                Blob.valueOf('PDF content'), 
                'application/pdf'
            )
        };
        config2.addAttachments(attachments);
        
        Integer sentEmails = 0;
        Test.startTest();
        EmailService service = new EmailService(new EmailSelectorImplMock(new Map<String, EmailTemplate>{testTemplate.DeveloperName => testTemplate}, new Map<String, OrgWideEmailAddress>{'contracts@hero.eu' => new OrgWideEmailAddress(Id = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType))}));
        service.sendEmails(new List<EmailService.EmailConfiguration>{config1, config2});
        sentEmails = service.emailInvocations;
        Test.stopTest();

        System.assertEquals(1, sentEmails, 'Emails should be sent');
    }
    
    @isTest
    static void testGetEmailMessage() {
        // Create test data
        Contact testContact = TestDataFactory.getContact();
        Account testAccount = new Account();
        testAccount.Name = 'Test Account' + String.valueOf(Math.random());
        EmailTemplate testTemplate = [SELECT DeveloperName FROM EmailTemplate WHERE Name = 'Welcome email' LIMIT 1];
        
        Test.startTest();
        
        // Create email configuration
        EmailService.EmailConfiguration config = 
            new EmailService.EmailConfiguration('Test_Template', testContact.Id, testAccount.Id);
            
        // Get the email message
        Messaging.SingleEmailMessage email = new EmailService(new EmailSelectorImplMock(new Map<String, EmailTemplate>{'Test_Template' => testTemplate}, new Map<String, OrgWideEmailAddress>{'contracts@hero.eu' => new OrgWideEmailAddress(Id = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType))})).getEmail(config);
        
        // Verify email was created correctly
        System.assertEquals(testTemplate.Id, email.getTemplateId(), 'Template ID should match');
        System.assertEquals(testContact.Id, email.getTargetObjectId(), 'Target object ID should match contact ID');
        System.assertEquals(testAccount.Id, email.getWhatId(), 'What ID should match account ID');
        
        Test.stopTest();
    }
    
    @isTest
    static void testEmailWithAttachments() {
        // Create test data
        Contact testContact = TestDataFactory.getContact();
        Account testAccount = TestDataFactory.getAccount();
        EmailTemplate testTemplate = [SELECT DeveloperName FROM EmailTemplate WHERE Name = 'Welcome email' LIMIT 1];
        
        Test.startTest();
        
        // Create email configuration with attachments
        EmailService.EmailConfiguration config = 
            new EmailService.EmailConfiguration('Test_Template', testContact.Id, testAccount.Id);
            
        // Add multiple attachments
        List<EmailService.EmailAttachment> attachments = new List<EmailService.EmailAttachment>{
            new EmailService.EmailAttachment(
                'test1.txt', 
                Blob.valueOf('First attachment'), 
                'text/plain'
            ),
            new EmailService.EmailAttachment(
                'test2.pdf', 
                Blob.valueOf('PDF content'), 
                'application/pdf'
            )
        };
        config.addAttachments(attachments);
        
        // Get the email message
        Messaging.SingleEmailMessage email = new EmailService(new EmailSelectorImplMock(new Map<String, EmailTemplate>{'Test_Template' => testTemplate}, new Map<String, OrgWideEmailAddress>{'contracts@hero.eu' => new OrgWideEmailAddress(Id = fflib_IDGenerator.generate(OrgWideEmailAddress.SObjectType))})).getEmail(config);
        
        // Verify attachments
        List<Messaging.EmailFileAttachment> emailAttachments = email.getFileAttachments();
        System.assertEquals(2, emailAttachments.size(), 'Should have 2 attachments');
        System.assertEquals('test1.txt', emailAttachments[0].getFileName(), 'First attachment filename should match');
        System.assertEquals('test2.pdf', emailAttachments[1].getFileName(), 'Second attachment filename should match');
        
        Test.stopTest();
    }

    private static EmailTemplate createMockEmailTemplate(String developerName) {
        // Since we can't create EmailTemplates in tests, we'll mock it using fflib
        EmailTemplate template = new EmailTemplate(
            Id = fflib_IDGenerator.generate(EmailTemplate.SObjectType),
            DeveloperName = developerName,
            Name = 'Test Template',
            Subject = 'Test Subject',
            Body = 'Test Body',
            HtmlValue = '<p>Test HTML Body</p>',
            FolderId = UserInfo.getUserId(), 
            RelatedEntityType = 'Account'
        );
        
        return template;
    }
}