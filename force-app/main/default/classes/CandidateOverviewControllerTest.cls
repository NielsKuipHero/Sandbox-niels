@istest
public class CandidateOverviewControllerTest {

    @istest
    public static void testCandidateOverview(){
        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
        insert job;

        cxsrec__cxsJob_application__c appl = TestDataFactory.getApplication(candi);
        appl.cxsrec__Position__c = job.id;
        appl.HERO_Job_Application_Offered_date_field__c = Date.today();
        appl.HERO_Job_Application_Intake_date_field__c = Date.today();
        appl.HERO_Intake_date__c = date.today();
        insert appl;

        cxsrec__Placement__c plaatsing = TestDataFactory.getPlacement();
        plaatsing.cxsrec__Candidate__c = candi.id;
        plaatsing.HERO_Start_date_placement__c = date.today();
        plaatsing.Profit_End_Date__c = date.today();
        insert plaatsing;

        Placement__c plaatsing2 = TestDataFactory.getNPlacement();
        plaatsing2.Candidate__c = candi.id;
        plaatsing2.Start_date__c = date.today();
        plaatsing2.Expected_end_date__c = date.today();
        insert plaatsing2;

        Opzegging__c opzegging = TestDataFactory.getOpzegging();
        opzegging.Candidate__c = candi.id;
        opzegging.Placement__c = plaatsing.id;
        insert opzegging;

        Gespreksverslag__c verslag = TestDataFactory.getGespreksverslag();
        verslag.Kandidaat__c = candi.id;
        insert verslag;

        Test.startTest();
        CandidateOverviewController.getTimeLineItems(candi.id);
        Test.stopTest();
    }
}