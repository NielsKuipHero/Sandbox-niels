global class PlacementStatusBatch implements Database.Batchable<sObject> {
   
    global Database.QueryLocator start(Database.BatchableContext context) {
        String query = 'SELECT id, Actie__c, Status__c, RecordTypeId, Verwachte_einddatum__c, Werkelijke_Einddatum__c, Profit_End_Date__c, HERO_Start_date_placement__c, Datum_start_nieuwe_tarieven__c, Nieuw_tarief_inkoop__c, Nieuw_tarief_verkoop__c FROM cxsrec__Placement__c WHERE (Status__c != \'Beëidigd\' OR Status__c != \'Geannuleerd\')';
        return Database.getQueryLocator(query);
	}

    global void execute(Database.BatchableContext context, List<cxsrec__Placement__c> scope) {
        Map<Id, cxsrec__Placement__c> placementsToUpdate = new Map<Id, cxsrec__Placement__c>();
        for(cxsrec__Placement__c placement : scope) {
            Date werkelijkeEinddatum = placement.Werkelijke_Einddatum__c != null ? placement.Profit_End_Date__c : placement.Werkelijke_Einddatum__c;
            
            // Check if today is the effective date for a new rate
            if (placement.Datum_start_nieuwe_tarieven__c <= Date.today()) {
                placement.HERO_Hired_rate_per_hour_placement__c = placement.Nieuw_tarief_inkoop__c;
                placement.HERO_Billed_rate_per_hour_placement__c = placement.Nieuw_tarief_verkoop__c;
                placement.Nieuw_tarief_verkoop__c = null;
                placement.Nieuw_tarief_inkoop__c = null;
                placement.Datum_start_nieuwe_tarieven__c = null;
                placementsToUpdate.put(placement.Id, placement);
            }

            // Your existing logic
            if(placement.Status__c == 'Nieuwe plaatsing' && placement.Actie__c == 'Geen' && placement.HERO_Start_date_placement__c <= Date.today()) {
                placement.Status__c = 'Actieve plaatsing';
                placementsToUpdate.put(placement.Id, placement);
            } else if(placement.Status__c == 'Actieve plaatsing' && placement.Actie__c == 'Geen' && placement.Verwachte_einddatum__c <= Date.today().addDays(60)) {
                placement.Actie__c = 'Aflopend';
                placement.Verwerkingsstatus__c = 'Nieuwe actie';
                placementsToUpdate.put(placement.Id, placement);
            } else if(werkelijkeEinddatum != null && werkelijkeEinddatum > Date.today()) {
                placement.Werkelijke_Einddatum__c = werkelijkeEinddatum;
                placement.Status__c = 'Actieve plaatsing';
                placement.Actie__c = 'Wordt Beëindigd';
                placementsToUpdate.put(placement.Id, placement);
            } else if(placement.Status__c == 'Actieve plaatsing' && placement.Actie__c == 'Wordt Beëindigd' && werkelijkeEinddatum <= Date.today()) {
                placement.Actie__c = 'Geen';
                placement.Status__c = 'Beëindigd';
                placementsToUpdate.put(placement.Id, placement);
            } else if(werkelijkeEinddatum <= Date.today()){
                placement.Actie__c = 'Geen';
                placement.Status__c = 'Beëindigd';
                placement.Werkelijke_Einddatum__c = werkelijkeEinddatum;
                placementsToUpdate.put(placement.Id, placement);
            }
        }

        update placementsToUpdate.values();
	}

	global void finish(Database.BatchableContext context) {
		// Any post-processing logic can be added here
    }
    
}