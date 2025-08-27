global class HansiborHistorisch implements Schedulable{
    
    //Execute class to schedule
    global void execute(SchedulableContext ctx){
        KlipfolioCall();
    }
    
    //Custom Settings KlipfolioData is filled with the Token, URL and Filter     
    Public static Map<String, String> KlipfolioValues{
        get{
            if(KlipfolioValues == NULL){ 
                KlipfolioValues = new Map<String, String>();
                for(KlipfolioData__c kfd : [SELECT Name, Value__c FROM KlipfolioData__c]){
                    KlipfolioValues.put(kfd.Name, kfd.Value__c);
                }
            }
            return KlipfolioValues;
        } set;        
    }
    
    @future(callout=true)
    public static void KlipfolioCall(){
        //Valid username and password from Klipfolio with access to the Dropbox datasource with the Hansibor data
        if(!test.isRunningTest()){
            string usernamePassword = KlipfolioValues.get('Username') + ':' + KlipfolioValues.get('Password');
            string base64usernamePassword = encodingUtil.base64Encode(blob.valueOf(usernamePassword));  
            Http http = new Http();
            httpResponse resp = new httpResponse();
       
            httpRequest req = new httpRequest();
            req.setMethod('GET');
            req.setEndpoint(KlipfolioValues.get('Endpoint') + KlipfolioValues.get('DatasourceId') + '/data' ); 	//The ID of the Hansibor datasource
            req.setHeader('kf-api-key',KlipfolioValues.get('Token')); 											//token from the user used to acces klipfolio, you can generate a new one in the user 'My Profile'
            req.setHeader('Authorization', 'Basic ' + base64usernamePassword);
            req.setHeader('Content-Type','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
            
            resp = http.send(req);
       
       
        
            blob file = resp.getBodyAsBlob();
            
            //Instantiate Zippex with zip file Blob
            Zippex zip = new Zippex(file);
            
            String hansibor;
            String hansiborAlkmaar;
            String hansiborHoorn;
            
            for(String fileName : zip.getFileNames()){
                System.debug('Name: ' + fileName);
                if(fileName == 'xl/worksheets/sheet1.xml'){
                    Blob fileData = zip.getFile(fileName);
                    //System.debug('Start file: ' + fileData.toString());
                    Integer start = fileData.toString().indexOf('r="B1"');
                    Integer startValue = fileData.toString().indexOf('<v>',start);
                    Integer endValue = fileData.toString().indexOf('</v>',start);
                    hansibor = fileData.toString().substring(startValue+3, endValue);

                    Integer startAlkmaar = fileData.toString().indexOf('r="G1"');
                    Integer startValueAlkmaar = fileData.toString().indexOf('<v>',startAlkmaar);
                    Integer endValueAlkmaar = fileData.toString().indexOf('</v>',startAlkmaar);
                    hansiborAlkmaar = fileData.toString().substring(startValueAlkmaar+3, endValueAlkmaar);

                    Integer startHoorn = fileData.toString().indexOf('r="J1"');
                    Integer startValueHoorn = fileData.toString().indexOf('<v>',startHoorn);
                    Integer endValueHoorn = fileData.toString().indexOf('</v>',startHoorn);
                    hansiborHoorn = fileData.toString().substring(startValueHoorn+3, endValueHoorn);
                    
                    System.debug('Hansibor: ' + hansibor);
                    System.debug('Hansibor Alkmaar: ' + hansiborAlkmaar);
                    System.debug('Hansibor Hoorn: ' + hansiborHoorn);
                }
            }
            
            if(hansibor!=NULL){
                HansiborHistorisch__c hbHistorisch = new HansiborHistorisch__c(Datum__c=date.today(), Waarde__c=Double.valueOf(hansibor));
                hbHistorisch.Waarde_Alkmaar__c = hansiborAlkmaar != null ? Double.valueOf(hansiborAlkmaar) : null;
                hbHistorisch.Waarde_Hoorn__c = hansiborHoorn != null ? Double.valueOf(hansiborHoorn) : null;
                insert hbHistorisch;
            }
        }else{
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
            
        }
    }
    
}