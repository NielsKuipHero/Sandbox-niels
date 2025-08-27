global class ProfitCount implements Schedulable {
    
    //Execute class to schedule
    global void execute(SchedulableContext ctx){
        retrieveProfitCount();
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
    
    Public static List<Project> ProfitCallout(Integer skip, Integer take){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(ProfitValues.get('token'))) );
        request.setEndpoint( ProfitValues.get('URL') + 'skip=' + skip + '&take=' + take); //ProfitValues.get('countfilter') + 
        HttpResponse response = new HttpResponse();
        
        If(Test.isRunningTest()){
            response.setStatus('OK');
            response.setStatusCode(200);
            response.setBody('{"skip": 0,"take": 4,"rows":[{"ProjectId": "000673", "Description": "Henny Bakel", "ProjectGroup": "HeroDeta","ClientId": "1000700","CandidateId": 3062,"DateBegin": "2016-11-14T00:00:00Z","DatePlanning": "2019-06-30T00:00:00Z","DateBusiness": "2019-08-31T00:00:00Z","DateEnd": "2019-08-31T00:00:00Z","IsFinished": true,"RemarkInvoice": null, "SalesRate": 92.5, "PurchaseRate": 80, "FunctionDescription": "Senior usiness Projectmanager","HiringManagerContactId": 5547,"HiringManagerName": "Pascal Bloemers","WorkcodeId": "HeroD HB5","WorkcodeIdKilometers": null,"HoursPerWeek": 32,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "10861","SalesRelationId": "09123","IsSpecialProject": false,"ClientNumber": "09123","SfPlacementId": "P-0060","DateAdded": "2016-11-14T13:56:01Z","HoofdProject": true},'+
                             '{"ProjectId": "000673", "Description": "Henny Bakel", "ProjectGroup": "HeroBrok","ClientId": "1000700","CandidateId": 3062,"DateBegin": "2016-11-14T00:00:00Z","DatePlanning": "2019-06-30T00:00:00Z","DateBusiness": "2019-08-31T00:00:00Z","DateEnd": "2019-08-31T00:00:00Z","IsFinished": true,"RemarkInvoice": null, "SalesRate": 92.5, "PurchaseRate": 80, "FunctionDescription": "Senior usiness Projectmanager","HiringManagerContactId": 5547,"HiringManagerName": "Pascal Bloemers","WorkcodeId": "HeroD HB5","WorkcodeIdKilometers": null,"HoursPerWeek": 32,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "10861","SalesRelationId": "09123","IsSpecialProject": false,"ClientNumber": "09123","SfPlacementId": "P-0060","DateAdded": "2016-11-14T13:56:01Z","HoofdProject": true},' +
                             '{"ProjectId": "000673", "Description": "Henny Bakel", "ProjectGroup": "HeroDeta","ClientId": "1000700","CandidateId": 3062,"DateBegin": "2016-11-14T00:00:00Z","DatePlanning": "2019-06-30T00:00:00Z","DateBusiness": "2019-08-31T00:00:00Z","DateEnd": "2019-08-31T00:00:00Z","IsFinished": true,"RemarkInvoice": null, "SalesRate": 92.5, "PurchaseRate": 80, "FunctionDescription": "Senior usiness Projectmanager","HiringManagerContactId": 5547,"HiringManagerName": "Pascal Bloemers","WorkcodeId": "HeroD HB5","WorkcodeIdKilometers": null,"HoursPerWeek": 32,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "10861","SalesRelationId": "09123","IsSpecialProject": false,"ClientNumber": "09123","SfPlacementId": "P-0060","DateAdded": "2016-11-14T13:56:01Z","HoofdProject": false},' +
                             '{"ProjectId": "000673", "Description": "Henny Bakel", "ProjectGroup": "HeroDeta","ClientId": "1000700","CandidateId": 3062,"DateBegin": "2017-02-12T00:00:00Z","DatePlanning": "2019-06-30T00:00:00Z","DateBusiness": "2019-08-31T00:00:00Z","DateEnd": "2018-07-12T00:00:00Z","IsFinished": true,"RemarkInvoice": null, "SalesRate": 92.5, "PurchaseRate": 80, "FunctionDescription": "Senior usiness Projectmanager","HiringManagerContactId": 5547,"HiringManagerName": "Pascal Bloemers","WorkcodeId": "HeroD HB5","WorkcodeIdKilometers": null,"HoursPerWeek": 32,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "10861","SalesRelationId": "09123","IsSpecialProject": false,"ClientNumber": "09123","SfPlacementId": "P-0060","DateAdded": "2016-11-14T13:56:01Z","HoofdProject": true},' +
                             '{"ProjectId": "000673", "Description": "Henny Bakel", "ProjectGroup": "HeroBrok","ClientId": "1000700","CandidateId": 3062,"DateBegin": "2016-11-14T00:00:00Z","DatePlanning": "2019-06-30T00:00:00Z","DateBusiness": "2019-08-31T00:00:00Z","DateEnd": "2019-08-31T00:00:00Z","IsFinished": true,"RemarkInvoice": null, "SalesRate": 92.5, "PurchaseRate": 80, "FunctionDescription": "Senior usiness Projectmanager","HiringManagerContactId": 5547,"HiringManagerName": "Pascal Bloemers","WorkcodeId": "HeroD HB5","WorkcodeIdKilometers": null,"HoursPerWeek": 32,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "10861","SalesRelationId": "09123","IsSpecialProject": false,"ClientNumber": "09123","SfPlacementId": "P-0060","DateAdded": "2016-11-14T13:56:01Z","HoofdProject": true}]}');
        } else {
            response = http.send(request);
        }        
        Result deserializedResults = (Result)JSON.deserialize(response.getBody(), Result.Class);
        
        return deserializedResults.Rows;
    }
    
    @future(callout=true)
    Public static void retrieveProfitCount(){
        List<Project> projectlist = new List<Project>();
        Integer skip = 0; Integer take = 200;
        Boolean looping = TRUE;
        Integer loopcount = 0;
        
        //Retrieve all Projects from Profit
        do{
            loopcount++;
            List<Project> tempList = ProfitCallOut(skip, take);
            if(tempList.size()>0){
                projectlist.addAll(tempList);
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping & loopcount<50);
        
        //Create 2 Maps for the Enddates and the Startdates
        Map<String, Map<Integer, Map<Integer, Set<String>>>> StartDates = new Map<String, Map<Integer, Map<Integer, Set<String>>>>();
        Map<String, Map<Integer, Map<Integer, Set<String>>>> EndDates = new Map<String, Map<Integer, Map<Integer, Set<String>>>>();
        
        //Create 2 Maps for the Average Margin
        Map<String, Map<Integer, Map<Integer, Decimal>>> StartMargin = new Map<String, Map<Integer, Map<Integer, Decimal>>>();
        Map<String, Map<Integer, Map<Integer, Decimal>>> EndMargin = new Map<String, Map<Integer, Map<Integer, Decimal>>>();        
        
        //Loop the Projectresults to fill the 2 maps 
        for(Project p : projectList){
            String pGroup = p.ProjectGroup;
            Integer beginYear = p.DateBegin.year();
            Integer beginMonth = p.DateBegin.month();
            String uniqueCandidate = p.ClientId + ' ' + p.CandidateId + ' ' + p.SalesRelationId + ' ' + p.ProjectId; //ProjectId is enough
            Decimal Margin = 0;
            if(p.HoursPerWeek != NULL && p.HoursPerWeek != 0 &&  p.SalesRate != NULL && p.PurchaseRate!= NULL) Margin = p.SalesRate - p.PurchaseRate;
            
            //Check if the Project is not a error where the start and enddates are the same. 
            Date endDate; if(p.DateEnd!=NULL) endDate = p.DateEnd.Date();
            if(p.HoofdProject == TRUE){
                //For each part of the map we check for the Key, if it exists we add an entry else we create the key and entry
                if(StartDates.containsKey(pGroup)){
                    if(StartDates.get(pGroup).containsKey(beginYear)){
                        if(StartDates.get(pGroup).get(beginYear).containsKey(beginMonth)){
                            StartDates.get(pGroup).get(beginYear).get(beginMonth).add(uniqueCandidate);
                            
                            StartMargin.get(pGroup).get(beginYear).put(beginMonth, StartMargin.get(pGroup).get(beginYear).get(beginMonth) + Margin); //add the margin on top
                        } else {
                            Set<String> tempSet = new Set<String>();
                            tempSet.add(uniqueCandidate);
                            StartDates.get(pGroup).get(beginYear).put(beginMonth, tempSet);
                            
                            StartMargin.get(pGroup).get(beginYear).put(beginMonth, Margin);
                        }
                    } else {
                        Set<String> tempSet = new Set<String>();
                        tempSet.add(uniqueCandidate);
                        Map<Integer, Set<String>> tempMap1 = new Map<Integer, Set<String>>();
                        tempMap1.put(beginMonth, tempSet);
                        StartDates.get(pGroup).put(beginYear, tempMap1);
                        
                        Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                        tempMargin1.put(beginMonth, Margin);
                        StartMargin.get(pGroup).put(beginYear, tempMargin1);
                    }
                } else {
                    Set<String> tempSet = new Set<String>();
                    tempSet.add(uniqueCandidate);
                    Map<Integer, Set<String>> tempMap1 = new Map<Integer, Set<String>>();
                    tempMap1.put(beginMonth, tempSet);
                    Map<Integer, Map<Integer, Set<String>>> tempMap2 = new Map<Integer, Map<Integer, Set<String>>>();
                    tempMap2.put(beginYear, tempMap1);
                    StartDates.put(pGroup, tempMap2);
                    
                    Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                    tempMargin1.put(beginMonth, Margin);
                    Map<Integer, Map<Integer, Decimal>> tempMargin2 = new Map<Integer, Map<Integer, Decimal>>();
                    tempMargin2.put(beginYear, tempMargin1);
                    StartMargin.put(pGroup, tempMargin2);
                }
                
                //Same check for the enddate Map            
                if(p.DateEnd!=NULL){
                    integer endYear = p.DateEnd.year();
                    integer endMonth = p.DateEnd.Month();
                    if(EndDates.containsKey(pGroup)){
                        if(EndDates.get(pGroup).containsKey(endYear)){
                            if(EndDates.get(pGroup).get(endYear).containsKey(endMonth)){
                                EndDates.get(pGroup).get(endYear).get(endMonth).add(uniqueCandidate);
                                
                                EndMargin.get(pGroup).get(endYear).put(endMonth, EndMargin.get(pGroup).get(endYear).get(endMonth) + Margin); 
                            } else {
                                Set<String> tempSet = new Set<String>();
                                tempSet.add(uniqueCandidate);
                                EndDates.get(pGroup).get(endYear).put(endMonth, tempSet);
                                
                                EndMargin.get(pGroup).get(endYear).put(endMonth, Margin);
                            }
                        } else {
                            Set<String> tempSet = new Set<String>();
                            tempSet.add(uniqueCandidate);
                            Map<Integer, Set<String>> tempMap1 = new Map<Integer, Set<String>>();
                            tempMap1.put(endMonth, tempSet);
                            EndDates.get(pGroup).put(endYear, tempMap1);
                            
                            Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                            tempMargin1.put(endMonth, Margin);
                            EndMargin.get(pGroup).put(endYear, tempMargin1);
                        }
                    } else {
                        Set<String> tempSet = new Set<String>();
                        tempSet.add(uniqueCandidate);
                        Map<Integer, Set<String>> tempMap1 = new Map<Integer, Set<String>>();
                        tempMap1.put(endMonth, tempSet);
                        Map<Integer, Map<Integer, Set<String>>> tempMap2 = new Map<Integer, Map<Integer, Set<String>>>();
                        tempMap2.put(endYear, tempMap1);
                        EndDates.put(pGroup, tempMap2);
                        
                        Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                        tempMargin1.put(endMonth, Margin);
                        Map<Integer, Map<Integer, Decimal>> tempMargin2 = new Map<Integer, Map<Integer, Decimal>>();
                        tempMargin2.put(endYear, tempMargin1);
                        EndMargin.put(pGroup, tempMargin2);
                    }
                }
            } else {
                if(StartDates.containsKey(pGroup)){
                    if(StartDates.get(pGroup).containsKey(beginYear)){
                        if(StartDates.get(pGroup).get(beginYear).containsKey(beginMonth)){
                            StartMargin.get(pGroup).get(beginYear).put(beginMonth, StartMargin.get(pGroup).get(beginYear).get(beginMonth) + Margin); //add the margin on top
                        } else {
                            StartMargin.get(pGroup).get(beginYear).put(beginMonth, Margin);
                        }
                    } else {
                        Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                        tempMargin1.put(beginMonth, Margin);
                        StartMargin.get(pGroup).put(beginYear, tempMargin1);
                    }
                } else {
                    Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                    tempMargin1.put(beginMonth, Margin);
                    Map<Integer, Map<Integer, Decimal>> tempMargin2 = new Map<Integer, Map<Integer, Decimal>>();
                    tempMargin2.put(beginYear, tempMargin1);
                    StartMargin.put(pGroup, tempMargin2);
                }
                
                //Same check for the enddate Map            
                if(p.DateEnd!=NULL){
                    integer endYear = p.DateEnd.year();
                    integer endMonth = p.DateEnd.Month();
                    if(EndDates.containsKey(pGroup)){
                        if(EndDates.get(pGroup).containsKey(endYear)){
                            if(EndDates.get(pGroup).get(endYear).containsKey(endMonth)){
                                EndMargin.get(pGroup).get(endYear).put(endMonth, EndMargin.get(pGroup).get(endYear).get(endMonth) + Margin); 
                            } else {
                                EndMargin.get(pGroup).get(endYear).put(endMonth, Margin);
                            }
                        } else {
                            Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                            tempMargin1.put(endMonth, Margin);
                            EndMargin.get(pGroup).put(endYear, tempMargin1);
                        }
                    } else {
                        Map<Integer, Decimal> tempMargin1 = new Map<Integer, Decimal>();
                        tempMargin1.put(endMonth, Margin);
                        Map<Integer, Map<Integer, Decimal>> tempMargin2 = new Map<Integer, Map<Integer, Decimal>>();
                        tempMargin2.put(endYear, tempMargin1);
                        EndMargin.put(pGroup, tempMargin2);
                    }
                }
            }
        }
        
        Date checkDate = date.newInstance(2009, 1, 1); //Startdate of the period Set
        Map<String, ProfitCandidateAmounts__c> profitCountMap = new Map <String, ProfitCandidateAmounts__c>();
        List<ProfitCandidateAmounts__c> updateList = new List<ProfitCandidateAmounts__c>();
        List<ProfitCandidateAmounts__c> insertList = new List<ProfitCandidateAmounts__c>();
        Integer IPCount = 0;
        Integer BrokerCount = 0;
        Decimal IPMargin = 0;
		Decimal BrokerMargin = 0;
        
        //Retrieve existing entries
        for(ProfitCandidateAmounts__c pca :[SELECT ID, Name, Year__c, Month__c, IPCount__c, IPIN__c, IPOUT__c, IPMargin__c, BrokerCount__c, BrokerIN__c, BrokerOUT__c, BrokerMargin__c FROM ProfitCandidateAmounts__c]){
            profitCountMap.put(pca.Name, pca);
        }
        
        //We put all the periods in a large Map and create Object entries
        Do{
            System.debug('Date: ' + checkDate);
            String pName;
            Integer IPIN = 0;
            Integer IPOUT = 0;
            Integer BrokerIN = 0;
            Integer BrokerOut = 0;            
            
            if(checkDate.month()<10) pName = checkDate.year() + '-0' + checkDate.month(); else pName = checkDate.year() + '-' + checkDate.month();
            
            if(StartDates.containsKey('HeroBrok')){
                if(StartDates.get('HeroBrok').containsKey(checkDate.year())){
                    if(StartDates.get('HeroBrok').get(checkDate.year()).containsKey(checkDate.month())){
                        BrokerCount += StartDates.get('HeroBrok').get(checkDate.year()).get(checkDate.month()).Size();
                        BrokerIN = StartDates.get('HeroBrok').get(checkDate.year()).get(checkDate.month()).Size();
                        
                        BrokerMargin += StartMargin.get('HeroBrok').get(checkDate.year()).get(checkDate.month());
                    }
                }
            }            
            if(StartDates.ContainsKey('HeroDeta')){
                if(StartDates.get('HeroDeta').containsKey(checkDate.year())){
                    if(StartDates.get('HeroDeta').get(checkDate.year()).containsKey(checkDate.month())){
                        IPCount += StartDates.get('HeroDeta').get(checkDate.year()).get(checkDate.month()).Size();
                        IPIN = StartDates.get('HeroDeta').get(checkDate.year()).get(checkDate.month()).Size();
                        
                        IPMargin += StartMargin.get('HeroDeta').get(checkDate.year()).get(checkDate.month());
                    }
                }
            }            
            //Enddates subtract the month after its ended
            checkDate = checkDate.addMonths(1);
            if(EndDates.containsKey('HeroBrok')){
                if(EndDates.get('HeroBrok').containsKey(checkDate.year())){
                    if(EndDates.get('HeroBrok').get(checkDate.year()).containsKey(checkDate.month())){
                        BrokerCount -= EndDates.get('HeroBrok').get(checkDate.year()).get(checkDate.month()).Size();
                        BrokerOut = EndDates.get('HeroBrok').get(checkDate.year()).get(checkDate.month()).Size();
                        
                        BrokerMargin -= EndMargin.get('HeroBrok').get(checkDate.year()).get(checkDate.month());
                    }
                }
            }
            if(EndDates.ContainsKey('HeroDeta')){
                if(EndDates.get('HeroDeta').containsKey(checkDate.year())){
                    if(EndDates.get('HeroDeta').get(checkDate.year()).containsKey(checkDate.month())){
                        IPCount -= EndDates.get('HeroDeta').get(checkDate.year()).get(checkDate.month()).Size();
                        IPOUT = EndDates.get('HeroDeta').get(checkDate.year()).get(checkDate.month()).Size();
                        
                        IPMargin -= EndMargin.get('HeroDeta').get(checkDate.year()).get(checkDate.month());
                    }
                }
            }
            Decimal TempBrokerMargin = 0; Decimal TempIPMargin = 0;
            if(IPCount>0) TempIPMargin = IPMargin/IPCount; System.debug('IPMargin: ' + TempIPMargin + ' is ' + IPMargin + ' divided by ' + IPCount);
            if(BrokerCount>0) TempBrokerMargin = BrokerMargin/BrokerCount; System.debug('BrokerMargin: ' + TempBrokerMargin + ' is ' + BrokerMargin + ' divided by ' + BrokerCount);
            
            //Check count results with already present count object ProfitCandidateAmounts__c
            if(profitCountMap.containsKey(pName)){
                if(profitCountMap.get(pName).IPCount__c != IPCount || profitCountMap.get(pName).IPIN__c != IPIN || profitCountMap.get(pName).IPOUT__c != IPOUT || profitCountMap.get(pName).BrokerCount__c != BrokerCount || profitCountMap.get(pName).BrokerIN__c != BrokerIN || profitCountMap.get(pName).BrokerOUT__c != BrokerOUT || profitCountMap.get(pName).IPMargin__c != TempIPMargin || profitCountMap.get(pName).BrokerMargin__c != TempBrokerMargin){
                    profitCountMap.get(pName).IPCount__c = IPCount;
                    profitCountMap.get(pName).IPIN__c = IPIN;
                    profitCountMap.get(pName).IPOUT__c = IPOUT;
                    profitCountMap.get(pName).IPMargin__c = TempIPMargin;
                    profitCountMap.get(pName).BrokerCount__c = BrokerCount;
                    profitCountMap.get(pName).BrokerIN__c = BrokerIN;
                    profitCountMap.get(pName).BrokerOUT__c = BrokerOUT;
                    profitCountMap.get(pName).BrokerMargin__c = TempBrokerMargin;
                    updateList.add(profitCountMap.get(pName));
                }
            } else {
                insertList.add(new ProfitCandidateAmounts__c(Name = pName, Year__c=checkDate.addMonths(-1).year(), Month__c=checkDate.addMonths(-1).month(), IPCount__c=IPCount, IPIN__c = IPIN, IPOUT__c = IPOUT, BrokerCount__c=BrokerCount, BrokerIN__c = BrokerIN, BrokerOUT__c = BrokerOUT, IPMargin__c = TempIPMargin, BrokerMargin__c = TempBrokerMargin));
            }           
        } While (checkDate <= Date.Today());
        
        if(insertList.size()>0) insert insertList;
        
        if(updateList.size()>0) update updateList;            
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
        String ProjectGroup 			{ get; set; }
        String ClientId 				{ get; set; }
        String CandidateId 				{ get; set; }
        DateTime DateBegin 				{ get; set; }
        DateTime DatePlanning  			{ get; set; }
        DateTime DateBusiness  			{ get; set; }
        DateTime DateEnd  				{ get; set; }
        Integer AdministrationId  		{ get; set; }
        String PurchaseRelationId 		{ get; set; }
        String SalesRelationId 			{ get; set; }
        String ClientNumber 			{ get; set; }
        DateTime DateAdded  			{ get; set; }
        Boolean HoofdProject			{ get; set; }
        Decimal PurchaseRate			{ get; set; }
        Decimal SalesRate				{ get; set; }
        Integer HoursPerWeek			{ get; set; }
    }    
}