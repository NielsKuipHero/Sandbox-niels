public interface ApprovalSelector {
    List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetId(Id recordId);
    List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetIds(Set<Id> recordIds);
    List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetIdAndActorInActorIds(Id recordId, Set<Id> validActorIds);
    List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetIdAndSubmittedBy(Id recordId, Set<Id> validSubmittedByIds);
}