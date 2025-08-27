public without sharing class TimesheetCreatorInvocable {

    public class TimesheetCreatorRequest {
        @InvocableVariable(label='Placement Id' required=true)
        public Id placementId;
    }

    @InvocableMethod(label='Create Timesheets for Placements' description='Creates or updates timesheets for specified Placement records')
    public static void invokeCreateTimesheets(List<TimesheetCreatorRequest> requests) {
        if (requests == null || requests.isEmpty()) {
            return;
        }
        Set<Id> ids = new Set<Id>();
        for (TimesheetCreatorRequest r : requests) ids.add(r.placementId);

        List<Placement__c> placements = [
            SELECT Id, Timesheets_created_till__c, Start_date__c, End_date__c, Approver_timesheets__c, Name, Timesheet_date_notation__c, Timesheet_size__c, Expected_end_date__c, Cost_center__c, Timesheet_approval_type__c, Professional__c,  Customer__c, Customer__r.Name, Secondary_approver_timesheets__c 
            FROM Placement__c
            WHERE Id IN :ids
        ];
        new TimesheetCreator().createTimesheets(
            new Map<Id, Placement__c>(placements)
        );
    }
}