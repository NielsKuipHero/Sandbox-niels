public with sharing class DossierItemApprovalService {
    private DossierItemSelector dossierItemSelector;
    private ApprovalService approvalServiceInstance;
    private DossierEmailService dossierEmailServiceInstance;

    public DossierItemApprovalService(DossierItemSelector dossierItemSelector, ApprovalService approvalService, DossierEmailService dossierEmailService) {
        this.dossierItemSelector = dossierItemSelector;
        this.approvalServiceInstance = approvalService;
        this.dossierEmailServiceInstance = dossierEmailService;
    }

    public void submitDossierItem(Id dossierItemId) {
        approvalServiceInstance.submit(dossierItemId);
    }

    public void submitDossierItem(Id dossierItemId, String comment) {
        approvalServiceInstance.submit(dossierItemId, comment);
    }

    public void recallDossierItem(Id dossierItemId) {
        approvalServiceInstance.recall(dossierItemId);
    }

    public void recallDossierItem(Id dossierItemId, String comment) {
        approvalServiceInstance.recall(dossierItemId, comment);
    }

    public void approveDossierItem(Id dossierItemId, String comment) {
        approvalServiceInstance.approve(dossierItemId, comment);
        Dossier_item__c dossierItem = new Dossier_item__c(Id = dossierItemId);
        DossierItemDomain.approveDossierItem(dossierItem);
        dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
    }

    public void rejectDossierItem(Id dossierItemId, String reason, String reasonOther, String clarification) {
        approvalServiceInstance.reject(dossierItemId, reason);
        Dossier_item__c dossierItem = new Dossier_item__c(Id = dossierItemId);
        DossierItemDomain.rejectDossierItemWithReason(dossierItem, reason, reasonOther, clarification);

        Id recipientId = getRejectionEmailRecipientId(dossierItemId);

        if (!String.isBlank(recipientId)) {
            dossierEmailServiceInstance.sendDossierItemRejectedEmail(dossierItemId, recipientId);
        }
        dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
    }

    public void rejectDossierItem(Id dossierItemId, String reason, String clarification) {
        rejectDossierItem(dossierItemId, reason, null, clarification);
    }

    public void rejectDossierItem(Id dossierItemId, String comment) {
        approvalServiceInstance.reject(dossierItemId, comment);
        Dossier_item__c dossierItem = new Dossier_item__c(Id = dossierItemId);
        DossierItemDomain.rejectDossierItem(dossierItem);

        Id recipientId = getRejectionEmailRecipientId(dossierItemId);

        if (!String.isBlank(recipientId)) {
            dossierEmailServiceInstance.sendDossierItemRejectedEmail(dossierItemId, recipientId);
        }
        dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{dossierItem});
    }
    
    private Id getRejectionEmailRecipientId(Id dossierItemId) {
        Dossier_item__c dossierItem = dossierItemSelector.getDossierItemsByIds(new Set<Id>{dossierItemId}).get(0);
       
        return dossierItem?.Submitted_by__r?.ContactId;
    }
}