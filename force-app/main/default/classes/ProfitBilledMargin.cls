global class ProfitBilledMargin implements Schedulable{
    
    //Execute class to schedule
    global void execute(SchedulableContext ctx){
        retrieveCustomerMargins();
        retrieveTeamMargins();
    }
    
    //Custom MetaDataTable ProfitValues is filled with the Token, URL and Filter     
    Public static Map<String, String> ProfitValues{
        get{
            if(ProfitValues == NULL){ 
                ProfitValues = new Map<String, String>();
                for(ProfitValues__mdt pv : [SELECT DeveloperName, Value__c FROM ProfitValues__mdt]){
                    ProfitValues.put(pv.DeveloperName, pv.Value__c);
                }
            }
            return ProfitValues;
        } set;        
    }
    
    Public static List<ProfitInvoice> ProfitCallout(Integer skip, Integer take){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        Integer lastYear = Date.today().year()-1;
        String Filter = 'filterfieldids=Boekjaar&filtervalues=' + lastYear + '&operatortypes=2&';
        if(ProfitValues.containsKey('MargeFilter')) Filter = ProfitValues.get('MargeFilter'); //I want to be able to refresh older data, can make an entry in the table 'MargeFilter'
        
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(ProfitValues.get('token'))) );
        request.setEndpoint( ProfitValues.get('MargeURL') + Filter + 'skip=' + skip + '&take=' + take); //Filter for the Metadatatable 'filterfieldids=Boekjaar&filtervalues=2021&operatortypes=1&'
        HttpResponse response = new HttpResponse();
        
        If(Test.isRunningTest()){
            response.setStatus('OK');
            response.setStatusCode(200);
            response.setBody('{"skip": 0,"take": 100,"rows": [{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001929", "Project_Omschrijving":"Rutger Stoit, 122%", "Detachant_ID":"8739", "Detachant_Naam":"Stoit, R. (Rutger)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005257", "Leverancier_Naam":"MedWay Talent B.V.", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD RS19", "Nacalc_Omschrijving":"Rutger Stoit", "Uurtype_code":"G", "Kostprijs":"81.79", "Verkoopprijs":"83.01", "Aantal":"4", "Kostprijs_Totaal":"327.16", "Verkoop_Totaal":"332.04"}, '+                             
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001929", "Project_Omschrijving":"Rutger Stoit, 147%", "Detachant_ID":"8739", "Detachant_Naam":"Stoit, R. (Rutger)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005257", "Leverancier_Naam":"MedWay Talent B.V.", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD RS19", "Nacalc_Omschrijving":"Rutger Stoit", "Uurtype_code":"G", "Kostprijs":"98.55", "Verkoopprijs":"100.02", "Aantal":"2.5", "Kostprijs_Totaal":"246.38", "Verkoop_Totaal":"250.05"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001929", "Project_Omschrijving":"Rutger Stoit (kilometervergoeding)", "Detachant_ID":"8739", "Detachant_Naam":"Stoit, R. (Rutger)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005257", "Leverancier_Naam":"MedWay Talent B.V.", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD RS22", "Nacalc_Omschrijving":"Rutger Stoit (kilometervergoeding)", "Uurtype_code":"G", "Kostprijs":"0.19", "Verkoopprijs":"0", "Aantal":"1400", "Kostprijs_Totaal":"266", "Verkoop_Totaal":"0"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001929", "Project_Omschrijving":"Rutger Stoit (kilometervergoeding)", "Detachant_ID":"8739", "Detachant_Naam":"Stoit, R. (Rutger)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005257", "Leverancier_Naam":"MedWay Talent B.V.", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD RS22", "Nacalc_Omschrijving":"Rutger Stoit (kilometervergoeding)", "Uurtype_code":"G", "Kostprijs":"0.19", "Verkoopprijs":"0.19", "Aantal":"1400", "Kostprijs_Totaal":"266", "Verkoop_Totaal":"266"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001770", "Project_Omschrijving":"Andy van Waes", "Detachant_ID":"8275", "Detachant_Naam":"Waes, A.G. van (Andy)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005028", "Leverancier_Naam":"Stelvio Finance B.V.", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD AW4", "Nacalc_Omschrijving":"Andy van Waes", "Uurtype_code":"G", "Kostprijs":"132.5", "Verkoopprijs":"133.5", "Aantal":"6", "Kostprijs_Totaal":"795", "Verkoop_Totaal":"801"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001900", "Project_Omschrijving":"Shanna Ramjad, 147%", "Detachant_ID":"8823", "Detachant_Naam":"Ramjad, S. (Shanna)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005348", "Leverancier_Naam":"S.Ramjad", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD SR2", "Nacalc_Omschrijving":"Shanna Ramjad", "Uurtype_code":"G", "Kostprijs":"95.55", "Verkoopprijs":"95.55", "Aantal":"1", "Kostprijs_Totaal":"95.55", "Verkoop_Totaal":"95.55"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001900", "Project_Omschrijving":"Shanna Ramjad, 152%", "Detachant_ID":"8823", "Detachant_Naam":"Ramjad, S. (Shanna)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005348", "Leverancier_Naam":"S.Ramjad", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD SR2", "Nacalc_Omschrijving":"Shanna Ramjad", "Uurtype_code":"G", "Kostprijs":"98.8", "Verkoopprijs":"98.8", "Aantal":"6", "Kostprijs_Totaal":"592.8", "Verkoop_Totaal":"592.8"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001900", "Project_Omschrijving":"Shanna Ramjad, 138%", "Detachant_ID":"8823", "Detachant_Naam":"Ramjad, S. (Shanna)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005348", "Leverancier_Naam":"S.Ramjad", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD SR2", "Nacalc_Omschrijving":"Shanna Ramjad", "Uurtype_code":"G", "Kostprijs":"89.7", "Verkoopprijs":"89.7", "Aantal":"1.5", "Kostprijs_Totaal":"134.55", "Verkoop_Totaal":"134.55"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001900", "Project_Omschrijving":"Shanna Ramjad (kilometervergoeding)", "Detachant_ID":"8823", "Detachant_Naam":"Ramjad, S. (Shanna)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005348", "Leverancier_Naam":"S.Ramjad", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD SR3", "Nacalc_Omschrijving":"Shanna Ramjad (kilometervergoeding)", "Uurtype_code":"G", "Kostprijs":"0.19", "Verkoopprijs":"0.19", "Aantal":"99", "Kostprijs_Totaal":"18.81", "Verkoop_Totaal":"18.81"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001777", "Project_Omschrijving":"Ingemar Emanuel", "Detachant_ID":"8280", "Detachant_Naam":"Emanuel, I. (Ingemar)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1001230", "Klant_Naam":"Stichting Noordwest Ziekenhuisgroep", "Leverancier_ID":"1005031", "Leverancier_Naam":"Ingemar Emanuel", "Administratie_ID":"10", "Administratie_Naam":"Hero Healthcare Services B.V.", "Nacalc_Itemcode":"HeroD IE", "Nacalc_Omschrijving":"Ingemar Emanuel", "Uurtype_code":"G", "Kostprijs":"62.5", "Verkoopprijs":"62.5", "Aantal":"90", "Kostprijs_Totaal":"5625", "Verkoop_Totaal":"5625"}, '+
                             '{"Boekjaar":"2021", "Periode":"2", "Project_ID":"001909", "Project_Omschrijving":"Jos Noorlander", "Detachant_ID":"8865", "Detachant_Naam":"Noorlander, J. (Jos)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003654", "Leverancier_Naam":"Arlande ProjectPartners B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD JN8", "Nacalc_Omschrijving":"Jos Noorlander", "Uurtype_code":"G", "Kostprijs":"77.5", "Verkoopprijs":"80", "Aantal":"96", "Kostprijs_Totaal":"7440", "Verkoop_Totaal":"7680"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001748", "Project_Omschrijving":"Huub Overbeek", "Detachant_ID":"8181", "Detachant_Naam":"Overbeek, H.C.M. (Huub)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003654", "Leverancier_Naam":"Arlande ProjectPartners B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD HO2", "Nacalc_Omschrijving":"Huub Overbeek", "Uurtype_code":"G", "Kostprijs":"115", "Verkoopprijs":"117.5", "Aantal":"159", "Kostprijs_Totaal":"18285", "Verkoop_Totaal":"18682.5"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001220", "Project_Omschrijving":"Simeon Bakker", "Detachant_ID":"5879", "Detachant_Naam":"Bakker, S. (Simeon)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003671", "Leverancier_Naam":"Tesorion Operations B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD SB8", "Nacalc_Omschrijving":"Simeon Bakker", "Uurtype_code":"G", "Kostprijs":"107.5", "Verkoopprijs":"110", "Aantal":"160", "Kostprijs_Totaal":"17200", "Verkoop_Totaal":"17600"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001253", "Project_Omschrijving":"Joris Borm", "Detachant_ID":"6049", "Detachant_Naam":"Borm, J.S. (Joris)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003765", "Leverancier_Naam":"T.I. Technical Intelligence", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD JB23", "Nacalc_Omschrijving":"Joris Borm", "Uurtype_code":"G", "Kostprijs":"94.5", "Verkoopprijs":"97.5", "Aantal":"40.75", "Kostprijs_Totaal":"3850.88", "Verkoop_Totaal":"3973.13"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001492", "Project_Omschrijving":"Leon Chevalking", "Detachant_ID":"7201", "Detachant_Naam":"Chevalking, S.K.L. (Leon)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1004413", "Leverancier_Naam":"Reiander Management B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD LC1", "Nacalc_Omschrijving":"Leon Chevalking", "Uurtype_code":"G", "Kostprijs":"99.5", "Verkoopprijs":"102.5", "Aantal":"123", "Kostprijs_Totaal":"12238.5", "Verkoop_Totaal":"12607.5"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001134", "Project_Omschrijving":"Dennis van der Aalst", "Detachant_ID":"5449", "Detachant_Naam":"Aalst, D.L.M. van der (Dennis)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003417", "Leverancier_Naam":"OSC B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD DA6", "Nacalc_Omschrijving":"Dennis van der Aalst", "Uurtype_code":"G", "Kostprijs":"87.5", "Verkoopprijs":"90", "Aantal":"160", "Kostprijs_Totaal":"14000", "Verkoop_Totaal":"14400"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001952", "Project_Omschrijving":"Remco Eijking", "Detachant_ID":"9006", "Detachant_Naam":"Eijking, R.W.J. (Remco)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1005441", "Leverancier_Naam":"Triage IT", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD RE10", "Nacalc_Omschrijving":"Remco Eijking", "Uurtype_code":"G", "Kostprijs":"100", "Verkoopprijs":"102.5", "Aantal":"144", "Kostprijs_Totaal":"14400", "Verkoop_Totaal":"14760"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001306", "Project_Omschrijving":"Mark Messink", "Detachant_ID":"6296", "Detachant_Naam":"Messink, E.M. (Mark)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003911", "Leverancier_Naam":"IT-to-IT B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD MM13", "Nacalc_Omschrijving":"Mark Messink", "Uurtype_code":"G", "Kostprijs":"90", "Verkoopprijs":"92.5", "Aantal":"160", "Kostprijs_Totaal":"14400", "Verkoop_Totaal":"14800"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001411", "Project_Omschrijving":"Sven de Prez", "Detachant_ID":"6815", "Detachant_Naam":"Prez, E.S. de (Sven)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003654", "Leverancier_Naam":"Arlande ProjectPartners B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD SP3", "Nacalc_Omschrijving":"Sven de Prez", "Uurtype_code":"G", "Kostprijs":"97.24", "Verkoopprijs":"99.74", "Aantal":"104", "Kostprijs_Totaal":"10112.96", "Verkoop_Totaal":"10372.96"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001281", "Project_Omschrijving":"Berry Sonneveldt", "Detachant_ID":"6165", "Detachant_Naam":"Sonneveldt, B. (Berry)", "SF_PlacementId":"", "Projectgroep":"HeroBrok", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1003654", "Leverancier_Naam":"Arlande ProjectPartners B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD BS4", "Nacalc_Omschrijving":"Berry Sonneveldt", "Uurtype_code":"G", "Kostprijs":"101", "Verkoopprijs":"103.5", "Aantal":"160", "Kostprijs_Totaal":"16160", "Verkoop_Totaal":"16560"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001964", "Project_Omschrijving":"Heng Khoon Boey", "Detachant_ID":"9033", "Detachant_Naam":"Boey, H.K. (Heng Khoon)", "SF_PlacementId":"P-0309", "Projectgroep":"HeroDeta", "Klant_ID":"1005060", "Klant_Naam":"ilionx Group BV", "Leverancier_ID":"1005455", "Leverancier_Naam":"Boey Consulting", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD HB10", "Nacalc_Omschrijving":"Heng Khoon Boey", "Uurtype_code":"G", "Kostprijs":"77.5", "Verkoopprijs":"90", "Aantal":"72", "Kostprijs_Totaal":"5580", "Verkoop_Totaal":"6480"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001859", "Project_Omschrijving":"Sidney de Vries", "Detachant_ID":"4098", "Detachant_Naam":"Vries, S. de (Sidney)", "SF_PlacementId":"P-0288", "Projectgroep":"HeroDeta", "Klant_ID":"1004198", "Klant_Naam":"Renewi Support B.V.", "Leverancier_ID":"1002648", "Leverancier_Naam":"Goby ICT diensten B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD SV16", "Nacalc_Omschrijving":"Sidney de Vries", "Uurtype_code":"G", "Kostprijs":"105", "Verkoopprijs":"125", "Aantal":"128", "Kostprijs_Totaal":"13440", "Verkoop_Totaal":"16000"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"000949", "Project_Omschrijving":"Frank Wijte", "Detachant_ID":"4395", "Detachant_Naam":"Wijte, F.J.N. (Frank)", "SF_PlacementId":"", "Projectgroep":"HeroDeta", "Klant_ID":"1002671", "Klant_Naam":"Stichting Beter Leven Keurmerk", "Leverancier_ID":"1002816", "Leverancier_Naam":"Forward Business Solutions | Support B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD FW6", "Nacalc_Omschrijving":"Frank Wijte", "Uurtype_code":"G", "Kostprijs":"95", "Verkoopprijs":"110", "Aantal":"141.5", "Kostprijs_Totaal":"13442.5", "Verkoop_Totaal":"15565"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"000644", "Project_Omschrijving":"Sandro Gori", "Detachant_ID":"2960", "Detachant_Naam":"Gori, A.C.J. (Sandro)", "SF_PlacementId":"", "Projectgroep":"HeroDeta", "Klant_ID":"1001948", "Klant_Naam":"Centric Netherlands B.V.", "Leverancier_ID":"1001981", "Leverancier_Naam":"Ormer ICT Staffing BV", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD SG3", "Nacalc_Omschrijving":"Sandro Gori", "Uurtype_code":"G", "Kostprijs":"74.5", "Verkoopprijs":"83", "Aantal":"160", "Kostprijs_Totaal":"11920", "Verkoop_Totaal":"13280"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001822", "Project_Omschrijving":"Felix Planjer", "Detachant_ID":"8507", "Detachant_Naam":"Planjer, F. (Felix)", "SF_PlacementId":"P-0282", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1002901", "Leverancier_Naam":"The NextGen B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD FP", "Nacalc_Omschrijving":"Felix Planjer", "Uurtype_code":"G", "Kostprijs":"79", "Verkoopprijs":"85", "Aantal":"160", "Kostprijs_Totaal":"12640", "Verkoop_Totaal":"13600"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001491", "Project_Omschrijving":"Niek Schouten", "Detachant_ID":"7196", "Detachant_Naam":"Schouten, N.L.D. (Niek)", "SF_PlacementId":"P-0169", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004411", "Leverancier_Naam":"Schouten Networks", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD NS6", "Nacalc_Omschrijving":"Niek Schouten", "Uurtype_code":"G", "Kostprijs":"80", "Verkoopprijs":"80", "Aantal":"160", "Kostprijs_Totaal":"12800", "Verkoop_Totaal":"12800"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001723", "Project_Omschrijving":"Cor van Steenoven", "Detachant_ID":"8105", "Detachant_Naam":"Steenoven, C. van (Cor)", "SF_PlacementId":"P-0246", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004934", "Leverancier_Naam":"CVS Consultancy", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD CS9", "Nacalc_Omschrijving":"Cor van Steenoven", "Uurtype_code":"G", "Kostprijs":"75", "Verkoopprijs":"89", "Aantal":"144", "Kostprijs_Totaal":"10800", "Verkoop_Totaal":"12816"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001185", "Project_Omschrijving":"Eric ter Beek", "Detachant_ID":"5749", "Detachant_Naam":"Beek, E. ter (Eric)", "SF_PlacementId":"", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1003594", "Leverancier_Naam":"Erison.net", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD EB5", "Nacalc_Omschrijving":"Eric ter Beek", "Uurtype_code":"G", "Kostprijs":"88", "Verkoopprijs":"88", "Aantal":"112", "Kostprijs_Totaal":"9856", "Verkoop_Totaal":"9856"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001663", "Project_Omschrijving":"Simon Klees", "Detachant_ID":"7916", "Detachant_Naam":"Klees, S.F. (Simon)", "SF_PlacementId":"P-0232", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004826", "Leverancier_Naam":"Hot Keys", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD SK7", "Nacalc_Omschrijving":"Simon Klees", "Uurtype_code":"G", "Kostprijs":"85", "Verkoopprijs":"102.5", "Aantal":"125", "Kostprijs_Totaal":"10625", "Verkoop_Totaal":"12812.5"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001736", "Project_Omschrijving":"Dimitri Kabatsjnikov", "Detachant_ID":"3434", "Detachant_Naam":"Kabatsjnikov, D. (Dimitri)", "SF_PlacementId":"", "Projectgroep":"HeroDeta", "Klant_ID":"1000700", "Klant_Naam":"KWF Kankerbestrijding", "Leverancier_ID":"1002262", "Leverancier_Naam":"Blackjack Consulting", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD DK3", "Nacalc_Omschrijving":"Dimitri Kabatsjnikov", "Uurtype_code":"G", "Kostprijs":"65", "Verkoopprijs":"75", "Aantal":"160", "Kostprijs_Totaal":"10400", "Verkoop_Totaal":"12000"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001590", "Project_Omschrijving":"Desiree Oldenhuis", "Detachant_ID":"7659", "Detachant_Naam":"Oldenhuis, M.D. (Désirée)", "SF_PlacementId":"P-0210", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1001172", "Leverancier_Naam":"Milana B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD DO", "Nacalc_Omschrijving":"Desiree Oldenhuis", "Uurtype_code":"G", "Kostprijs":"85", "Verkoopprijs":"85", "Aantal":"128", "Kostprijs_Totaal":"10880", "Verkoop_Totaal":"10880"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001765", "Project_Omschrijving":"Jeroen Klaassen", "Detachant_ID":"8265", "Detachant_Naam":"Klaassen, J.P.T.G. (Jeroen)", "SF_PlacementId":"P-0250", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1005023", "Leverancier_Naam":"JKL Solutions", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD JK19", "Nacalc_Omschrijving":"Jeroen Klaassen", "Uurtype_code":"G", "Kostprijs":"63.5", "Verkoopprijs":"82.5", "Aantal":"160", "Kostprijs_Totaal":"10160", "Verkoop_Totaal":"13200"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001808", "Project_Omschrijving":"Jeroen Klaassen (kicback fee)", "Detachant_ID":"8265", "Detachant_Naam":"Klaassen, J.P.T.G. (Jeroen)", "SF_PlacementId":"P-0250", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004963", "Leverancier_Naam":"Fortiflex B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD JK20", "Nacalc_Omschrijving":"Jeroen Klaassen (kicback fee)", "Uurtype_code":"G", "Kostprijs":"2.5", "Verkoopprijs":"0", "Aantal":"160", "Kostprijs_Totaal":"400", "Verkoop_Totaal":"0"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001960", "Project_Omschrijving":"Jurgen Alebregtse", "Detachant_ID":"9028", "Detachant_Naam":"Alebregtse, J.M. (Jurgen)", "SF_PlacementId":"P-0311", "Projectgroep":"HeroDeta", "Klant_ID":"1000656", "Klant_Naam":"Energie Data Services Nederland B.V.", "Leverancier_ID":"1000528", "Leverancier_Naam":"Newspark BV", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD JA10", "Nacalc_Omschrijving":"Jurgen Alebregtse", "Uurtype_code":"G", "Kostprijs":"77.5", "Verkoopprijs":"90", "Aantal":"10", "Kostprijs_Totaal":"775", "Verkoop_Totaal":"900"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001408", "Project_Omschrijving":"Hans Vollebregt", "Detachant_ID":"6854", "Detachant_Naam":"Vollebregt, H.G. (Hans)", "SF_PlacementId":"P-0132", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004217", "Leverancier_Naam":"Maatschap Integration Technology Services", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD HV1", "Nacalc_Omschrijving":"Hans Vollebregt", "Uurtype_code":"G", "Kostprijs":"95", "Verkoopprijs":"95", "Aantal":"156", "Kostprijs_Totaal":"14820", "Verkoop_Totaal":"14820"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001623", "Project_Omschrijving":"Raphael The", "Detachant_ID":"7808", "Detachant_Naam":"The, R.E.H.L. (Raphael)", "SF_PlacementId":"P-0224", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004767", "Leverancier_Naam":"Omnitelligence", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD RT5", "Nacalc_Omschrijving":"Raphael The", "Uurtype_code":"G", "Kostprijs":"60", "Verkoopprijs":"60", "Aantal":"160", "Kostprijs_Totaal":"9600", "Verkoop_Totaal":"9600"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001951", "Project_Omschrijving":"Arnoud Hartman", "Detachant_ID":"9003", "Detachant_Naam":"Hartman, A. (Arnoud)", "SF_PlacementId":"P-0313", "Projectgroep":"HeroDeta", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1004080", "Leverancier_Naam":"Linden IT B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD AH4", "Nacalc_Omschrijving":"Arnoud Hartman", "Uurtype_code":"G", "Kostprijs":"37", "Verkoopprijs":"45", "Aantal":"24", "Kostprijs_Totaal":"888", "Verkoop_Totaal":"1080"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001972", "Project_Omschrijving":"Ismet Dilekci", "Detachant_ID":"9057", "Detachant_Naam":"Dilekci, I. (Ismet)", "SF_PlacementId":"P-0315", "Projectgroep":"HeroDeta", "Klant_ID":"1003303", "Klant_Naam":"De Connectie", "Leverancier_ID":"1004059", "Leverancier_Naam":"igen B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD ID3", "Nacalc_Omschrijving":"Ismet Dilekci", "Uurtype_code":"G", "Kostprijs":"38", "Verkoopprijs":"45", "Aantal":"104", "Kostprijs_Totaal":"3952", "Verkoop_Totaal":"4680"}, '+
                             '{"Boekjaar":"2021", "Periode":"1", "Project_ID":"001870", "Project_Omschrijving":"Jorn Visser", "Detachant_ID":"8685", "Detachant_Naam":"Visser, J. (Jorn)", "SF_PlacementId":"P-0291", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1005260", "Leverancier_Naam":"Nedscaper B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD JV22", "Nacalc_Omschrijving":"Jorn Visser", "Uurtype_code":"G", "Kostprijs":"90", "Verkoopprijs":"107.5", "Aantal":"31", "Kostprijs_Totaal":"2790", "Verkoop_Totaal":"3332.5"}, '+
                             '{"Boekjaar":"2021", "Periode":"2", "Project_ID":"001576", "Project_Omschrijving":"Elmer Rijnders", "Detachant_ID":"7583", "Detachant_Naam":"Rijnders, E. (Elmer)", "SF_PlacementId":"P-0197", "Projectgroep":"HeroDeta", "Klant_ID":"1000895", "Klant_Naam":"Vrije Universiteit Amsterdam", "Leverancier_ID":"1004641", "Leverancier_Naam":"BORN-IT B.V.", "Administratie_ID":"3", "Administratie_Naam":"Hero Interim Professionals B.V.", "Nacalc_Itemcode":"HeroD ER5", "Nacalc_Omschrijving":"Elmer Rijnders", "Uurtype_code":"G", "Kostprijs":"60", "Verkoopprijs":"60", "Aantal":"160", "Kostprijs_Totaal":"9600", "Verkoop_Totaal":"9600"}]}');
        } else {
            response = http.send(request);
        }        
        Result deserializedResults = (Result)JSON.deserialize(response.getBody(), Result.Class);
        
        return deserializedResults.Rows;
    }
    
    @future(callout=true)
    Public static void retrieveTeamMargins(){
        List<ProfitInvoice> invoicelist = new List<ProfitInvoice>();
        Integer skip = 0; Integer take = 1000;
        Boolean looping = TRUE;
        Integer loopcount = 0;
        
        //Retrieve all Invoices from Profit
        do{
            loopcount++;
            List<ProfitInvoice> tempList = ProfitCallOut(skip, take);
            if(tempList.size()>0){
                invoicelist.addAll(tempList);
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping & loopcount<100);
        
        System.debug('InvoiceList Size: ' + invoicelist.size() + ' Looped: ' + loopCount);
        
        Map<String, cxsrec__Placement__c> placementMap = new Map<String, cxsrec__Placement__c>();
        for(cxsrec__Placement__c placement :[SELECT id, Name, HERO_Team__c, Classification__c FROM cxsrec__Placement__c]){
            placementMap.put(placement.Name, placement);
        }
        
        //Jaar, Maand, KlantId, Inzet ID, Totaal Inkoop, Totaal Uren, Totaal Verkoop, Gemiddelde Marge 
        Map<Integer, Map<Integer, Map<String, Map<String, TotalCalc>>>> groupMap = new Map<Integer, Map<Integer, Map<String, Map<String, TotalCalc>>>>();
        
        for(ProfitInvoice pi : invoicelist){
            //Invoices from the future are errors and can be discarded. They also mess up the timeline
            if(pi.periode > Date.today().Month() && pi.Boekjaar == Date.today().Year()) continue;
            
            //Invoices without margin are usualy declared Costs or some kind of internal kick-back and cut the margin in half
            if(pi.Kostprijs_Totaal == pi.Verkoop_Totaal) continue;
            
            //Internal Invoices are also filtered out and skipped in the Profit API
            
            //Check if the Candidate is linked
            if(pi.Detachant_ID == NULL) continue;
            
            //Only interim candidates
            if(pi.Projectgroep != 'HeroDeta') continue;
            
            String pl_Class = 'Leeg'; String pl_Team = 'Leeg';
            if(pi.SF_PlacementId != NULL && placementMap.containsKey(pi.SF_PlacementId)){
                if(placementMap.get(pi.SF_PlacementId).Classification__c!=NULL) pl_Class = placementMap.get(pi.SF_PlacementId).Classification__c;
                if(placementMap.get(pi.SF_PlacementId).HERO_Team__c!=NULL) pl_Team = placementMap.get(pi.SF_PlacementId).HERO_Team__c;
            }
            
            if(groupMap.containsKey(pi.Boekjaar)){
                if(groupMap.get(pi.Boekjaar).containsKey(pi.Periode)){
                    if(groupMap.get(pi.Boekjaar).get(pi.Periode).containsKey(pi.Klant_ID)){
                        if(groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).containsKey(pi.Detachant_ID)){
                            //Invoice lines outside the same project are probably kick-back etc. and hours are already counted, but we do need the invoiced amounts
                            groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).get(pi.Detachant_ID).Inkoop += pi.Kostprijs_Totaal;
                            groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).get(pi.Detachant_ID).Verkoop += pi.Verkoop_Totaal;
                            //So we check the used WorkItem Code, and if its the same we add the hours
                            if(groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).get(pi.Detachant_ID).WS == pi.Nacalc_Itemcode){
                                groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).get(pi.Detachant_ID).Uren += pi.Aantal;
                            }
                            //Check class and Team to see if they need to be updated
                            if(pl_Class != 'Leeg') groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).get(pi.Detachant_ID).Classification = pl_Class;
                            if(pl_Team != 'Leeg') groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).get(pi.Detachant_ID).Team = pl_Team;
                        } else {
                            TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 0);
                            groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Klant_ID).put(pi.Detachant_ID, newCalc);
                        }
                    } else {
                        TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 0);
                        Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                        detachantMap.put(pi.Detachant_ID, newCalc);
                        groupMap.get(pi.Boekjaar).get(pi.Periode).put(pi.Klant_ID, detachantMap);
                    } 
                } else {
                    TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 0);
                    Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                    detachantMap.put(pi.Detachant_ID, newCalc);
                    Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                    klantMap.put(pi.Klant_ID, detachantMap);
                    groupMap.get(pi.Boekjaar).put(pi.Periode, klantMap);
                } 
            } else {
                TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 0);
                Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                detachantMap.put(pi.Detachant_ID, newCalc);
                Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                klantMap.put(pi.Klant_ID, detachantMap);
                Map<Integer, Map<String, Map<String, TotalCalc>>> maandMap = new Map<Integer, Map<String, Map<String, TotalCalc>>>();
                maandMap.put(pi.Periode, klantMap);
                groupMap.put(pi.Boekjaar, maandMap);
            }
        }
        
        Map<Integer, Map<Integer, Map<String, TotalCalc>>> teamMap = new Map<Integer, Map<Integer, Map<String, TotalCalc>>>();
        Map<Integer, Map<Integer, Map<String, TotalCalc>>> classMap = new Map<Integer, Map<Integer, Map<String, TotalCalc>>>();
        
        for(Integer jaar : groupMap.keySet()){
            for(Integer maand : groupMap.get(jaar).keySet()){
                for(String klant_ID : groupMap.get(jaar).get(maand).keySet()){
                    for(String inzet_ID : groupMap.get(jaar).get(maand).get(klant_ID).keySet()){
                        //Group Teams
                        String sTeam = groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).Team;
                        if(teamMap.containsKey(jaar)){
                            if(teamMap.get(jaar).containsKey(maand)){                                
                                if(teamMap.get(jaar).get(maand).containsKey(sTeam)){
                                    teamMap.get(jaar).get(maand).get(sTeam).Inkoop += groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).Inkoop;
                                    teamMap.get(jaar).get(maand).get(sTeam).Uren += groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).Uren;
                                    teamMap.get(jaar).get(maand).get(sTeam).verkoop += groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).verkoop;
                                } else {
                                    TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).WS, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Classification, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Team, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Inkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Uren, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Verkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Marge, (Decimal) 0, (Integer) 0);
                                    teamMap.get(jaar).get(maand).put(sTeam, newCalc);
                                }
                            } else {
                                TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).WS, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Classification, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Team, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Inkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Uren, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Verkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Marge, (Decimal) 0, (Integer) 0);
                                Map<String, TotalCalc> tempMap = new Map<String, TotalCalc>();
                                tempMap.put(sTeam, newCalc);
                                teamMap.get(jaar).put(maand, tempMap);
                            }
                        } else {
                            TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).WS, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Classification, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Team, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Inkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Uren, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Verkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Marge, (Decimal) 0, (Integer) 0);
                            Map<String, TotalCalc> tempMap = new Map<String, TotalCalc>();
                            tempMap.put(sTeam, newCalc);
                            Map<Integer, Map<String, TotalCalc>> maandMap = new Map<Integer, Map<String, TotalCalc>>();
                            maandMap.put(maand, tempMap);
                            teamMap.put(jaar, maandMap);
                        }
                        //Group Classification
                        String sClass = groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).Classification;
                        if(classMap.containsKey(jaar)){
                            if(classMap.get(jaar).containsKey(maand)){                                
                                if(classMap.get(jaar).get(maand).containsKey(sClass)){
                                    classMap.get(jaar).get(maand).get(sClass).Inkoop += groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).Inkoop;
                                    classMap.get(jaar).get(maand).get(sClass).Uren += groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).Uren;
                                    classMap.get(jaar).get(maand).get(sClass).verkoop += groupMap.get(jaar).get(maand).get(klant_ID).get(inzet_ID).verkoop;
                                } else {
                                    TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).WS, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Classification, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Team, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Inkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Uren, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Verkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Marge, (Decimal) 0, (Integer) 0);
                                    classMap.get(jaar).get(maand).put(sClass, newCalc);
                                }
                            } else {
                                TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).WS, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Classification, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Team, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Inkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Uren, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Verkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Marge, (Decimal) 0, (Integer) 0);
                                Map<String, TotalCalc> tempMap = new Map<String, TotalCalc>();
                                tempMap.put(sClass, newCalc);
                                classMap.get(jaar).put(maand, tempMap);
                            }
                        } else {
                            TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).WS, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Classification, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Team, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Inkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Uren, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Verkoop, groupMap.get(jaar).get(maand).get(Klant_ID).get(inzet_ID).Marge, (Decimal) 0, (Integer) 0);
                            Map<String, TotalCalc> tempMap = new Map<String, TotalCalc>();
                            tempMap.put(sClass, newCalc);
                            Map<Integer, Map<String, TotalCalc>> maandMap = new Map<Integer, Map<String, TotalCalc>>();
                            maandMap.put(maand, tempMap);
                            classMap.put(jaar, maandMap);
                        }
                    }
                }
            }
        }
        //Get Margin Object
        Map<String, ProfitMargin__c> marginMap = new Map<String, ProfitMargin__c>();
        for(ProfitMargin__c pm :[SELECT Id, Jaar__c, Maand__c, Type__c, Description__c, Inkoop__c, Uren__c, Verkoop__c, Gemiddelde_Marge__c FROM ProfitMargin__c WHERE Type__c = 'Team' OR Type__c = 'Classification']){
            marginMap.put(pm.Type__c + pm.Description__c + pm.Jaar__c + pm.Maand__c, pm);
        }
        
        //Check if things need to be updated or inserted
        List<ProfitMargin__c> insertList = new List<ProfitMargin__c>();
        List<ProfitMargin__c> updateList = new List<ProfitMargin__c>();
        
        for(Integer jaar : teamMap.keySet()){
            for(Integer maand : teamMap.get(jaar).keySet()){
                for(String team : teamMap.get(jaar).get(maand).keySet()){                    
                    if(teamMap.get(jaar).get(maand).get(team).Uren>0) teamMap.get(jaar).get(maand).get(team).Marge = (teamMap.get(jaar).get(maand).get(team).Verkoop - teamMap.get(jaar).get(maand).get(team).Inkoop)/teamMap.get(jaar).get(maand).get(team).Uren;                    
                    teamMap.get(jaar).get(maand).get(team).Inkoop = teamMap.get(jaar).get(maand).get(team).Inkoop.setScale(2);
                    teamMap.get(jaar).get(maand).get(team).Uren = teamMap.get(jaar).get(maand).get(team).Uren.setScale(2);
                    teamMap.get(jaar).get(maand).get(team).Verkoop = teamMap.get(jaar).get(maand).get(team).Verkoop.setScale(2);
                    teamMap.get(jaar).get(maand).get(team).Marge = teamMap.get(jaar).get(maand).get(team).Marge.setScale(2);
                    teamMap.get(jaar).get(maand).get(team).WS = null;
                    System.debug('Jaar: ' + jaar + ' Maand: ' + maand + ' Team: ' + team + ' TotalCalc: ' + teamMap.get(jaar).get(maand).get(team));
                    
                    if(marginMap.containsKey('Team'+team+jaar+maand)){
                        if(marginMap.get('Team'+team+jaar+maand).Inkoop__c != teamMap.get(jaar).get(maand).get(team).Inkoop || marginMap.get('Team'+team+jaar+maand).Uren__c != teamMap.get(jaar).get(maand).get(team).Uren || marginMap.get('Team'+team+jaar+maand).Verkoop__c != teamMap.get(jaar).get(maand).get(team).Verkoop || marginMap.get('Team'+team+jaar+maand).Gemiddelde_Marge__c != teamMap.get(jaar).get(maand).get(team).Marge){
                            marginMap.get('Team'+team+jaar+maand).Inkoop__c = teamMap.get(jaar).get(maand).get(team).Inkoop;
                            marginMap.get('Team'+team+jaar+maand).Uren__c = teamMap.get(jaar).get(maand).get(team).Uren;
                            marginMap.get('Team'+team+jaar+maand).Verkoop__c = teamMap.get(jaar).get(maand).get(team).Verkoop;
                            marginMap.get('Team'+team+jaar+maand).Gemiddelde_Marge__c = teamMap.get(jaar).get(maand).get(team).Marge;
                            updateList.add(marginMap.get('Team'+team+jaar+maand));
                        }
                    } else {
                        insertList.add(new ProfitMargin__c(Jaar__c = jaar, Maand__c = maand, Type__c = 'Team', Description__c = team, Inkoop__c = teamMap.get(jaar).get(maand).get(team).Inkoop, Uren__c = teamMap.get(jaar).get(maand).get(team).Uren, Verkoop__c = teamMap.get(jaar).get(maand).get(team).Verkoop, Gemiddelde_Marge__c = teamMap.get(jaar).get(maand).get(team).Marge));
                    }   
                }
            }
        }
        
        for(Integer jaar : classMap.keySet()){
            for(Integer maand : classMap.get(jaar).keySet()){
                for(String classification : classMap.get(jaar).get(maand).keySet()){                    
                    if(classMap.get(jaar).get(maand).get(classification).Uren>0) classMap.get(jaar).get(maand).get(classification).Marge = (classMap.get(jaar).get(maand).get(classification).Verkoop - classMap.get(jaar).get(maand).get(classification).Inkoop)/classMap.get(jaar).get(maand).get(classification).Uren;                    
                    classMap.get(jaar).get(maand).get(classification).Inkoop = classMap.get(jaar).get(maand).get(classification).Inkoop.setScale(2);
                    classMap.get(jaar).get(maand).get(classification).Uren = classMap.get(jaar).get(maand).get(classification).Uren.setScale(2);
                    classMap.get(jaar).get(maand).get(classification).Verkoop = classMap.get(jaar).get(maand).get(classification).Verkoop.setScale(2);
                    classMap.get(jaar).get(maand).get(classification).Marge = classMap.get(jaar).get(maand).get(classification).Marge.setScale(2);
                    classMap.get(jaar).get(maand).get(classification).WS = null;
                    System.debug('Jaar: ' + jaar + ' Maand: ' + maand + ' Classification: ' + classification + ' TotalCalc: ' + classMap.get(jaar).get(maand).get(classification));
                    
                    if(marginMap.containsKey('Classification'+classification+jaar+maand)){
                        if(marginMap.get('Classification'+classification+jaar+maand).Inkoop__c != classMap.get(jaar).get(maand).get(classification).Inkoop || marginMap.get('Classification'+classification+jaar+maand).Uren__c != classMap.get(jaar).get(maand).get(classification).Uren || marginMap.get('Classification'+classification+jaar+maand).Verkoop__c != classMap.get(jaar).get(maand).get(classification).Verkoop || marginMap.get('Classification'+classification+jaar+maand).Gemiddelde_Marge__c != classMap.get(jaar).get(maand).get(classification).Marge){
                            marginMap.get('Classification'+classification+jaar+maand).Inkoop__c = classMap.get(jaar).get(maand).get(classification).Inkoop;
                            marginMap.get('Classification'+classification+jaar+maand).Uren__c = classMap.get(jaar).get(maand).get(classification).Uren;
                            marginMap.get('Classification'+classification+jaar+maand).Verkoop__c = classMap.get(jaar).get(maand).get(classification).Verkoop;
                            marginMap.get('Classification'+classification+jaar+maand).Gemiddelde_Marge__c = classMap.get(jaar).get(maand).get(classification).Marge;
                            updateList.add(marginMap.get('Classification'+classification+jaar+maand));
                        }
                    } else {
                        insertList.add(new ProfitMargin__c(Jaar__c = jaar, Maand__c = maand, Type__c = 'Classification', Description__c = classification, Inkoop__c = classMap.get(jaar).get(maand).get(classification).Inkoop, Uren__c = classMap.get(jaar).get(maand).get(classification).Uren, Verkoop__c = classMap.get(jaar).get(maand).get(classification).Verkoop, Gemiddelde_Marge__c = classMap.get(jaar).get(maand).get(classification).Marge));
                    }  
                }
            }
        }
        
        if(updateList.size()>0) update updateList;
        if(insertList.size()>0) insert insertList;
    }
    
    //Marge per maand per klant en totale omzet
    @future(callout=true)
    Public static void retrieveCustomerMargins(){
        List<ProfitInvoice> invoicelist = new List<ProfitInvoice>();
        Integer skip = 0; Integer take = 1000;
        Boolean looping = TRUE;
        Integer loopcount = 0;
        
        //Retrieve all Invoices from Profit
        do{
            loopcount++;
            List<ProfitInvoice> tempList = ProfitCallOut(skip, take);
            if(tempList.size()>0){
                invoicelist.addAll(tempList);
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping & loopcount<100);
        
        System.debug('InvoiceList Size: ' + invoicelist.size() + ' Looped: ' + loopCount);
        
        //Jaar, Maand, ProjectGroep, KlantId, Inzet ID, Totaal Inkoop, Totaal Uren, Totaal Verkoop, Gemiddelde Marge 
        Map<Integer, Map<Integer, Map<String, Map<String, Map<String, TotalCalc>>>>> groupMap = new Map<Integer, Map<Integer, Map<String, Map<String, Map<String, TotalCalc>>>>>();
        
        for(ProfitInvoice pi : invoicelist){
            //Invoices from the future are errors and can be discarded. They also mess up the timeline
            if(pi.periode > Date.today().Month() && pi.Boekjaar == Date.today().Year()) continue;
            
            //Invoices without margin are usualy declared Costs or some kind of internal kick-back and cut the margin in half
            if(pi.Kostprijs_Totaal == pi.Verkoop_Totaal) continue;
            
            //Internal Invoices are also filtered out and skipped in the Profit API
            
            //Check if the Candidate is linked
            if(pi.Detachant_ID == NULL) continue;
            
            String pl_Class = 'Leeg'; String pl_Team = 'Leeg';
            
            //Group the invoices on Year on Month on ProjectGrouping and Candidate
            if(groupMap.containsKey(pi.Boekjaar)){
                if(groupMap.get(pi.Boekjaar).containsKey(pi.Periode)){
                    if(groupMap.get(pi.Boekjaar).get(pi.Periode).containsKey(pi.Projectgroep)){
                        if(groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).containsKey(pi.Klant_ID + ' ' + pi.Klant_Naam)){
                            if(groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).get(pi.Klant_ID + ' ' + pi.Klant_Naam).containsKey(pi.Detachant_ID)){
                                //Invoice lines outside the same project are probably kick-back etc. and hours are already counted, but we do need the invoiced amounts
                                groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).get(pi.Klant_ID + ' ' + pi.Klant_Naam).get(pi.Detachant_ID).Inkoop += pi.Kostprijs_Totaal;
                                groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).get(pi.Klant_ID + ' ' + pi.Klant_Naam).get(pi.Detachant_ID).Verkoop += pi.Verkoop_Totaal;
                                //So we check the used WorkItem Code, and if its the same we add the hours
                                if(groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).get(pi.Klant_ID + ' ' + pi.Klant_Naam).get(pi.Detachant_ID).WS == pi.Nacalc_Itemcode) {
                                    groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).get(pi.Klant_ID + ' ' + pi.Klant_Naam).get(pi.Detachant_ID).Uren += pi.Aantal;
                                }
                            } else {
                                TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 1);
                                groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).get(pi.Klant_ID + ' ' + pi.Klant_Naam).put(pi.Detachant_ID, newCalc);
                            }
                        } else {
                            TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 1);
                            Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                            detachantMap.put(pi.Detachant_ID, newCalc);
                            groupMap.get(pi.Boekjaar).get(pi.Periode).get(pi.Projectgroep).put(pi.Klant_ID + ' ' + pi.Klant_Naam, detachantMap);   
                        }
                    } else {
                        TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 1);
                        Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                        detachantMap.put(pi.Detachant_ID, newCalc);
                        Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                        klantMap.put(pi.Klant_ID + ' ' + pi.Klant_Naam, detachantMap);
                        groupMap.get(pi.Boekjaar).get(pi.Periode).put(pi.Projectgroep, klantMap);
                    }
                } else {
                    TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 1);
                    Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                    detachantMap.put(pi.Detachant_ID, newCalc);
                    Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                    klantMap.put(pi.Klant_ID + ' ' + pi.Klant_Naam, detachantMap);
                    Map<String, Map<String, Map<String, TotalCalc>>> projectGroepMap = new Map<String, Map<String, Map<String, TotalCalc>>>();
                    projectGroepMap.put(pi.Projectgroep, klantMap);
                    groupMap.get(pi.Boekjaar).put(pi.Periode, projectGroepMap);
                }
            } else {
                TotalCalc newCalc = new TotalCalc(pi.Nacalc_Itemcode, pl_Class, pl_Team, pi.Kostprijs_Totaal, pi.Aantal, pi.Verkoop_Totaal, (Decimal) 0, (Decimal) 0, (Integer) 1);
                Map<String, TotalCalc> detachantMap = new Map<String, TotalCalc>();
                detachantMap.put(pi.Detachant_ID, newCalc);
                Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                klantMap.put(pi.Klant_ID + ' ' + pi.Klant_Naam, detachantMap);
                Map<String, Map<String, Map<String, TotalCalc>>> projectGroepMap = new Map<String, Map<String, Map<String, TotalCalc>>>();
                projectGroepMap.put(pi.Projectgroep, klantMap);
                Map<Integer, Map<String, Map<String, Map<String, TotalCalc>>>> maandMap = new Map<Integer, Map<String, Map<String, Map<String, TotalCalc>>>>();
                maandMap.put(pi.Periode, projectGroepMap);
                groupMap.put(pi.Boekjaar, maandMap);
            }
        }

        //Remove the seperation for individual candidates
        Map<Integer, Map<Integer, Map<String, Map<String, TotalCalc>>>> groupMap2 = new Map<Integer, Map<Integer, Map<String, Map<String, TotalCalc>>>>();
        //Loop through all the Keysets once
        for(Integer jaar : groupMap.keySet()){
            for(Integer periode : groupMap.get(jaar).keySet()){
                for(String projectGroep : groupMap.get(jaar).get(periode).keySet()){
                    for(String Klant_ID : groupMap.get(jaar).get(periode).get(projectGroep).keySet()){
                        for(String detachant_ID : groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).keySet()){
                            //After all the keysets are assigned a variable check if they exist in the aggregated map
                            if(groupMap2.containsKey(jaar)){
                                if(groupMap2.get(jaar).containsKey(periode)){
                                    if(groupMap2.get(jaar).get(periode).containsKey(Klant_ID)){
                                        if(groupMap2.get(jaar).get(periode).get(Klant_ID).containsKey(projectGroep)){
                                            //Add amounts on the Customer
                                            groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).Inkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).inkoop;
                                            groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).Uren += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren;
                                            groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).Verkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop;
                                            groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).InzetAantal += 1;
                                            //Add amounts on the totals
                                            groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Inkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).inkoop;
                                            groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Uren += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren;
                                            groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Verkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop;
                                            System.debug('Jaar: ' + Jaar + ' Periode: ' + periode + ' Groep: ' + ProjectGroep);
                                            groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal += 1;
                                            
                                        } else {
                                            //add the not existing grouping for the customer
                                            groupMap2.get(jaar).get(periode).get(Klant_ID).put(projectGroep, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID));
                                            groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).InzetAantal = 1;
                                            
                                            //Check if the grouping exists for the totals
                                            if(groupMap2.get(jaar).get(periode).get('Total').containsKey(projectGroep)){
                                                //add on to the totals if they exist
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Inkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).inkoop;
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Uren += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren;
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Verkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop;
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal += 1;
                                            } else {
                                                //Add grouping for the totals if they don't exist
                                                TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).WS, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Classification, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Team, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Inkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Marge, (Decimal) 0, (Integer) 1);
                                                groupMap2.get(jaar).get(periode).get('Total').put(projectGroep, newCalc);
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal = 1;
                                            }
                                        }
                                    } else {
                                        //Add Customer because it does not exist
                                        Map<String, TotalCalc> projectGroepMap = new Map<String, TotalCalc>();
                                        projectGroepMap.put(projectGroep, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID));
                                        groupMap2.get(jaar).get(periode).put(Klant_ID, projectGroepMap);
                                        groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).InzetAantal = 1;
                                        
                                        //Check if the totals exist
                                        if(groupMap2.get(jaar).get(periode).containsKey('Total')){
                                            //Check if the total has the grouping
                                            if(groupMap2.get(jaar).get(periode).get('Total').containsKey(projectGroep)){
                                                //Add the totals
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Inkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).inkoop;
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Uren += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren;
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).Verkoop += groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop;
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal += 1;
                                            } else {
                                                //Add grouping for the totals if they don't exist
                                                TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).WS, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Classification, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Team, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Inkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Marge, (Decimal) 0,(Integer) 1);
                                                groupMap2.get(jaar).get(periode).get('Total').put(projectGroep, newCalc);
                                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal = 1;
                                            }
                                        } else{
                                            //Add grouping for the totals if they don't exist
                                            TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).WS, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Classification, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Team, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Inkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Marge, (Decimal) 0,(Integer) 1);
                                            Map<String, TotalCalc> totalsGroupMap = new Map<String, TotalCalc>();
                                            totalsGroupMap.put(projectGroep, newCalc);
                                            groupMap2.get(Jaar).get(periode).put('Total', totalsGroupMap);
                                            groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal = 1;
                                        }
                                    }
                                } else {
                                    //Create all if the month does not yet exist
                                    Map<String, TotalCalc> projectGroepMap = new Map<String, TotalCalc>();
                                    projectGroepMap.put(projectGroep, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID));
                                                                        
                                    TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).WS, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Classification, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Team, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Inkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Marge, (Decimal) 0, (Integer) 1);
                                    Map<String, TotalCalc> totalsGroupMap = new Map<String, TotalCalc>();
                                    totalsGroupMap.put(projectGroep, newCalc);
                                    Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                                    klantMap.put(Klant_ID, projectGroepMap);
                                    klantMap.put('Total', totalsGroupMap);
                                    groupMap2.get(Jaar).put(periode, klantMap);
                                    groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).InzetAantal = 1;
                                    groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal = 1;
                                } 
                            } else {
                                //Create all if the year does not yet exist
                                Map<String, TotalCalc> projectGroepMap = new Map<String, TotalCalc>();
                                projectGroepMap.put(projectGroep, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID));
                                
                                TotalCalc newCalc = new TotalCalc(groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).WS, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Classification, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Team, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Inkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Uren, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Verkoop, groupMap.get(jaar).get(periode).get(projectGroep).get(Klant_ID).get(detachant_ID).Marge, (Decimal) 0, (Integer) 1);
                                Map<String, TotalCalc> totalsGroupMap = new Map<String, TotalCalc>();
                                totalsGroupMap.put(projectGroep, newCalc);
                                Map<String, Map<String, TotalCalc>> klantMap = new Map<String, Map<String, TotalCalc>>();
                                klantMap.put(Klant_ID, projectGroepMap);
                                klantMap.put('Total', totalsGroupMap);
                                Map<Integer, Map<String, Map<String, TotalCalc>>> maandMap = new Map<Integer, Map<String, Map<String, TotalCalc>>>();
                                maandMap.put(periode, klantMap);
                                groupMap2.put(Jaar, maandMap);
                                groupMap2.get(jaar).get(periode).get(Klant_ID).get(projectGroep).InzetAantal = 1;
                                groupMap2.get(jaar).get(periode).get('Total').get(projectGroep).InzetAantal = 1;
                            }
                        }
                    }
                }
            }
        }
        
        //Get Margin Object
        Map<String, ProfitMargin__c> marginMap = new Map<String, ProfitMargin__c>();
        for(ProfitMargin__c pm :[SELECT Id, Jaar__c, Maand__c, Type__c, Description__c, ProjectGroep__c, Inkoop__c, Uren__c, Verkoop__c, Gemiddelde_Marge__c, Aantal_Kandidaten__c FROM ProfitMargin__c WHERE Type__c = 'Customer']){
            marginMap.put(pm.Description__c + pm.ProjectGroep__c + pm.Jaar__c + pm.Maand__c, pm);
        }
        
        //Check if things need to be updated or inserted
        List<ProfitMargin__c> insertList = new List<ProfitMargin__c>();
        List<ProfitMargin__c> updateList = new List<ProfitMargin__c>();
        
        //System.debug, setscale and insert/update
        for(Integer jaar : groupMap2.keySet()){
            for(Integer maand : groupMap2.get(jaar).keySet()){
                for(String klantId : groupMap2.get(jaar).get(maand).keySet()){
                    for(String projectGroep : groupMap2.get(jaar).get(maand).get(klantId).keySet()){
                        if(groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren>0) groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Marge = (groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Verkoop - groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Inkoop)/groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren;
                            groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Inkoop = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Inkoop.setScale(2);
                            groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren.setScale(2);
                            groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Verkoop = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Verkoop.setScale(2);
                            groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Marge = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Marge.setScale(2);
                            groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).WS = null;

                        if(marginMap.containsKey(klantId+projectGroep+jaar+maand)){
                            if(marginMap.get(klantId+projectGroep+jaar+maand).Inkoop__c != groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Inkoop || marginMap.get(klantId+projectGroep+jaar+maand).Uren__c != groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren || marginMap.get(klantId+projectGroep+jaar+maand).Verkoop__c != groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Verkoop || marginMap.get(klantId+projectGroep+jaar+maand).Gemiddelde_Marge__c != groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Marge || marginMap.get(klantId+projectGroep+jaar+maand).Aantal_Kandidaten__c != groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).InzetAantal){
                                marginMap.get(klantId+projectGroep+jaar+maand).Inkoop__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Inkoop;
                                marginMap.get(klantId+projectGroep+jaar+maand).Uren__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren;
                                marginMap.get(klantId+projectGroep+jaar+maand).Verkoop__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Verkoop;
                                marginMap.get(klantId+projectGroep+jaar+maand).Gemiddelde_Marge__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Marge;
                                marginMap.get(klantId+projectGroep+jaar+maand).Aantal_Kandidaten__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).InzetAantal;
                                updateList.add(marginMap.get(klantId+projectGroep+jaar+maand));
                            }
                        } else {
                            insertList.add(new ProfitMargin__c(Type__c = 'Customer', Description__c = klantId, Jaar__c = jaar, Maand__c = maand, ProjectGroep__c= projectGroep, Inkoop__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Inkoop, Uren__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Uren, Verkoop__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Verkoop, Gemiddelde_Marge__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).Marge, Aantal_Kandidaten__c = groupMap2.get(jaar).get(maand).get(klantId).get(projectGroep).InzetAantal));
                        }                        
                    }
                }
            }
        }
        
        Integer Count = 0;
        for(ProfitMargin__c pm: updateList){
            count++;
            System.debug('Update #' + count + ' Aantal Kandidaten: ' + pm.Aantal_Kandidaten__c);
        }
        
        Count = 0;
        for(ProfitMargin__c pm: insertList){
            count++;
            System.debug('Insert #' + count + ' Aantal Kandidaten: ' + pm.Aantal_Kandidaten__c);
        }
        
        if(updateList.size()>0) update updateList;
        if(insertList.size()>0) insert insertList;
    }
        
    //Custom Classes to parse the result 
    Public Class Result{
        Integer Take {get;set;}
        Integer Skip {get;set;}
        List<ProfitInvoice> Rows {get;set;}
        
        Result(Integer take, Integer skip, List<ProfitInvoice> rows){
            Take = take;
            Skip = skip;
            Rows = rows;
        }
    }
    
    Public Class ProfitInvoice{
        Integer Boekjaar 			{ get; set; }
        Integer Periode 			{ get; set; }
        //String Project_ID 			{ get; set; }
        //String Project_Omschrijving { get; set; }
        String Detachant_ID 		{ get; set; }
        //String Detachant_Naam 		{ get; set; }
        String SF_PlacementId 		{ get; set; }
        String Projectgroep 		{ get; set; }
        String Klant_ID 			{ get; set; }
        String Klant_Naam 			{ get; set; }
        //String Leverancier_ID		{ get; set; }
        //String Leverancier_Naam		{ get; set; }
        //Integer Administratie_ID 	{ get; set; }
        //String Administratie_Naam 	{ get; set; }
        String Nacalc_Itemcode 		{ get; set; }
        //String Nacalc_Omschrijving 	{ get; set; }
        //String Uurtype_code 		{ get; set; }
        Decimal Kostprijs 			{ get; set; }
        //Decimal Verkoopprijs 		{ get; set; }
        Decimal Aantal 				{ get; set; }
        Decimal Kostprijs_Totaal 	{ get; set; }
        Decimal Verkoop_Totaal 		{ get; set; }
    }
    
    Public Class TotalCalc{
        String WS				{ get; set; }
        String Classification	{ get; set; }
        String Team				{ get; set; }        
        Decimal Inkoop 			{ get; set; }
        Decimal Uren 			{ get; set; }
        Decimal Verkoop 		{ get; set; }
        Decimal Marge			{ get; set; }
        Decimal Contractduur	{ get; set; }
        Integer InzetAantal		{ get; set; }        
        
        TotalCalc(String WS, String Classification, String Team, Decimal Inkoop, Decimal Uren, Decimal Verkoop, Decimal Marge, Decimal Contractduur, Integer InzetAantal){
            this.WS = WS;
            this.Classification = Classification;
            this.Team = Team;            
            this.Inkoop = Inkoop;
            this.Uren = Uren;
            this.Verkoop = Verkoop;
            this.Marge = Marge;
        }
    }
}