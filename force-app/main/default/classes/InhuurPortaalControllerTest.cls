@istest
public with sharing class InhuurPortaalControllerTest {
    


    @istest
    public static void testGetProjectRelatedToUser(){
        User u = TestDataFactory.getSimpleUser();
        u.Email = 'relatedUser@placement.com';
        insert u;

        Account acc = TestDataFactory.getAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        c.Portal_Access_Emails__c = 'relatedUser@placement.com';
        insert c;

        cxsrec__Placement__c pl = TestDataFactory.getPlacement();
        pl.Inhurende_manager__c = c.Id;
        insert pl;

        Test.startTest();
        InhuurPortaalController.WrapperProjectInfo pjInfo = InhuurPortaalController.getProjectRelatedToUser(u.id);
        Test.stopTest();

        System.assert(pjInfo.placements.size() == 1);
    }

    @istest
    public static void testUpdateProjectVerleng(){
        User u = TestDataFactory.getSimpleUser();
        u.Email = 'relatedUser@placement.com';
        insert u;

        Account acc = TestDataFactory.getAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        c.Portal_Access_Emails__c = 'relatedUser@placement.com';
        insert c;

        Placement__c pl = TestDataFactory.getNPlacement();
        pl.Hiring_manager__c = c.Id;
        insert pl;

        Test.startTest();
        String statusCode = InhuurPortaalController.updateProject(pl, String.valueOf(Date.today()),'verleng', 'test', 'test', 'test',  u.id);
        Test.stopTest();

        System.assert(statusCode == '200' || statusCode == null);
    } 

    @istest
    public static void testUpdateProjectWijzig(){
        User u = TestDataFactory.getSimpleUser();
        u.Email = 'relatedUser@placement.com';
        insert u;

        Account acc = TestDataFactory.getAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        c.Portal_Access_Emails__c = 'relatedUser@placement.com';
        insert c;

        Placement__c pl = TestDataFactory.getNPlacement();
        pl.Hiring_manager__c = c.Id;
        insert pl;

        Test.startTest();
        String statusCode = InhuurPortaalController.updateProject(pl, String.valueOf(Date.today()),'wijzig', 'test', 'test', 'test',  u.id);
        Test.stopTest();

        System.assert(statusCode == '200' || statusCode == null);
    }

    @istest
    public static void testUpdateProjectBeeindig(){
        User u = TestDataFactory.getSimpleUser();
        u.Email = 'relatedUser@placement.com';
        insert u;

        Account acc = TestDataFactory.getAccount();
        insert acc;

        Contact c = TestDataFactory.getSimpleContact(acc.Id);
        c.Portal_Access_Emails__c = 'relatedUser@placement.com';
        insert c;

        Placement__c pl = TestDataFactory.getNPlacement();
        pl.Hiring_manager__c = c.Id;
        insert pl;

        Test.startTest();
        String statusCode = InhuurPortaalController.updateProject(pl, String.valueOf(Date.today()),'beeindig', 'test', 'test', 'test',  u.id);
        Test.stopTest();


        System.assert(statusCode == '200' || statusCode == null);
    }

    @istest 
    public static void testGetUser(){
        User u = TestDataFactory.getSimpleUser();
        insert u;

        Test.startTest();
        User foundUser = InhuurPortaalController.getUser(u.id);
        Test.stopTest();

        System.assert(foundUser != null);
    }

    @istest
    public static void testSend(){
        User u = TestDataFactory.getSimpleUser();
        insert u;

        Test.startTest();
        InhuurPortaalController.Bureau bi = new InhuurPortaalController.Bureau(); 
        bi.bureauNaam = 'test';
        bi.voornaamContact = 'test';
        bi.achternaamContact = 'test'; 
        bi.emailContact = 'test@test.com';
        bi.telefoonContact = '0612345678';
        String biString = JSON.serialize(bi);
        InhuurPortaalController.sendInzetAanmelden('firstName', 'lastName', 'email@email.com', String.valueOf(Date.today()), 'phone', biString, 'inzetType', 'functie', 'vog', 'vogOpties',
        'plaatsWerkzaamheden', String.valueOf(Date.today()), String.valueOf(Date.today()),
        'urenPerWeek', 'uurTarief', 'reiskostenVergoeding', 'kilometerVergoeding', 'afspraken', 
        'bijzonderheden', 'grootboekRekening', 'kostenplaats', 'kostendrager', 'goedkeurderNaam1', 'goedkeurderEmail1', 
        'goedkeurderNaam2', 'goedkeurderEmail2','tekeningsBevoegdeNaam', 'tekeningsBevoegdeEmail', 'showGoedkeurderPage', 
        'showNWZKostenplaatsRequired', u);
        Test.stopTest();

        //Nothing to assert.
    }

    
    @istest
    public static void testSendTerugbelVerzoek(){
        User u = TestDataFactory.getSimpleUser();
        insert u;

        Test.startTest();
        InhuurPortaalController.sendTerugBelVerzoek('', '', u);
        Test.stopTest();

        //Nothing to assert.
    }

    @istest
    public static void testSendAanvraag(){

        Account acc = TestDataFactory.getSimpleAccount();
        insert acc;

        Contact con = TestDataFactory.getSimpleContact(acc.Id);
        insert con;

        User u = TestDataFactory.getPortalUser(con.Id);
        insert u;

        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = 'Test';
        contentVersion.PathOnClient = 'Test.csv';
        contentVersion.VersionData = Blob.valueOf('Test Content Data');
        insert contentVersion;

        ContentDocument doc = [SELECT id FROM ContentDocument LIMIT 1];

        Test.startTest();
        System.runAs(u){
            InhuurPortaalController.SendAanvraag('functieTitel', 'functieEisen',  'werkzaamheden',  'standplaats',
            'uurTarief',  '8',  String.valueOf(Date.today()),  'duurOpdracht',
            'mogelijkheidVerlengen', 'mogelijkheidOvernemen', 'duurVerlenging',  String.valueOf(Date.today()),  'aanvulling',
            'contactpersoon',  'emailContactPersoon',  'telContactPersoon',
           new List<String>{doc.id}, '{ "goedkeurderNaam1":"test", "goedkeurderEmail1":"test", "goedkeurderNaam2":"test", "goedkeurderEmail2":"test", "tekeningsBevoegdeEmail":"test", "tekeningsBevoegdeNaam":"test"}',
           '{ "voorkeursKandidaatName":"test", "voorkeursKandidaatEmail":"test", "voorkeursKandidaatTarief":"test", "voorkeursKandidaatTel":"test"}', 'true', 'showDeadlineInleverenCVs', 'showMogelijkheidOvernemen', 
           'showGoedkeurderVelden', 'kostenplaats', u);
        }
        Test.stopTest();

        List<cxsrec__cxsPosition__c> jobs = [SELECT Id FROM cxsrec__cxsPosition__c];
        system.assert(jobs.size() == 1);
    }
}