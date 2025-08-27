public with sharing class ApprovalSelectorImpl implements ApprovalSelector {
    public List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetId(Id recordId) {
        return [
            SELECT Id, ProcessInstance.TargetObjectId, 
            ProcessInstance.SubmittedById 
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstance.TargetObjectId = :recordId 
            AND ProcessInstance.Status = 'Pending'];
    }

    public List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetIds(Set<Id> recordIds) {
        return [
            SELECT Id, ProcessInstance.TargetObjectId, 
            ProcessInstance.SubmittedById 
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstance.TargetObjectId IN :recordIds 
            AND ProcessInstance.Status = 'Pending'
        ];
    }

    public List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetIdAndActorInActorIds(Id recordId, Set<Id> validActorIds) {
        return [
            SELECT Id, ProcessInstance.TargetObjectId, 
            ProcessInstance.SubmittedById, ActorId
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstance.TargetObjectId = :recordId 
            AND ActorId IN :validActorIds
            AND ProcessInstance.Status = 'Pending'
        ];
    }

    public List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetIdAndSubmittedBy(Id recordId, Set<Id> validSubmittedByIds) {
        return [
            SELECT Id, ProcessInstance.TargetObjectId, 
            ProcessInstance.SubmittedById 
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstance.TargetObjectId = :recordId 
            AND ProcessInstance.SubmittedById IN :validSubmittedByIds 
            AND ProcessInstance.Status = 'Pending'
        ];
    }
}