@istest
public class InkooprelatieTriggerTest {

    @istest
    public static void testCheckUpdateInProfit(){
        Inkooprelatie__c inkRel = TestDataFactory.getInkooprelatie();
        inkRel.Business_Central_Id__c = '1';
        inkRel.Profit_Id__c = '1';
        insert inkRel;

        Test.startTest();
        inkRel.Name = 'testname';
        update inkRel;
        Test.stopTest();

        List<Async_Request__c> requests = [SELECT Id FROM Async_Request__c];
        System.assert(requests.size() > 0);
    }

    @IsTest
    public static void testCreateDossier() {
        Inkooprelatie__c ink = TestDataFactory.getInkooprelatie();

        insert ink;

        List<Dossier__c> dossiers = [SELECT Id FROM Dossier__c WHERE Inkooprelatie__c = :ink.Id];

        System.assertEquals(1, dossiers.size());
    }

    @IsTest
    public static void testDeleteDossier() {
        Inkooprelatie__c ink = TestDataFactory.getInkooprelatie();
        insert ink;

        List<Dossier__c> dossiersBeforeDelete = [SELECT Id FROM Dossier__c WHERE Inkooprelatie__c = :ink.Id];
        System.assertEquals(1, dossiersBeforeDelete.size(), 'One dossier should be created');

        Test.startTest();
        delete ink;
        Test.stopTest();

        List<Dossier__c> dossiersAfterDelete = [SELECT Id FROM Dossier__c WHERE Inkooprelatie__c = :ink.Id];
        System.assertEquals(0, dossiersAfterDelete.size(), 'Dossier should be deleted');
    }
}