public with sharing class DossierItemStatusService {
    private DossierItemSelector dossierItemSelector;

    private static final Map<String, String> AGREEMENT_TYPE_BY_DEFINITION_NAME = new Map<String, String>{
        'Inkoopcontract' => AgreementConstants.PURCHASE_AGREEMENT,
        'Verkoopcontract' => AgreementConstants.SALES_AGREEMENT
    };

    public DossierItemStatusService(DossierItemSelector dossierItemSelector) {
        this.dossierItemSelector = dossierItemSelector;
    }

    @TestVisible
    private DossierItemStatusService() {}
    
    public class DossierItemStatusServiceException extends Exception {}

    @TestVisible
    private class StatusTransition {
        @TestVisible
        private String timestampField;
        @TestVisible
        private String userField;

        public StatusTransition(String timestampField, String userField) {
            this.timestampField = timestampField;
            this.userField = userField;
        }
    }

    // public void setAgreementLookup(Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementIds) {
    //     if (!(agreementIdByAgreementTypeByPlacementIds == null || agreementIdByAgreementTypeByPlacementIds.isEmpty())) {
    //         List<Dossier_item__c> updatedDossierItems = this.getDossierItemsWithAgreementsSet(agreementIdByAgreementTypeByPlacementIds);

    //         this.dossierItemSelector.updateDossierItems(updatedDossierItems);
    //     }
    // }

    // @TestVisible
    // private List<Dossier_item__c> getDossierItemsWithAgreementsSet(Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementIds) {
    //     Map<Id, Map<AgreementConstants.AgreementType, Id>> dossierItemByAgreementTypeByPlacementId = getDossierItemByAgreementTypeByPlacementId(agreementIdByAgreementTypeByPlacementIds.keySet());
    //     List<Dossier_item__c> updatedDossierItems = new List<Dossier_item__c>();

    //     for (Id placementId : agreementIdByAgreementTypeByPlacementIds.keySet()) {
    //         Map<AgreementConstants.AgreementType, Id> agreementIdByAgreementType = agreementIdByAgreementTypeByPlacementIds.get(placementId);
    //         if (dossierItemByAgreementTypeByPlacementId.get(placementId) == null) {
    //             continue;
    //         }
    //         Id purchaseAgreementDossierItemId = dossierItemByAgreementTypeByPlacementId.get(placementId).get(AgreementConstants.AgreementType.PURCHASE);
    //         Id salesAgreementDossierItemId = dossierItemByAgreementTypeByPlacementId.get(placementId).get(AgreementConstants.AgreementType.SALES);

    //         Id purchaseAgreementId = agreementIdByAgreementType.get(AgreementConstants.AgreementType.PURCHASE);
    //         Id salesAgreementId = agreementIdByAgreementType.get(AgreementConstants.AgreementType.SALES);

    //         if (purchaseAgreementDossierItemId != null && purchaseAgreementId != null) {
    //             updatedDossierItems.add(new Dossier_item__c(
    //                 Id = purchaseAgreementDossierItemId,
    //                 Agreement__c = purchaseAgreementId
    //             ));
    //         }
    //         if (salesAgreementDossierItemId != null && salesAgreementId != null) {
    //             updatedDossierItems.add(new Dossier_item__c(
    //                 Id = salesAgreementDossierItemId,
    //                 Agreement__c = salesAgreementId
    //             ));
    //         }
    //     }

    //     return updatedDossierItems;
    // }

    // @TestVisible
    // private Map<Id, Map<AgreementConstants.AgreementType, Id>> getDossierItemByAgreementTypeByPlacementId(Set<Id> placementIds) {
    //     List<Dossier_item__c> dossierItems = this.dossierItemSelector.getPurchaseAndSalesAgreementsByPlacementId(placementIds);
        
    //     Map<Id, Map<AgreementConstants.AgreementType, Id>> dossierItemByAgreementTypeByPlacementId = new Map<Id, Map<AgreementConstants.AgreementType, Id>>();
        
    //     for (Dossier_item__c dossierItem : dossierItems) {
    //         Map<AgreementConstants.AgreementType, Id> agreementIdByAgreementType = new Map<AgreementConstants.AgreementType, Id>();
    //         if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Inkoopcontract') {
    //             agreementIdByAgreementType.put(AgreementConstants.AgreementType.PURCHASE, dossierItem.Id);
    //         }
    //         else if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Verkoopcontract') {
    //             agreementIdByAgreementType.put(AgreementConstants.AgreementType.SALES, dossierItem.Id);
    //         }

    //         dossierItemByAgreementTypeByPlacementId.put(dossierItem.Dossier__r.NPlacement__c, agreementIdByAgreementType);
    //     }

    //     return dossierItemByAgreementTypeByPlacementId;
    // }

    // public void updateStatusOnArchiveItemOnTransactionStatusChange(Set<Id> completedAgreementIds) {
    //     List<Dossier_item__c> dossierItemsToUpdate = this.getUpdatedDossierItems(completedAgreementIds);

    //     this.dossierItemSelector.updateDossierItems(dossierItemsToUpdate);
    // }

    // @TestVisible
    // private List<Dossier_item__c> getUpdatedDossierItems(Set<Id> completedAgreementIds) {
    //     List<Dossier_item__c> dossierItems = this.dossierItemSelector.getDossierItemsByAgreementId(completedAgreementIds);

    //     List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
    //     for (Dossier_item__c dossierItem : dossierItems) {
    //         dossierItem.Status__c = DossierConstants.COMPLETED_STATUS;
    //         dossierItemsToUpdate.add(dossierItem);
    //     }

    //     return dossierItemsToUpdate;
    // }

    public void setStatusTransitionFields(List<Dossier_item__c> dossierItems) {
        if (!(dossierItems == null || dossierItems.isEmpty())) {
            for (Dossier_item__c dossierItem : dossierItems) {
                StatusTransition statusTransition = this.getStatusTransition(null, dossierItem.Status__c);

                if (statusTransition != null) {
                    dossierItem.put(statusTransition.timestampField, System.now());
                    dossierItem.put(statusTransition.userField, UserInfo.getUserId());
                }
            }
        }
    }

    public void updateSetStatusTransitionFields(Map<Id, Dossier_item__c> oldDossierItems, Map<Id, Dossier_item__c> newDossierItems) {
        List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
        if (!(newDossierItems == null || newDossierItems.isEmpty())) {
            for (Id dossierItemId : newDossierItems.keySet()) {
                Dossier_item__c oldDossierItem = oldDossierItems?.get(dossierItemId);
                Dossier_item__c newDossierItem = newDossierItems.get(dossierItemId);

                StatusTransition statusTransition = this.getStatusTransition(oldDossierItem?.Status__c, newDossierItem.Status__c);

                if (statusTransition != null) {
                    newDossierItem.put(statusTransition.timestampField, System.now());
                    newDossierItem.put(statusTransition.userField, UserInfo.getUserId());
                }
            }
        }
    }
    
    @TestVisible
    private StatusTransition getStatusTransition(String oldStatus, String newStatus) {
        if (newStatus == DossierConstants.OPEN_STATUS) {
            if (oldStatus == DossierConstants.CANCELLED_STATUS || oldStatus == DossierConstants.NON_APPLICABLE_STATUS) {
                return new StatusTransition('Timestamp_reopened__c', 'Reopened_by__c');
            }
            else if (oldStatus == null) {
                return new StatusTransition('Timestamp_requested__c', 'Requested_by__c');
            }
            else {
                return null;
            }
        }
        else if (newStatus == DossierConstants.PENDING_SPECIFICATION_STATUS) {
            return new StatusTransition('Timestamp_requested__c', 'Requested_by__c');
        }
        else if (newStatus == DossierConstants.SUBMITTED_STATUS) {
            return new StatusTransition('Timestamp_submitted__c', 'Submitted_by__c');
        }
        else if (newStatus == DossierConstants.APPROVED_STATUS) {
            return new StatusTransition('Timestamp_approval__c', 'Approved_by__c');
        }
        else if (newStatus == DossierConstants.REJECTED_STATUS) {
            return new StatusTransition('Timestamp_rejected__c', 'Rejected_by__c');
        }
        else if (newStatus == DossierConstants.CANCELLED_STATUS) {
            return new StatusTransition('Timestamp_cancelled__c', 'Cancelled_by__c');
        }
        else if (newStatus == DossierConstants.COMPLETED_STATUS) {
            return new StatusTransition('Timestamp_completed__c', 'Completed_by__c');
        }
        else if (newStatus == DossierConstants.NON_APPLICABLE_STATUS) {
            return new StatusTransition('Timestamp_declared_not_applicable__c', 'Declared_not_applicable_by__c');
        }
        else {
            throw new DossierItemStatusServiceException('Invalid status: ' + newStatus);
        }
    }
}