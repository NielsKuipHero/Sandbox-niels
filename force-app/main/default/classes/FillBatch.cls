global class FillBatch implements Database.Batchable<SObject>  {

    global Database.QueryLocator start(Database.BatchableContext context) {
        String query = 'SELECT Id FROM cxsrec__Placement__c';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext context, List<cxsrec__Placement__c> scope) {
        List<cxsrec__Placement__c> placementsToUpdate = new List<cxsrec__Placement__c>();

        Map<Id, cxsrec__Placement__c> placementMap = new Map<Id, cxsrec__Placement__c>(scope);
        Map<Id, Conga_Contract__c> contractsById = new Map<Id, Conga_Contract__c>([SELECT Id, Status__c, Verwerkingsstatus__c, CreatedDate, Startdatum__c, Type__c, Plaatsing__c FROM Conga_Contract__c WHERE Plaatsing__c IN :placementMap.keySet()]);

        Map<Id, id> latestInkoopContractByplacement = new Map<Id, Id>();
        Map<Id, id> latestVerkoopContractByplacement = new Map<Id, Id>();

        for(Conga_Contract__c contract : contractsById.values()){
            if(contract.Type__c == 'Inkoop'){
                if(!latestInkoopContractByplacement.containsKey(contract.Plaatsing__c)){
                    latestInkoopContractByplacement.put(contract.Plaatsing__c, contract.id);
                }else{
                    if(contractsById.get(latestInkoopContractByplacement.get(contract.Plaatsing__c)).Startdatum__c < contract.Startdatum__c){
                        latestInkoopContractByplacement.put(contract.Plaatsing__c, contract.id);
                    }
                }
            }else if(contract.Type__c == 'Verkoop'){
                if(!latestVerkoopContractByplacement.containsKey(contract.Plaatsing__c)){
                    latestVerkoopContractByplacement.put(contract.Plaatsing__c, contract.id);
                }else{
                    if(contractsById.get(latestVerkoopContractByplacement.get(contract.Plaatsing__c)).Startdatum__c < contract.Startdatum__c){
                        latestVerkoopContractByplacement.put(contract.Plaatsing__c, contract.id);
                    }
                }
            }
        }

        for(Id placementId : placementMap.keySet()){
            cxsrec__Placement__c placement = placementMap.get(placementId);
            placement.Conga_Contract_Verkoop__c = latestVerkoopContractByplacement.get(placementId);
            placement.Conga_Contract_Inkoop__c = latestInkoopContractByplacement.get(placementId);
            placementsToUpdate.add(placement);
        }

        update placementsToUpdate;
    }

    global void finish(Database.BatchableContext context) {

    }
}