@istest
public class CongaContractStatusBatchTest {

    @istest 
    public static void testBatch(){
        Conga_Contract__c contract = TestDataFactory.getCongaContract();
        contract.Startdatum__c = Date.today();
        contract.Status__c = 'Ondertekend - in afwachting van start';
        contract.Verwerkingsstatus__c = 'Gereed';
        insert contract;

        Test.startTest();
        CongaContractStatusBatch batch = new CongaContractStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        Conga_Contract__c contractToAssert = [SELECT Id, Status__c FROM Conga_Contract__c LIMIT 1];

        Assert.isTrue(contractToAssert.Status__c == 'Actief');
    }

    @istest 
    public static void testBatchConcept(){
        Conga_Contract__c contract = TestDataFactory.getCongaContract();
        contract.Startdatum__c = Date.today();
        contract.Status__c = 'Concept';
        contract.Verwerkingsstatus__c = 'Gereed';
        insert contract;

        Test.startTest();
        CongaContractStatusBatch batch = new CongaContractStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        Conga_Contract__c contractToAssert = [SELECT Id, Status__c FROM Conga_Contract__c LIMIT 1];

        Assert.isTrue(contractToAssert.Status__c == 'Actief');
    }

    @istest 
    public static void testBatchFalse(){
        Conga_Contract__c contract = TestDataFactory.getCongaContract();
        contract.Startdatum__c = Date.today().addDays(1);
        contract.Status__c = 'Ondertekend - in afwachting van start';
        contract.Verwerkingsstatus__c = 'Gereed';
        insert contract;

        Test.startTest();
        CongaContractStatusBatch batch = new CongaContractStatusBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        Conga_Contract__c contractToAssert = [SELECT Id, Status__c FROM Conga_Contract__c LIMIT 1];

        Assert.isFalse(contractToAssert.Status__c == 'Actief');
    }
}