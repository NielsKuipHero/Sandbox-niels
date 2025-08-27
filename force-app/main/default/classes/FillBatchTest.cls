@istest
public class FillBatchTest {
	
    @istest
    public static void testFillBatch(){
        cxsrec__Placement__c placement  = TestDataFactory.getPlacement();
        insert placement;

        Conga_Contract__c contract1 = TestDataFactory.getCongaContract();
        contract1.Plaatsing__c = placement.id;
        contract1.Type__c = 'Inkoop';
        insert contract1;
        
        Conga_Contract__c contract2 = TestDataFactory.getCongaContract();
        contract2.Plaatsing__c = placement.id;
        contract2.Type__c = 'Verkoop';
        insert contract2;

        Test.startTest();
        FillBatch b = new FillBatch();
        Database.executeBatch(b);
        Test.stopTest();

        
    }
}