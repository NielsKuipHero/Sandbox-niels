public class PlacementUtil {
    
    public static void updateActieAndStatus(Map<Id,cxsrec__Placement__c> newMap, Map<Id,cxsrec__Placement__c> oldMap){
        for(Id pid : newMap.keySet()){
            cxsrec__Placement__c newValue = newMap.get(pid);
            cxsrec__Placement__c oldValue = oldMap.get(pid);
            
            if(newValue.Actie__c != 'Geen' && oldValue.Actie__c == 'Geen' && newValue.Actie__c != 'Aflopend' && newValue.Actie__c != 'Wordt Beëindigd'){
                newValue.Verwerkingsstatus__c = 'Nieuwe actie';
            }else if(newValue.Actie__c != 'Geen' && newValue.Verwerkingsstatus__c == 'Gereed'){
                if(newValue.Actie__c == 'Gereed maken' && newValue.Status__c == 'Nieuwe plaatsing' && newValue.HERO_Start_date_placement__c <= Date.today()){
                    newValue.Status__c = 'Actieve plaatsing';
                    newValue.Platform_event_type__c = 'Create placement';
                }else if(newValue.Actie__c == 'Gereed maken' && newValue.Status__c == 'Nieuwe plaatsing'){
                    newValue.Platform_event_type__c = 'Create placement';
                }else if(newValue.Actie__c == 'Wordt verlengd' && newValue.Status__c == 'Actieve plaatsing'){
                    newValue.Status__c = 'Actieve plaatsing';
                    newValue.Platform_event_type__c = 'Renew placement';
                }else if(newValue.Actie__c == 'Wordt beëindigd' && newValue.Status__c == 'Actieve plaatsing' && newValue.Werkelijke_einddatum__c >= Date.today()){
                    newValue.Status__c = 'Actieve plaatsing'; //Actually redundant but useful for overview
                }else if(newValue.Actie__c == 'Wordt beëindigd' && newValue.Status__c == 'Actieve plaatsing' && newValue.Werkelijke_einddatum__c < Date.today()){
                    newValue.Status__c = 'Beëindigd';
                    newValue.Platform_event_type__c = 'Complete placement';
                }
                newValue.Actie__c = 'Geen';
            }
        }
    }

    //Verwerkingsstatus from contract
    public static void updatePlacementVerwerkingsstatus(Map<Id, Conga_Contract__c> newMap, Map<Id, Conga_Contract__c> oldMap){
        Set<Id> placementIds = new Set<Id>();
        for(Id contractId : newMap.KeySet()){
            if(newMap.get(contractId).Verwerkingsstatus__c != oldMap.get(contractId).Verwerkingsstatus__c && !placementIds.contains(newMap.get(contractId).Plaatsing__c)){
                placementIds.add(newMap.get(contractId).Plaatsing__c);
            }
        }
        if(placementIds.size() == 1){
            updatePlacementVerwerkingsstatusDirect(placementIds);
        }else if(!placementIds.isEmpty()){
            updatePlacementVerwerkingsstatusFuture(placementIds);
        } 
    }

    public static void updatePlacementVerwerkingsstatusDirect(Set<Id> placementIds){
        applyVerwerkingsstatusRulesBulk(placementIds);
    }

    @future
    public static void updatePlacementVerwerkingsstatusFuture(Set<Id> placementIds){
        applyVerwerkingsstatusRulesBulk(placementIds);
    }
    
    public static void applyVerwerkingsstatusRulesBulk(Set<Id> placementIds){
        Map<Id, cxsrec__Placement__c> placementsById = new Map<Id, cxsrec__Placement__c>([SELECT id, Verwerkingsstatus__c, Verwerkingsstatus_nummer__c FROM cxsrec__Placement__c WHERE Id IN :placementIds]);
        List<Conga_Contract__c> contracts = [SELECT Id, Plaatsing__c, Verwerkingsstatus__c, Verwerkingsstatus_nummer__c FROM Conga_Contract__c WHERE Plaatsing__c IN :placementIds];

        Map<Id, String> placementsWithVerwerkingsstatus = new Map<Id, String>();
        Map<Id, Integer> placementsWithVerwerkingsstatusnummer = new Map<Id, Integer>();

        for(Conga_Contract__c contract : contracts){
            if(placementsById.containsKey(contract.Plaatsing__c)){
                cxsrec__Placement__c placement = placementsById.get(contract.Plaatsing__c);
                String currentVerwerkingsstatus = '';
                Integer currentVerwerkingsstatusnummer = 0;
                if(placementsWithVerwerkingsstatus.containsKey(placement.id)){
                    currentVerwerkingsstatus = placementsWithVerwerkingsstatus.get(placement.id);
                    currentVerwerkingsstatusnummer = placementsWithVerwerkingsstatusnummer.get(placement.id);
                    if(contract.Verwerkingsstatus_nummer__c < currentVerwerkingsstatusnummer){
                        placementsWithVerwerkingsstatus.put(placement.id, contract.Verwerkingsstatus__c);
                        placementsWithVerwerkingsstatusnummer.put(placement.id, Integer.valueOf(contract.Verwerkingsstatus_nummer__c));
                    }
                }else{
                    placementsWithVerwerkingsstatus.put(placement.id, contract.Verwerkingsstatus__c);
                    placementsWithVerwerkingsstatusnummer.put(placement.id, Integer.valueOf(contract.Verwerkingsstatus_nummer__c));
                }
            }
        }

        for(Id placementId : placementsWithVerwerkingsstatus.KeySet()){
            cxsrec__Placement__c placement = placementsById.get(placementId);
            placement.Verwerkingsstatus__c = placementsWithVerwerkingsstatus.get(placementId);
            placement.Laatste_verandering_verwerkingsstatus__c = DateTime.now();
            placementsById.put(placementId, placement);
        }
        update placementsById.values();
    }

    @future
    public static void sendEndDateMail(Set<Id> idsToSend){
        List<cxsrec__Placement__c> placementsToSendEmail = [SELECT Id, Profit_End_Date__c, Inkooprelatie__r.Leverancierstype__c, Contactpersoon_inhuur__r.Email FROM cxsrec__Placement__c WHERE Id IN :idsToSend];
        
        Map<String, Mail_Template__mdt> mailTemplatesByUniqueId = MailController.fetchMailTemplatesByFetchByString('Definitieve Einddatum', null, null, null, null);

        Messaging.SingleEmailMessage[] messagesToSend =   new List<Messaging.SingleEmailMessage>();
        for(cxsrec__Placement__c placement : placementsToSendEmail){
            String key = 'Definitieve Einddatum>';
            key = placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming' ? key + 'Leverancier' : key + 'ZZP';
            if(mailTemplatesByUniqueId.containsKey(key)){
                Mail_Template__mdt mailTemplate = mailTemplatesByUniqueId.get(key);
                messagesToSend.addAll(MailController.createEmailWithoutSending(placement.Id, mailTemplate.Template__c, new List<String>{placement.Contactpersoon_inhuur__r.Email}, null, null, LABEL.OrgWideEmailContracts, false, mailTemplate.Subject__c, null, null));
            }else{
                //TODO: handle error
            }
        }

        if(messagesToSend.size() > 0){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messagesToSend);
        }
    }

    public static void selectCorrectInfoFromRelaties(List<cxsrec__Placement__c> newList){
        List<cxsrec__Placement__c> placementsToProcessVerkooprelatie = new List<cxsrec__Placement__c>();
        List<cxsrec__Placement__c> placementsToProcessInkooprelatie = new List<cxsrec__Placement__c>();

        Set<Id> verkooprelatieIds = new Set<Id>();
        Set<Id> inkooprelatieIds = new Set<Id>();

        for(cxsrec__Placement__c placement : newList){
            if(placement.Verkooprelatie__c != null){
                verkooprelatieIds.add(placement.Verkooprelatie__c);
                placementsToProcessVerkooprelatie.add(placement);
            }
            if(placement.Opdrachtgever__c != null){
                verkooprelatieIds.add(placement.Opdrachtgever__c);
                placementsToProcessVerkooprelatie.add(placement);
            }
            if(placement.Inkooprelatie__c != null){
                inkooprelatieIds.add(placement.Inkooprelatie__c);
                placementsToProcessInkooprelatie.add(placement);
            }
        }

        Map<Id, Verkooprelatie__c> verkooprelatiesById = new Map<Id, Verkooprelatie__c>([SELECT id, Account__c, Facturatievereisten__c, Administratie__c, Standaard_Broker__c, Maximale_aansprakelijkheid__c FROM Verkooprelatie__c WHERE Id IN :verkooprelatieIds]);
        Map<Id, Inkooprelatie__c> inkooprelatiesById = new Map<Id, Inkooprelatie__c>([SELECT id, Leverancier__c, Leverancierstype__c FROM Inkooprelatie__c WHERE Id IN :inkooprelatieIds]);

        for(cxsrec__Placement__c placement : placementsToProcessVerkooprelatie){
            if(placement.Verkooprelatie__c == null){
                placement.Verkooprelatie__c = verkooprelatiesById.get(placement.Opdrachtgever__c).Standaard_Broker__c != null ? verkooprelatiesById.get(placement.Opdrachtgever__c).Standaard_Broker__c : placement.Opdrachtgever__c;
            }
            if(verkooprelatiesById.get(placement.Verkooprelatie__c).Account__c != null){
                placement.cxsrec__Account__c = verkooprelatiesById.get(placement.Verkooprelatie__c).Account__c;
                placement.Facturatievereisten__c = verkooprelatiesById.get(placement.Verkooprelatie__c).Facturatievereisten__c;
                placement.Administratie__c = verkooprelatiesById.get(placement.Verkooprelatie__c).Administratie__c;
                placement.Maximale_aansprakelijkheid_bedrag__c = verkooprelatiesById.get(placement.Verkooprelatie__c).Maximale_aansprakelijkheid__c;
            }
        }

        for(cxsrec__Placement__c placement : placementsToProcessInkooprelatie){
            placement.HERO_Supplier_account_placement__c = inkooprelatiesById.get(placement.Inkooprelatie__c).Leverancier__c;
            if(inkooprelatiesById.get(placement.Inkooprelatie__c).Leverancierstype__c == 'ZZP-er'){
                placement.Boete_1__c = 5000.00;
                placement.Boete_2__c = 500.00;
            }
            else {
                placement.Boete_1__c = 0;
                placement.Boete_2__c = 0;
            }
        }
    }

    public static void generateVerlengingsContracten( Map<Id, cxsrec__Placement__c> placementsById) {
        List<Conga_Contract__c> relatedCongaContracts = [SELECT Id, Plaatsing__c, Contract_Manager__c, Type__c, Inkooprelatie__c, 
        Overige_bepalingen_tekstueel__c, Tarief__c, Administratie__c, Betaaltermijn__c, Bijzonderheden_contract__c, Functie_Deskundige__c, Handmatig_aanmaken__c,
        Leverancier__c, Maximale_aansprakelijkheid__c, Opzegtermijn_opdrachtnemer__c, Plaats_van_werkzaamheden__c,
        Recursive_Merge_Status__c, Sta_ondertekening_toe__c, Uren_per_week__c, Verkooprelatie_Tekenbevoegde__c, Werkzaamheden_deskundige__c,
        Boete_1__c, Boete_2__c, Inkooprelatie_Tekenbevoegde__c, Maximale_aansprakelijkheid_bedrag__c, Minimale_dekking_verzekering__c,
        Verkooprelatie__c
        FROM Conga_Contract__c WHERE Plaatsing__c IN :placementsById.keySet() AND Status__c = 'Actief'];
        
        List<Conga_Contract__c> contractsToInsert = new List<Conga_Contract__c>();
        for(Conga_Contract__c contract : relatedCongaContracts){
            if((placementsById.get(contract.Plaatsing__c).Inkoopcontract_genereren__c && contract.Type__c == 'Inkoop')
            || (placementsById.get(contract.Plaatsing__c).Verkoopcontract_genereren__c && contract.Type__c == 'Verkoop')){

                Conga_Contract__c newContract = contract.clone(false,false,false,false);
                newContract.Verlenging_van__c = contract.Id;
                newContract.Status__c = 'Concept';
                newContract.Verwerkingsstatus__c = 'Nieuwe actie';
                newContract.Facturatievereisten__c = placementsById.get(contract.Plaatsing__c).Facturatievereisten__c;
                newContract.Startdatum__c = placementsById.get(contract.Plaatsing__c).Nieuwe_Startdatum__c;
                newContract.Einddatum__c = placementsById.get(contract.Plaatsing__c).Verwachte_Einddatum__c;
                newContract.Betaaltermijn_Tekst__c = placementsById.get(contract.Plaatsing__c).Betaaltermijn_Tekst__c != null ? placementsById.get(contract.Plaatsing__c).Betaaltermijn_Tekst__c : '';
                if(newContract.Type__c == 'Inkoop'){
                    newContract.Overige_Bepalingen_Tekstueel__c = placementsById.get(contract.Plaatsing__c).Overige_Bepalingen_Inkoop__c;
                    if(placementsById.get(contract.Plaatsing__c).Datum_start_nieuwe_tarieven__c == placementsById.get(contract.Plaatsing__c).Nieuwe_Startdatum__c){
                        Decimal heroPremiumFee = placementsById.get(contract.Plaatsing__c).Hero_premium_fee__c != null ? placementsById.get(contract.Plaatsing__c).Hero_premium_fee__c : 0;
                        newContract.Tarief__c = placementsById.get(contract.Plaatsing__c).Nieuw_tarief_inkoop__c - heroPremiumFee;
                    }else{
                        newContract.Tarief__c = placementsById.get(contract.Plaatsing__c).Calculated_hired_rate__c;
                    }
                }else if(newContract.Type__c == 'Verkoop'){
                    newContract.Overige_Bepalingen_Tekstueel__c = placementsById.get(contract.Plaatsing__c).Overige_Bepalingen_Verkoop__c;
                    if(placementsById.get(contract.Plaatsing__c).Datum_start_nieuwe_tarieven__c == placementsById.get(contract.Plaatsing__c).Nieuwe_Startdatum__c){
                        newContract.Tarief__c = placementsById.get(contract.Plaatsing__c).Nieuw_tarief_verkoop__c;
                    }else{
                        newContract.Tarief__c = placementsById.get(contract.Plaatsing__c).HERO_Billed_rate_per_hour_placement__c;
                    }
                }
                contractsToInsert.add(newContract);
            }
        }
        
        for(Conga_Contract__c contract : contractsToInsert){
            if(placementsById.containsKey(contract.Plaatsing__c)){
                placementsById.remove(contract.Plaatsing__c);
            }
        }

        if(placementsById.size() > 0){
            generateFirstContracts(placementsById.values(), placementsById.keySet(), true);
        }
        insert contractsToInsert;
    }

     public static void generateFirstContracts(List<cxsrec__Placement__c> placements,  Set<Id> placementIds, Boolean isVerlenging) {
        List<Conga_contract__c> existingContracts = [SELECT Id, Name, Plaatsing__c FROM Conga_contract__c WHERE Plaatsing__c IN :placementIds];
        Map<Id, Boolean> placementContracts= new Map<Id, Boolean>();
        
        List<cxsrec__Placement__c> placementsToCreateContract = new List<cxsrec__Placement__c>();
        if(!isVerlenging){
            for (Conga_contract__c contract : existingContracts) {
                placementContracts.put(contract.Plaatsing__c, true);
            }
    
            for (cxsrec__Placement__c placement : placements) {
                if (!placementContracts.containsKey(placement.Id)) {
                    placementsToCreateContract.add(placement);         
                } 
            }
        }else{
            placementsToCreateContract.addAll(placements);
        }

        if (placementsToCreateContract.size() == 0 ){
            return;
        }

        List<Conga_contract__c> contractsToInsert = new List<Conga_contract__c>();
        
        for (cxsrec__Placement__c placement : placements) {
            if(placement.Inkoopcontract_genereren__c){
                Conga_contract__c inkoopContract = new Conga_contract__c();
                inkoopContract.Status__c ='Concept';
                inkoopContract.Verwerkingsstatus__c = 'Nieuwe actie';
                inkoopContract.Klant__c = placement.cxsrec__Account__c;
                inkoopContract.Leverancier__c = placement.HERO_Supplier_account_placement__c;
                inkoopContract.Verkooprelatie__c = placement.Opdrachtgever__c;
                inkoopContract.Inkooprelatie__c = placement.Inkooprelatie__c;
                inkoopContract.Verkooprelatie_tekenbevoegde__c = placement.Tekenbevoegde_opdrachtgever__c;
                inkoopContract.Inkooprelatie_tekenbevoegde__c = placement.Tekenbevoegde_inhuur__c;
                inkoopContract.Startdatum__c = isVerlenging ? placement.Nieuwe_Startdatum__c : placement.HERO_Start_date_placement__c;
                inkoopContract.Opzegtermijn_opdrachtnemer__c = placement.Opzegtermijn_opdrachtnemer__c;
                inkoopContract.Einddatum__c = placement.Verwachte_Einddatum__c;
                inkoopContract.Verlenging_contract__c = 'Optie op verlenging';
                if(placement.Datum_start_nieuwe_tarieven__c != null && placement.Datum_start_nieuwe_tarieven__c == placement.Nieuwe_Startdatum__c){
                    inkoopContract.Tarief__c = placement.Hero_premium_fee__c != null ? placement.Nieuw_tarief_inkoop__c - placement.Hero_premium_fee__c : placement.Nieuw_tarief_inkoop__c;
                }else{
                    inkoopContract.Tarief__c = placement.Calculated_hired_rate__c;
                }
                inkoopContract.Betaaltermijn__c = placement.Betaaltermijn__c;
                inkoopContract.Plaats_van_werkzaamheden__c = placement.HERO_Place_location_of_the_job_placement__c;
                inkoopContract.Werkzaamheden_deskundige__c = placement.Werkzaamheden_deskundige__c;
                inkoopContract.Functie_Deskundige__c = placement.Functie_Deskundige__c;
                inkoopContract.Administratie__c = placement.Administratie__c;
                inkoopContract.Contract_manager__c = placement.Contract_manager__c;
                inkoopContract.Type__c = 'Inkoop';
                inkoopContract.Plaatsing__c = placement.Id;
                inkoopContract.Overige_Bepalingen_Tekstueel__c = placement.Overige_Bepalingen_Inkoop__c != null ? placement.Overige_Bepalingen_Inkoop__c : '';

                inkoopContract.Boete_1__c = placement.Boete_1__c != null && placement.Boete_1__c != 0 
                ? '€ ' + String.valueOf(placement.Boete_1__c.setScale(2)).replace('.', ',') 
                : 'n.v.t.';
            
                inkoopContract.Boete_2__c = placement.Boete_2__c != null && placement.Boete_2__c != 0 
                ? '€ ' + String.valueOf(placement.Boete_2__c.setScale(2)).replace('.', ',') 
                : 'n.v.t.';
            
            
                /*
                System.debug(placement.Inkooprelatie__r.Leverancierstype__c);
                if(inkoopContract.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    inkoopContract.Boete_1__c = '123123';
                    inkoopContract.Boete_2__c = '123123';
                }*/

                inkoopContract.Maximale_aansprakelijkheid_bedrag__c = placement.Maximale_aansprakelijkheid_bedrag__c != null && placement.Maximale_aansprakelijkheid_bedrag__c != 0 ? 'EUR ' + Utility.currencyToString(placement.Maximale_aansprakelijkheid_bedrag__c.format()) : 'n.v.t.';
                inkoopContract.Minimale_dekking_verzekering__c = placement.Minimale_dekking_verzekering__c != null && placement.Minimale_dekking_verzekering__c != 0 ? 'EUR ' + Utility.currencyToString(placement.Minimale_dekking_verzekering__c.format()) : 'n.v.t.';
                inkoopContract.Betaaltermijn_Tekst__c = placement.Betaaltermijn_Tekst__c != null ? placement.Betaaltermijn_Tekst__c : '';
                if(!placement.Verkoopcontract_genereren__c){
                    inkoopContract.Sta_ondertekening_toe__c = true;
                }
                contractsToInsert.add(inkoopContract);
            }

            if(placement.Verkoopcontract_genereren__c){
                Conga_contract__c verkoopContract = new Conga_contract__c();
                verkoopContract.Status__c ='Concept';
                verkoopContract.Verwerkingsstatus__c = 'Nieuwe actie';
                verkoopContract.Klant__c = placement.cxsrec__Account__c;
                verkoopContract.Facturatievereisten__c = placement.Facturatievereisten__c;
                verkoopContract.Is_Facturatievereisten_filled__c = verkoopContract.Facturatievereisten__c != null ? true : false;
                verkoopContract.Leverancier__c = placement.HERO_Supplier_account_placement__c;
                verkoopContract.Verkooprelatie__c = placement.Opdrachtgever__c;
                verkoopContract.Inkooprelatie__c = placement.Inkooprelatie__c;
                verkoopContract.Verkooprelatie_tekenbevoegde__c = placement.Tekenbevoegde_opdrachtgever__c;
                verkoopContract.Inkooprelatie_tekenbevoegde__c = placement.Tekenbevoegde_inhuur__c;
                verkoopContract.Startdatum__c = isVerlenging ? placement.Nieuwe_Startdatum__c : placement.HERO_Start_date_placement__c;
                verkoopContract.Opzegtermijn_opdrachtnemer__c = placement.Opzegtermijn_opdrachtnemer__c;
                verkoopContract.Einddatum__c = placement.Verwachte_Einddatum__c;
                verkoopContract.Verlenging_contract__c = 'Optie op verlenging';
                if(placement.Datum_start_nieuwe_tarieven__c != null && placement.Datum_start_nieuwe_tarieven__c == placement.Nieuwe_Startdatum__c){
                    verkoopContract.Tarief__c = placement.Nieuw_tarief_verkoop__c;
                }else{
                    verkoopContract.Tarief__c = placement.HERO_Billed_rate_per_hour_placement__c;
                }
                //verkoopContract.Tarief__c = placement.Nieuw_tarief_verkoop__c != null ? placement.Nieuw_tarief_verkoop__c : placement.HERO_Billed_rate_per_hour_placement__c;
                verkoopContract.Betaaltermijn__c = placement.Betaaltermijn__c;
                verkoopContract.Plaats_van_werkzaamheden__c = placement.HERO_Place_location_of_the_job_placement__c;
                verkoopContract.Werkzaamheden_deskundige__c = placement.Werkzaamheden_deskundige__c;
                verkoopContract.Functie_Deskundige__c = placement.Functie_Deskundige__c;
                verkoopContract.Administratie__c = placement.Administratie__c;
                verkoopContract.Contract_manager__c = placement.Contract_manager__c;
                verkoopContract.Type__c = 'Verkoop';
                verkoopContract.Plaatsing__c = placement.Id;
                verkoopContract.Overige_Bepalingen_Tekstueel__c = placement.Overige_Bepalingen_Verkoop__c != null ? placement.Overige_Bepalingen_Verkoop__c : '';
                contractsToInsert.add(verkoopContract);
            }
        }

        if (!contractsToInsert.isEmpty()) {
            insert contractsToInsert;
        }
    }

    public static void updateCandidateStatus(List<cxsrec__Placement__c> newList){
        Map<Id, cxsrec__Placement__c> candidateMap = new Map<Id, cxsrec__Placement__c>();	
        for(cxsrec__Placement__c p : newList){
            if(p.Profit_Project_ID__c != NULL && p.cxsrec__Candidate__c != NULL){
                candidateMap.put(p.cxsrec__Candidate__c, p); 
            }
        }
        
        if(candidateMap.keySet().Size() > 0){
            list<cxsrec__cxsCandidate__c> candidateUpdate = new List<cxsrec__cxsCandidate__c>();
            Set<Id> ids = candidateMap.keySet(); 
            for(cxsrec__cxsCandidate__c ca : [SELECT id, Actief_project_in_profit__c, Profit_End_Date__c FROM cxsrec__cxsCandidate__c WHERE id IN :ids ]){ 
                if(ca.Actief_project_in_profit__c != !candidateMap.get(ca.id).Afgemeld_in_Profit__c || ca.Profit_End_Date__c != candidateMap.get(ca.id).Profit_End_Date__c){ //Actief project is dus niet afgemeld project... ;)
                    ca.Actief_project_in_profit__c = !candidateMap.get(ca.id).Afgemeld_in_Profit__c;
                    ca.Profit_End_Date__c = candidateMap.get(ca.id).Profit_End_Date__c;
                    candidateUpdate.add(ca);
                }
            } 
            if(candidateUpdate.size()>0){
                update candidateUpdate;
            }
        }
    }

    public static void addHunterId(List<cxsrec__Placement__c> newList){
        Map<Id,cxsrec__cxsJob_application__c> applicationsByPlacementId = new Map<Id,cxsrec__cxsJob_application__c>();
        Set<Id> jobApplicationIdSet = new Set<Id>();

        List<cxsrec__Placement__c> placementsToUpdate = new List<cxsrec__Placement__c>();

        for(cxsrec__Placement__c p : newList){
            if(p.Hunter__c == null && p.Inschrijving__c != null){
                jobApplicationIdSet.add(p.Inschrijving__c);
                placementsToUpdate.add(p);
            }
        }
        
        List<cxsrec__cxsJob_application__c> applications = [SELECT Id, HERO_Candidate_found_by__c, HERO_Candidate_found_by__r.Related_to_user__c FROM cxsrec__cxsJob_application__c WHERE Id IN :jobApplicationIdSet];
        Map<Id, cxsrec__cxsJob_application__c> jobApplicationsById = new Map<Id, cxsrec__cxsJob_application__c>(applications);

        for(cxsrec__Placement__c p : placementsToUpdate){
            cxsrec__cxsJob_application__c jobApplication = jobApplicationsById.get(p.Inschrijving__c);
            if(jobApplication.HERO_Candidate_found_by__r != null && jobApplication.HERO_Candidate_found_by__r.Related_to_user__c !=null){
            p.Hunter__c =  jobApplication.HERO_Candidate_found_by__r.Related_to_user__c;
        }
        }
    }

    private static Map<Id, Contact>	getEmailByContactId(Set<Id> contactIds) {
        contactIds.remove(null);

        Map<Id, Contact>   emailByContactId = new Map<Id, Contact>([
            SELECT Id, Email
            FROM Contact
            WHERE Id IN :contactIds 
        ]);
        
        return emailByContactId;
    }

    public static void  addWelcomeMailAddress(List<cxsrec__Placement__c> newPlacements) {
        /* Gets welcome mail email address from contactpersoon inhuur when placement created */
        Set<Id> contactIds = new Set<Id>();
        for (cxsrec__Placement__c placement: newPlacements)
            contactIds.add(placement.Contactpersoon_inhuur__c);

        Map<Id, Contact>   emailByContactId = getEmailByContactId(contactIds);
 
        for (cxsrec__Placement__c placement: newPlacements) {
            if (String.isBlank(placement.Contact_Welkomstmail_Email__c)) {
                Id inhuurContactId = placement.Contactpersoon_inhuur__c;
                if (inhuurContactId != null) {
                    placement.Contact_Welkomstmail_Email__c = emailByContactId.get(inhuurContactId).Email;
                }
            }
        }
    }

    public static void  updateWelcomeMailAddress(Map<Id, cxsrec__Placement__c> newPlacements, Map<Id, cxsrec__Placement__c> oldPlacements) {
        /* Update welcome email address if contactpersoon inhuur on placement changes */
        Map<Id, cxsrec__Placement__c> placementsToUpdate = New Map<Id, cxsrec__Placement__c>();
        Set<Id> contactIds = new Set<Id>();
        // Get affected placements
        for (Id placementId: newPlacements.keySet()) {
            if (newPlacements.get(placementId).Contactpersoon_inhuur__c != oldPlacements.get(placementId).Contactpersoon_inhuur__c) {
                cxsrec__Placement__c placementToUpdate = newPlacements.get(placementId);
                placementsToUpdate.put(placementId, placementToUpdate);
                contactIds.add(placementToUpdate.Contactpersoon_inhuur__c);
            }
        }

        Map<Id, Contact>   emailByContactId = getEmailByContactId(contactIds);

        for (Id placementId: placementsToUpdate.keySet()) {
            cxsrec__Placement__c placement = placementsToUpdate.get(placementId);
            Id newCont = placement.Contactpersoon_inhuur__c;

            if (newCont == null) {
                placement.Contact_Welkomstmail_Email__c = null;
            }
            else {
                placement.Contact_Welkomstmail_Email__c = emailByContactId.get(newCont).Email;
            }
        }
    }
}