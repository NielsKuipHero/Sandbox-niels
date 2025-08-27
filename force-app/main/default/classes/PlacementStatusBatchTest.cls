@istest
public class PlacementStatusBatchTest {

    @istest
    public static void testBatchNieuwGeen(){
        cxsrec__Placement__c p = TestDataFactory.getPlacement();
        p.Status__c = 'Nieuwe plaatsing';
        P.Actie__c = 'Geen';
        p.HERO_Start_date_placement__c = Date.today().addDays(-1);
        insert p;

        Test.startTest();
        PlacementStatusBatch batch = new PlacementStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        cxsrec__Placement__c returnP = [SELECT Id, Actie__c, Status__c FROM cxsrec__Placement__c LIMIT 1];
        System.assert(returnP.Status__c == 'Actieve plaatsing');
    }

    @istest
    public static void testBatchOpenGeen(){
        cxsrec__Placement__c p = TestDataFactory.getPlacement();
        p.Status__c = 'Actieve plaatsing';
        p.Datum_start_nieuw_inkooptarief__c = Date.today();
        p.Datum_start_nieuw_verkooptarief__c = Date.today();
        P.Actie__c = 'Geen';
        p.Verwachte_einddatum__c = Date.today().addDays(1);
        p.Profit_End_Date__c = null;
        insert p;

        Test.startTest();
        PlacementStatusBatch batch = new PlacementStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        cxsrec__Placement__c returnP = [SELECT Id, Actie__c, Status__c FROM cxsrec__Placement__c LIMIT 1];
        System.assert(returnP.Actie__c == 'Aflopend');
    } 
    
    @istest
    public static void testBatchOpenWordtBeeindigd(){
        cxsrec__Placement__c p = TestDataFactory.getPlacement();
        p.Status__c = 'Actieve plaatsing';
        P.Actie__c = 'Wordt Beëindigd';
        p.Werkelijke_Einddatum__c = Date.today();
        insert p;

        Test.startTest();
        PlacementStatusBatch batch = new PlacementStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        cxsrec__Placement__c returnP = [SELECT Id, Actie__c, Status__c FROM cxsrec__Placement__c LIMIT 1];
        System.assert(returnP.Status__c == 'Beëindigd');
    }
}