@isTest
public class CandidateTriggerTest {
	/*
    REMOVED BY Niels Kuip
    No longer necessary 
    @isTest
    static void runTest(){
        Contact con = new Contact(FirstName='1', LastName ='Test', email='test@test.com', MobilePhone='+31612345678');
    	insert con;
        Contact heroEmployee = new Contact(FirstName='Hero', LastName='Employee', email='Hero@hero.eu', MobilePhone='+31612345678');
        insert heroEmployee;
        
        User u = new User(FirstName='Hero', LastName='Employee', email='Hero@hero.eu', UserName='Herotest@hero.eu.test', Alias='Test', TimeZoneSidKey='Europe/Amsterdam',LocaleSidKey='nl_NL',EmailEncodingKey='ISO-8859-1', ProfileId='00e0X000001ImHgQAK',LanguageLocaleKey='nl_NL');
        insert u;
        
        //test Candidate Trigger
        cxsrec__cxsCandidate__c can = new cxsrec__cxsCandidate__c(HERO_is_also_contact__c = con.id, cxsrec__mobilePhone__c='+31612345678', cxsrec__First_name__c='1', cxsrec__Last_name__c='test');
        insert can;
        
        //test Contact Trigger
        Contact con2 = new Contact(FirstName='2', LastName ='Test', email='test@test.com', MobilePhone='+31612345678', HERO_is_also_candidate__c = can.id);
        insert con2;
        
        cxsrec__cxsPosition__c pos = new cxsrec__cxsPosition__c(cxsrec__Channel_Internet__c=FALSE, cxsrec__HR_advisor__c = heroEmployee.Id);
        insert pos;
        
        //test Placement Trigger
        cxsrec__Placement__c pl = new cxsrec__Placement__c(Profit_Project_ID__c='000001', Afgemeld_in_Profit__c = FALSE, cxsrec__Candidate__c = can.id, HERO_Job_placement__c=pos.id);
        insert pl;
        
        cxsrec__cxsJob_application__c app = new cxsrec__cxsJob_application__c(cxsrec__Candidate__c=can.id,cxsrec__Position__c=pos.id); //status gets filled after workflow object created workflow status object :\ Put in a initial value of 'New' so it gets update with NULL
        insert app;
    }   */

    @isTest
    public static void testDeleteJAR(){
        cxsrec__cxsJob_alert_registration__c jar = new cxsrec__cxsJob_alert_registration__c();
        jar.cxsrec__Email__c = 'test@test.com';
        insert jar;

        cxsrec__cxsCandidate__c c = TestDataFactory.getCandidate();
        c.Business_Central_Id__c = '1';
        c.cxsrec__E_mail_address__c = 'test@test.com';
        insert c;

        Test.startTest();
        c.cxsrec__Anonymize_date__c = date.today();
        update c;
        Test.stopTest();
    }

    @IsTest
    public static void testCreateDossier() {
        cxsrec__cxsCandidate__c cand = TestDataFactory.getCandidate();

        insert cand;

        List<Dossier__c> dossiers = [SELECT Id FROM Dossier__c WHERE Candidate__c = :cand.Id];

        System.assertEquals(1, dossiers.size());
    }

    @IsTest
    public static void testDeleteDossier() {
        cxsrec__cxsCandidate__c cand = TestDataFactory.getCandidate();
        insert cand;

        List<Dossier__c> dossiersBeforeDelete = [SELECT Id FROM Dossier__c WHERE Candidate__c = :cand.Id];  
        System.assertEquals(1, dossiersBeforeDelete.size(), 'One dossier should be created');

        Test.startTest();
        delete cand;
        Test.stopTest();
        
        List<Dossier__c> dossiersAfterDelete = [SELECT Id FROM Dossier__c WHERE Candidate__c = :cand.Id];
        System.assertEquals(0, dossiersAfterDelete.size(), 'Dossier should be deleted');
    }
}