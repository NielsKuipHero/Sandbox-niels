/**
 * Generic service for handling approval flows
 */
public virtual class ApprovalService {
    
    /**
     * Class to hold the result of an approval submission
     */

    public static final String APPROVE = 'Approve';
    public static final String REJECT = 'Reject';
    public static final String RECALL = 'Removed';

    public class ApprovalResult {
        public Boolean isSuccess;
        public String errorMessage;
        
        public ApprovalResult(Boolean isSuccess, String errorMessage) {
            this.isSuccess = isSuccess;
            this.errorMessage = errorMessage;
        }
    }
    
    class ApprovalServiceException extends Exception {}

    private ApprovalSelector approvalSelector;

    public ApprovalService(ApprovalSelector approvalSelector) {
        this.approvalSelector = approvalSelector;
    }

    @testVisible
    private ApprovalService() {}

    public void submit(Id recordId) {
        submitApprovalRequest(recordId, '');
    }

    public void submit(Id recordId, String comment) {
        submitApprovalRequest(recordId, comment);
    }

    public void recall(Id recordId) {
        recallApprovalRequest(recordId, '');
    }

    public void recall(Id recordId, String comment) {
        recallApprovalRequest(recordId, comment);
    }

    public void approve(Id recordId, String comment) {
        processResponse(recordId, comment, APPROVE);
    }

    public void approve(Id recordId) {
        processResponse(recordId, '', APPROVE);
    }

    public void reject(Id recordId, String comment) {
        processResponse(recordId, comment, REJECT);
    }

    public void reject(Id recordId) {
        processResponse(recordId, '', REJECT);
    }

    @testVisible
    private void recallApprovalRequest(Id recordId, String comment) {
        Set<Id> validActorIds = SchemaUtils.getValidActorIds(UserInfo.getUserId());
        List<ProcessInstanceWorkItem> piwis = this.approvalSelector.getPendingApprovalRequestsWithTargetIdAndSubmittedBy(recordId, validActorIds);

        if (piwis.isEmpty()) {
            throw new ApprovalServiceException('No approval requests found for record with Id that user can recall: ' + recordId);
        }

        List<Approval.ProcessWorkitemRequest> approvalReqs = getRequests(piwis, comment, RECALL);
        List<Approval.ProcessResult> results = Approval.process(approvalReqs);

        processResults(results);
    }

    @testVisible
    private void processResponse(Id recordId, String comment, String action) {
        Set<Id> validActorIds = SchemaUtils.getValidActorIds(UserInfo.getUserId());
        List<ProcessInstanceWorkItem> piwis = this.approvalSelector.getPendingApprovalRequestsWithTargetIdAndActorInActorIds(recordId, validActorIds);

        if (piwis.isEmpty()) {
            throw new ApprovalServiceException('No approval requests found for record with Id that user can approve: ' + recordId);
        }

        List<Approval.ProcessWorkitemRequest> approvalReqs = getRequests(piwis, comment, action);
        List<Approval.ProcessResult> results = Approval.process(approvalReqs);

        processResults(results);
    }

    @testVisible
    private List<Approval.ProcessWorkitemRequest> getRequests(List<ProcessInstanceWorkItem> piwis, String comment, String action) {
        List<Approval.ProcessWorkitemRequest> approvalReqs = new List<Approval.ProcessWorkitemRequest>();

        for (ProcessInstanceWorkItem piwi: piwis) {
            Approval.ProcessWorkitemRequest approvalReq = new Approval.ProcessWorkitemRequest();
            approvalReq.setWorkitemId(piwi.Id);
            approvalReq.setAction(action);
            approvalReq.setComments(comment);
            approvalReqs.add(approvalReq);
        }

        return approvalReqs;
    }

    @testVisible
    private void submitApprovalRequest(Id recordId, String comment) {
        Approval.ProcessSubmitRequest approvalReq = getSubmitRequest(recordId, comment);

        Approval.ProcessResult results = Approval.process(approvalReq);

        processResults(new List<Approval.ProcessResult>{results});
    }

    @testVisible
    private void processResults(List<Approval.ProcessResult> results) {
        for (Approval.ProcessResult result: results) {
            if (!result.isSuccess()) {
                String error = getErrorMessage(result.getErrors(), result.getEntityId());

                throw new ApprovalServiceException(error);
            }
        }
    }

    @testVisible
    private String getErrorMessage(List<Database.Error> errors, Id recordId) {
        String error = 'Could not process approval of ' + SchemaUtils.getObjectNameFromRecordId(recordId) + ' record with Id ' + recordId + ' for approval on behalf of User with Id ' + UserInfo.getUserId();
        
        for (Database.Error err: errors) {
            error += err + '\n';
        }

        return error;
    }

    @testVisible
    private Approval.ProcessSubmitRequest getSubmitRequest(Id recordId, String comment) {
        Approval.ProcessSubmitRequest approvalReq = new Approval.ProcessSubmitRequest();
        approvalReq.setComments(comment);
        approvalReq.setObjectId(recordId);
        approvalReq.setSubmitterId(UserInfo.getUserId());

        return approvalReq;
    }
}