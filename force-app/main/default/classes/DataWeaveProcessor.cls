public with sharing class DataWeaveProcessor {
    
    public class Request {
        @InvocableVariable(required=true)
        public String jsonPayload;
        
        @InvocableVariable(required=true)
        public String dataWeaveResourceName;

        @InvocableVariable(required=true)
        public String sObjectName;
    }
    
    public class Response {
        @InvocableVariable
        public cxsrec__cxsPosition__c resultJob;
        
        @InvocableVariable
        public Job_wens_eis__c resultWensEis; // DEV NOTE: Add new objects this way
    }
    
    @InvocableMethod(label='Process JSON with DataWeave' description='Process JSON payload using specified DataWeave resource')
    public static List<Response> processJson(List<Request> requests) {
        List<Response> responses = new List<Response>();
        
        for (Request req : requests) {
            try {
                if (req.sObjectName == 'cxsrec__cxsPosition__c') {
                    cxsrec__cxsPosition__c resultRecord = (cxsrec__cxsPosition__c)processWithDataWeave(req.jsonPayload, req.dataWeaveResourceName, req.sObjectName);
                    Response res = new Response();
                    res.resultJob = resultRecord;
                    responses.add(res);
                } else if (req.sObjectName == 'Job_wens_eis__c') { // This is how you add a new object
                    Job_wens_eis__c resultRecord = (Job_wens_eis__c)processWithDataWeave(req.jsonPayload, req.dataWeaveResourceName, req.sObjectName);
                    Response res = new Response();
                    res.resultWensEis = resultRecord;
                    responses.add(res);
                }
            } catch (Exception e) {
                System.debug('Exception: ' + e);
            }
        }
        
        return responses;
    }
    
    public static sObject processWithDataWeave(String jsonPayload, String dataWeaveResourceName, String sObjectName) {
        DataWeave.Script script = selectDataWeaveScript(dataWeaveResourceName);
        List<sObject> sObjectResult;
        
        try {
            DataWeave.Result result = script.execute(new Map<String, Object>{'payload' => jsonPayload});
            String resultJson = result.getValueAsString();
            
            if (sObjectName == 'cxsrec__cxsPosition__c') {
                sObjectResult = (List<sObject>) JSON.deserialize(resultJson, List<cxsrec__cxsPosition__c>.class);
                fillLookups((cxsrec__cxsPosition__c)sObjectResult[0]);
            } else if (sObjectName == 'Job_wens_eis__c') { // This is how you add a new object
                sObjectResult = (List<sObject>) JSON.deserialize(resultJson, List<Job_wens_eis__c>.class);
            } else {
                throw new IllegalArgumentException('Unsupported sObject type: ' + sObjectName);
            }
        } catch (Exception e) {
            throw new IllegalArgumentException('Error processing JSON payload with DataWeave resource: ' + e.getMessage());
        }
        
        return sObjectResult[0];
    }
    
    private static void fillLookups(cxsrec__cxsPosition__c position) {
        String accountName = position.Account_Name__c;
        String contactName = position.Contact_Name__c;

        // Fill Account lookup
        List<Account> accounts = [SELECT Id FROM Account WHERE Name = :accountName LIMIT 1];
        if (!accounts.isEmpty()) {
            position.cxsrec__Account__c = accounts[0].Id;
        }

        // Fill Contact lookup
        List<Contact> contacts = [SELECT Id FROM Contact WHERE Name = :contactName LIMIT 1];
        if (!contacts.isEmpty()) {
            position.behandelend_inkoper__c = contacts[0].Id;
        }
    }

    private static DataWeave.Script selectDataWeaveScript(String dataWeaveResourceName) {
        try {
            String className = 'DataWeaveScriptResource.' + dataWeaveResourceName;
            Type scriptType = Type.forName(className);
            if (scriptType != null) {
                return (DataWeave.Script) scriptType.newInstance();
            } else {
                throw new IllegalArgumentException('No DataWeave script found for resource: ' + dataWeaveResourceName);
            }
        } catch (Exception e) {
            throw new IllegalArgumentException('Error instantiating script class for resource: ' + dataWeaveResourceName + ': ' + e.getMessage());
        }
    }
}