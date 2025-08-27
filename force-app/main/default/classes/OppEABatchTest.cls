@istest
public class OppEABatchTest {
  
    @istest
    public static void testOppEABatch(){
        Account acc = TestDataFactory.getSimpleAccount();
        acc.Aanbesteding_Branch__c = 'Rijksoverheid';
        insert acc;

        Opportunity opp = TestDataFactory.getOpportunity();
        Id recordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Tender').getRecordTypeId();
        opp.StageName = 'Forecast';
        opp.Verwachte_Publicatiedatum__c = Date.today().addDays(200);
        opp.AccountId = acc.id;
        opp.RecordTypeId = recordTypeId;
        insert opp;

        Test.startTest();
        OppEABatch b = new OppEABatch();
        Database.executeBatch(b);
        Test.stopTest();
    }
}