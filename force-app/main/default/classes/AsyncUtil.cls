public with sharing class AsyncUtil {
    public static List<Async_Request__c> checkIfExists(Set<String> idsToCheck, String asyncRequestType) {
        return [
            SELECT
                Id, Record_Id__c, Last_Runtime__c, Attempts__c, Status__c, Type__c
            FROM
                Async_Request__c
            WHERE
                Record_Id__c IN :idsToCheck
            AND
                Type__c = :asyncRequestType
            AND
                (NOT Status__c IN ('Executed'))
            // AND
            //  Status__c IN ('Todo', 'Error', 'Locked')
        ];
    }

    

    public static void runAsyncScript(Set<Id> idsToCheck, String asyncRequestType) {
        runAsyncScript(idsToCheck, asyncRequestType, null);
    }

    public static void runAsyncScript(Set<Id> idsToCheck, String asyncRequestType, String extraInfo) {
        Set<String> idsAsStrings = new Set<String>();
        if (idsToCheck != null) {
            for (Id recordId : idsToCheck) {
                idsAsStrings.add(String.valueOf(recordId));
            }
        }
        runAsyncScript(idsAsStrings, asyncRequestType, extraInfo);
    }

    public static void runAsyncScript(Set<String> idsToCheck, String asyncRequestType, String extraInfo) {
        List<Async_Request__c> sameAsyncs = checkIfExists(idsToCheck, asyncRequestType);
        Map<String, Async_Request__c> mapOfRequests = new Map<String, Async_Request__c>();
        
        // If same asyncs are found, convert the found async list to a map
        if(sameAsyncs.size() > 0){
            mapOfRequests = (Map<String, Async_Request__c>) Utility.createMapWithStringFieldAsKey('Record_Id__c', sameAsyncs);
        }
        
        System.debug('mapOfRequests');
        System.debug(mapOfRequests);

        List<Async_Request__c> newAsyncs = new List<Async_Request__c>();

        // Check each id from idsToCheck to see if they are present in the found asyncs. If not, create a new async request
        for(String recordId : idsToCheck){
            if(!mapOfRequests.containsKey(recordId)){
                newAsyncs.add(insertAsyncSingle(recordId, asyncRequestType, extraInfo));
            }
        }

        // System.debug('newAsyncs');
        // System.debug(newAsyncs);
        
        if(newAsyncs.size() > 0){
            insert newAsyncs;
        }
        
        // Start the queablehandler proces
        QueueableHandler.enqueueRecords(null);
    }
    

    public static void runBusinessCentralSync(Set<Id> vendorIds, Set<Id> customerIds) {
        if (!vendorIds.isEmpty()) {
            runAsyncScript(vendorIds, 'BCUpsertVendor');
        }
        
        if (!customerIds.isEmpty()) {
            runAsyncScript(customerIds, 'BCUpsertCustomer');
        }
    }

    public static Async_Request__c insertAsyncSingle(Id recordId, String asyncRequestType){
        return insertAsyncSingle(recordId, asyncRequestType, null);
    }

    public static Async_Request__c insertAsyncSingle(Id recordId, String asyncRequestType, String extraInfo){
        return new Async_Request__c(
            Type__c = asyncRequestType,
            Record_Id__c = recordId,
            Last_Runtime__c = System.now(),
            Attempts__c = 0,
            Status__c = 'Todo',
            Extra_Info__c = extraInfo
        );
    }

    public static Async_Request__c insertAsyncSingle(String recordId, String asyncRequestType, String extraInfo){
        return new Async_Request__c(
            Type__c = asyncRequestType,
            Record_Id__c = recordId,
            Last_Runtime__c = System.now(),
            Attempts__c = 0,
            Status__c = 'Todo',
            Extra_Info__c = extraInfo
        );
    }

    

    public static Async_Request__c updateAsyncSingle(Async_Request__c asyncRequest){
        // If the asyncRequest has reached it's 3rd try, then set the status on locked
        if(asyncRequest.Attempts__c == null){
            asyncRequest.Attempts__c = 0;
        }
        if(asyncRequest.Attempts__c < 3){
            asyncRequest.Attempts__c++;
        }else{
            asyncRequest.Status__c = 'Locked';
        }
        
       return asyncRequest;
    }
}