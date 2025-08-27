public without sharing class ProfitService {
    public ProfitService() {

    }

    public HttpResponse updateInProfit(String requestBody, String profitValue){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('PUT');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('SalesforceToken'))) );
        request.setEndpoint(profitValues.get(profitValue)); 
        request.setBody(requestBody);
        HttpResponse response = http.send(request);
        return response;
    }

    public HttpResponse insertInProfit(Object requestBody, String profitValue){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('POST');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('SalesforceToken'))) );
        request.setEndpoint(profitValues.get(profitValue)); 
        request.setBody(JSON.serialize(requestBody, true));
        HttpResponse response = http.send(request);
        return response;
    }

    public HttpResponse insertInProfit(String requestBody, String profitValue){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('POST');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('SalesforceToken'))) );
        request.setEndpoint(profitValues.get(profitValue)); 
        request.setBody(requestBody);
        HttpResponse response = http.send(request);
        return response;
    }

    public HttpResponse getFromProfit(String requestStringFilters, String profitValue){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('SalesforceToken'))) );
        if(profitValues.get(profitValue).contains('test.')){
            request.setEndpoint(profitValues.get(profitValue)+ requestStringFilters.replace('Nummer', 'OrganizationId'));
        }else{
            request.setEndpoint(profitValues.get(profitValue) + requestStringFilters);
        }
        HttpResponse response = http.send(request);
        return response;
    }
	
    public List<ProjectInfo> getProjectInfoInhuurPortaal(String searchTerm){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('token'))) );
        request.setEndpoint(profitValues.get('ProfitProject') + 'filterfieldids=SF_users_toegang_tot_project_in_Portal%2CAfgemeld&filtervalues=' + searchTerm + '%2Cfalse&operatortypes=6%2C1&take=100000');
        HttpResponse response = http.send(request);
        ResponseClass res = (ResponseClass) JSON.deserialize(String.valueOf(response.getBody()), ResponseClass.class);
        return res.rows;
    }

    public Integer verlengProject(String projectId, String verlengNaarDatum){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('PUT');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('token'))) );
        request.setEndpoint(profitValues.get('ProfitUpdateProject')); 
        request.setBody('{ "PtProject": { "Element": { "Fields": { "PrId": " ' + projectId + '", "U6EE7D99F4BAA48F6962F3293B8CEB79D": "' + verlengNaarDatum + '" } } } }');
        HttpResponse response = http.send(request);
        return response.getStatusCode();
    }

    public Integer wijzigUrenProject(String projectId, String newAantalUren){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('PUT');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('token'))) );
        request.setEndpoint(profitValues.get('ProfitUpdateProject')); 
        request.setBody('{"PtProject": { "Element": { "Fields": {"PrId": "' + projectId + '","U1DA8629F4010F10540DB78D06C8D8D3C": ' + newAantalUren + ' }}}}');
        HttpResponse response = http.send(request);
        return response.getStatusCode();
    }

    public Integer beeindigProject(String projectId, String werkelijkeEinddatum){
        Map<String, String> profitValues = getProfitValues();
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setMethod('PUT');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(profitValues.get('token'))) );
        request.setEndpoint(profitValues.get('ProfitUpdateProject')); 
        system.debug(werkelijkeEindDatum);
        request.setBody('{ "PtProject": { "Element": { "Fields": { "PrId": "' + projectId + '", "DtGw": "' + werkelijkeEinddatum + '" } } } }');
        HttpResponse response = http.send(request);
        system.debug(response.getBody());
        return response.getStatusCode();
    }

    @TestVisible
    private Map<String, String> getProfitValues(){
        Map<String, String> ProfitValues = new Map<String, String>();
        for(ProfitValues__mdt pv : [SELECT DeveloperName, Value__c FROM ProfitValues__mdt]){
            ProfitValues.put(pv.DeveloperName, pv.Value__c);
        }
        
        return ProfitValues;
          
    }
    
    public class ResponseClass{
        public String skip;
        public String take;
        public List<ProjectInfo> rows;
    }


    //project
    public class ProjectInfo{
        @AuraEnabled public String ProjectId;
        @AuraEnabled public String Omschrijving;
        @AuraEnabled public String Deskundige;
        @AuraEnabled public String Functie_deskundige;
        @AuraEnabled public Decimal PurchasePrice;
        @AuraEnabled public DateTime Begindatum;
        @AuraEnabled public String BegindatumFormatted;
        @AuraEnabled public DateTime Business_datum;
        @AuraEnabled public String Business_datumFormatted;
        @AuraEnabled public DateTime Werkelijke_datum_gereed;
        @AuraEnabled public String Werkelijke_datum_gereedFormatted;
        @AuraEnabled public Boolean Afgemeld;
        @AuraEnabled public String SF_users_toegang_tot_project_in_Portal;
        @AuraEnabled public String Aantal_uur_per_week;
        @AuraEnabled public Boolean HoofdProject;
        @AuraEnabled public String relatedFeeProject;
        @AuraEnabled public Decimal Verkooptarief;
    }

    public class ProfitInsertProjectMain{
        public ProfitInsertProjectPtProject PtProject;
    }

    public class ProfitInsertProjectPtProject{
        public ProfitInsertProjectElement Element;
    }

    public class ProfitInsertProjectElement{
        public ProfitInsertProjectFields Fields;
    }

    public class ProfitInsertProjectFields{
        public String PrGp; //ProjectGroep
        public String PrId; //ProjectId -- Voor update
        public String Ds;   //Omschrijving
        public String DaSt; //Startdatum
        public String DtGp; //planning einddatum
        public String DbId; //Verkooprelatie,
        public String TeId; //Team,
        public String VbCo; //Vestiging
        public Integer Prof; //Projectprofiel
        public String UnFi; //administratie
        public String BcCo; //organisatie/persoon
		public String CpId; //contactpersoon
        public String U537926F144ED3BD376781983588763DC; //Opdrachtgever
        public String U80295CC044D163749204C995E69979E0; //inkooptarief
        public String U3EDA69CD44AA828B3D79178AAB8A6A49; //verkooptarief
        public String U1DA8629F4010F10540DB78D06C8D8D3C; //uren per week
        public String UC19C6EB64ACB5476301813BF8DBB0C18; //inkooprelatie
        public String U6EE7D99F4BAA48F6962F3293B8CEB79D; //business date
        public String U336AF3BF446BDE285274CBBE96AAB800; //deskundige
        public String U6B358FCC4C189C842E7BEAB75D2C1D5F; //plaatsingsnummer
        public String UA4442D4E44E919A42A532BA8220A7D12; //Functie deskundige
        public String U3D8D01314B31EA97176E3E9523843E70; //plaats van werkzaamheden
        public String U22EBF68F4D08FCF727E03C9132BBE866; //Inzet bijv. 36 uur per week
        public String UB3A640A04C439B79DF60DC9ACEEA8D61; //Verlenging contract, altijd O
        public String U3ACA06A7496207841A077685996BC884; //Inkoopvoorwaarden
        public String U15B2038E415F9B4CB939E6A116E904D5; //Belasting en Soc. Pr.
        public String U4D21FD584632B061E5A81885CF0B4373; //Werkzaamheden
        public String U78221E6C471223F22C31EB8942A72F8A; //Maximale aansprak.
        public String U139D8E4942BDE846BD19A89DC6C327DD; //Min. dekking verzekering
        public String U51FFA90C47908B966B8634B13FC9719F; //Boete 1
        public String UB905C8504BD1488E586990BE2428C48D; //Boete 2
        public Boolean U1A0BD3F049573AE6128368E0EE502051; //betreft een BTW zorg inzet
        public String UD481534F4DCDD4B0996054A11A080861; //reminder aan
        public String UFCA16590456DDA776A634280A1ADDE81; //Huidig team
        //public String UC9C6EEF044370A00CCF8EE9F7AEEE14E; //verkoop traject
        public String U17BE6FEF4FFF79A5209129A21094730C; //contract aan verkoop
        public String U960CA17C4D0274DD4FC90880F347BD93; //ondertekenaar verkoop
        public String UC15081184DCE69C5BDEE12AC94906238; //Contract aan inkoop
        public String U2B06A7FD401B52FC421C94A05DEAC7CF; //ondertekenaar inkoop
        //public String U8C95BDAE459B1631112FC1AE4335F54D; //inkoop traject
        public Boolean SeIn; // Apart factureren standaard aan
    }

    public class ProfitInsertProjectResponse{
        public ProfitInsertProjectResponseResults results;
    }

    public class ProfitInsertProjectResponseResults{
        public ProfitInsertProjectResponsePtProject PtProject;
    }

    public class ProfitInsertProjectResponsePtProject{
        public String PrId;
    }

    ///////////////////////
    //Get Internal Number Response
    ///////////////////////
	/*
		{
			"skip": 0,
			"take": 100,
			"rows": [
				{
					"OrganizationId": "1001060",
					"Organisatie_persoon__intern_": 1400
				}
			]
		}
	*/
    public class ProfitGetInternalNumberResponseMain{
		public Integer skip;
		public Integer take;
		public List<ProfitGetInternalNumberResponseRow> rows;
    }

	public class ProfitGetInternalNumberResponseRow{
		public String OrganizationId;
		public String Organisatiepersoonintern;	
	}


    ///////////////////////
    //Opdrachtgever
    ///////////////////////
    public class ProfitInsertOpdrachtgeverMain {
        public ProfitInsertOpdrachtgeverKnOrganisation KnOrganisation;
    }

    public class ProfitInsertOpdrachtgeverKnOrganisation {
        public ProfitInsertOpdrachtgeverElement Element;
    }
    
    public class ProfitInsertOpdrachtgeverElement {
        public ProfitInsertOpdrachtgeverFields Fields;
        public List<ProfitInsertDeskundigeInOrgObject> Objects;
    }
    
    public class ProfitInsertOpdrachtgeverFields {
        public Boolean AutoNum;
        public String MatchOga;
        public String Nm;
        public String BcCo;
    }

    public class ProfitInsertDeskundigeInOrgObject{
        public ProfitInsertDeskundigeInOrgKnContact KnContact;
    }

    public class ProfitInsertDeskundigeInOrgKnContact{
       public ProfitInsertDeskundigeInOrgKnContactElement Element;
    }

    public class ProfitInsertDeskundigeInOrgKnContactElement{
        public List<ProfitInsertDeskundigeInOrgKnContactObject> Objects;
        public ProfitInsertDeskundigeInOrgKnContactElementFields Fields;
    }

    public class ProfitInsertDeskundigeInOrgKnContactElementFields{
        public String EmAd;
        public String TeNr;
    }

    public class ProfitInsertDeskundigeInOrgKnContactObject{
        public ProfitInsertDeskundigeInOrgKnPerson KnPerson;
    }

    public class ProfitInsertDeskundigeInOrgKnPerson{
        public ProfitInsertDeskundigeInOrgKnPersonElement Element;
    }

    public class ProfitInsertDeskundigeInOrgKnPersonElement{
        public ProfitInsertDeskundigeInOrgKnPersonFields Fields;
    }

    public class ProfitInsertDeskundigeInOrgKnPersonFields{
        public Boolean AutoNum;
        public String MatchPer;
        public String BcCo;
        public String CaNm;
        public String LaNm;
        public String FiNm;
        public String ViGe;
        public String EmAd;
        public String Is;
    }
    
    public class ProfitInsertOpdrachtgeverResponseMain{
        public ProfitInsertOpdrachtgeverResponse results;
    }
    public class ProfitInsertOpdrachtgeverResponse{
        public ProfitInsertOpdrachtgeverResponseKnOrganisation KnOrganisation;
    }

    public class ProfitInsertOpdrachtgeverResponseKnOrganisation{
        public String BcId;
        public String BcCo;
    }

    

    /////////////////////////
    //Person
    /////////////////////////

    public class ProfitInsertDeskundigeMain{
        public ProfitInsertDeskundigeKnPerson KnPerson;
    }

    public class ProfitInsertDeskundigeKnPerson{
        public ProfitInsertDeskundigeElement Element;
    }

    public class ProfitInsertDeskundigeElement{
        public ProfitInsertDeskundigeFields Fields;
    }

    public class ProfitInsertDeskundigeFields{
        public Boolean AutoNum;
        public String MatchPer;
        public String CaNm;
        public String LaNm;
        public String FiNm;
        public String ViGe;
        public String MbN2;
        public String EmA2;
        public String EmAd;
        public String Is;
    }

    public class ProfitInsertDeskundigeResponseMain{
        public ProfitInsertDeskundigeResponse results;
    }

    public class ProfitInsertDeskundigeResponse{
        public ProfitInsertDeskundigeResponseKnPerson KnPerson;
    }

    public class ProfitInsertDeskundigeResponseKnPerson{
        public String BcId;
        public String BcCo;
    }

    /////////////////////////
    //Verkooprelatie
    /////////////////////////
    public class ProfitInsertVerkooprelatieMain {
        public ProfitInsertVerkooprelatieKnSalesRelationOrg KnSalesRelationOrg;
    }

    public class ProfitInsertVerkooprelatieKnSalesRelationOrg {
        public ProfitInsertVerkooprelatieElement Element;
    }
    
    public class ProfitInsertVerkooprelatieElement {
        public String DbId;
        public ProfitInsertVerkooprelatieFields Fields;
        public List<ProfitInsertVerkooprelatieObjects> Objects;
    }
    
    public class ProfitInsertVerkooprelatieFields {
        public Boolean IsDb;
        public String PaCd;
        public String CuId;
        public String ColA;
        public String DeCo;
        public String InPv;
        public String VaId;
        public String MatchOga;
    }

    public class ProfitInsertVerkooprelatieObjects{
        public ProfitInsertVerkooprelatieKnOrganisation KnOrganisation;
    }

    public class ProfitInsertVerkooprelatieKnOrganisation{
        public ProfitInsertVerkooprelatieKnOrganisationElement Element;
    }

    public class ProfitInsertVerkooprelatieKnOrganisationElement{
        public ProfitInsertVerkooprelatieKnOrganisationFields Fields;
        public List<ProfitInsertVerkooprelatieKnOrganisationObject> Objects;
    }

    public class ProfitInsertVerkooprelatieKnOrganisationFields {
        public Boolean AutoNum;
        public String MatchOga;
        public String Nm;
        public String CcNr;
        public String BcCo;
    }
    
    public virtual class ProfitInsertVerkooprelatieKnOrganisationObject{

    }

    //KnBasicAddressAdr
    public class ProfitInsertVerkooprelatieKnBasicAddressAdr extends ProfitInsertVerkooprelatieKnOrganisationObject{
        public ProfitInsertVerkooprelatieKnBasicAddressAdrInside KnBasicAddressAdr;
    }
    public class ProfitInsertVerkooprelatieKnBasicAddressAdrInside{
        public ProfitInsertVerkooprelatieKnBasicAddressAdrElement Element;
    }

    public class ProfitInsertVerkooprelatieKnBasicAddressAdrElement{
        public ProfitInsertVerkooprelatieKnBasicAddressAdrFields Fields;
    }
    
    public class ProfitInsertVerkooprelatieKnBasicAddressAdrFields{
        public String CoId;
        public Boolean PbAd;
        public String Ad;
        public String HmNr;
        public String HmAd;
        public String ZpCd;
        public String Rs;
    }

    //KnBasicAddressPad
    public class ProfitInsertVerkooprelatieKnBasicAddressPad extends ProfitInsertVerkooprelatieKnOrganisationObject{
        public ProfitInsertVerkooprelatieKnBasicAddressPadInside KnBasicAddressPad;
    }
    public class ProfitInsertVerkooprelatieKnBasicAddressPadInside {
        public ProfitInsertVerkooprelatieKnBasicAddressPadElement Element;
    }

    public class ProfitInsertVerkooprelatieKnBasicAddressPadElement{
        public ProfitInsertVerkooprelatieKnBasicAddressPadFields Fields;
    }
    
    public class ProfitInsertVerkooprelatieKnBasicAddressPadFields{
        public String CoId;
        public Boolean PbAd;
        public String Ad;
        public String HmNr;
        public String HmAd;
        public String ZpCd;
        public String Rs;
    }

    //Verkooprelatie response

    public class ProfitInsertVerkooprelatieResponse{
        public ProfitInsertVerkooprelatieResults results;
    }

    public class ProfitInsertVerkooprelatieResults{
        public ProfitInsertVerkooprelatieResponseKnSalesRelationOrg KnSalesRelationOrg;
    }

    public class ProfitInsertVerkooprelatieResponseKnSalesRelationOrg{
        public String DbId;
        public String BcCo;
        public String BcId;
    }

    ////////////////////////////////////
    //Inkooprelatie
    ////////////////////////////////////
    public class ProfitInsertInkooprelatieMain {
        public ProfitInsertInkooprelatieKnSalesRelationOrg KnPurchaseRelationOrg;
    }

    public class ProfitInsertInkooprelatieKnSalesRelationOrg{
        public ProfitInsertInkooprelatieElement Element;
    }

    public class ProfitInsertInkooprelatieElement{
        public ProfitInsertInkooprelatieFields Fields;
        public List<ProfitInsertInkooprelatieObjects> Objects;
        public String CrId;
    }

    public class ProfitInsertInkooprelatieFields{
        public Boolean IsCr;
        public String ToAc;
        public String PaCd;
        public String CuId;
        public String ColA;
        public String VaId; //btw nummer
        public String MatchOga;
        public String U310AEBA54C653CD4FE66C2889301AD55; //NenCode
    }

    public class ProfitInsertInkooprelatieObjects{
        public ProfitInsertInkooprelatieKnOrganisation KnOrganisation;
    }

    public class ProfitInsertInkooprelatieKnOrganisation{
        public ProfitInsertInkooprelatieKnOrganisationElement Element;
    }

    public class ProfitInsertInkooprelatieKnOrganisationElement{
        public ProfitInsertInkooprelatieKnOrganisationFields Fields;
        public List<ProfitInsertInkooprelatieKnOrganisationObject> Objects;
    }

    public class ProfitInsertInkooprelatieKnOrganisationFields {
        public String BcCo;
        public Boolean AutoNum;
        public String MatchOga;
        public String Nm;
        public String CcNr;
    }
    
    public virtual class ProfitInsertInkooprelatieKnOrganisationObject{

    }

    //KnBasicAddress
    public class ProfitInsertInkooprelatieKnBasicAddressAdr extends ProfitInsertInkooprelatieKnOrganisationObject{
        public ProfitInsertInkooprelatieKnBasicAddressAdrInside KnBasicAddressAdr;
    }

    public class ProfitInsertInkooprelatieKnBasicAddressAdrInside{
        public ProfitInsertInkooprelatieKnBasicAddressAdrElement Element;
    }

    public class ProfitInsertInkooprelatieKnBasicAddressAdrElement{
        public ProfitInsertInkooprelatieKnBasicAddressAdrFields Fields;
    }
    
    public class ProfitInsertInkooprelatieKnBasicAddressAdrFields{
        public String CoId;
        public Boolean PbAd;
        public String Ad;
        public String HmNr;
        public String HmAd;
        public String ZpCd;
        public String Rs;
    }

    //KnBasicAddressPad
    public class ProfitInsertInkooprelatieKnBasicAddressPad extends ProfitInsertInkooprelatieKnOrganisationObject{
        public ProfitInsertInkooprelatieKnBasicAddressPadInside KnBasicAddressPad;
    }

    public class ProfitInsertInkooprelatieKnBasicAddressPadInside{
        public ProfitInsertInkooprelatieKnBasicAddressPadElement Element;
    }

    public class ProfitInsertInkooprelatieKnBasicAddressPadElement{
        public ProfitInsertInkooprelatieKnBasicAddressPadFields Fields;
    }
    
    public class ProfitInsertInkooprelatieKnBasicAddressPadFields{
        public String CoId;
        public Boolean PbAd;
        public String Ad;
        public String HmNr;
        public String HmAd;
        public String ZpCd;
        public String Rs;
    }


    //KnContact
    public class ProfitInsertInkooprelatieKnContact extends ProfitInsertInkooprelatieKnOrganisationObject{
        public ProfitInsertInkooprelatieKnContactInside KnContact;
    }

    public class ProfitInsertInkooprelatieKnContactInside{
        public ProfitInsertInkooprelatieKnContactElement Element;
    }

    public class ProfitInsertInkooprelatieKnContactElement{
        public List<ProfitInsertInkooprelatieKnContactElementObject> Objects;
    }
    
    public class ProfitInsertInkooprelatieKnContactElementObject{
        public ProfitInsertInkooprelatieKnContactElementObjectKnPerson KnPerson;
    }
    
    public class ProfitInsertInkooprelatieKnContactElementObjectKnPerson{
        public ProfitInsertInkooprelatieKnPersonElement Element;
    }

    public class ProfitInsertInkooprelatieKnPersonElement{
        public ProfitInsertInkooprelatieKnPersonElementFields Fields;
    }

    public class ProfitInsertInkooprelatieKnPersonElementFields{
        public Boolean AutoNum;
        public String MatchPer;
        public String BcCo;
    }
    
    //Inkooprelatie response

    public class ProfitInsertInkooprelatieResponse{
        public ProfitInsertInkooprelatieResults results;
    }

    public class ProfitInsertInkooprelatieResults{
        public ProfitInsertInkooprelatieResponseKnSalesRelationOrg KnPurchaseRelationOrg;
    }

    public class ProfitInsertInkooprelatieResponseKnSalesRelationOrg{
        public String CrId;
        public String BcCo;
        public String BcId;
    }

    
    /* Inkooprelatie
    {
        "KnPurchaseRelationOrg": {
            "Element": {
            "Fields": {
                "IsCr": true,
                "ToAc": "2700",
                "PaCd": "35dag",
                "CuId": "EUR",
                "ColA": "1600",
                "U310AEBA54C653CD4FE66C2889301AD55": "Z"
            },
            "Objects": [
                {
                "KnOrganisation": {
                    "Element": {
                    "Fields": {
                        "AutoNum": true,
                        "MatchOga": "3",
                        "Nm": "TestNaam1",
                        "CcNr": "KVK nummer"
                    },
                    "Objects": [
                        {
                        "KnBasicAddressAdr": {
                            "Element": {
                            "Fields": {
                                "CoId": "NL",
                                "PbAd": false,
                                "Ad": "Straat",
                                "HmNr": 1,
                                "ZpCd": "1234AB",
                                "Rs": "Nooitgedacht"
                            }
                            }
                        }
                        },
                        {
                        "KnBasicAddressPad": {
                            "Element": {
                            "Fields": {
                                "CoId": "NL",
                                "PbAd": false,
                                "Ad": "straat",
                                "HmNr": 1,
                                "ZpCd": "1234AB",
                                "Rs": "Wognum"
                            }
                            }
                        }
                        }
                    ]
                    }
                }
                }
            ]
            }
        }
    }
    

    Deskundige
    {
    "KnPurchaseRelationOrg": {
        "Element": {
        "Fields": {
            "CuId": "EUR"
        },
        "Objects": [
            {
            "KnOrganisation": {
                "Element": {
                "Fields": {
                    "MatchOga": "0",
                    "BcCo": "1010181"
                },
                "Objects": [
                    {
                    "KnContact": {
                        "Element": {
                        "Objects": [
                            {
                            "KnPerson": {
                                "Element": {
                                "Fields": {
                                    "AutoNum": true,
                                    "MatchPer": "7",
                                    "CaNm": "Niels",
                                    "FiNm": "Niels",
                                    "LaNm": "Kuip",
                                    "ViGe": "O",
                                    "EmAd": "niels.kuip@hero.eu"
                                }
                                }
                            }
                            }
                        ]
                        }
                    }
                    }
                ]
                }
            }
            }
        ]
        }
    }
    }

    Verkooprelatie
    {
        "KnSalesRelationOrg": {
            "Element": {
            "Fields": {
                "IsDb": true,
                "PaCd": "35dag",
                "CuId": "EUR",
                "ColA": "1300",
                "DeCo": "2",
                "InPv": "A"
            },
            "Objects": [
                {
                "KnOrganisation": {
                    "Element": {
                    "Fields": {
                        "AutoNum": true,
                        "MatchOga": "3",
                        "Nm": "NaamTest2",
                        "CcNr": "12345678"
                    },
                    "Objects": [
                        {
                        "KnBasicAddressAdr": {
                            "Element": {
                            "Fields": {
                                "CoId": "NL",
                                "PbAd": false,
                                "Ad": "Test ",
                                "HmNr": 1,
                                "ZpCd": "1234AB",
                                "Rs": "Wognum"
                            }
                            }
                        }
                        },
                        {
                        "KnBasicAddressPad": {
                            "Element": {
                            "Fields": {
                                "CoId": "NL",
                                "PbAd": false,
                                "Ad": "test",
                                "HmNr": 1,
                                "ZpCd": "1234AB",
                                "Rs": "Wognum"
                            }
                            }
                        }
                        }
                    ]
                    }
                }
                }
            ]
            }
        }
    }
    {
    "results": {
        "KnSalesRelationOrg": {
            "DbId": "09709",
            "BcCo": "1010096",
            "BcId": "24119"
        }
    }
}

    */
}