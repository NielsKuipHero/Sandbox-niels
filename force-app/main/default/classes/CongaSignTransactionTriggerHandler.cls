public class CongaSignTransactionTriggerHandler {
    
    private System.TriggerOperation triggerOperation;
    private List<APXT_CongaSign__Transaction__c> newList;
    private List<APXT_CongaSign__Transaction__c> oldList;
    private Map<Id, APXT_CongaSign__Transaction__c> newMap;
    private Map<Id, APXT_CongaSign__Transaction__c> oldMap;

    public CongaSignTransactionTriggerHandler(System.TriggerOperation triggerOperation, List<APXT_CongaSign__Transaction__c> newList, List<APXT_CongaSign__Transaction__c> oldList, Map<Id, APXT_CongaSign__Transaction__c> newMap, Map<Id, APXT_CongaSign__Transaction__c> oldMap) {
        this.triggerOperation = triggerOperation;
        this.newList = newList;
        this.newMap = newMap;
        this.oldMap = oldMap;
        this.oldList = oldList;
    }
    
    public void execute() {
        switch on this.triggerOperation {
            when BEFORE_INSERT {
            }
            when AFTER_INSERT {
                setLatestCongaSignTransactionOnCongaContract(newList);
            }
            when BEFORE_UPDATE{
            }
            when AFTER_UPDATE{
                updateCongaSignTransactionStatusOnCongaContract(newMap, oldmap);
            }
            when AFTER_DELETE{
            }
        }
    }

    public static void updateCongaSignTransactionStatusOnCongaContract(Map<Id, APXT_CongaSign__Transaction__c> newMap, Map<Id, APXT_CongaSign__Transaction__c> oldMap){
        List<Conga_Contract__c> contractsToUpdate = new List<Conga_Contract__c>();
        
        Set<Id> congaContractIds = new Set<Id>();
        for(Id transactionId : newMap.keySet()){
            if(newMap.get(transactionId).APXT_CongaSign__Status__c != oldMap.get(transactionId).APXT_CongaSign__Status__c){
                congaContractIds.add(newMap.get(transactionId).Parent_a2S__c);
            }
        }

        Map<Id, Conga_Contract__c> contractsById = new Map<id, Conga_Contract__c>([SELECT Id, Laatste_Conga_Sign_Transactie__c FROM Conga_Contract__c WHERE Id IN :congaContractIds]);

        for(Id transactionId : newMap.keySet()){
            if(newMap.get(transactionId).Parent_a2S__c != null && contractsById.containsKey(newMap.get(transactionId).Parent_a2S__c)){
                Conga_Contract__c relatedContract = contractsById.get(newMap.get(transactionId).Parent_a2S__c);
                relatedContract.Laatste_Conga_Sign_Transactie_Status__c = newMap.get(transactionId).APXT_CongaSign__Status__c;
                contractsToUpdate.add(relatedContract);
            }
        }
        update contractsToUpdate;

    }

    public static void setLatestCongaSignTransactionOnCongaContract(List<APXT_CongaSign__Transaction__c> transactions){
        List<Conga_Contract__c> contractsToUpdate = new List<Conga_Contract__c>();
        
        Set<Id> congaContractIds = new Set<Id>();
        for(APXT_CongaSign__Transaction__c trans : transactions){
            congaContractIds.add(trans.Parent_a2S__c);
        }

        Map<Id, Conga_Contract__c> contractsById = new Map<id, Conga_Contract__c>([SELECT Id, Laatste_Conga_Sign_Transactie__c FROM Conga_Contract__c WHERE Id IN :congaContractIds]);

        for(APXT_CongaSign__Transaction__c trans : transactions){
            if(trans.Parent_a2S__c != null && contractsById.containsKey(trans.Parent_a2S__c)){
                Conga_Contract__c relatedContract = contractsById.get(trans.Parent_a2S__c);
                relatedContract.Laatste_Conga_Sign_Transactie__c = trans.id;
                relatedContract.Laatste_Conga_Sign_Transactie_Status__c = trans.APXT_CongaSign__Status__c;
                contractsToUpdate.add(relatedContract);
            }
        }
        update contractsToUpdate;

    }
}