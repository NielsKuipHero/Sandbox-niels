@istest
public class SendWelkomstMailControllerTest {
    @istest
    public static void testReturnStringSpecificatieZZPActief(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Leverancierstype__c = 'ZZP-er';
        inkRel.Status__c = 'Actief';
        inkrel.Adres__City__s = 'Hoorn';
        inkrel.Adres__Street__s = 'Veemark 6';
        inkrel.Adres__PostalCode__s = '1655AB';
        inkrel.NEN_Code__c = 'Anders';
        insert inkRel;

        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        u.Email = 'test@test.com';
        u.Phone = '0612345678';
        insert u;

        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        placement.Actie__c = 'Gereed maken';
        placement.Inkooprelatie__c = inkrel.id;
        placement.Contract_Manager__c = u.id;
        placement.Reiskosten__c = 'Ja';
        placement.Reiskosten_Bedrag__c = 0.19;
        insert placement;

        Test.startTest();
        MailController.Wrapper returnWrapper = SendWelkomstMailController.returnString(placement.id, u.id, 'Specificatie');
        Test.stopTest();

        System.assert(returnWrapper.body != null);
    }

    @istest
    public static void testReturnStringSpecificatieZZPActiefBroker(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Leverancierstype__c = 'ZZP-er';
        inkRel.Status__c = 'Actief';
        inkrel.Adres__City__s = 'Hoorn';
        inkrel.Adres__Street__s = 'Veemark 6';
        inkrel.Adres__PostalCode__s = '1655AB';
        inkrel.NEN_Code__c = 'Anders';
        insert inkRel;

        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        u.Email = 'test@test.com';
        u.Phone = '0612345678';
        insert u;

        Id brokerPlaatsingRecordTypeId = Schema.SObjectType.cxsrec__Placement__c.getRecordTypeInfosByName().get('Broker plaatsing').getRecordTypeId();
        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        placement.Actie__c = 'Gereed maken';
        placement.RecordTypeId = brokerPlaatsingRecordTypeId;
        placement.Inkooprelatie__c = inkrel.id;
        placement.Contract_Manager__c = u.id;
        insert placement;

        Test.startTest();
        MailController.Wrapper returnWrapper = SendWelkomstMailController.returnString(placement.id, u.id, 'Specificatie');
        Test.stopTest();

        System.assert(returnWrapper.body != null);

    }

    @istest
    public static void testReturnStringWelkomstZZPActief(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Leverancierstype__c = 'ZZP-er';
        inkRel.Status__c = 'Actief';
        inkrel.Adres__City__s = 'Hoorn';
        inkrel.Adres__Street__s = 'Veemark 6';
        inkrel.Adres__PostalCode__s = '1655AB';
        inkrel.NEN_Code__c = 'Anders';
        insert inkRel;

        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        u.Email = 'test@test.com';
        u.Phone = '0612345678';
        insert u;


        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        placement.Actie__c = 'Gereed maken';
        placement.Inkooprelatie__c = inkRel.id;
        placement.Contract_Manager__c = u.id;
        insert placement;

        Test.startTest();
        MailController.Wrapper returnWrapper = SendWelkomstMailController.returnString(placement.id, u.id, 'Welkomst');
        Test.stopTest();

        System.assert(returnWrapper.body != null);
    }

    @istest
    public static void testReturnStringWelkomstZZPActiefbroker(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Leverancierstype__c = 'ZZP-er';
        inkRel.Status__c = 'Actief';
        inkrel.Adres__City__s = 'Hoorn';
        inkrel.Adres__Street__s = 'Veemark 6';
        inkrel.Adres__PostalCode__s = '1655AB';
        inkrel.NEN_Code__c = 'Anders';
        insert inkRel;

        User u = TestDataFactory.getSimpleUser();
        u.FirstName = 'test';
        u.LastName = 'test';
        u.Email = 'test@test.com';
        u.Phone = '0612345678';
        insert u;

        Id brokerPlaatsingRecordTypeId = Schema.SObjectType.cxsrec__Placement__c.getRecordTypeInfosByName().get('Broker plaatsing').getRecordTypeId();
        cxsrec__Placement__c placement = TestDataFactory.getCompletePlacement();
        placement.Actie__c = 'Gereed maken';
        placement.RecordTypeId = brokerPlaatsingRecordTypeId;
        placement.Inkooprelatie__c = inkRel.id;
        placement.Contract_Manager__c = u.id;
        insert placement;

        Test.startTest();
        MailController.Wrapper returnWrapper = SendWelkomstMailController.returnString(placement.id, u.id, 'Welkomst');
        Test.stopTest();

        System.assert(returnWrapper.body != null);

    }
    

    @istest
    public static void testSendEmail(){
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        placement.Contact_Welkomstmail_Email__c = 'test@test.com';
        insert placement;
    
        Test.startTest();
        SendWelkomstMailController.sendEmail('Testbody', true, placement.id, 'test@test.com', 'Specificatie', new List<String>(), new List<Contentversion>(), null, null);
        Test.stopTest();
    }
}