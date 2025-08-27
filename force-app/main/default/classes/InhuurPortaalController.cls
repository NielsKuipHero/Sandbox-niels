public without sharing class InhuurPortaalController {

    @AuraEnabled(cacheable=true)
    public static User getUser(String userId){
        User u = [SELECT Id, FirstName, LastName, AccountName__c, ContactId, Email, Phone FROM User WHERE ID=: userId LIMIT 1];
        return u;
    }

    @AuraEnabled
    public static String deleteFile(String documentId){
        ContentDocument cd = [SELECT id FROM ContentDocument WHERE Id = :documentId];
        delete cd;
        return 'OK';
    }

    @AuraEnabled(cacheable=true)
    public static WrapperProjectInfo getProjectRelatedToUser(String userId){
        User u = [SELECT Email, AccountName__c FROM User WHERE id = :userId];
        
        String searchEmail = '%' + u.Email.remove('.invalid') + '%';
        List<cxsrec__Placement__c> placements = [
            SELECT Id, Candidate_Search_Name__c, HERO_Billed_rate_per_hour_placement__c, HERO_Hours_per_week_placement__c, HERO_Start_date_placement__c, HERO_End_date_placement__c, Verwachte_einddatum__c, Werkelijke_einddatum__c, Functie_Deskundige__c
            FROM cxsrec__Placement__c 
            WHERE (Inhurende_manager__r.Portal_access_emails__c LIKE :searchEmail OR Portal_access_emails__c LIKE :searchEmail) 
            AND (Werkelijke_einddatum__c > :Date.today().addMonths(-1) OR Werkelijke_einddatum__c = null)];

        List<Placement__c> Nplacements = [
            SELECT Id, Name, Professional__r.Name, Purchase_rate__c, Hours__c, Start_date__c, End_date__c, Expected_end_date__c, Function_professional__c
            FROM Placement__c 
            WHERE (Hiring_manager__r.Portal_access_emails__c LIKE :searchEmail OR Portal_access_emails__c LIKE :searchEmail) 
            AND (End_date__c > :Date.today().addMonths(-1) OR End_date__c = null)];
          
        WrapperProjectInfo wrapper = new WrapperProjectInfo();
        wrapper.placements = placements;
        wrapper.Nplacements = Nplacements;
        return wrapper;
    }

    public class WrapperProjectInfo{
        @AuraEnabled public List<cxsrec__Placement__c> placements;
        @AuraEnabled public List<Placement__c> nplacements;
    }

    @AuraEnabled
    public static string updateProject(Placement__c placementSelected, String verlengNaarDatum, String typeOfUpdate, String comment, String nieuwAantalUren, String werkelijkeEindDatum, String userId){
        Integer statusCode;
        String HTMLBodyIntern = '';
        String HTMLBodyExtern = '';
        String onderwerp;
        User u = [SELECT Email, AccountName__c FROM User WHERE id = :userId];
        switch on typeOfUpdate{
            when 'verleng' {
                HTMLBodyIntern = 'Beste Contracts, <br/> <br/> Er is een verlenging aangevraagd via het portaal voor <b>' + placementSelected.Professional__r.Name  + ' </b> tot <b>' + Date.valueOf(verlengNaarDatum).format() + '</b>. <br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/>';
                HTMLBodyExtern = 'Beste, <br/> <br/> Bedankt voor uw aanvraag tot verlenging van <b>' + placementSelected.Professional__r.Name + '</b> tot <b>' + Date.valueOf(verlengNaarDatum).format() + '</b>. <br/> We zullen de aanvraag behandelen.<br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/> Contracts<br/> 085 - 222 1999<br/>';
                onderwerp = 'Verlengingsaanvraag';
            }
            when 'wijzig' {
                HTMLBodyIntern = 'Beste Contracts, <br/> <br/> Er is een wijziging aangevraagd via het portaal voor <b>' + placementSelected.Professional__r.Name + ' </b> <br/> Aantal uren: '+ nieuwAantalUren + ' <br/> Anders: ' + comment + ' <br/><br/> Met vriendelijke groet,<br/> <br/> Hero<br/>';            
                HTMLBodyExtern = 'Beste, <br/> <br/> Bedankt voor uw aanvraag tot wijziging van <b>' + placementSelected.Professional__r.Name + '</b>. De volgende wijzigingen zijn aangevraagd:<br/> Aantal uren: '+ nieuwAantalUren + ' <br/> Anders: ' + comment + ' <br/> We zullen de aanvraag behandelen.<br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/> Contracts<br/> 085 - 222 1999<br/>';
                onderwerp = 'Wijzigingsaanvraag';
            }
            when 'beeindig' {
                HTMLBodyIntern = 'Beste Contracts, <br/> <br/> Er is een beëindiging aangevraagd voor <b>' + placementSelected.Professional__r.Name + ' </b> op ' + werkelijkeEindDatum + ' via het portaal <br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/> <br/>';
                HTMLBodyExtern = 'Beste, <br/> <br/> Bedankt voor uw aanvraag tot beëindiging van <b>' + placementSelected.Professional__r.Name + '</b> op <b>' + werkelijkeEindDatum + '</b> .<br/> We zullen de aanvraag behandelen.<br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/> Contracts<br/> 085 - 222 1999<br/>';
                onderwerp = 'Beëindigingsaanvraag';
            }
        }

        sendEmail(u.Email, HTMLBodyExtern, onderwerp, null, 'contracts'); //u.email
        sendEmail('contracts@hero.eu', HTMLBodyIntern, onderwerp, null, 'contracts'); //contracts@hero.eu
        if(u.AccountName__c == 'Noordwest Ziekenhuisgroep'){
            sendEmail('noordwestziekenhuisgroep@hero.eu', HTMLBodyIntern, onderwerp, null, 'contracts'); //noordwestziekenhuisgroep@hero.eu
        }else if(u.AccountName__c == 'Windesheim'){
            sendEmail('windesheim@hero.eu', HTMLBodyIntern, onderwerp, null, 'contracts'); // windesheim@hero.eu
            sendEmail('pjm.broekhaar@windesheim.nl', HTMLBodyExtern, onderwerp, null, 'contracts'); // pjm.broekhaar@windesheim.nl
        }
        return String.valueOf(statusCode);
    }
    

    @AuraEnabled(cacheable=true)
    public static String sendTerugbelVerzoek(String belMomentZSM, String belMoment, User u){
        String HTMLBodyExtern = '';
        String HTMLBodyIntern = '';
        if(belMomentZSM == 'Graag zo spoedig mogelijk'){
            HTMLBodyIntern = 'Beste Recruitment,<br/> <br/> Er is een nieuw terugbelverzoek met betrekking tot het scherp krijgen van een functieprofiel voor een nieuwe aanvraag. <br/> <br/> Terugbelmoment:Zo snel mogelijk<br/> Organisatie: ' + u.AccountName__c + '<br/> Naam: ' + u.FirstName + ' ' + u.LastName + '<br/> Mobiel:' + u.Phone + '<br/>';
            HTMLBodyExtern = 'Beste ' + u.FirstName + ' ' + u.LastName + ',<br/> <br/> Bedankt voor het inplannen van een terugbelverzoek.  Wij zullen zo spoedig mogelijk contact met u opnemen. U kunt ook bellen naar 085 222 1999.<br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/> Recruitment<br/> 085 - 222 1900<br/>';

        }else{
            HTMLBodyIntern = 'Beste Recruitment,<br/> <br/> Er is een nieuw terugbelverzoek met betrekking tot het scherp krijgen van een functieprofiel voor een nieuwe aanvraag. <br/> <br/> Terugbelmoment: ' + belMoment + '<br/> Organisatie: ' + u.AccountName__c + '<br/> Naam: ' + u.FirstName + ' ' + u.LastName + '<br/> Mobiel:' + u.Phone + '<br/>';
            HTMLBodyExtern = 'Beste ' + u.FirstName + ' ' + u.LastName + ',<br/> <br/> Bedankt voor het inplannen van een terugbelverzoek.  Wij zullen ' + belMoment.toLowerCase() + ' contact met u opnemen. <br/> Mocht u eerder vragen hebben dan kunt u contact opnemen via 085 222 1999.<br/> <br/> Met vriendelijke groet,<br/> <br/> Hero<br/> Recruitment<br/> 085 - 222 1900<br/>';
        }

        sendEmail('recruitment@hero.eu', HTMLBodyIntern, 'Nieuw terugbelverzoek vanuit Portal ZSM', null, 'recruitment'); //recruitment@hero.eu
        sendEmail('noordwestziekenhuisgroep@hero.eu', HTMLBodyIntern, 'Nieuw terugbelverzoek vanuit Portal ZSM', null, 'recruitment'); //noordwestziekenhuisgroep@hero.eu
        sendEmail(u.Email, HTMLBodyExtern, 'Aanmelding inzet', null, 'recruitment'); //u.Email
        if(u.AccountName__c == 'Noordwest Ziekenhuisgroep'){
            sendEmail('noordwestziekenhuisgroep@hero.eu', HTMLBodyIntern, 'Nieuw terugbelverzoek vanuit Portal ZSM', null, 'recruitment'); //noordwestziekenhuisgroep@hero.eu
        }else if(u.AccountName__c == 'Windesheim'){
            sendEmail('windesheim@hero.eu', HTMLBodyIntern, 'Nieuw terugbelverzoek vanuit Portal ZSM', null, 'recruitment'); //windesheim@hero.eu
        }
        return 'OK';
    }

    @AuraEnabled 
    public static String sendAanvraag(String functieTitel, String functieEisen, String werkzaamheden, String standplaats,
        String uurTarief, String aantalUren, String startDatum, String duurOpdracht,
        String mogelijkheidVerlengen, String mogelijkheidOvernemen, String duurVerlenging, String deadlineCV, String aanvulling,
        String contactpersoon, String emailContactPersoon, String telContactPersoon,
        List<String> documentIds, String goedkeurderVelden, String voorkeursKandidaatgegevens, String voorkeursKandidaatCheckbox,
        String showDeadlineInleverenCVs, String showMogelijkheidOvernemen, String showGoedkeurderVelden, String kostenPlaats, User u){
    
        startFutureAanvraag( functieTitel,  functieEisen,  werkzaamheden,  standplaats,
        uurTarief,  aantalUren,  startDatum,  duurOpdracht,
        mogelijkheidVerlengen, mogelijkheidOvernemen,  duurVerlenging,  deadlineCV,  aanvulling,
        contactpersoon,  emailContactPersoon,  telContactPersoon,
        documentIds, goedkeurdervelden, voorkeursKandidaatgegevens, u.FirstName, u.LastName, u.ContactId, u.Email, u.AccountName__c,
        showDeadlineInleverenCVs, voorkeursKandidaatCheckbox, showMogelijkheidOvernemen, showGoedkeurderVelden, kostenPlaats);

        return 'OK'; 
    }

    @future
    public static void startFutureAanvraag(String functieTitel, String functieEisen, String werkzaamheden, String standplaats,
        String uurTarief, String aantalUren, String startDatum, String duurOpdracht,
        String mogelijkheidVerlengen, String mogelijkheidOvernemen, String duurVerlenging, String deadlineCV, String aanvulling,
        String contactpersoon, String emailContactPersoon, String telContactPersoon,
        List<String> documentIds, String goedkeurdervelden, String voorkeursKandidaatgegevens, String userFirstName, String userLastName, String userContactId,
        String userEmail, String UserAccountName, String showDeadlineInleverenCVs, String voorkeursKandidaatCheckbox, String showMogelijkheidOvernemen, String showGoedkeurderVelden, String kostenPlaats){
        
        Goedkeurders goedkeurders = (Goedkeurders) JSON.deserialize(goedkeurdervelden, Goedkeurders.class);
        Voorkeurskandidaat voorkeurskandidaat = (Voorkeurskandidaat) JSON.deserialize(voorkeursKandidaatgegevens, Voorkeurskandidaat.class);

        String totaleAanvulling = aanvulling + ' - Naam goedkeurder 1: ' + goedkeurders.goedkeurderNaam1 + ' - Email goedkeurder 1: ' + goedkeurders.goedkeurderEmail1;
        totaleAanvulling += ' - Naam goedkeurder 2: ' + goedkeurders.goedkeurderNaam2 + ' - Email goedkeurder 2: ' + goedkeurders.goedkeurderEmail2;
        totaleAanvulling += ' - Naam tekeningsbevoegde: ' + goedkeurders.tekeningsBevoegdeNaam + ' - Email tekeningsbevoegde: ' + goedkeurders.tekeningsBevoegdeEmail;
        totaleAanvulling += ' - Kostenplaats: ' + kostenPlaats;

        Contact c = [SELECT Id, AccountId FROM Contact WHERE id = :userContactId];
        cxsrec__cxsPosition__c job = new cxsrec__cxsPosition__c();
        job.Hero_Customer_Job_Name__c = functieTitel; 
        job.cxsrec__Job_requirements__c = functieEisen;
        job.Name = functieTitel;
        job.cxsrec__Job_description__c = werkzaamheden;
        job.cxsrec__Location__c = standplaats;
        job.HERO_Indication_of_rate_on_website__c = uurTarief;
        job.HERO_Hours_per_week__c = aantalUren;
        job.Startdate_text__c = String.valueOf(startDatum);
        job.cxsrec__Job_start_date__c = Date.valueOf(startDatum);
        job.HERO_Duration__c = duurOpdracht;
        job.cxsrec__Duration_prolongation_optional__c = mogelijkheidVerlengen != 'Ja' ? false : true;
        job.Mogelijkheid_Overnemen__c = mogelijkheidOvernemen != 'Ja' ? false : true;
        job.Duur_verlenging__c = duurVerlenging;
        job.HERO_External_deadline__c = deadlineCV != null ? Date.valueOf(deadlineCV) : null;
        job.HERO_Extra_portal_information__c = totaleAanvulling;
        job.cxsrec__Hiringmanager__c = c.Id;  //'0030D00000UdfMaQAJ'
        job.cxsrec__Account__c = c.AccountId; //c.AccountId; 0010X00004N7wyOQAR
        job.cxsrec__Status__c = 'Expected';
        job.cxsrec__Channel_Internet_start_date__c = Date.today();
        job.RecordTypeId = Schema.SObjectType.cxsrec__cxsPosition__c.getRecordTypeInfosByName().get('Portal job').getRecordTypeId();
        insert job;

        List<ContentDocumentLink> contentDocumentLinksToInsert = new List<ContentDocumentLink>();
        for(String id : documentIds){
            ContentDocumentLink linkMessage = new ContentDocumentLink();
            linkMessage.ContentDocumentId = id;
            linkMessage.LinkedEntityId = job.id;
            linkMessage.shareType = 'V';
            linkMessage.visibility = 'AllUsers';
            contentDocumentLinksToInsert.add(linkMessage);
        }
        insert contentDocumentLinksToInsert;

        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'EmailNieuweAanvraag' LIMIT 1];
        String HTMLBodyGeneral = sr.Body.toString();
        if(!Test.isRunningTest()){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{naamOpdrachtgever}', UserAccountName);
        }
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{functieTitel}', functieTitel != null ? functieTitel: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{functieEisen}', functieEisen != null ? functieEisen: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{kostenPlaats}', kostenPlaats != null ? kostenPlaats: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{werkzaamheden}', werkzaamheden != null ? werkzaamheden: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{standplaats}', standplaats != null ? standplaats : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{uurTarief}', uurTarief != null ? uurTarief: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{aantalUren}', aantalUren != null ? aantalUren : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{startDatum}', startDatum != null ? Date.valueOf(startDatum).format() : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{duurOpdracht}', duurOpdracht != null ? duurOpdracht : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{mogelijkheidVerlengen}', mogelijkheidVerlengen != null ? mogelijkheidVerlengen : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{duurVerlenging}', duurVerlenging != null ? duurVerlenging : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{deadlineCV}', deadlineCV != null ? Date.valueOf(deadlineCV).format() : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{aanvulling}', aanvulling != null ? aanvulling : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{aanvullendeDocumenten}', 'Zie bijlage(n)');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{contactpersoon}', contactpersoon != null ? contactpersoon : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{emailContactPersoon}', emailContactPersoon != null ? emailContactPersoon : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{telContactPersoon}', telContactPersoon != null ? telContactPersoon : '');

        if(showMogelijkheidOvernemen == 'true'){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{mogelijkheidOvernemen}', mogelijkheidOvernemen);
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startMogelijkheidOvernemen}').remove('{eindMogelijkheidOvernemen}');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startMogelijkheidOvernemen}') + HTMLBodyGeneral.substringAfter('{eindMogelijkheidOvernemen}');
        }

        if(showGoedkeurderVelden == 'true'){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderNaam1}', goedkeurders.goedkeurderNaam1 != null ? goedkeurders.goedkeurderNaam1 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderEmail1}', goedkeurders.goedkeurderEmail1 != null ? goedkeurders.goedkeurderEmail1 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderNaam2}', goedkeurders.goedkeurderNaam2 != null ? goedkeurders.goedkeurderNaam2 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderEmail2}', goedkeurders.goedkeurderEmail2 != null ? goedkeurders.goedkeurderEmail2 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{tekeningsBevoegdeNaam}', goedkeurders.tekeningsBevoegdeNaam != null ? goedkeurders.tekeningsBevoegdeNaam : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{tekeningsBevoegdeEmail}', goedkeurders.tekeningsBevoegdeEmail != null ? goedkeurders.tekeningsBevoegdeEmail : '');
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startGoedkeurdervelden}').remove('{eindeGoedkeurdervelden}');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startGoedkeurdervelden}') + HTMLBodyGeneral.substringAfter('{eindeGoedkeurdervelden}');
        }

        if(voorkeursKandidaatCheckbox == 'true'){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{voorkeursKandidaatName}', voorkeurskandidaat.voorkeursKandidaatName != null ? voorkeurskandidaat.voorkeursKandidaatName : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{voorkeursKandidaatEmail}', voorkeurskandidaat.voorkeursKandidaatEmail != null ? voorkeurskandidaat.voorkeursKandidaatEmail : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{voorkeursKandidaatTel}', voorkeurskandidaat.voorkeursKandidaatTel != null ? voorkeurskandidaat.voorkeursKandidaatTel : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{voorkeursKandidaatTarief}', voorkeurskandidaat.voorkeursKandidaatTarief != null ? voorkeurskandidaat.voorkeursKandidaatTarief : '');  
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startVoorkeurskandidaatvelden}').remove('{eindeVoorkeurskandidaatvelden}');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startVoorkeurskandidaatvelden}') + HTMLBodyGeneral.substringAfter('{eindeVoorkeurskandidaatvelden}');
        }

        if(showDeadlineInleverenCVs == 'true'){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{deadlineCV}', deadlineCV != null ? deadlineCV : '');
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startDeadlineCV}').remove('{eindeDeadlineCV}');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startDeadlineCV}') + HTMLBodyGeneral.substringAfter('{eindeDeadlineCV}');
        }


        String HTMLBodyIntern = HTMLBodyGeneral;
        String HTMLBodyExtern = HTMLBodyGeneral;

        HTMLBodyIntern = HTMLBodyIntern.replace('{introtext}', 'Er is een nieuwe aanvraag aangemeld via het Portal: ' + URL.getSalesforceBaseUrl().toExternalForm() + '/' + job.Id);
        HTMLBodyIntern = HTMLBodyIntern.replace('{firstNameToMailTo}', '');
        
        HTMLBodyExtern = HTMLBodyExtern.replace('{firstNameToMailTo}', contactpersoon);
        HTMLBodyExtern = HTMLBodyExtern.replace('{introtext}', 'Bedankt voor het plaatsen van een nieuwe aanvraag. Als onderstaande gegevens niet kloppen kunt u een mail sturen naar aanvragen@hero.eu');

        //sendEmail('sigrid.mulder@hero.eu', HTMLBodyExtern, 'Bevestiging nieuwe aanvraag', documentIds, 'aanvragen'); //userEmail
        
        sendEmail('aanvragen@hero.eu', HTMLBodyIntern, 'Nieuwe aanvraag via Portal', documentIds, 'aanvragen'); //aanvragen@hero.eu
        
        sendEmail(userEmail, HTMLBodyExtern, 'Bevestiging nieuwe aanvraag', documentIds, 'aanvragen'); //userEmail
        if(UserAccountName == 'Noordwest Ziekenhuisgroep'){
            sendEmail('noordwestziekenhuisgroep@hero.eu', HTMLBodyIntern, 'Nieuwe aanvraag via Portal', documentIds, 'aanvragen'); //noordwestziekenhuisgroep@hero.eu
        }else if(UserAccountName == 'Windesheim'){
            sendEmail('windesheim@hero.eu', HTMLBodyIntern, 'Nieuwe aanvraag via Portal', documentIds, 'aanvragen'); //windesheim@hero.eu
            sendEmail('pjm.broekhaar@windesheim.nl', HTMLBodyExtern, 'Bevestiging nieuwe aanvraag', documentIds, 'aanvragen'); //pjm.broekhaar@windesheim.nl
        }else if(UserAccountName == 'Brinks'){
            sendEmail('brinks@hero.eu', HTMLBodyIntern, 'Nieuwe aanvraag via Portal', documentIds, 'aanvragen');
            sendEmail('judith.theunissen@brinks.com', HTMLBodyExtern, 'Bevestiging nieuwe aanvraag', documentIds, 'aanvragen'); //judith.theunissen@brinks.com
        }
    }

    @AuraEnabled(cacheable=true)
    public static String sendInzetAanmelden(String firstName, String lastName, String email, String geboorteDatum, String phone, String bureauInfo, String inzetType,
        String functie, String vog, String vogOpties, String plaatsWerkzaamheden, String startDatum, String eindDatum, String urenPerWeek,
        String uurTarief, String reiskostenVergoeding, String kilometerVergoeding,
        String afspraken, String bijzonderheden, String grootboekRekening, String kostenplaats, String kostendrager,
        String goedkeurderNaam1, String goedkeurderEmail1, String goedkeurderNaam2, String goedkeurderEmail2,
        String tekeningsBevoegdeNaam, String tekeningsBevoegdeEmail, String showGoedkeurderPage, String showNWZKostenplaatsRequired,  User u){

        Bureau bureau = (Bureau) JSON.deserialize(bureauInfo, Bureau.class);

        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'EmailNieuweInzet' LIMIT 1];
        String HTMLBodyGeneral = sr.Body.toString();
        if(!Test.isRunningTest()){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{naamOpdrachtgever}', u.AccountName__c);
        }
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{firstName}', firstName != null ? firstName : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{lastName}', lastName != null ? lastName : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{geboorteDatum}', geboorteDatum != null ? Date.valueOf(geboorteDatum).format() : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{email}', email != null ? email : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{phone}', phone != null ? phone : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{inzetType}', inzetType != null ? inzetType : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{bureauNaam}', bureau.bureauNaam != null ? bureau.bureauNaam : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{voornaamContact}', bureau.voornaamContact != null ? bureau.voornaamContact : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{achternaamContact}', bureau.achternaamContact != null ? bureau.achternaamContact : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{emailContact}', bureau.emailContact != null ? bureau.emailContact : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{telefoonContact}', bureau.telefoonContact != null ? bureau.telefoonContact : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{functie}', functie != null ? functie : '');

        HTMLBodyGeneral = HTMLBodyGeneral.replace('{plaatsWerkzaamheden}', plaatsWerkzaamheden != null ? plaatsWerkzaamheden : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{startDatum}', startDatum != null ? Date.valueOf(startDatum).format() : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{eindDatum}', eindDatum != null ? Date.valueOf(eindDatum).format() : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{urenPerWeek}', urenPerWeek != null ? urenPerWeek : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{uurTarief}', uurTarief != null ? uurTarief: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{reiskostenVergoeding}', reiskostenVergoeding != null ? reiskostenVergoeding: '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{kilometerVergoeding}', kilometerVergoeding  != null ? kilometerVergoeding : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{afspraken}', afspraken  != null ? afspraken : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{bijzonderheden}', bijzonderheden  != null ? bijzonderheden : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{grootboekRekening}', grootboekRekening  != null ? grootboekRekening : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{kostenplaats}', kostenplaats != null ? kostenplaats : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{kostendrager}', kostendrager  != null ? kostendrager : '');
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{contactpersoon}', u.LastName);
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{emailContactPersoon}', u.Email != null ? u.Email : '') ;
        HTMLBodyGeneral = HTMLBodyGeneral.replace('{telContactPersoon}', u.Phone != null ? u.Phone : '');

        if(vog != null){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{vog}', vog != null ? vog : '');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{vog}', vogOpties != null ? vogOpties : '');
        }
        if(inzetType == 'zzp\'er'){
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startBureau}') + HTMLBodyGeneral.substringAfter('{eindBureau}');    
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startBureau}').remove('{eindBureau}');
        }
        if(reiskostenVergoeding == 'Nee'){
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startKilometerVergoeding}') + HTMLBodyGeneral.substringAfter('{eindeKilometerVergoeding}');    
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startKilometerVergoeding}').remove('{eindeKilometerVergoeding}');
        }
        if(showGoedkeurderPage == 'true'){
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderNaam1}', goedkeurderNaam1 != null ? goedkeurderNaam1 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderEmail1}', goedkeurderEmail1 != null ? goedkeurderEmail1 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderNaam2}', goedkeurderNaam2 != null ? goedkeurderNaam2 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{goedkeurderEmail2}', goedkeurderEmail2 != null ? goedkeurderEmail2 : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{tekeningsBevoegdeNaam}', tekeningsBevoegdeNaam != null ? tekeningsBevoegdeNaam : '');
            HTMLBodyGeneral = HTMLBodyGeneral.replace('{tekeningsBevoegdeEmail}', tekeningsBevoegdeEmail != null ? tekeningsBevoegdeEmail : '');
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startGoedkeurdervelden}').remove('{eindeGoedkeurdervelden}');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startGoedkeurdervelden}') + HTMLBodyGeneral.substringAfter('{eindeGoedkeurdervelden}');
        }
        if(showNWZKostenplaatsRequired == 'true' ){
            HTMLBodyGeneral = HTMLBodyGeneral.remove('{startGrootboekRekeningEnKostendrager}').remove('{eindeGrootboekRekeningEnKostendrager}');
        }else{
            HTMLBodyGeneral = HTMLBodyGeneral.substringBefore('{startGrootboekRekeningEnKostendrager}') + HTMLBodyGeneral.substringAfter('{eindeGrootboekRekeningEnKostendrager}');    
        }

        String HTMLBodyIntern = HTMLBodyGeneral;
        String HTMLBodyExtern = HTMLBodyGeneral;

        HTMLBodyIntern = HTMLBodyIntern.replace('{introtext}', 'Er is een nieuwe kandidaat aangemeld via het Portal:');
        HTMLBodyIntern = HTMLBodyIntern.replace('{firstNameToMailTo}', 'afdeling contractbeheer');
        
        HTMLBodyExtern = HTMLBodyExtern.replace('{introtext}', 'Bedankt voor het aanmelden van {firstName} {lastName}.<br/> <br/> Mochten deze gegevens niet kloppen neem dan contact op met contracts@hero.eu.');
        HTMLBodyExtern = HTMLBodyExtern.replace('{firstName}', firstName);
        HTMLBodyExtern = HTMLBodyExtern.replace('{lastName}', lastName);
        HTMLBodyExtern = HTMLBodyExtern.replace('{firstNameToMailTo}', u?.FirstName != null ? u.FirstName : '');
 
        sendEmail('contracts@hero.eu', HTMLBodyIntern, 'Nieuwe inzet aangemeld via Portal', null, 'contracts'); //contracts@hero.eu
        sendEmail(u.email, HTMLBodyExtern, 'Aanmelding inzet', null, 'contracts'); //u.email
        if(u.AccountName__c == 'Noordwest Ziekenhuisgroep'){
            sendEmail('noordwestziekenhuisgroep@hero.eu', HTMLBodyIntern, 'Nieuwe inzet aangemeld via Portal', null, 'contracts'); //noordwestziekenhuisgroep@hero.eu
        }else if(u.AccountName__c == 'Windesheim'){
            sendEmail('windesheim@hero.eu', HTMLBodyIntern, 'Nieuwe inzet aangemeld via Portal', null, 'contracts'); //windesheim@hero.eu
            sendEmail('pjm.broekhaar@windesheim.nl', HTMLBodyExtern, 'Aanmelding inzet', null, 'contracts'); //pjm.broekhaar@windesheim.nl
        }

        return 'OK';
    }

    public static void sendEmail(String emailAddress, String HTMLBody, String subject, List<String> attachmentIds, String aanvraagOfAanmeldingOfRecruitment){
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.toAddresses = new String[] {emailAddress };
        switch on aanvraagOfAanmeldingOfRecruitment {
            when 'recruitment' {  
                message.setOrgWideEmailAddressId(LABEL.OrgWideEmailRecruitment);
            }  
            when 'aanvragen' {  
                message.setOrgWideEmailAddressId(LABEL.OrgWideEmailAanvragen);
            }
            when 'contracts' {  
                message.setOrgWideEmailAddressId(LABEL.OrgWideEmailContracts);  
            }
            when else {     
                message.setOrgWideEmailAddressId(LABEL.OrgWideEmailContracts);
            }
        }

        message.subject = subject;
        message.htmlbody = HTMLBody;
        if(attachmentIds != null){
            List<String> contentVersionIds =  new List<String>();
            for(ContentDocument thisCd : [SELECT LatestPublishedVersionId FROM ContentDocument WHERE Id IN :attachmentIds]) {
                contentVersionIds.add(thisCd.LatestPublishedVersionId);
            }
            message.setEntityAttachments(contentVersionIds);
        }

        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};

        if(!Test.isRunningTest()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        }
    }

    public class Bureau{
        public String bureauNaam;
        public String voornaamContact;
        public String achternaamContact;
        public String emailContact;
        public String telefoonContact;
    }

    public class Goedkeurders{
        public String goedkeurderNaam1;
        public String goedkeurderEmail1;
        public String goedkeurderNaam2;
        public String goedkeurderEmail2;
        public String tekeningsBevoegdeEmail;
        public String tekeningsBevoegdeNaam;
    }

    public class Voorkeurskandidaat{
        public String voorkeursKandidaatName;
        public String voorkeursKandidaatEmail;
        public String voorkeursKandidaatTarief;
        public String voorkeursKandidaatTel;
    }
}