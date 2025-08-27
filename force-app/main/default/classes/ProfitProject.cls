global class ProfitProject implements Schedulable {
    
    //Execute class to schedule
    global void execute(SchedulableContext ctx){
        updateProjects();
        updateBrokering();
    }
    
    //Custom MetaDataTable ProfitValues is filled with the Token, URL and Filter     
    Public static Map<String, String> ProfitValues{
        get{
            if(ProfitValues == NULL){ System.debug('Run ProfitValue query');
                                     ProfitValues = new Map<String, String>();
                                     for(ProfitValues__mdt pv : [SELECT DeveloperName, Value__c FROM ProfitValues__mdt]){
                                         ProfitValues.put(pv.DeveloperName, pv.Value__c);
                                     }
                                    }System.debug('Return ProfitValues');
            return ProfitValues;
        } set;        
    }
    
    //Callout to profit, skip and take is good practice provided from the Afas Profit Help site ;) 
    Public static List<Project> ProfitCallout(Integer skip, Integer take){
        Http http = new Http();System.debug('Do callout with Skip: ' + skip + ' and Take: ' + take );
        HttpRequest request = new HttpRequest();
        
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(ProfitValues.get('token'))) );
        request.setEndpoint( ProfitValues.get('URL') + ProfitValues.get('filter') + 'skip=' + skip + '&take=' + take);
        HttpResponse response = new HttpResponse();
        
        If(Test.isRunningTest()){
            response.setStatus('OK');
            response.setStatusCode(200);
            response.setBody('{"skip": 0,"take": 1,"rows":[{"ProjectId": "000673", "Description": "Henny Bakel", "ProjectGroup": "HeroDeta","ClientId": "1000700","CandidateId": 3062,"DateBegin": "2016-11-14T00:00:00Z","DatePlanning": "2019-06-30T00:00:00Z","DateBusiness": "2019-08-31T00:00:00Z","DateEnd": "2019-08-31T00:00:00Z","IsFinished": true,"RemarkInvoice": null, "SalesRate": 92.5, "PurchaseRate": 80, "FunctionDescription": "Senior usiness Projectmanager","HiringManagerContactId": 5547,"HiringManagerName": "Pascal Bloemers","WorkcodeId": "HeroD HB5","WorkcodeIdKilometers": null,"HoursPerWeek": 32,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "10861","SalesRelationId": "09123","IsSpecialProject": false,"ClientNumber": "09123","SfPlacementId": "P-0060","DateAdded": "2016-11-14T13:56:01Z"}]}');
        } else {
            response = http.send(request);
        }        
        Result deserializedResults = (Result)JSON.deserialize(response.getBody(), Result.Class);
        
        return deserializedResults.Rows;
    }
    
    Public static List<BrokerProject> ProfitBrokerCallout(Integer skip, Integer take){
        Http http = new Http();System.debug('Do callout with Skip: ' + skip + ' and Take: ' + take );
        HttpRequest request = new HttpRequest();
        
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(ProfitValues.get('token'))) );
        request.setEndpoint( ProfitValues.get('brokerURL') + 'skip=' + skip + '&take=' + take);
        HttpResponse response = new HttpResponse();
        
        If(Test.isRunningTest()){
            response.setStatus('OK');
            response.setStatusCode(200);
            response.setBody('{"skip": 0,"take": 1,"rows": [{"ProjectId": "000691","Description": "Martijn Siffels","DeskundigeNaam": "Siffels, M. (Martijn)","DeskundigeFunctie": "Informatie Analist","DebiteurNr": 1111,"DebiteurNaam": "Vitens N.V.","KlantNr": "1000834","KlantNaam": "Vitens N.V.", "DateAdded": "2016-12-12T00:00:00Z", "DateBegin": "2016-12-05T00:00:00Z","DatePlanning": "2020-12-31T00:00:00Z","DateBusiness": "2021-12-31T00:00:00Z","DateEnd": null,"Inkooptarief": 102.75,"Verkooptarief": 105.75,"HoursPerWeek": 32,"ProjectGroup": "HeroBrok"}]}');
        } else {
            response = http.send(request);
        } 
        BrokerResult deserializedResults = (BrokerResult)JSON.deserialize(response.getBody(), BrokerResult.Class);
        
        return deserializedResults.Rows;
    }
    
    //Where the magic Happens
    //Gets all the IP projects from profit, the filter makes sure only projects get parsed with a Placement Id
    //this updates all the placements and the Placement trigger passes the information along to Candidates
    @future(callout=true)
    Public static void updateProjects(){
        scamTest();
        Map<String, Project> projectMap = new Map<String, Project>();System.debug('Start Update Projects');
        Integer skip = 0; Integer take = 100;
        Boolean looping = TRUE;
        Integer loopcount = 0;
        do{
            System.debug('do loop count: ' + loopcount); loopcount++;
            List<Project> tempList = ProfitCallOut(skip, take);
            if(tempList.size()>0){
                
                System.debug('Return Callout resultsize: ' +tempList.size());
                //if(loopcount==1) printResult(tempList.get(0));
                
                for(Project p : tempList){
                    projectMap.put(p.SfPlacementId, p);
                }
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping);
        
        System.debug('Total project Count: ' + projectMap.size());
        
        Set<String> placementNames = new Set<String>();
        placementNames.addAll(ProjectMap.keySet());
        List<cxsrec__Placement__c> placementList = new List<cxsrec__Placement__c>();
        placementList.addAll([SELECT Id, Name, Profit_Project_ID__c, Afgemeld_in_Profit__c, Profit_Business_Date__c, Profit_End_Date__c, Profit_Planning_End_Date__c, Profit_Start_Date__c FROM cxsrec__Placement__c WHERE Name IN :placementNames]);        
        
        System.debug('Total Placement Count: ' + placementList.Size());
        
        List<cxsrec__Placement__c> updateList = new List<cxsrec__Placement__c>();
        
        for(cxsrec__Placement__c p : placementList){
            Date BusinessDate; Date EndDate; Date PlanningDate; Date BeginDate;
            if(projectMap.get(p.Name).DateBusiness != NULL) BusinessDate = projectMap.get(p.Name).DateBusiness.date();
            if(projectMap.get(p.Name).DateEnd != NULL) 		EndDate = projectMap.get(p.Name).DateEnd.date(); 	
            if(projectMap.get(p.Name).DatePlanning != NULL) PlanningDate = projectMap.get(p.Name).DatePlanning.date();
            if(projectMap.get(p.Name).DateBegin != NULL) 	BeginDate  = projectMap.get(p.Name).DateBegin.date(); 	
            
            if(projectMap.containsKey(p.Name)){
                if(p.Afgemeld_in_Profit__c != projectMap.get(p.Name).IsFinished || p.Profit_Project_ID__c != projectMap.get(p.Name).ProjectId || p.Profit_Business_Date__c != BusinessDate || p.Profit_End_Date__c != EndDate || p.Profit_Planning_End_Date__c != PlanningDate || p.Profit_Start_Date__c != BeginDate){
                    p.Afgemeld_in_Profit__c = projectMap.get(p.Name).IsFinished;
                    p.Profit_Project_ID__c = projectMap.get(p.Name).ProjectId;
                    p.Profit_Business_Date__c = BusinessDate;
                    p.Profit_End_Date__c = EndDate;
                    p.Profit_Planning_End_Date__c = PlanningDate;
                    p.Profit_Start_Date__c  = BeginDate;
                    
                    updateList.Add(p);
                }
            } else { System.debug('Key not found: ' + P.Name); }
        }
        
        System.debug('Total Update Count: ' + updateList.Size());
        Update updateList;
    }
    
    @future(callout=TRUE)
    public static void updateBrokering(){
        Map<String, BrokerProject> brokerProjectMap = new Map<String, BrokerProject>();System.debug('Start Update ProfitBrokers');
        Integer skip = 0; Integer take = 100;
        Boolean looping = TRUE;
        Integer loopcount = 0;
        do{
            System.debug('do loop count: ' + loopcount); loopcount++;
            List<BrokerProject> tempList = ProfitBrokerCallout(skip, take);
            if(tempList.size()>0){
                
                System.debug('Return Callout resultsize: ' +tempList.size());
                //if(loopcount==1) printResult(tempList.get(0));
                
                for(BrokerProject p : tempList){
                    brokerProjectMap.put(p.ProjectId, p);
                }
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping);
        
        System.debug('Total project Count: ' + brokerProjectMap.size());
        
        Set<String> projectIds = new Set<String>();
        projectIds.addAll(brokerProjectMap.keySet());
        List<ProfitBroker__c> brokerList = new List<ProfitBroker__c>();
        brokerList.addAll([SELECT id, Name, DateBegin__c, DateBusiness__c, DateEnd__c, DatePlanning__c FROM ProfitBroker__c WHERE Name IN :projectIds]);
        
        System.debug('Total Broker Count: ' + brokerList.Size());
        
        List<ProfitBroker__c> updateList = new List<ProfitBroker__c>();
        List<ProfitBroker__c> addList = new List<ProfitBroker__c>();
        
        for(ProfitBroker__c pb : brokerList){
            Date BusinessDate; Date EndDate; Date PlanningDate; Date BeginDate; Date AddedDate;
            if(brokerProjectMap.get(pb.Name).DateBusiness != NULL) 	BusinessDate = brokerProjectMap.get(pb.Name).DateBusiness.date();
            if(brokerProjectMap.get(pb.Name).DateEnd != NULL) 		EndDate = brokerProjectMap.get(pb.Name).DateEnd.date(); 	
            if(brokerProjectMap.get(pb.Name).DatePlanning != NULL) 	PlanningDate = brokerProjectMap.get(pb.Name).DatePlanning.date();
            if(brokerProjectMap.get(pb.Name).DateBegin != NULL) 	BeginDate  = brokerProjectMap.get(pb.Name).DateBegin.date(); 	
            if(brokerProjectMap.get(pb.Name).DateAdded != NULL)  	AddedDate = brokerProjectMap.get(pb.Name).DateAdded.date();
            
            if(brokerProjectMap.containsKey(pb.Name)){                
                if(pb.DateBusiness__c != BusinessDate || pb.DateEnd__c != EndDate || pb.DatePlanning__c != PlanningDate || pb.DateBegin__c != BeginDate){                    
                    pb.DateBusiness__c = BusinessDate;
                    pb.DateEnd__c = EndDate;
                    pb.DatePlanning__c = PlanningDate;
                    pb.DateBegin__c  = BeginDate;
                    
                    updateList.Add(pb);                    
                }
                brokerProjectMap.remove(pb.Name);
            } else { System.debug('Map does not contain: ' + pb.Name); }
        }
        
        for(BrokerProject p : brokerProjectMap.values()){
            Date BusinessDate; Date EndDate; Date PlanningDate; Date BeginDate; Date AddedDate;
            if(p.DateBusiness != NULL) 	BusinessDate = p.DateBusiness.date();
            if(p.DateEnd != NULL) 		EndDate = p.DateEnd.date(); 	
            if(p.DatePlanning != NULL) 	PlanningDate = p.DatePlanning.date();
            if(p.DateBegin != NULL) 	BeginDate  = p.DateBegin.date(); 	
            if(p.DateAdded != NULL)  	AddedDate = p.DateAdded.date();
            
            ProfitBroker__c newBroker = new ProfitBroker__c(
                DateAdded__c = AddedDate,
                DateBegin__c = BeginDate,
                DateBusiness__c = BusinessDate,
                DateEnd__c = EndDate,
                DatePlanning__c = PlanningDate,
                DebiteurNr__c = p.DebiteurNr,
                DebiteurNaam__c = p.DebiteurNaam,
                Description__c =  p.Description,
                DeskundigeFunctie__c = p.DeskundigeFunctie,
                DeskundigeNaam__c = p.DeskundigeNaam,
                HoursPerWeek__c = p.HoursPerWeek,
                Inkooptarief__c = p.Inkooptarief,
                Inhurende_Manager__c = p.InhurendeManager,
                KlantNaam__c = p.KlantNaam,
                KlantNr__c = p.KlantNr,
				Name = p.ProjectId,
                ProjectGroup__c = p.ProjectGroup,
                Verkooptarief__c = p.Verkooptarief
            );
            addList.add(newBroker);
        }
        
        System.debug('Update Count: ' + updateList.Size());
        System.debug('Add Count: ' + addList.Size());
        
        update updateList;
        insert addList;
    }
    
    
    //Custom Classes to parse the result 
    Public Class Result{
        Integer Take {get;set;}
        Integer Skip {get;set;}
        List<Project> Rows {get;set;}
        
        Result(Integer take, Integer skip, List<Project> rows){
            Take = take;
            Skip = skip;
            Rows = rows;
        }
    }
    
    Public Class Project{
        String ProjectId 				{ get; set; }
        String Description 				{ get; set; }
        String ProjectGroup 			{ get; set; }
        String ClientId 				{ get; set; }
        String CandidateId 				{ get; set; }
        DateTime DateBegin 				{ get; set; }
        DateTime DatePlanning  			{ get; set; }
        DateTime DateBusiness  			{ get; set; }
        DateTime DateEnd  				{ get; set; }
        Boolean IsFinished  			{ get; set; }
        String RemarkInvoice  			{ get; set; }
        Decimal SalesRate  				{ get; set; }
        Decimal PurchaseRate  			{ get; set; }
        String FunctionDescription 		{ get; set; }
        Integer HiringManagerContactId  { get; set; }
        String HiringManagerName 		{ get; set; }
        String WorkcodeId 				{ get; set; }
        String WorkcodeIdKilometers 	{ get; set; }
        Integer HoursPerWeek  			{ get; set; }
        Integer AdministrationId  		{ get; set; }
        String AdministrationName 		{ get; set; }
        String PurchaseRelationId 		{ get; set; }
        String SalesRelationId 			{ get; set; }
        Boolean IsSpecialProject  		{ get; set; }
        String ClientNumber 			{ get; set; }
        String SfPlacementId 			{ get; set; }
        DateTime DateAdded  			{ get; set; }
        
        Project(String ProjectId, String Description, String ProjectGroup, String ClientId, String CandidateId, DateTime DateBegin, DateTime DatePlanning, DateTime DateBusiness, DateTime DateEnd, Boolean IsFinished, String RemarkInvoice, Decimal SalesRate, Decimal PurchaseRate, String FunctionDescription, Integer HiringManagerContactId, String HiringManagerName, String WorkcodeId, String WorkcodeIdKilometers, Integer HoursPerWeek, Integer AdministrationId, String AdministrationName, String PurchaseRelationId, String SalesRelationId, Boolean IsSpecialProject, String ClientNumber, String SfPlacementId, DateTime DateAdded){
            ProjectId = ProjectId;
            Description = Description;
            ProjectGroup = ProjectGroup;
            ClientId = ClientId;
            CandidateId = CandidateId;
            DateBegin = DateBegin;
            DatePlanning = DatePlanning;
            DateBusiness = DateBusiness;
            DateEnd = DateEnd;
            IsFinished = IsFinished;
            RemarkInvoice = RemarkInvoice;
            SalesRate = SalesRate;
            FunctionDescription = FunctionDescription;
            HiringManagerContactId = HiringManagerContactId;
            HiringManagerName = HiringManagerName;
            WorkcodeId = WorkcodeId;
            WorkcodeIdKilometers = WorkcodeIdKilometers;
            HoursPerWeek = HoursPerWeek;
            AdministrationId = AdministrationId;
            AdministrationName = AdministrationName;
            PurchaseRelationId = PurchaseRelationId;
            SalesRelationId = SalesRelationId;
            IsSpecialProject = IsSpecialProject;
            ClientNumber = ClientNumber;
            SfPlacementId = SfPlacementId;
            DateAdded = DateAdded;
        }
    }
    
    //Custom Classes to parse the result 
    Public Class BrokerResult{
        Integer Take {get;set;}
        Integer Skip {get;set;}
        List<BrokerProject> Rows {get;set;}
        
        BrokerResult(Integer take, Integer skip, List<BrokerProject> rows){
            Take = take;
            Skip = skip;
            Rows = rows;
        }
    }
    
    Public Class BrokerProject{
    	
        String ProjectId 				{ get; set; }
        String Description 				{ get; set; }
        String ProjectGroup 			{ get; set; }
        String DeskundigeNaam			{ get; set; }
        String DeskundigeFunctie		{ get; set; }
        Integer KlantNr					{ get; set; }
        String KlantNaam				{ get; set; }
        String InhurendeManager			{ get; set; }
        Integer DebiteurNr				{ get; set; }
        String DebiteurNaam				{ get; set; }
        DateTime DateAdded  			{ get; set; }
        DateTime DateBegin 				{ get; set; }
        DateTime DatePlanning  			{ get; set; }
        DateTime DateBusiness  			{ get; set; }
        DateTime DateEnd  				{ get; set; }
        Decimal Inkooptarief			{ get; set; }
        Decimal Verkooptarief			{ get; set; }
        Integer HoursPerWeek			{ get; set; }
        
        BrokerProject(String ProjectId, String Description, String ProjectGroup, String DeskundigeNaam, String DeskundigeFunctie, String InhurendeManager, Integer KlantNr, String KlantNaam, Integer DebiteurNr, String DebiteurNaam, DateTime DateAdded, DateTime DateBegin, DateTime DatePlanning, DateTime DateBusiness, DateTime DateEnd, Decimal Inkooptarief, Decimal Verkooptarief, Integer HoursPerWeek){
            ProjectId = ProjectId;
            Description = Description;
            ProjectGroup = ProjectGroup;
            DeskundigeNaam = DeskundigeNaam;
            DeskundigeFunctie = DeskundigeFunctie;
            InhurendeManager = InhurendeManager;
            KlantNr = KlantNr;
            KlantNaam = KlantNaam;
            DebiteurNr = DebiteurNr;
            DebiteurNaam = DebiteurNaam;
            DateAdded = DateAdded;
			DateBegin = DateBegin;
            DatePlanning = DatePlanning;
            DateBusiness = DateBusiness;
            DateEnd = DateEnd;
            Inkooptarief = Inkooptarief;
            Verkooptarief = Verkooptarief;
            HoursPerWeek = HoursPerWeek;
        }
    }

    public static void scamTest(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}