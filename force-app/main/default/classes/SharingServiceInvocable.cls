public with sharing class SharingServiceInvocable {

        public class Request {
            @InvocableVariable(label='SObject API Name' description='e.g. Timesheet__c' required=true)
            public String sObjectApiName;
    
            @InvocableVariable(label='Record Id' required=true)
            public Id recordId;
    
            @InvocableVariable(label='Target User or Group Id' required=true)
            public Id targetId;
    
            @InvocableVariable(label='Sharing Reason' description='RowCause picklist API name' required=true)
            public String sharingReason;
    
            @InvocableVariable(label='Access Level' description='READ, EDIT, or ALL' required=true)
            public String accessLevel;
        }
    
        @InvocableMethod(label='Share SObject Record')
        public static void shareRecords(List<Request> requests) {
            for (Request r : requests) {
                // Build a single-record map
                Map<Id, Set<Id>> recipientsByRecord = new Map<Id, Set<Id>>{
                    r.recordId => new Set<Id>{ r.targetId }
                };
    
                // Instantiate config and call service
                SharingService.SharingConfig config = new SharingService.SharingConfig(
                    Type.forName(r.sObjectApiName),
                    SharingService.AccessLevel.valueOf(r.accessLevel),
                    r.sharingReason
                );
    
                SharingService.shareRecords(recipientsByRecord, config);
            }
        }
    }