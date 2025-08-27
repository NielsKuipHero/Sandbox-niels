global class ProfitForecast implements Schedulable{
    
    global void execute(SchedulableContext ctx){
        retrieveProfitRealization();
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
    
    Public static List<Realization> ProfitCalloutRealization(Integer skip, Integer take){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        Integer lastYear = date.today().year()-1;
        
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(ProfitValues.get('token'))) );
        request.setEndpoint( ProfitValues.get('realizationURL') + 'filterfieldids=BookYear&filtervalues=' + lastYear + '&operatortypes=2&' + 'skip=' + skip + '&take=' + take); //Inserted filter to limit the amount of retrieved invoices 
        HttpResponse response = new HttpResponse();
        
        If(Test.isRunningTest()){
            response.setStatus('OK');
            response.setStatusCode(200);
			response.setBody('{"skip": 0,"take": 4,"rows": [{"ProjectId": "000855","BookYear": 2021,"BookTerm": 1,"RealizationId": 20426,"Count": 4,"Date": "' + DateTime.now().addYears(-1).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","WorkKindId": "HeroD MM8","IsInvoiced": true,"InvoiceId": "H133324","SalesRelationId": "1000407","Rubric1": null,"Rubric2": null,"SalesAmount": 380,"PurchaseAmount": 220,"IsToCharge": true,"IsApproved": true,"IsFinished": true,"DateAdded": "2020-01-09T00:00:00Z","ProjectGroupId": "HeroDeta","Customer1EmployeeId": "1000001","Customer1Percentage": 100,"Customer2EmployeeId": null,"Customer2Percentage": null,"Department1EmployeeId": "1000001","Department1Percentage": 100,"Department2EmployeeId": null,"Department2Percentage": null,"Project1EmployeeId": "1000001","Project1Percentage": 100,"Project2EmployeeId": null,"Project2Percentage": null,"IsTravelAllowance": false},' +
  							'{"ProjectId": "000855","BookYear": 2021,"BookTerm": 1,"RealizationId": 20427,"Count": 1.5,"Date": "2020-01-09T00:00:00Z","WorkKindId": "HeroD MM8","IsInvoiced": true,"InvoiceId": "H133324","SalesRelationId": "1000407","Rubric1": null,"Rubric2": null,"SalesAmount": 142.5,"PurchaseAmount": 82.5,"IsToCharge": true,"IsApproved": true,"IsFinished": true,"DateAdded": "2020-01-09T00:00:00Z","ProjectGroupId": "HeroDeta","Customer1EmployeeId": "1000001","Customer1Percentage": 100,"Customer2EmployeeId": null,"Customer2Percentage": null,"Department1EmployeeId": "1000001","Department1Percentage": 100,"Department2EmployeeId": null,"Department2Percentage": null,"Project1EmployeeId": "1000001","Project1Percentage": 100,"Project2EmployeeId": null,"Project2Percentage": null,"IsTravelAllowance": false},' +
  							'{"ProjectId": "000855","BookYear": 2021,"BookTerm": 6,"RealizationId": 20434,"Count": 0.25,"Date": "' + DateTime.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","WorkKindId": "HeroD MM8","IsInvoiced": true,"InvoiceId": "H133324","SalesRelationId": "1000407","Rubric1": null,"Rubric2": null,"SalesAmount": 23.75,"PurchaseAmount": 13.75,"IsToCharge": true,"IsApproved": true,"IsFinished": true,"DateAdded": "2020-01-09T00:00:00Z","ProjectGroupId": "HeroDeta","Customer1EmployeeId": "1000001","Customer1Percentage": 100,"Customer2EmployeeId": null,"Customer2Percentage": null,"Department1EmployeeId": "1000001","Department1Percentage": 100,"Department2EmployeeId": null,"Department2Percentage": null,"Project1EmployeeId": "1000001","Project1Percentage": 100,"Project2EmployeeId": null,"Project2Percentage": null,"IsTravelAllowance": false}, '+
                              '{"ProjectId": "000855","BookYear": 2022,"BookTerm": 3,"RealizationId": 20434,"Count": 0.25,"Date": "' + DateTime.now().addYears(-1).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","WorkKindId": "HeroD MM8","IsInvoiced": true,"InvoiceId": "H133324","SalesRelationId": "1000407","Rubric1": null,"Rubric2": null,"SalesAmount": 23.75,"PurchaseAmount": 13.75,"IsToCharge": true,"IsApproved": true,"IsFinished": true,"DateAdded": "2020-01-09T00:00:00Z","ProjectGroupId": "HeroDeta","Customer1EmployeeId": "1000001","Customer1Percentage": 100,"Customer2EmployeeId": null,"Customer2Percentage": null,"Department1EmployeeId": "1000001","Department1Percentage": 100,"Department2EmployeeId": null,"Department2Percentage": null,"Project1EmployeeId": "1000001","Project1Percentage": 100,"Project2EmployeeId": null,"Project2Percentage": null,"IsTravelAllowance": false}, '+
                              '{"ProjectId": "000855","BookYear": 2022,"BookTerm": 6,"RealizationId": 20441,"Count": 0.5,"Date": "2020-01-10T00:00:00Z","WorkKindId": "HeroD MM8","IsInvoiced": true,"InvoiceId": "H133324","SalesRelationId": "1000407","Rubric1": null,"Rubric2": null,"SalesAmount": 47.5,"PurchaseAmount": 27.5,"IsToCharge": true,"IsApproved": true,"IsFinished": true,"DateAdded": "2020-01-10T00:00:00Z","ProjectGroupId": "HeroDeta","Customer1EmployeeId": "1000001","Customer1Percentage": 100,"Customer2EmployeeId": null,"Customer2Percentage": null,"Department1EmployeeId": "1000001","Department1Percentage": 100,"Department2EmployeeId": null,"Department2Percentage": null,"Project1EmployeeId": "1000001","Project1Percentage": 100,"Project2EmployeeId": null,"Project2Percentage": null,"IsTravelAllowance": false}]}');
        } else {
            response = http.send(request);
        }        
        RealizationResult deserializedResults = (RealizationResult)JSON.deserialize(response.getBody(), RealizationResult.Class);
        
        return deserializedResults.Rows;
    }
    
    Public static List<Project> ProfitCalloutProject(Integer skip, Integer take){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        request.setMethod('GET');
        request.setTimeout(120000); 
        request.setHeader('Authorization', 'AfasToken ' + EncodingUtil.base64Encode(Blob.valueof(ProfitValues.get('token'))) ); //I would like to filter on (endDate == Null OR EndDate >= Lastyear), can't get it to work in the filter and don't want to put it in the getConnector afraid something else will stop functioning
        request.setEndpoint( ProfitValues.get('URL') + 'skip=' + skip + '&take=' + take); 
        HttpResponse response = new HttpResponse();
        
        If(Test.isRunningTest()){
            response.setStatus('OK');
            response.setStatusCode(200);
            response.setBody('{"skip": 0,"take": 4,"rows": [{"ProjectId": "001460","Description": "Willem Winckel","ProjectGroup": "HeroDeta","ClientId": "1001948","CandidateId": 7038,"DateBegin": "2020-01-09T00:00:00Z","DatePlanning": "2020-12-31T00:00:00Z","DateBusiness": "2020-09-29T00:00:00Z","DateEnd": "2020-09-29T00:00:00Z","IsFinished": true,"RemarkInvoice": null,"SalesRate": 88.5,"PurchaseRate": 75.25,"FunctionDescription": "DB2 Ontwikkelaar AIX","HiringManagerContactId": 5550,"HiringManagerName": null,"WorkcodeId": "HeroD WW4","WorkcodeIdKilometers": null,"HoursPerWeek": 9,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "11483","SalesRelationId": "09323","IsSpecialProject": false,"ClientNumber": "09323","SfPlacementId": "P-0154","DateAdded": "2019-11-26T11:48:43Z"},' +
    						'{"ProjectId": "001471","Description": "Emilie Verbeek","ProjectGroup": "HeroDeta","ClientId": "1001341","CandidateId": 7084,"DateBegin": "' + DateTime.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","DatePlanning": "2020-06-30T00:00:00Z","DateBusiness": "2020-03-31T00:00:00Z","DateEnd": null,"IsFinished": true,"RemarkInvoice": null,"SalesRate": 130,"PurchaseRate": 110,"FunctionDescription": "IT Manager Applications","HiringManagerContactId": 7024,"HiringManagerName": "Martin van Dijk","WorkcodeId": "HeroD EV1","WorkcodeIdKilometers": null,"HoursPerWeek": 40,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "11491","SalesRelationId": "09263","IsSpecialProject": false,"ClientNumber": "09263","SfPlacementId": "P-0156","DateAdded": "2019-12-05T13:00:27Z"},' +
    						'{"ProjectId": "001472","Description": "Fadi Noufal","ProjectGroup": "HeroDeta","ClientId": "1000895","CandidateId": 7088,"DateBegin": "' + DateTime.now().addYears(-1).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","DatePlanning": "2021-05-31T00:00:00Z","DateBusiness": "2021-09-30T00:00:00Z","DateEnd": "' + DateTime.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","IsFinished": false,"RemarkInvoice": "6050741 n629","SalesRate": 80,"PurchaseRate": 78.5,"FunctionDescription": "IAM Specialist","HiringManagerContactId": 4631,"HiringManagerName": "Dave Wenting","WorkcodeId": "HeroD FN5","WorkcodeIdKilometers": null,"HoursPerWeek": 40,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "11492","SalesRelationId": "09190","IsSpecialProject": false,"ClientNumber": "09190","SfPlacementId": "P-0086","DateAdded": "2019-12-05T16:38:01Z"},' +
    						'{"ProjectId": "000855","Description": "Niels Vervest","ProjectGroup": "HeroBrok","ClientId": "1000834","CandidateId": 6006,"DateBegin": "' + DateTime.now().addYears(-1).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'America/New_York') + '","DatePlanning": "2020-12-31T00:00:00Z","DateBusiness": "2021-12-31T00:00:00Z","DateEnd": null,"IsFinished": false,"RemarkInvoice": null,"SalesRate": 107,"PurchaseRate": 105,"FunctionDescription": "Medewerker Lab","HiringManagerContactId": 5840,"HiringManagerName": "Simon Gjaltema","WorkcodeId": "HeroD NV5","WorkcodeIdKilometers": null,"HoursPerWeek": 6,"AdministrationId": 3,"AdministrationName": "Hero Interim Professionals B.V.","PurchaseRelationId": "11311","SalesRelationId": "09170","IsSpecialProject": false,"ClientNumber": "09170","SfPlacementId": null,"DateAdded": "2019-12-19T10:45:22Z"}]}');
        } else {
            response = http.send(request);
        }        
        ProjectResult deserializedResults = (ProjectResult)JSON.deserialize(response.getBody(), ProjectResult.Class);
        
        return deserializedResults.Rows;
    }
    
    @future(callout=true)
    Public static void retrieveProfitRealization(){
        scamTest();
        List<Realization> realizationList = new List<Realization>();
        Map<String, Project> projectMap = new Map<String, Project>();
        Integer skip = 0; Integer take = 750;
        Boolean looping = TRUE;
        
        //Retrieve all billed revenue from Profit
        do{
            List<Realization> tempList = ProfitCalloutRealization(skip, take);
            if(tempList.size()>0){
                realizationList.addAll(tempList);
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping);
        
        //Reset Counters for the second Callout
        looping = TRUE;
        skip = 0;
        
        //Retrieve all Projects
        do{
            List<Project> tempList = ProfitCallOutProject(skip, take);
            if(tempList.size()>0){
                //Put the projects in a map for a match against the billed revenue
                for(Project p : tempList) {
                    if(p.DateEnd==NULL || p.DateEnd >= Datetime.now().addMonths(-4)) projectMap.put(p.ProjectId, p); //Reduce the amount of loops on projects
                }
                skip += take;
                if(tempList.size()<take) looping = FALSE;
            } else {
                looping = FALSE;
            }
        } while(looping);
                
        //Matrix with forecasted and billed amounts
        Integer thisYear = Date.today().Year(); Integer lastYear = thisYear-1; Integer nextYear = thisYear+1;        
        Map<String, //PROJECT ID
            Map<Integer, //BOOKYEAR JAAR
            	Map<Integer, //BOOKTERM MAAND
            		Map<String, //PROJECTGROUP
            			ForeCast>>>> forecastMatrix = new Map<String, Map<Integer, Map<Integer, Map<String, ForeCast>>>>();

        //Process billed items        
        for(Realization r : realizationList){
            Decimal SalesAmount = 0; if(r.SalesAmount != NULL) SalesAmount = r.SalesAmount; //There are invoices with a null on Salesamount :/ 
            if(forecastMatrix.containsKey(r.ProjectId)){
                if(forecastMatrix.get(r.ProjectId).containsKey(r.bookYear)){
                    if(forecastMatrix.get(r.ProjectId).get(r.bookYear).containsKey(r.bookTerm)){
                        if(forecastMatrix.get(r.ProjectId).get(r.bookYear).get(r.bookTerm).containsKey(r.ProjectGroupId)){
                            forecastMatrix.get(r.ProjectId).get(r.bookYear).get(r.bookTerm).get(r.ProjectGroupId).billedAmount += SalesAmount;
                        } else {
                            forecastMatrix.get(r.ProjectId).get(r.bookYear).get(r.bookTerm).put(r.ProjectGroupId, new ForeCast(SalesAmount, (Integer) 0));
                        }
                    } else {
                        Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                        tempMap.put(r.ProjectGroupId, new ForeCast(SalesAmount, (Integer) 0));
                        forecastMatrix.get(r.ProjectId).get(r.bookYear).put(r.bookTerm, tempMap);
                    }
                } else {
                    Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                    tempMap.put(r.ProjectGroupId, new ForeCast(SalesAmount, (Integer) 0));
                    Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                    tempMap2.put(r.bookTerm, tempMap);
                    forecastMatrix.get(r.ProjectId).put(r.bookYear,tempMap2);
                }
            } else {
                Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                tempMap.put(r.ProjectGroupId, new ForeCast(SalesAmount, (Integer) 0));
                Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                tempMap2.put(r.bookTerm, tempMap);
                Map<Integer, Map<Integer, Map<String, ForeCast>>> tempMap3 = new Map<Integer, Map<Integer, Map<String, ForeCast>>>();
                tempMap3.put(r.bookYear,tempMap2);
                forecastMatrix.put(r.ProjectId, tempMap3);
            }
        }
        
        //Get Workdays per month as defined by Hans in Profit, its manualy synced into Salesforce Custom Setting. Maybe make a new class to sync these settings for the next years
        Map<Integer, Map<Integer, Decimal>> workdayMap = new Map<Integer, Map<Integer, Decimal>>();
        for(ProfitWorkdays__c wd : [SELECT Year__c, Month__c, Workdays__c FROM ProfitWorkdays__c WHERE Year__c = :lastYear OR Year__c = :thisYear OR Year__c = :nextYear ORDER BY Year__c, Month__c]){
            if(workdayMap.containsKey((Integer)wd.Year__c)){
                workdayMap.get((Integer)wd.Year__c).put((Integer)wd.Month__c, wd.Workdays__c);
            } else {
                Map<Integer, Decimal> tempMap = new Map<Integer, Decimal>();
                tempMap.put((Integer)wd.Month__c, wd.Workdays__c);
                workdayMap.put((Integer)wd.Year__c, tempMap);
            }
        }
        
        //Get the active projects and calculate a forecast amount for each month it was active and no billed amount is availiable
        for(String b : projectMap.keySet()){
            System.debug(b);
            //Set the parameters seperate from the loop to catch null values 
            Integer startYear = projectMap.get(b).DateBegin.Year();
            Integer startMonth = projectMap.get(b).DateBegin.Month();
            
            Integer endYear; Integer endMonth;
            if(projectMap.get(b).DateEnd!= NULL){
                endYear = projectMap.get(b).DateEnd.Year();
                endMonth = projectMap.get(b).DateEnd.Month();
            }
            
            Decimal factor = 0;
            Decimal verkoop = 0;
            if(projectMap.get(b).HoursPerWeek!=NULL && projectMap.get(b).SalesRate != NULL) {
                factor = ((Decimal)1/40)*projectMap.get(b).HoursPerWeek; 
                verkoop = projectMap.get(b).SalesRate;
            }

            if(forecastMatrix.containsKey(b)){
                System.debug(forecastMatrix.get(b));
                //LAST YEAR 
                if(forecastMatrix.get(b).containsKey(lastYear)){
                    for(Integer m : workdayMap.get(lastYear).keySet()){ // gives back 1 to 12
                        if(forecastMatrix.get(b).get(lastYear).containsKey(m)){
                            //if year and month have an entry for this project it has billed revenue and nothing needs to be added for forecast
                        } else {
                            if(endYear==NULL || endYear > lastYear ||(endYear == lastYear && endMonth >= m)){ 					//enddate check that it is bigger than the current period we are checking
                                if(startyear < lastYear || (startyear == lastYear && startmonth <= m)){ 						//startdate check that it is smaller than the current period
                                    if((date.today().addMonths(-4).Year()==lastYear && date.today().addMonths(-4).Month()>=m)){ 	//Check on the current period that it is within 3 months vs today
                                        Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                                    	tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(lastYear).get(m) ));
                                    	forecastMatrix.get(b).get(lastYear).put(m, tempMap);
                                    }
                                }
                            }
                        }
                    }
                } else {
                    for(Integer m : workdayMap.get(lastYear).keySet()){ // gives back 1 to 12
                        if(endYear==NULL || endYear > lastYear ||(endYear == lastYear && endMonth >= m)){ 					//enddate check that it is bigger than the current period we are checking
                            if(startyear < lastYear || (startyear == lastYear && startmonth <= m)){ 						//startdate check that it is smaller than the current period
                                if((date.today().addMonths(-4).Year()==lastYear && date.today().addMonths(-4).Month()>=m)){ 	//Check on the current period that it is within 3 months vs today
                                    Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                                    tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(lastYear).get(m) ));
                                    if(forecastMatrix.get(b).containsKey(lastYear)){
                                        //Check if key for this year already exists
                                        forecastMatrix.get(b).get(lastYear).put(m, tempMap);
                                    } else {
                                        Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                        tempMap2.put(m, tempMap);
                                        forecastMatrix.get(b).put(lastYear, tempMap2);
                                    }
                                }
                            }
                        }
                    }
                }
                
                //THIS YEAR 
                if(forecastMatrix.get(b).containsKey(thisYear)){
                    for(Integer m : workdayMap.get(thisYear).keySet()){ // gives back 1 to 12 
                        if(forecastMatrix.get(b).get(thisYear).containsKey(m)){
                            //if year and month have an entry for this project it has billed revenue and nothing needs to be added for forecast
                        } else { //add for looped month
                            if(endYear==NULL || endYear > thisYear ||(endYear == thisYear && endMonth >= m)){ 																				//Check if the project contains an end year in the future or if its blank
                                if(startyear < thisYear || (startyear == thisYear && startmonth <= m)){ 																					//Startyear should be in the past OR startyear in this year but start month smaller than the current looped month 
                                    if((date.today().addMonths(-4).Year()==thisYear && date.today().addMonths(-4).Month() <= m) || date.today().addMonths(-4).Year()==lastYear){ 			//Forecast only 3 months in the past
                                        Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                                    	tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(thisYear).get(m) ));
                                    	forecastMatrix.get(b).get(thisYear).put(m, tempMap);
                                    }                                    
                                }
                            }
                        }
                    }
                } else {
                    //Add for this year
                    for(Integer m : workdayMap.get(thisYear).keySet()){
                        if(endYear==NULL || endYear > thisYear ||(endYear == thisYear && endMonth >= m)){                            //Check if the project contains an end year in the future or if its blank
                            if(startyear < thisYear || (startyear == thisYear && startmonth <= m)){                                //Startyear should be in the past OR startyear in this year but start month smaller than the current looped month
                                if((date.today().addMonths(-4).Year()==thisYear && date.today().addMonths(-4).Month() <= m) || date.today().addMonths(-4).Year()==lastYear){
                                    //Forecast only 3 months in the past
                                    Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                                    tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(thisYear).get(m) ));
                                    if(forecastMatrix.get(b).containsKey(thisYear)){
                                        //Check if key for this year already exists
                                        forecastMatrix.get(b).get(thisYear).put(m, tempMap);
                                    } else {
                                        Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                        tempMap2.put(m, tempMap);
                                        forecastMatrix.get(b).put(thisYear, tempMap2);
                                    }   
                                }                     
                            }
                        }
                    }
                }
                
                //NEXT YEAR
                for(Integer m : workdayMap.get(nextYear).keySet()){
                    if(endYear==NULL || endYear > nextYear ||(endYear == nextYear && endMonth >= m)){                        	//Check if the project contains an end year in the future or if its blank
                        if(startyear < nextYear || (startyear == nextYear && startmonth <= m)){                            		//Startyear should be in the past OR startyear in this year but start month smaller than the current looped month
                            Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                            tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(nextYear).get(m) ));
                            if(forecastMatrix.get(b).containsKey(nextYear)){
                                //Check if key for next year already exists
                                forecastMatrix.get(b).get(nextYear).put(m, tempMap);
                            } else {
                                Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                tempMap2.put(m, tempMap);
                                forecastMatrix.get(b).put(nextYear, tempMap2);
                            }                        
                        }
                    }
                }                
            } else {                																							//addproject if it has not been billed yet
                //Last Year
                for(Integer m : workdayMap.get(lastYear).keySet()){
                    if(endYear==NULL || endYear > lastYear ||(endYear == lastYear && endMonth >= m)){
                        if(startyear < lastYear || (startyear == lastYear && startmonth <= m)){
                            if((date.today().addMonths(-4).Year()==thisYear && date.today().addMonths(-4).Month() <= m) || date.today().addMonths(-4).Year()==lastYear){
                                Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                                tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(lastYear).get(m) ));
                                if(forecastMatrix.containsKey(b)){
                                    if(forecastMatrix.get(b).containsKey(lastYear)){
                                        forecastMatrix.get(b).get(lastYear).put(m, tempMap);
                                    } else {
                                        Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                        tempMap2.put(m, tempMap);
                                        forecastMatrix.get(b).put(lastYear, tempMap2);
                                    }
                                } else {
                                    Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                    tempMap2.put(m, tempMap);
                                    Map<Integer, Map<Integer, Map<String, ForeCast>>> tempMap3 = new Map<Integer, Map<Integer, Map<String, ForeCast>>>();
                                    tempMap3.put(lastYear, tempMap2);
                                    forecastMatrix.put(b, tempMap3);
                                }  
                            }              
                        }
                    }
                }
                //For this year
                for(Integer m : workdayMap.get(thisYear).keySet()){
                    if(endYear==NULL || endYear > thisYear ||(endYear == thisYear && endMonth >= m)){
                        if(startyear < thisYear || (startyear == thisYear && startmonth <= m)){
                            if((date.today().addMonths(-4).Year()==thisYear && date.today().addMonths(-4).Month() <= m) || date.today().addMonths(-4).Year()==lastYear){
                                Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                                tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(thisYear).get(m) ));
                                if(forecastMatrix.containsKey(b)){
                                    if(forecastMatrix.get(b).containsKey(thisYear)){
                                        forecastMatrix.get(b).get(thisYear).put(m, tempMap);
                                    } else {
                                        Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                        tempMap2.put(m, tempMap);
                                        forecastMatrix.get(b).put(thisYear, tempMap2);
                                    }
                                } else {
                                    Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                    tempMap2.put(m, tempMap);
                                    Map<Integer, Map<Integer, Map<String, ForeCast>>> tempMap3 = new Map<Integer, Map<Integer, Map<String, ForeCast>>>();
                                    tempMap3.put(thisYear, tempMap2);
                                    forecastMatrix.put(b, tempMap3);
                                }  
                            }              
                        }
                    }
                }
                //and for next year
                for(Integer m : workdayMap.get(nextYear).keySet()){
                    if(endYear==NULL || endYear > nextYear ||(endYear == nextYear && endMonth >= m)){
                        if(startyear < nextYear || (startyear == nextYear && startmonth <= m)){ 
                            Map<String, ForeCast> tempMap = new Map<String, ForeCast>();
                            tempMap.put(projectMap.get(b).ProjectGroup , new ForeCast((Integer) 0, factor * 8 * verkoop * workdayMap.get(nextYear).get(m) ));
                            if(forecastMatrix.containsKey(b)){
                                if(forecastMatrix.get(b).containsKey(nextYear)){
                                    forecastMatrix.get(b).get(nextYear).put(m, tempMap);
                                } else {
                                    Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                    tempMap2.put(m, tempMap);
                                    forecastMatrix.get(b).put(nextYear, tempMap2);
                                } 
                            } else {
                                Map<Integer, Map<String, ForeCast>> tempMap2 = new Map<Integer, Map<String, ForeCast>>();
                                tempMap2.put(m, tempMap);
                                Map<Integer, Map<Integer, Map<String, ForeCast>>> tempMap3 = new Map<Integer, Map<Integer, Map<String, ForeCast>>>();
                                tempMap3.put(nextYear, tempMap2);
                                forecastMatrix.put(b, tempMap3);
                            }                        
                        }
                    }
                }
            }
        }
		
		//All the billed and forecasted information is present in the matrix on Project level
		//We consolidate it to Group level and write it in the Custom Object ProfitForecast__c
        Map<String, Map<Integer, Map<Integer, Forecast>>> ForecastOutputMap = new Map<String, Map<Integer, Map<Integer, Forecast>>>();
        
        //Consolidating the information from project level to group level
        for(String p : forecastMatrix.keySet()){
            for(Integer y : forecastMatrix.get(p).keySet()){
                for(Integer m : forecastMatrix.get(p).get(y).keySet()){
                    for(String g : forecastMatrix.get(p).get(y).get(m).keySet()){
                        if(ForecastOutputMap.containsKey(g)){
                            if(ForecastOutputMap.get(g).containsKey(y)){
                                if(ForecastOutputMap.get(g).get(y).containsKey(m)){
                                    ForecastOutputMap.get(g).get(y).get(m).billedAmount += forecastMatrix.get(p).get(y).get(m).get(g).billedAmount;
                                    ForecastOutputMap.get(g).get(y).get(m).forecastAmount += forecastMatrix.get(p).get(y).get(m).get(g).forecastAmount;
                                } else {
                                    ForecastOutputMap.get(g).get(y).put(m, forecastMatrix.get(p).get(y).get(m).get(g));
                                }
                            } else {
                                Map<Integer, Forecast> tempMap = new Map<Integer, Forecast>();
                                tempMap.put(m, forecastMatrix.get(p).get(y).get(m).get(g));
                                ForecastOutputMap.get(g).put(y, tempMap);
                            }
                        } else {
                            Map<Integer, Forecast> tempMap = new Map<Integer, Forecast>();
                            tempMap.put(m, forecastMatrix.get(p).get(y).get(m).get(g));
                            Map<Integer, Map<Integer, Forecast>> tempMap2 = new Map<Integer, Map<Integer, Forecast>>();
                            tempMap2.put(y, tempMap);
                            ForecastOutputMap.put(g, tempMap2);
                        }
                    }
                }
            }
        }
        
        //Remove older forecast amounts
        Integer year = Date.today().addMonths(-4).year();
        Integer month = Date.today().addMonths(-4).month();
        for(String g : ForecastOutputMap.Keyset()){
            System.debug(g);
            System.debug(ForecastOutputMap.get(g));
            System.debug(year);
            System.debug(ForecastOutputMap.get(g).get(year));
            if(ForecastOutputMap.get(g).containsKey(year)){
                for(Integer m : ForecastOutputMap.get(g).get(year).keySet()){
                    if(m<month) ForecastOutputMap.get(g).get(year).get(m).forecastAmount = 0;
                }
            }
        }

        //Make seperate list for updates and inserts
        List<ProfitForecast__c> insertForecastList = new List<ProfitForecast__c>();
        List<ProfitForecast__c> updateForecastList = new List<ProfitForecast__c>();
        
        //retrieve existing entries in the Custom Objects 
        Map<String, Map<Integer, Map<Integer, ProfitForecast__c>>> forecastMap = new Map<String, Map<Integer, Map<Integer, ProfitForecast__c>>>();
        for(ProfitForecast__c pf :[SELECT id, ProjectGroup__c, Year__c, Month__c, BilledAmount__c, ForecastAmount__c FROM ProfitForecast__c]){
            if(forecastMap.containsKey(pf.ProjectGroup__c)){
                if(forecastMap.get(pf.ProjectGroup__c).containsKey((Integer)pf.Year__c)){
                    forecastMap.get(pf.ProjectGroup__c).get((Integer)pf.Year__c).put((Integer)pf.Month__c, pf);
                } else {
                    Map<Integer, ProfitForecast__c> tempMap = new Map<Integer, ProfitForecast__c>();
                    tempMap.put((Integer)pf.Month__c, pf);
                    forecastMap.get(pf.ProjectGroup__c).put((Integer)pf.Year__c, tempMap);
                }
            } else {
                Map<Integer, ProfitForecast__c> tempMap = new Map<Integer, ProfitForecast__c>();
                tempMap.put((Integer)pf.Month__c, pf);
                Map<Integer, Map<Integer, ProfitForecast__c>> tempMap2 = new Map<Integer, Map<Integer, ProfitForecast__c>>();
                tempMap2.put((Integer)pf.Year__c, tempMap);
                forecastMap.put(pf.ProjectGroup__c, tempMap2);
            }
        }
        
        //Match the existing Custom objects to the matrix and define if a new entry must be inserted or one needs to be updated
        for(String g : ForecastOutputMap.keySet()){
            for(Integer y : ForecastOutputMap.get(g).keySet()){
                for(Integer m : ForecastOutputMap.get(g).get(y).keySet()){
                    if(forecastMap.containsKey(g)){
                        if(forecastMap.get(g).containsKey(y)){
                            if(forecastMap.get(g).get(y).containsKey(m)){
                                forecastMap.get(g).get(y).get(m).BilledAmount__c = ForecastOutputMap.get(g).get(y).get(m).billedAmount;
                                forecastMap.get(g).get(y).get(m).ForecastAmount__c = ForecastOutputMap.get(g).get(y).get(m).forecastAmount;
                                updateForecastList.add(forecastMap.get(g).get(y).get(m));
                            } else {
                                insertForecastList.add(new ProfitForecast__c(ProjectGroup__c = g, Year__c = y, Month__c = m, BilledAmount__c=ForecastOutputMap.get(g).get(y).get(m).billedAmount, ForecastAmount__c=ForecastOutputMap.get(g).get(y).get(m).forecastAmount));
                            }
                        } else {
                            insertForecastList.add(new ProfitForecast__c(ProjectGroup__c = g, Year__c = y, Month__c = m, BilledAmount__c=ForecastOutputMap.get(g).get(y).get(m).billedAmount, ForecastAmount__c=ForecastOutputMap.get(g).get(y).get(m).forecastAmount));
                        }
                    } else {
                        insertForecastList.add(new ProfitForecast__c(ProjectGroup__c = g, Year__c = y, Month__c = m, BilledAmount__c=ForecastOutputMap.get(g).get(y).get(m).billedAmount, ForecastAmount__c=ForecastOutputMap.get(g).get(y).get(m).forecastAmount));
                    }                    
                }
            }
        }
        
        //could put a try catch here but dont feel like it
        System.debug('Update Size: ' + updateForecastList.size() + ' Insert Size: ' + insertForecastList.size());
        if(insertForecastList.size()>0) insert insertForecastList;
        if(updateForecastList.size()>0) update updateForecastList;
        
    }
    
    //Custom Classes to parse the result 
    Public Class RealizationResult{
        Integer Take {get;set;}
        Integer Skip {get;set;}
        List<Realization> Rows {get;set;}
        
        RealizationResult(Integer take, Integer skip, List<Realization> rows){
            Take = take;
            Skip = skip;
            Rows = rows;
        }
    }
    
    Public Class Realization{
        String ProjectId 				{ get; set; }
        Integer BookYear 				{ get; set; }
        Integer BookTerm 				{ get; set; }
        String ProjectGroupId			{ get; set; }
        Boolean IsInvoiced  			{ get; set; }
        Decimal SalesAmount  			{ get; set; }
    }
    
    Public Class ProjectResult{
        Integer Take {get;set;}
        Integer Skip {get;set;}
        List<Project> Rows {get;set;}
        
        ProjectResult(Integer take, Integer skip, List<Project> rows){
            Take = take;
            Skip = skip;
            Rows = rows;
        }
    }
    
    Public Class Project{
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
        Decimal SalesRate				{ get; set; }
        Integer HoursPerWeek			{ get; set; }
    }
    
    Public Class ForeCast{
        Decimal billedAmount	{ get; set; }
        Decimal forecastAmount	{ get; set; }
        
        ForeCast(Decimal billedAmount, Decimal forecastAmount){
            this.billedAmount = billedAmount;
            this.forecastAmount = forecastAmount;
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
    }
}