@istest
public class TalentpoolOverzichtJAControllerTest {

    @istest
    public static void testGetTalentpools(){
        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        cxsrec__cxsJob_application__c jobApplication = TestDataFactory.getApplication(candi);
        insert jobApplication;

        Test.startTest();
        TalentpoolOverzichtJAController.TalentpoolWrapper wrapper = TalentpoolOverzichtJAController.getCurrentTalentpools(jobApplication.Id);
        Test.stopTest();

        System.assert(wrapper != null);

    }

    
    @istest
    public static void testSearchTalentpools(){
        Test.startTest();
        List<cxsrec__cxsTalentpool__c> tps = TalentpoolOverzichtJAController.getSearchResults('test', '[{"Id":"test"}]');
        Test.stopTest();

        System.assert(tps.size() == 0);
    }

    
    @istest
    public static void testAddTalentPool(){
        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        cxsrec__cxsJob_application__c jobApplication = TestDataFactory.getApplication(candi);
        insert jobApplication;

        cxsrec__cxsTalentpool__c tp = TestDataFactory.getTalentpool();
        insert tp;

        Test.startTest();
        TalentpoolOverzichtJAController.TalentpoolWrapper wrapper = TalentpoolOverzichtJAController.addTalentpool(jobApplication.Id, tp.Id);
        Test.stopTest();

        System.assert(wrapper != null);

    }

    @istest
    public static void testDeletePersonInTalentpool(){
        cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
        insert candi;

        cxsrec__cxsTalentpool__c tp = TestDataFactory.getTalentpool();
        insert tp;

        cxsrec__cxsPerson_in_Talentpool__c pit = TestDataFactory.getPersonInTalentpool(tp, candi);
        insert pit;

        Test.startTest();
        String result = TalentpoolOverzichtJAController.deleteTalentpool(pit.id);
        Test.stopTest();

        System.assert(result == 'OK');
    }
}