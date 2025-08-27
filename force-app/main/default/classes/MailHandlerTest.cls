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
private class MailHandlerTest {
    @TestSetup
    static void setup() {
               
        EmailTemplate template = new EmailTemplate(
            Name = 'Test Template',
            DeveloperName = 'Test_Template',
            TemplateType = 'text',
            FolderId = UserInfo.getUserId(),
            IsActive = true
        );
        insert template;
    }

    @isTest
    static void testGetTemplateId() {
        Test.startTest();
        
        Id templateId = MailHandler.getTemplateId('Test Template');
        EmailTemplate template = [SELECT Id FROM EmailTemplate WHERE Name = 'Test Template' LIMIT 1];
        System.assertEquals(template.Id, templateId, 'Template ID should match');
        
        try {
            MailHandler.getTemplateId('Non Existent Template');
            System.assert(false, 'Should have thrown exception');
        } catch(MailHandler.MailHandlerException e) {
            System.assertEquals('Template not found: Non Existent Template', e.getMessage());
        }
        
        EmailTemplate template2 = new EmailTemplate(
            Name = 'Test Template',
            DeveloperName = 'Test_Template_2', 
            TemplateType = 'text',
            FolderId = UserInfo.getUserId(),
            IsActive = true
        );
        insert template2;
        
        try {
            MailHandler.getTemplateId('Test Template');
            System.assert(false, 'Should have thrown exception');
        } catch(MailHandler.MailHandlerException e) {
            System.assertEquals('Multiple templates found for: Test Template', e.getMessage());
        }
        
        Test.stopTest();
    }

    @isTest
    static void testCreateAttachment() {
        String fileName = 'test.txt';
        String content = 'Test content';
        Blob fileContent = Blob.valueOf(content);
        String contentType = 'text/plain';
        
        Test.startTest();
        
        Messaging.EmailFileAttachment attachment = MailHandler.createAttachment(fileName, fileContent, contentType);
        System.assertEquals(fileName, attachment.getFileName(), 'File name should match');
        System.assertEquals(fileContent, attachment.getBody(), 'File content should match');
        System.assertEquals(contentType, attachment.getContentType(), 'Content type should match');
        
        Messaging.EmailFileAttachment attachmentNoType = MailHandler.createAttachment(fileName, fileContent, null);
        System.assertEquals(fileName, attachmentNoType.getFileName(), 'File name should match');
        System.assertEquals(fileContent, attachmentNoType.getBody(), 'File content should match');
        System.assertEquals(null, attachmentNoType.getContentType(), 'Content type should be null');
        
        Test.stopTest();
    }

    @isTest
    static void testSendSimpleEmail() {
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com'
        );
        insert contact;

        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        insert placement;

        List<String> toAddresses = new List<String>{'test@example.com'};
        String subject = 'Test Subject';
        String htmlBody = 'Test Body';
        
        Id targetObjectId = contact.Id;
        Id whatId = placement.Id;

        Test.startTest();

        MailHandler handler = new MailHandler();

        try {
            handler.sendSimpleEmail(toAddresses, subject, htmlBody);
        } catch(MailHandler.MailHandlerException e) {
        }

        try {
            handler.sendSimpleEmail(targetObjectId, whatId, subject, htmlBody);
        } catch(MailHandler.MailHandlerException e) {
        }

        try {
            MailHandler handlerWithOrgWide = new MailHandler('contracts@hero.eu');
            handlerWithOrgWide.sendSimpleEmail(toAddresses, subject, htmlBody);
        } catch(MailHandler.MailHandlerException e) {
        }

        Test.stopTest();
    }

    @isTest
    static void testCreateEmail() {
        
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com'
        );
        insert contact;

        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        insert placement;

        Dossier_item__c dossierItem = TestDataFactory.getCompleteDossierItem();
        insert dossierItem;

        EmailTemplate template = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Test_Template'];

        MailHandler.EmailConfig config = new MailHandler.EmailConfig();
        config.templateId = template.Id;
        config.targetObjectId = contact.Id;
        config.whatId = dossierItem.Id;

        MailHandler handler = new MailHandler();
        Messaging.SingleEmailMessage email = handler.createEmail(config);

        System.assertEquals(template.Id, email.getTemplateId(), 'Template ID should match');
        System.assertEquals(contact.Id, email.getTargetObjectId(), 'Target Object ID should match');
        System.assertEquals(dossierItem.Id, email.getWhatId(), 'What ID should match');

        config = new MailHandler.EmailConfig();
        config.toAddresses.add('test@example.com');
        config.subject = 'Test Subject';
        config.htmlBody = 'Test Body';

        Test.startTest();
        email = handler.createEmail(config);
        System.assertEquals('Test Subject', email.getSubject(), 'Subject should match');
        System.assertEquals('Test Body', email.getHtmlBody(), 'HTML Body should match');
        System.assertEquals(new List<String>{'test@example.com'}, email.getToAddresses(), 'To addresses should match');
        Test.stopTest();
    }
}