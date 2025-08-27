global class CongaContractStatusBatch implements Database.Batchable<sObject>{
    global Database.QueryLocator start( Database.BatchableContext context ) {
        String query = 'SELECT Id, Status__c, Startdatum__c, Einddatum__c, Verwerkingsstatus__c FROM Conga_Contract__c WHERE Status__c = \'Ondertekend - in afwachting van start\' OR Status__c = \'Actief\'  OR Status__c = \'Concept\'';
        return Database.getQueryLocator( query );
	}

    global void execute( Database.BatchableContext context, List<Conga_Contract__c> scope)  {
        List<Conga_Contract__c> contractsToUpdate = new List<Conga_Contract__c>();
        for(Conga_Contract__c contract : scope){
            if(contract.Status__c == 'Ondertekend - in afwachting van start' && contract.Startdatum__c <= Date.today()){
                contract.Status__c = 'Actief';
                contractsToUpdate.add(contract);
            }else if(contract.Status__c == 'Actief' && contract.Einddatum__c < Date.today()){
                contract.Status__c = 'Inactief';
                contractsToUpdate.add(contract);
            }else if(contract.Status__c == 'Concept' && contract.Verwerkingsstatus__c == 'Gereed'){
                if(contract.Startdatum__c > Date.today()){
                    contract.Status__c = 'Ondertekend - in afwachting van start';
                }else{
                    contract.Status__c = 'Actief';
                }
                contractsToUpdate.add(contract);
            }
        }

        update contractsToUpdate;
	}

	global void finish( Database.BatchableContext context ) {
		
    }
}