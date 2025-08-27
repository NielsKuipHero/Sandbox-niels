@istest
public class ProfitServiceTest {

    @istest
    public static void testGetProjectInfoInhuurPortaal(){
        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitService pService = new ProfitService();
        List<ProfitService.ProjectInfo> pjInfo = pService.getProjectInfoInhuurPortaal('test');
        Test.stopTest();

        System.assert(pjInfo.size() == 1);
    }

    @istest
    public static void testVerlengProject(){
        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitService pService = new ProfitService();
        Integer statusCode = pService.verlengProject('test', 'test');
        Test.stopTest();

        System.assert(statusCode == 200);
    }

    @istest
    public static void testWijzigUrenProject(){
        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitService pService = new ProfitService();
        Integer statusCode = pService.wijzigUrenProject('test', 'test');
        Test.stopTest();

        System.assert(statusCode == 200);
    }

    @istest
    public static void testBeeindigProject(){
        Test.setMock(HttpCalloutMock.class, new ProfitServiceMock());
        Test.startTest();
        ProfitService pService = new ProfitService();
        Integer statusCode = pService.beeindigProject('test', 'test');
        Test.stopTest();

        System.assert(statusCode == 200);
    }

    @istest
    public static void testGetProfitValues(){
        Test.startTest();
        ProfitService pService = new ProfitService();
        Map<String, String> profitValues = pService.getProfitValues();
        Test.stopTest();

        System.assert(profitValues != null);
    }
}