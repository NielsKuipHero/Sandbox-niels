public with sharing class DossierItemApprovalComponentController {
    public class ApprovalResult {
        @AuraEnabled
        public Boolean success;
        @AuraEnabled
        public String errorMessage;

        ApprovalResult(Boolean success, String errorMessage) {
            this.success = success;
            this.errorMessage = errorMessage;
        }
    }

    @AuraEnabled
    public static ApprovalResult approveDossierItem(Id dossierItemId, String comment) {
        try {
            DossierItemApprovalService approvalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
            approvalService.approveDossierItem(dossierItemId, comment);
        } catch (Exception e) {
            return new ApprovalResult(false, e.getMessage());
        }
        return new ApprovalResult(true, null);
    }

    @AuraEnabled
    public static ApprovalResult rejectDossierItem(Id dossierItemId, String comment) {
        try {
            DossierItemApprovalService approvalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
            approvalService.rejectDossierItem(dossierItemId, comment);
        } catch (Exception e) {
            return new ApprovalResult(false, e.getMessage());
        }
        return new ApprovalResult(true, null);
    }
}