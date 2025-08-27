global class CandidateOverviewController {

    @AuraEnabled(cacheable=true)
    public static ReturnWrapper getTimeLineItems(String id){
        ReturnWrapper rw;
        if(id.startsWith('a0A')){
            rw = getTimeLineItemsCandi(id);
        }else{
            rw = getTimeLineItemsJA(id);
        }
        return rw;
    }

    @AuraEnabled(cacheable=true)
    public static ReturnWrapper getTimeLineItemsJA(String jobApplicationId){
        cxsrec__cxsJob_application__c ja = [SELECT Id, cxsrec__Candidate__c FROM cxsrec__cxsJob_application__c WHERE Id = :jobApplicationId];
        ReturnWrapper rw = getTimeLineItemsCandi(ja.cxsrec__Candidate__c);
        return rw;
    }

    @AuraEnabled(cacheable=true)
    public static ReturnWrapper getTimeLineItemsCandi(String candidateId){
        ReturnWrapper wrapper = new ReturnWrapper();
        String kandidaatStatus = '';
        List<ActivityTimeLineItem> atlItems = new List<ActivityTimeLineItem>();
        List<ActivityTimeLineItem> atlItemsToReturn = new List<ActivityTimeLineItem>();

        Boolean lopendePlaatsing = false;
        String lopendePlaatsingBusinessDate = '';
        String geplaatstBij = '';
        String geplaatstAls = ''; 

        Boolean eindigePlaatsing = false;
        String eindigePlaatsingBusinessDate = '';

        Boolean lopendeInschrijving = false;
        Integer lopendeInschrijvingDagen = 0;
        String viaWie = '';

        //try {
            Integer counter = 0;
            List<cxsrec__cxsJob_application__c> inschrijvingen = [SELECT Id, cxsrec__Position__r.cxsrec__Position_name__c, Account_Name__c, HERO_Candidate_found_by__r.Name, 
            Hero_Candidate_Availability__c, HERO_Job_Application_Intake_date_field__c, HERO_Intake_date__c, cxsrec__Process_end_date__c, cxsrec__Status__c,
            Klant_Intake_Contact_1__r.Name, Klant_Intake_Contact_2__r.Name, Hero_Intake_Contact__r.Name, HERO_Job_Application_Offered_date_field__c, 
            HERO_Agreed_rate__c, HERO_Rental_Rate__c, cxsrec__Recruiter__c, CreatedDate, cxsrec__Process_time__c, HERO_Desired_rate__c,
            cxsrec__Hiringmanager_s_fullname__c, Intake_Type__c
            FROM cxsrec__cxsJob_application__c 
            WHERE cxsrec__Candidate__c = :candidateId];



            List<Placement__c> placements = [SELECT Id, Start_date__c, Job__r.cxsrec__Position_name__c, Customer__r.Name, 
            Sales_rate__c, Other_relevant_details__c, Purchase_rate__c, CreatedDate,
            Hours__c, Expected_end_date__c, End_date__c, Connexys_Placement__c 
            FROM Placement__c 
            WHERE Candidate__c = :candidateId];

            Set<Id> connexysPlacementIds = new Set<Id>();
            for(Placement__c placement : placements){
                connexysPlacementIds.add(placement.Connexys_Placement__c);
            }

            List<cxsrec__Placement__c> plaatsingen = [SELECT Id,HERO_Start_date_placement__c, HERO_Job_placement__r.cxsrec__Position_name__c, cxsrec__Account__r.Name, 
            HERO_Hired_rate_per_hour_placement__c, HERO_Other_relevant_details_placement__c, HERO_Billed_rate_per_hour_placement__c, CreatedDate,
            Profit_End_Date__c, Profit_Planning_End_Date__c, Profit_Start_Date__c, HERO_Hours_per_week_placement__c, Verwachte_einddatum__c
            FROM cxsrec__Placement__c 
            WHERE cxsrec__Candidate__c = :candidateId AND Id NOT IN :connexysPlacementIds];
            
            List<Opzegging__c> opzeggingen = [SELECT Id, Placement__r.HERO_Job_placement__r.cxsrec__Position_name__c, Placement__r.cxsrec__Account__r.Name , Opmerking__c, 
            Opzegging_vanuit__c, CreatedDate, Hoofdreden__c 
            FROM Opzegging__c 
            WHERE Candidate__c = :candidateId];

            List<Gespreksverslag__c> gespreksverslagen = [SELECT id, Notitie__c, Gerelateerd_aan_inschrijving__c, Gerelateerd_aan_vacature__c, Datum_gesprek__c,
            Type__c, Vakantie__c, CreatedBy.Firstname, CreatedBy.LastName, Beschikbaar_vanaf__c, Tarief__c FROM Gespreksverslag__c WHERE Kandidaat__c = :candidateId];

            for(cxsrec__cxsJob_application__c inschrijving : inschrijvingen){
                ActivityTimeLineItem inschrijvingItem = createATL(counter, 
                'Inschrijving voor ' + inschrijving.cxsrec__Position__r.cxsrec__Position_name__c
                ,'Bij ' + inschrijving.Account_Name__c + ', kandidaat gevonden door ' + inschrijving.HERO_Candidate_found_by__r.Name , 
                'Inschrijving', 
                inschrijving.Id, 
                'Kandidaat wilt ' + inschrijving.HERO_Desired_rate__c + ' euro per uur | Beschikbaarheid: ' + inschrijving.Hero_Candidate_Availability__c,
                true,
                inschrijving.CreatedDate);
                atlItems.add(inschrijvingItem);
                counter ++;

                if(inschrijving.HERO_Job_Application_Offered_date_field__c != null){
                    ActivityTimeLineItem aanbieding = createATL(counter, 
                    'Aanbieding voor ' + inschrijving.cxsrec__Position__r.cxsrec__Position_name__c
                    ,'Voor €' + inschrijving.HERO_Rental_Rate__c + ' om €' + inschrijving.HERO_Agreed_rate__c + ' bij ' + inschrijving.Account_Name__c, 
                    'Aanbieding', 
                    inschrijving.Id, 
                    'Aangeboden door ' + inschrijving.cxsrec__Recruiter__c + ' op ' + inschrijving.HERO_Job_Application_Offered_date_field__c.format() + ' aan ' + inschrijving.cxsrec__Hiringmanager_s_fullname__c,
                    false,
                    inschrijving.HERO_Job_Application_Offered_date_field__c);
                    atlItems.add(aanbieding);
                    counter ++;
                }

                if(inschrijving.HERO_Intake_date__c != null){
                    ActivityTimeLineItem intake = createATL(counter, 
                    'Intake gepland voor ' + inschrijving.cxsrec__Position__r.cxsrec__Position_name__c
                    ,inschrijving.Intake_Type__c + ' | Intake om ' + inschrijving.HERO_Intake_date__c.format('HH:mm | dd MMM YYYY') + ', bij ' +  inschrijving.Account_Name__c, 
                    'Intake', 
                    inschrijving.Id, 
                    'Intake met: ' + inschrijving.Hero_Intake_Contact__r.Name + '/' + inschrijving.Klant_Intake_Contact_1__r.Name + '/' + inschrijving.Klant_Intake_Contact_2__r.Name,
                    false,
                    inschrijving.HERO_Intake_date__c);
                    atlItems.add(intake);
                    counter ++;
                }

                
                if(inschrijving.cxsrec__Process_end_date__c != null && inschrijving.cxsrec__Status__c.StartsWith('9.')){
                    ActivityTimeLineItem afwijzing = createATL(counter, 
                    'Afwijzing voor ' + inschrijving.cxsrec__Position__r.cxsrec__Position_name__c
                    ,'Bij ' + inschrijving.Account_Name__c + ', Status: ' + inschrijving.cxsrec__Status__c, 
                    'Afwijzing', 
                    inschrijving.Id, 
                    '',
                    false,
                    inschrijving.cxsrec__Process_end_date__c);
                    atlItems.add(afwijzing);
                    counter ++;
                }else{
                    if(inschrijving.cxsrec__Status__c != null && !(inschrijving.cxsrec__Status__c.StartsWith('8.'))){
                        lopendeInschrijving = true;
                        if(!(lopendeInschrijvingDagen > (Integer)inschrijving.cxsrec__Process_time__c)){
                            lopendeInschrijvingDagen = (Integer)inschrijving.cxsrec__Process_time__c;
                            if(viaWie.length() == 0){
                                viaWie = inschrijving.HERO_Candidate_found_by__r.Name;
                            }else{
                                viaWie += '/' + inschrijving.HERO_Candidate_found_by__r.Name;
                            }
                        }
                    }
                }
            }

            for(cxsrec__Placement__c plaatsing : plaatsingen){
                ActivityTimeLineItem plaatsingItem = createATL(counter, 
                'Plaatsing voor ' + plaatsing.HERO_Job_placement__r.cxsrec__Position_name__c + ' bij ' + plaatsing.cxsrec__Account__r.Name
                ,'Start ' + plaatsing.HERO_Start_date_placement__c.format() + ' voor €' +  plaatsing.HERO_Hired_rate_per_hour_placement__c + ' om €' + plaatsing.HERO_Billed_rate_per_hour_placement__c + ' voor ' + plaatsing.HERO_Hours_per_week_placement__c + ' uur bij ' + plaatsing.cxsrec__Account__r.Name, 
                'Plaatsing', 
                plaatsing.Id, 
                plaatsing.HERO_Other_relevant_details_placement__c,
                true,
                plaatsing.CreatedDate);
                atlItems.add(plaatsingItem);
                counter ++;

                if(plaatsing.Profit_Start_Date__c != null){
                    ActivityTimeLineItem startPlaatsingItem = createATL(counter, 
                    'Het contract is opgepakt door afdeling contracts'
                    ,'Verwachte startdatum vanuit profit is ' + plaatsing.Profit_Start_Date__c.format(), 
                    'Profit Plaatsing', 
                    plaatsing.Id, 
                    plaatsing.HERO_Other_relevant_details_placement__c,
                    false,
                    plaatsing.Profit_Start_Date__c);
                    atlItems.add(startPlaatsingItem);
                    counter ++;
                }
                    
                if(plaatsing.Profit_End_Date__c != null){
                    ActivityTimeLineItem eindePlaatsingItem = createATL(counter, 
                    'Einde plaatsing ' + plaatsing.HERO_Job_placement__r.cxsrec__Position_name__c + ' bij ' + plaatsing.cxsrec__Account__r.Name
                    ,'Einde per ' + plaatsing.Profit_End_Date__c.format() + ' bij ' + plaatsing.cxsrec__Account__r.Name, 
                    'Einde plaatsing', 
                    plaatsing.Id, 
                    plaatsing.HERO_Other_relevant_details_placement__c,
                    false,
                    plaatsing.Profit_End_Date__c);
                    atlItems.add(eindePlaatsingItem);
                    counter ++;
                    if(plaatsing.Profit_End_Date__c > Date.today()){
                        eindigePlaatsing = true;
                        eindigePlaatsingBusinessDate = plaatsing.Profit_End_Date__c.format();
                    }
                }else{
                    lopendePlaatsing = true;
                    if(plaatsing.Verwachte_einddatum__c != null){
                        lopendePlaatsingBusinessDate = plaatsing.Verwachte_einddatum__c.format();
                    }
                    geplaatstBij = plaatsing.cxsrec__Account__r.Name;
                    geplaatstAls = plaatsing.HERO_Job_placement__r.cxsrec__Position_name__c;
                }

            }

            for(Placement__c plaatsing : placements){
                ActivityTimeLineItem plaatsingItem = createATL(counter, 
                'Plaatsing voor ' + plaatsing.Job__r.cxsrec__Position_name__c + ' bij ' + plaatsing.Customer__r.Name
                ,'Start ' + plaatsing.Start_date__c.format() + ' voor €' +  plaatsing.Sales_rate__c + ' om €' + plaatsing.Purchase_rate__c + ' voor ' + plaatsing.Hours__c + ' uur bij ' + plaatsing.Customer__r.Name, 
                'Plaatsing',    
                plaatsing.Id, 
                plaatsing.Other_relevant_details__c,
                true,
                plaatsing.CreatedDate);
                atlItems.add(plaatsingItem);
                counter ++;

                if(plaatsing.Start_date__c != null){
                    ActivityTimeLineItem startPlaatsingItem = createATL(counter, 
                    'Het contract is opgepakt door afdeling contracts'
                    ,'Verwachte startdatum vanuit profit is ' + plaatsing.Start_date__c.format(), 
                    'Profit Plaatsing', 
                    plaatsing.Id, 
                    plaatsing.Other_relevant_details__c,
                    false,
                    plaatsing.Start_date__c);
                    atlItems.add(startPlaatsingItem);
                    counter ++;
                }
                    
                if(plaatsing.End_date__c != null){
                    ActivityTimeLineItem eindePlaatsingItem = createATL(counter, 
                    'Einde plaatsing ' + plaatsing.Job__r.cxsrec__Position_name__c + ' bij ' + plaatsing.Customer__r.Name
                    ,'Einde per ' + plaatsing.Expected_end_date__c.format() + ' bij ' + plaatsing.Customer__r.Name, 
                    'Einde plaatsing', 
                    plaatsing.Id, 
                    plaatsing.Other_relevant_details__c,
                    false,
                    plaatsing.End_date__c); 
                    atlItems.add(eindePlaatsingItem);
                    counter ++;
                    if(plaatsing.End_date__c > Date.today()){
                        eindigePlaatsing = true;
                        eindigePlaatsingBusinessDate = plaatsing.End_date__c.format();
                    }
                }else{
                    lopendePlaatsing = true;
                    if(plaatsing.Expected_end_date__c != null){
                        lopendePlaatsingBusinessDate = plaatsing.Expected_end_date__c.format();
                    }
                    geplaatstBij = plaatsing.Customer__r.Name;
                    geplaatstAls = plaatsing.Job__r.cxsrec__Position_name__c;
                }

            }

            for(Gespreksverslag__c gv : gespreksverslagen){
                String beschikbaarvanafdate = gv.beschikbaar_vanaf__c != null ? gv.Beschikbaar_vanaf__c .format() : 'Onbekend';
                ActivityTimeLineItem gvItem = createATL(counter, 
                gv.Type__c + ' met ' + gv.CreatedBy.Firstname + ' ' + gv.CreatedBy.LastName,
                '', 
                'Gesprek ' + gv.Type__c ,
                gv.Id, 
                'Beschikbaar vanaf: ' + beschikbaarvanafdate + ' | Tarief: ' + gv.Tarief__c + ' | Vakantie: ' + gv.Vakantie__c + ' | Notitie: ' + gv.Notitie__c,
                true,
                gv.Datum_gesprek__c);
                atlItems.add(gvItem);
                counter ++;
            }

        //} catch (Exception e) {
        //    throw new AuraHandledException(e.getMessage());
        //}

        if(lopendePlaatsing){
            wrapper.kandidaatStatus = 'Geplaatst bij ' + geplaatstBij + ' als ' + geplaatstAls + ' tot ' + lopendePlaatsingBusinessDate + ' met optie tot verlengen';
            wrapper.kandidaatStatusShort = 'geplaatst';
        }else if(eindigePlaatsing){
            wrapper.kandidaatStatus = 'Kandidaat komt beschikbaar op ' + eindigePlaatsingBusinessDate + ' na door ons geplaatst te zijn.';
            wrapper.kandidaatStatusShort = 'eindeplaatsing';
        }else if(lopendeInschrijving){
            wrapper.kandidaatStatus = 'Lopende inschrijving(en) via ' + viaWie + ' gedurende ' + String.valueOf(lopendeInschrijvingDagen) + ' dagen.';
            wrapper.kandidaatStatusShort = 'ingeschreven';
        }else{
            wrapper.kandidaatStatus = 'Kandidaat kan worden benaderd';
            wrapper.kandidaatStatusShort = 'vrij';
        }

        atlItems.sort();
        wrapper.items = atlItems;
        return wrapper;
    }

    public static ActivityTimeLineItem createATL(Integer id, String name, String subtext, String type, String objectId, String description, Boolean hasTime, Datetime itemDateTime){
        ActivityTimeLineItem item = new ActivityTimeLineItem();
        item.id = String.valueOf(id);
        item.articleId = 'A' + String.valueOf(id);
        item.name = name;
        item.subtext = subtext.replace('null', 'Onbekend');
        switch on type {
            when 'Inschrijving' {
                item.isInschrijving = true;
            }
            when 'Aanbieding' {
                item.isAanbieding = true;
            }
            when 'Intake' {
                item.isIntake = true;
            }
            when 'Afwijzing' {
                item.isAfwijzing = true;
            }
            when 'Plaatsing' {
                item.isPlaatsing = true;
            }
            when 'Einde plaatsing' {
                item.isEindePlaatsing = true;
            }
            when 'Opzegging' {
                item.isOpzegging = true;
            }
            when 'Profit Plaatsing'{
                item.isProfitPlaatsing = true;
            }
            when 'Gesprek Telefoongesprek'{
                item.isGesprekTelefoon = true;
            }
            when 'Gesprek Lunch'{
                item.isGesprekLunch = true;
            }
            when 'Gesprek Gesprek op locatie'{
                item.isGesprekLocatie = true;
            }
            when 'Gesprek Chat'{
                item.isGesprekChat = true;
            }
            when 'Gesprek Mail'{
                item.isGesprekMail = true;
            }
            when else {
                item.isDefault = true;
            }
        }
        item.linkToItem = '/' + objectId;
        item.description = description != null ? description.stripHtmlTags() : 'Onbekend';
        item.itemDateTime = itemDateTime;
        item.hasTime = hasTime;
        if(hasTime){
            item.itemDateTimeFormatted = item.itemDateTime != null ? item.itemDateTime.format('dd MMM YYYY') : null;
            item.itemDateTimeDescriptionFormatted = item.itemDateTime != null ? item.itemDateTime.format('HH:mm | dd MMM YYYY') : null;
        }else{
            
            item.itemDateTimeFormatted = item.itemDateTime != null ? item.itemDateTime.format('dd MMM YYYY') : null;
            item.itemDateTimeDescriptionFormatted = item.itemDateTime != null ? item.itemDateTime.format('dd MMM YYYY') : null;
        }
        return item;
    }
    
    global class returnWrapper{
        @AuraEnabled public List<ActivityTimeLineItem> items;
        @AuraEnabled public String kandidaatStatus;
        @Auraenabled public String kandidaatStatusShort;
    }

    global class ActivityTimeLineItem implements Comparable{
        @AuraEnabled public String id;
        @AuraEnabled public String articleId;
        @AuraEnabled public String name;
        @AuraEnabled public String subtext;
        @AuraEnabled public Boolean isAanbieding = false;
        @AuraEnabled public Boolean isIntake = false;
        @AuraEnabled public Boolean isAfwijzing = false;
        @AuraEnabled public Boolean isInschrijving = false;
        @AuraEnabled public Boolean isPlaatsing = false;
        @AuraEnabled public Boolean isEindePlaatsing = false;
        @AuraEnabled public Boolean isOpzegging = false;
        @AuraEnabled public Boolean isProfitPlaatsing = false;
        @AuraEnabled public Boolean isGesprekTelefoon = false;
        @AuraEnabled public Boolean isGesprekLunch = false;
        @AuraEnabled public Boolean isGesprekLocatie = false;
        @AuraEnabled public Boolean isGesprekChat = false;
        @AuraEnabled public Boolean isGesprekMail = false;
        @AuraEnabled public Boolean isDefault = false;
        @AuraEnabled public String linkToItem;
        @AuraEnabled public String description; 
        @AuraEnabled public Boolean hasTime;
        @AuraEnabled public DateTime itemDateTime;
        @AuraEnabled public String itemDateTimeFormatted;
        @AuraEnabled public String itemDateTimeDescriptionFormatted;

        global Integer compareTo(Object compareTo) {
            ActivityTimeLineItem itemCompareTo = (ActivityTimeLineItem) compareTo;
            DateTime compareDateTimeOfCurrentItem;
            DateTime compareDateTimeOfCompareToItem;

            if(linkToItem == itemCompareTo.linkToItem){
                if(isInschrijving && (itemCompareTo.isAanbieding || itemCompareTo.isIntake || itemCompareTo.isAfwijzing)){
                    return 1;
                }
            }

            if(itemDateTime > itemCompareTo.itemDateTime){
                return -1;
            }else if(itemDateTime < itemCompareTo.itemDateTime){
                return 1;
            }else{
                return -1;
            }
        }
    }
}