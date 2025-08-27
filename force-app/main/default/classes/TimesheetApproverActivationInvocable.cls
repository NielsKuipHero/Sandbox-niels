public with sharing class TimesheetApproverActivationInvocable {

    /**
     * Wrapper for Flow / Process Builder input
     */
    public class Request {
        @InvocableVariable(
            label='Timesheet Approver Contact IDs'
            description='Collection of Contact record IDs to activate as Timesheet Approvers'
            required=true
        )
        public List<Id> timesheetApproverIds;
    }

    /**
     * Invocable entry point for Flow / Process Builder
     */
    @InvocableMethod(
        label='Activate Timesheet Approvers in Hero Portal'
        description='Enqueue the given Contact IDs as Timesheet Approvers for portal activation'
    )
    public static void activate(List<Request> requests) {
        Set<Id> allApproverIds = new Set<Id>();
        for (Request req : requests) {
            if (req.timesheetApproverIds != null) {
                allApproverIds.addAll(req.timesheetApproverIds);
            }
        }
        if (allApproverIds.isEmpty()) {
            return;
        }

        // Delegate to your singleton-managed service
        PlacementServiceManager.getInstance().getPortalActivationService().activateHiringManagers(allApproverIds);
    }
}