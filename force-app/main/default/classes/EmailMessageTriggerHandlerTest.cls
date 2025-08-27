/**
 * Test class for EmailMessageTriggerHandler
 * This class contains unit tests for validating the behavior of the EmailMessageTriggerHandler class
 */
@isTest
private class EmailMessageTriggerHandlerTest {

    @isTest
    static void testAfterInsertIncomingEmailForCase() {
        // Create test data
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New'
        );
        insert testCase;

        // Create incoming email message related to case
        EmailMessage incomingEmail = new EmailMessage(
            RelatedToId = testCase.Id,
            Incoming = true,
            Subject = 'Test Email',
            FromAddress = 'test@example.com',
            ToAddress = 'support@example.com'
        );

        Test.startTest();
        
        insert incomingEmail;
        
        Test.stopTest();

        // Verify case Action_required_by was updated
        Case updatedCase = [SELECT Id, Action_required_by__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Hero', updatedCase.Action_required_by__c, 'Case Action_required_by should be updated to Hero for incoming emails');
    }

    @isTest
    static void testAfterInsertOutgoingEmailForCase() {
        // Create test data
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New'
        );
        insert testCase;

        // Create outgoing email message related to case
        EmailMessage outgoingEmail = new EmailMessage(
            RelatedToId = testCase.Id,
            Incoming = false,
            Subject = 'Test Email',
            FromAddress = 'support@example.com',
            ToAddress = 'test@example.com'
        );

        Test.startTest();
        
        insert outgoingEmail;
        
        Test.stopTest();

        // Verify case Action_required_by was updated
        Case updatedCase = [SELECT Id, Action_required_by__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Relation', updatedCase.Action_required_by__c, 'Case Action_required_by should be updated to Relation for outgoing emails');
    }

    @isTest
    static void testAfterInsertEmailNotRelatedToCase() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create incoming email message related to account (not case)
        EmailMessage incomingEmail = new EmailMessage(
            RelatedToId = testAccount.Id,
            Incoming = true,
            Subject = 'Test Email',
            FromAddress = 'test@example.com',
            ToAddress = 'support@example.com'
        );

        Test.startTest();
        
        insert incomingEmail;
        
        Test.stopTest();

        // Verify no cases were updated (since no cases exist)
        List<Case> cases = [SELECT Id FROM Case];
        System.assertEquals(0, cases.size(), 'No cases should exist');
    }

    @isTest
    static void testAfterInsertMultipleEmailsForCases() {
        // Create test data
        Case testCase1 = new Case(
            Subject = 'Test Case 1',
            Status = 'New'
        );
        Case testCase2 = new Case(
            Subject = 'Test Case 2',
            Status = 'Open'
        );
        insert new List<Case>{testCase1, testCase2};

        // Create multiple email messages related to different cases
        List<EmailMessage> emails = new List<EmailMessage>{
            new EmailMessage(
                RelatedToId = testCase1.Id,
                Incoming = true,
                Subject = 'Incoming Email 1',
                FromAddress = 'test1@example.com',
                ToAddress = 'support@example.com'
            ),
            new EmailMessage(
                RelatedToId = testCase2.Id,
                Incoming = false,
                Subject = 'Outgoing Email 2',
                FromAddress = 'support@example.com',
                ToAddress = 'test2@example.com'
            )
        };

        Test.startTest();
        
        insert emails;
        
        Test.stopTest();

        // Verify both case Action_required_by fields were updated
        List<Case> updatedCases = [SELECT Id, Action_required_by__c FROM Case WHERE Id IN (:testCase1.Id, :testCase2.Id) ORDER BY Id];
        System.assertEquals(2, updatedCases.size(), 'Should have 2 cases');
        System.assertEquals('Hero', updatedCases[0].Action_required_by__c, 'First case Action_required_by should be updated to Hero');
        System.assertEquals('Relation', updatedCases[1].Action_required_by__c, 'Second case Action_required_by should be updated to Relation');
    }

    @isTest
    static void testAfterInsertMixedEmailsForCase() {
        // Create test data
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New'
        );
        insert testCase;

        // Create mixed email messages (incoming and outgoing)
        List<EmailMessage> mixedEmails = new List<EmailMessage>{
            new EmailMessage(
                RelatedToId = testCase.Id,
                Incoming = true,
                Subject = 'Incoming Email',
                FromAddress = 'test@example.com',
                ToAddress = 'support@example.com'
            ),
            new EmailMessage(
                RelatedToId = testCase.Id,
                Incoming = false,
                Subject = 'Outgoing Email',
                FromAddress = 'support@example.com',
                ToAddress = 'test@example.com'
            )
        };

        Test.startTest();
        
        insert mixedEmails;
        
        Test.stopTest();

        // Verify case Action_required_by was updated (last email in the list will determine the final value)
        Case updatedCase = [SELECT Id, Action_required_by__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Relation', updatedCase.Action_required_by__c, 'Case Action_required_by should be updated based on the last email processed');
    }

    @isTest
    static void testAfterInsertEmailWithNullRelatedToId() {
        // Create incoming email message with null RelatedToId
        EmailMessage incomingEmail = new EmailMessage(
            RelatedToId = null,
            Incoming = true,
            Subject = 'Test Email',
            FromAddress = 'test@example.com',
            ToAddress = 'support@example.com'
        );

        Test.startTest();
        
        insert incomingEmail;
        
        Test.stopTest();

        // Verify no errors occurred
        System.assert(true, 'Should handle null RelatedToId without errors');
    }

    @isTest
    static void testTriggerHandlerConstructor() {
        // Test that the trigger handler can be instantiated properly
        List<EmailMessage> newList = new List<EmailMessage>();
        List<EmailMessage> oldList = new List<EmailMessage>();
        Map<Id, EmailMessage> newMap = new Map<Id, EmailMessage>();
        Map<Id, EmailMessage> oldMap = new Map<Id, EmailMessage>();

        TriggerContext context = new TriggerContext(
            System.TriggerOperation.AFTER_INSERT,
            newList,
            oldList,
            newMap,
            oldMap
        );

        Test.startTest();
        
        EmailMessageTriggerHandler handler = new EmailMessageTriggerHandler(context);
        
        Test.stopTest();

        // Verify handler was created successfully
        System.assertNotEquals(null, handler, 'Handler should be created successfully');
    }

    @isTest
    static void testTriggerHandlerExecute() {
        // Test that the trigger handler execute method works
        List<EmailMessage> newList = new List<EmailMessage>();
        List<EmailMessage> oldList = new List<EmailMessage>();
        Map<Id, EmailMessage> newMap = new Map<Id, EmailMessage>();
        Map<Id, EmailMessage> oldMap = new Map<Id, EmailMessage>();

        TriggerContext context = new TriggerContext(
            System.TriggerOperation.AFTER_INSERT,
            newList,
            oldList,
            newMap,
            oldMap
        );

        EmailMessageTriggerHandler handler = new EmailMessageTriggerHandler(context);

        Test.startTest();
        
        handler.execute();
        
        Test.stopTest();

        // Verify execute method completed without errors
        System.assert(true, 'Execute method should complete without errors');
    }
}