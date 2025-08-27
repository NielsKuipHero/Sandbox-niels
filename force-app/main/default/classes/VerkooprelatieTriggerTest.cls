@istest
public class VerkooprelatieTriggerTest {

    @istest
    public static void testCheckUpdateInProfit(){
        Verkooprelatie__c vrkRel = TestDataFactory.getVerkoopRelatie();
        vrkRel.Business_Central_Id__c = '1';
        vrkRel.Profit_Id__c = '1';
        insert vrkRel;

        Test.startTest();
        vrkRel.Name = 'testname';
        
        update vrkRel;
        Test.stopTest();

        List<Async_Request__c> requests = [SELECT Id FROM Async_Request__c];
        System.assert(requests.size() > 0);
    }

    @IsTest
    public static void testCreateDossier() {
        Verkooprelatie__c verk = TestDataFactory.getVerkoopRelatie();

        insert verk;

        List<Dossier__c> dossiers = [SELECT Id FROM Dossier__c WHERE Opdrachtgever__c = :verk.Id];

        System.assertEquals(1, dossiers.size());
    }

    @IsTest
    public static void testDeleteDossier() {
        Verkooprelatie__c verk = TestDataFactory.getVerkoopRelatie();
        insert verk;

        List<Dossier__c> dossiersBeforeDelete = [SELECT Id FROM Dossier__c WHERE Opdrachtgever__c = :verk.Id];
        System.assertEquals(1, dossiersBeforeDelete.size(), 'One dossier should be created');

        Test.startTest();
        delete verk;
        Test.stopTest();

        List<Dossier__c> dossiersAfterDelete = [SELECT Id FROM Dossier__c WHERE Opdrachtgever__c = :verk.Id];
        System.assertEquals(0, dossiersAfterDelete.size(), 'Dossier should be deleted');
    }
}