global class OppEABatch implements Database.Batchable<SObject>{
    global Database.QueryLocator start(Database.BatchableContext context) {
        Date vandaagPlusJaar = Date.today().addYears(1);
        String query = 'SELECT Id, IsWon, IsClosed, Verwachte_Publicatiedatum__c, Historische_Winrate_Branch__c, Name, Account.Name, Account.Aanbesteding_branch__c, StageName, Verwachte_startdatum_contract__c FROM Opportunity WHERE RecordType.Name = \'Tender\'';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext context, List<Opportunity> scope) {
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        List<Opportunity> updateAccountsAndContactsOpps = new List<Opportunity>();
        for(Opportunity opp : scope){
            if(!opp.isClosed){
                if(opp.Verwachte_Publicatiedatum__c <= Date.today().addYears(1) && opp.StageName == 'Forecast'){          
                    opp.StageName = 'Verwacht';
                    oppsToUpdate.add(opp);
                }
            }else{
                if(opp.StageName == 'Gesloten/gewonnen' && opp.Verwachte_startdatum_contract__c == Date.today()){
                    updateAccountsAndContactsOpps.add(opp);
                }
            }
        }
        OpportunityTriggerHandler.setCheckboxOnContact(updateAccountsAndContactsOpps);
        update oppsToUpdate;
    }

    global void finish(Database.BatchableContext context) {

    }

   
}