public with sharing class DossierComponentProfessionalController {    
    @AuraEnabled(cacheable=true)
    public static List<Dossier_item__c> getDossierItems() {
        DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
        return dossierItemSelector.getAccessibleMostRecentNonCancelledDossierItems();
    }

    @AuraEnabled
    public static void setStatusToCancelled(Id recordId) { // Used to return string?
        DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
        Dossier_item__c updatedDossierItem = new Dossier_item__c(Id = recordId, Status__c = DossierDomain.getStatusString(DossierConstants.STATUS.CANCELLED));
        try {
            dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{updatedDossierItem});
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Map<Id, List<ContentDocumentService.FileInfo>> getFileInfoForRecords(List<Id> recordIds) {
        Map<Id, Map<Id, ContentDocumentService.FileInfo>> fileInfo = ContentDocumentService.getDownloadFileInfoForRecords(recordIds);
      
        Map<Id, List<ContentDocumentService.FileInfo>> wrapper = new Map<Id, List<ContentDocumentService.FileInfo>>();
        for(Id recordId : fileInfo.keySet()) {
            wrapper.put(recordId, fileInfo.get(recordId).values());
        }
        return wrapper;
    }

    @AuraEnabled
    public static void submitDossierItem(Id dossierItemId) {
        DossierItemApprovalService dossierItemApprovalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
        dossierItemApprovalService.submitDossierItem(dossierItemId);
    }

    @AuraEnabled
    public static void recallDossierItem(Id dossierItemId) {
        DossierItemApprovalService dossierItemApprovalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
        dossierItemApprovalService.recallDossierItem(dossierItemId);
    }
}