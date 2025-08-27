@istest
public class MailControllerTest {

    @istest
    public static void testGetWrapperWelkomstAndSpecificatieMails(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Leverancierstype__c = 'ZZP-er';
        inkRel.Status__c = 'Actief';
        insert inkRel;

        Verkooprelatie__c verRel = TestDataFactory.getVerkoopRelatie();
        verRel.Specificatiemail_bijlagen__c = '';
        insert verRel;

        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        insert u;

        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.id);
        insert c;
        
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        placement.Actie__c = 'Gereed maken';
        placement.Inkooprelatie__c = inkRel.id;
        placement.Verkooprelatie__c = verRel.id;
        placement.cxsrec__Candidate__c = candi.id;
        placement.Contract_Manager__c = u.id;
        placement.HERO_Supplier_contact_placement__c = c.id;
        placement.Reiskosten__c = 'Ja';
        placement.Reiskosten_Bedrag__c = 0.19;
        insert placement;

        Mail_Template__mdt template = MailController.fetchMailTemplate('Test', null, null, null, null);
        List<Mail_Template_Part__mdt> mailTemplateParts = [SELECT Id, EqualsText__c, ObjectName__c, Fieldname__c, Text_To_Place__c, DeveloperName FROM Mail_Template_Part__mdt ORDER BY DeveloperName ASC];
    
        Test.startTest();
        MailController.Wrapper wrapper = MailController.getWrapperWelkomstAndSpecificatieMails('Specificatie', template, mailTemplateParts, placement, u);
        Test.stopTest();

        System.assert(wrapper != null);
    }

    @istest
    public static void testRequiredValues(){
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        placement.Inkooprelatie__r = null;
        placement.Verkooprelatie__r = null;
        placement.Contract_Manager__c = null;
        placement.Inkooprelatie__r = null;
        placement.HERO_Hired_rate_per_hour_placement__c = 0;
        MailController.Wrapper wrapper = new MailController.Wrapper();
        Test.startTest();
        MailController.Wrapper wrap = MailController.areRequiredFieldsInserted(placement, wrapper, 'Specificatie');
        Test.stopTest();
        System.assert (wrap.IsError = true);
    }
    @istest
    public static void testRequiredValuesWelkom(){
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        placement.Inkooprelatie__r = null;
        placement.Verkooprelatie__r = null;
        placement.Contract_Manager__c = null;
        placement.Inkooprelatie__r = null;
        placement.HERO_Hired_rate_per_hour_placement__c = 0;
        MailController.Wrapper wrapper = new MailController.Wrapper();
        Test.startTest();
        MailController.Wrapper wrap = MailController.areRequiredFieldsInserted(placement, wrapper, 'Welkomst');
        Test.stopTest();
        System.assert (wrap.IsError = true);
    }
    @istest
    public static void testRequiredValuesKlant(){
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        placement.Inkooprelatie__r = null;
        placement.Verkooprelatie__r = null;
        placement.Contract_Manager__c = null;
        placement.Inkooprelatie__r = null;
        placement.HERO_Hired_rate_per_hour_placement__c = 0;
        MailController.Wrapper wrapper = new MailController.Wrapper();
        Test.startTest();
        MailController.Wrapper wrap = MailController.areRequiredFieldsInserted(placement, wrapper, 'WelkomstKlant');
        Test.stopTest();
        System.assert (wrap.IsError = true);
    }
    
    @istest
    public static void welkomstKlantCompleteTest(){
        //vult getWrapperWelkomst met waardes die nodig zijn 
        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        insert u;

        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        insert placement;

        Mail_Template__mdt template = MailController.fetchMailTemplate('Test', 'Test', 'Test', 'Test', 'Test');
        List<Mail_Template_Part__mdt> mailTemplateParts = [SELECT Id, EqualsText__c, ObjectName__c, Fieldname__c, Text_To_Place__c, DeveloperName FROM Mail_Template_Part__mdt ORDER BY DeveloperName ASC];
        cxsrec__Placement__c placementToUse = SendWelkomstMailController.queryPlacement(mailTemplateParts, placement.id);
        Test.startTest();
        MailController.Wrapper wrapper = MailController.getWrapperWelkomstAndSpecificatieMails('WelkomstKlant', template, mailTemplateParts, placementToUse, u);
        Test.stopTest();

        //Kijkt of er wat in de email body zit
        System.assert(wrapper.body != null);
    }

    @istest
    public static void welkomstMailCompleteTest(){
        //vult getWrapperWelkomst met waardes die nodig zijn 
        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        insert u;

        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        insert placement;

        Mail_Template__mdt template = MailController.fetchMailTemplate('Test', 'Test', 'Test', 'Test', 'Test');
        List<Mail_Template_Part__mdt> mailTemplateParts = [SELECT Id, EqualsText__c, ObjectName__c, Fieldname__c, Text_To_Place__c, DeveloperName FROM Mail_Template_Part__mdt ORDER BY DeveloperName ASC];
        
        cxsrec__Placement__c placementToUse = SendWelkomstMailController.queryPlacement(mailTemplateParts, placement.id);
        
        Test.startTest();
        MailController.Wrapper wrapper = MailController.getWrapperWelkomstAndSpecificatieMails('Welkomst', template, mailTemplateParts, placementToUse, u);
        Test.stopTest();

        //Kijkt of er wat in de email body zit
        System.assert(wrapper.body != null);
    }

    @istest
    public static void specificatieCompleteTest(){
        //vult getWrapperWelkomst met waardes die nodig zijn 
        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        insert u;

        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        insert placement;

        Mail_Template__mdt template = MailController.fetchMailTemplate('Test', 'Test', 'Test', 'Test', 'Test');
        List<Mail_Template_Part__mdt> mailTemplateParts = [SELECT Id, EqualsText__c, ObjectName__c, Fieldname__c, Text_To_Place__c, DeveloperName FROM Mail_Template_Part__mdt ORDER BY DeveloperName ASC];

        cxsrec__Placement__c placementToUse = SendWelkomstMailController.queryPlacement(mailTemplateParts, placement.id);

        Test.startTest();
        MailController.Wrapper wrapper = MailController.getWrapperWelkomstAndSpecificatieMails('Specificatie', template, mailTemplateParts, placementToUse, u);
        Test.stopTest();

        //Kijkt of er wat in de email body zit
        System.assert(wrapper.body != null);
    }
    

    @istest
    public static void testFetchMailTemplate(){
        Test.startTest();
        Mail_Template__mdt template = MailController.fetchMailTemplate('Test', 'Test', 'Test', 'Test', 'Test');
        Test.stopTest();
        
        System.assert(template != null);
    }

    @istest
    public static void testFetchMailTemplateByString(){
        Test.startTest();
        Map<String, Mail_Template__mdt> templateMap = MailController.fetchMailTemplatesByFetchByString('Test', 'Test', 'Test', 'Test', 'Test');
        Test.stopTest();
        
        System.assert(templateMap != null);
    }
    @istest
    public static void testSendEmail(){
        Test.startTest();
            MailController.sendEmail(null, 'testBody', new List<String>{'test@test.com'}, null, null, LABEL.OrgWideEmailContracts, true, 'TestSubject', new List<String>(), new List<ContentVersion>());
        Test.stopTest();
    }

    @istest
    public static void testSendEmailWithoutSending(){
        Test.startTest();
            Messaging.SingleEmailMessage[] messagesToSend = MailController.createEmailWithoutSending(null, 'testBody', new List<String>{'test@test.com'}, null, null, LABEL.OrgWideEmailContracts, true, 'TestSubject', new List<String>(), new List<ContentVersion>());
        Test.stopTest();
    }
}