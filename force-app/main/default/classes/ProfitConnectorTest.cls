@istest
public class ProfitConnectorTest {

    @istest
    public static void testCheckUpdateVerkooprelatieInProfit(){
        Verkooprelatie__c vrkRel = TestDataFactory.getVerkoopRelatie();
        vrkRel.Profit_Id__c = '1';
        insert vrkRel;

        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitConnector.executeProfitUpdateVerkooprelatieRequest(new List<Id>{vrkRel.Id});
        Test.stopTest();
    }

    @istest
    public static void testCheckUpdateInkooprelatieInProfit(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Profit_Id__c = '1';
        insert inkRel;

        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitConnector.executeProfitUpdateInkooprelatieRequest(new List<Id>{inkRel.Id});
        Test.stopTest();
    }

    @istest
    public static void testSendToProfitUpdate(){
        cxsrec__Placement__c p = TestDataFactory.getCompletePlacement();
        p.Profit_Id__c = '1';
        insert p;

        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitConnector.executeProfitUpdateProjectRequest(new List<Id>{p.Id});
        Test.stopTest();
    }

    @istest 
    public static void testProfitConnector(){
        Account acc = TestDataFactory.getSimpleAccount();
        acc.Name = 'Test Account';
        insert acc;

        List<Contact> contactList = new List<Contact>();
        Contact c1 = TestDataFactory.getSimpleContact(acc.id);
        c1.LastName = 'test';
        contactList.add(c1);

        Contact c2 = TestDataFactory.getSimpleContact(acc.id);
        c2.LastName = 'test';
        contactList.add(c2);

        Contact c3 = TestDataFactory.getSimpleContact(acc.id);
        c3.LastName = 'test';
        contactList.add(c3);

        Contact c4 = TestDataFactory.getSimpleContact(acc.id);
        c4.LastName = 'test';
        contactList.add(c4);

        Contact c5 = TestDataFactory.getSimpleContact(acc.id);
        c5.LastName = 'test';
        contactList.add(c5);

        insert contactList;

        //kandidaat maken;
        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        cxsrec__cxsJob_application__c application = TestDataFactory.getApplication(candi);
        insert application;

        Verkooprelatie__c verkoopRelatie = TestDataFactory.getVerkoopRelatie();
        verkoopRelatie.Name = 'test name';
        insert verkoopRelatie;

        Inkooprelatie__c inkoopRelatie = TestDataFactory.getInkooprelatie();
        inkoopRelatie.Name = 'Test inkoop Name';
        insert inkoopRelatie;

        cxsrec__Placement__c p = TestDataFactory.getPlacement();
        p.inschrijving__c = application.Id;
        p.Inkooprelatie__c = inkoopRelatie.Id;
        p.Verkooprelatie__c = verkoopRelatie.Id;
        p.HERO_Billed_rate_per_hour_placement__c = 100;
        p.HERO_Hired_rate_per_hour_placement__c = 90;
        p.HERO_Hours_per_week_placement__c = 40;
        p.Opdrachtgever__c = verkoopRelatie.Id;
        p.cxsrec__Candidate__c = candi.Id;
        p.Inhurende_Manager__c = c1.Id;
        p.Goedkeurder_contract_opdrachtgever__c = c2.id;
        p.Tekenbevoegde_opdrachtgever__c = c5.id;
        p.Goedkeurder_contract_inhuur__c = c3.Id;
        p.Tekenbevoegde_inhuur__c = c4.Id;
        insert p;

        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitConnector.executeProfitNewProjectRequest(new List<Id>{p.Id});
        Test.stopTest(); 
    }

    @istest 
    public static void testProfitConnectorWithBroker(){
        Account acc = TestDataFactory.getSimpleAccount();
        acc.Name = 'Test Account';
        insert acc;

        //kandidaat maken;
        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        cxsrec__cxsJob_application__c application = TestDataFactory.getApplication(candi);
        insert application;

        Verkooprelatie__c verkoopRelatieBroker = TestDataFactory.getVerkoopRelatie();
        verkoopRelatieBroker.Name = 'Broker name';
        insert verkoopRelatieBroker;

        Verkooprelatie__c verkoopRelatieOpdrachtgever = TestDataFactory.getVerkoopRelatie();
        verkoopRelatieOpdrachtgever.Name = 'Opdrachtgever name';
        verkoopRelatieOpdrachtgever.Standaard_Broker__c = verkoopRelatieBroker.Id;
        insert verkoopRelatieOpdrachtgever;

        Inkooprelatie__c inkoopRelatie = TestDataFactory.getInkooprelatie();
        inkoopRelatie.Name = 'Test inkoop Name';
        insert inkoopRelatie;

        cxsrec__Placement__c p = TestDataFactory.getPlacement();
        p.inschrijving__c = application.Id;
        p.Inkooprelatie__c = inkoopRelatie.Id;
        p.Verkooprelatie__c = verkoopRelatieBroker.Id;
        p.HERO_Billed_rate_per_hour_placement__c = 100;
        p.HERO_Hired_rate_per_hour_placement__c = 90;
        p.HERO_Hours_per_week_placement__c = 40;
        p.Opdrachtgever__c = verkoopRelatieOpdrachtgever.Id;
        p.cxsrec__Candidate__c = candi.Id;
        insert p;

        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitConnector.executeProfitNewProjectRequest(new List<Id>{p.Id});
        Test.stopTest();

        
    }
}