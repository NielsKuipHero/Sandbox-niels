public with sharing class DossierItemAgreementService {
    private DossierItemSelector dossierItemSelector;
    private DossierItemVersionService dossierItemVersionService;

    public DossierItemAgreementService(DossierItemSelector dossierItemSelector, DossierItemVersionService dossierItemVersionService) {
        this.dossierItemSelector = dossierItemSelector;
        this.dossierItemVersionService = dossierItemVersionService;
    }

    @TestVisible
    private DossierItemAgreementService() {}

    public class DossierItemAgreementServiceException extends Exception {}

    public void setAgreementLookup(Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementIds) {
        if (!(agreementIdByAgreementTypeByPlacementIds == null || agreementIdByAgreementTypeByPlacementIds.isEmpty())) {
            List<Dossier_item__c> dossierItemsToProcess = this.getDossierItemsWithAgreementsSet(agreementIdByAgreementTypeByPlacementIds);
            
            if (!dossierItemsToProcess.isEmpty()) {
                List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
                List<Dossier_item__c> dossierItemsToInsert = new List<Dossier_item__c>();

                for (Dossier_item__c dossierItem : dossierItemsToProcess) {
                    if (dossierItem.Id != null) {
                        dossierItemsToUpdate.add(dossierItem);
                    } else {
                        dossierItemsToInsert.add(dossierItem);
                    }
                }

                if (!dossierItemsToUpdate.isEmpty()) {
                    this.dossierItemSelector.updateDossierItems(dossierItemsToUpdate);
                }

                if (!dossierItemsToInsert.isEmpty()) {
                    this.dossierItemSelector.insertDossierItems(dossierItemsToInsert);
                }
            }
        }
    }

    @TestVisible
    private List<Dossier_item__c> getDossierItemsWithAgreementsSet(Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementIds) {
        Map<Id, Map<AgreementConstants.AgreementType, Dossier_item__c>> dossierItemByAgreementTypeByPlacementId = 
            getDossierItemByAgreementTypeByPlacementId(agreementIdByAgreementTypeByPlacementIds.keySet());
        List<Dossier_item__c> dossierItemsToProcess = new List<Dossier_item__c>();

        for (Id placementId : agreementIdByAgreementTypeByPlacementIds.keySet()) {
            Map<AgreementConstants.AgreementType, Id> agreementIdByAgreementType = agreementIdByAgreementTypeByPlacementIds.get(placementId);
            if (dossierItemByAgreementTypeByPlacementId.get(placementId) == null) {
                continue;
            }
            
            Map<AgreementConstants.AgreementType, Dossier_item__c> dossierItemByAgreementType = 
                dossierItemByAgreementTypeByPlacementId.get(placementId);
            
            Id purchaseAgreementId = agreementIdByAgreementType.get(AgreementConstants.AgreementType.PURCHASE);
            Id salesAgreementId = agreementIdByAgreementType.get(AgreementConstants.AgreementType.SALES);

            if (dossierItemByAgreementType.containsKey(AgreementConstants.AgreementType.PURCHASE) && purchaseAgreementId != null) {
                Dossier_item__c purchaseDossierItem = dossierItemByAgreementType.get(AgreementConstants.AgreementType.PURCHASE);
                Dossier_item__c processedItem = processDossierItemForAgreement(purchaseDossierItem, purchaseAgreementId);
                if (processedItem != null) {
                    dossierItemsToProcess.add(processedItem);
                }
            }
            
            if (dossierItemByAgreementType.containsKey(AgreementConstants.AgreementType.SALES) && salesAgreementId != null) {
                Dossier_item__c salesDossierItem = dossierItemByAgreementType.get(AgreementConstants.AgreementType.SALES);
                Dossier_item__c processedItem = processDossierItemForAgreement(salesDossierItem, salesAgreementId);
                if (processedItem != null) {
                    dossierItemsToProcess.add(processedItem);
                }
            }
        }

        return dossierItemsToProcess;
    }

    @TestVisible
    private Dossier_item__c processDossierItemForAgreement(Dossier_item__c dossierItem, Id agreementId) {
        if (dossierItem.Agreement__c != null) {
            Dossier_item__c clonedItem = DossierItemDomain.cloneDossierItem(dossierItem);
            clonedItem.Agreement__c = agreementId;
            return clonedItem;
        } else {
            dossierItem.Agreement__c = agreementId;
            return dossierItem;
        }
    }

    @TestVisible
    private Map<Id, Map<AgreementConstants.AgreementType, Dossier_item__c>> getDossierItemByAgreementTypeByPlacementId(Set<Id> placementIds) {
        List<Dossier_item__c> dossierItems = this.dossierItemSelector.getPurchaseAndSalesAgreementsByPlacementId(placementIds);
        
        Map<Id, Map<AgreementConstants.AgreementType, Dossier_item__c>> dossierItemByAgreementTypeByPlacementId = 
            new Map<Id, Map<AgreementConstants.AgreementType, Dossier_item__c>>();
        
        for (Dossier_item__c dossierItem : dossierItems) {
            Id placementId = dossierItem.Dossier__r.NPlacement__c;
            
            if (!dossierItemByAgreementTypeByPlacementId.containsKey(placementId)) {
                dossierItemByAgreementTypeByPlacementId.put(placementId, new Map<AgreementConstants.AgreementType, Dossier_item__c>());
            }
            
            Map<AgreementConstants.AgreementType, Dossier_item__c> agreementTypeToDossierItem = 
                dossierItemByAgreementTypeByPlacementId.get(placementId);
            
            if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Inkoopcontract') {
                agreementTypeToDossierItem.put(AgreementConstants.AgreementType.PURCHASE, dossierItem);
            }
            else if (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Verkoopcontract') {
                agreementTypeToDossierItem.put(AgreementConstants.AgreementType.SALES, dossierItem);
            }
        }

        return dossierItemByAgreementTypeByPlacementId;
    }

    public void updateStatusOnArchiveItemOnAgreementSigned(Set<Id> completedAgreementIds) {
        List<Dossier_item__c> dossierItemsToUpdate = this.getUpdatedDossierItems(completedAgreementIds);

        if (!dossierItemsToUpdate.isEmpty()) {
            this.dossierItemSelector.updateDossierItems(dossierItemsToUpdate);
        }
    }

    @TestVisible
    private List<Dossier_item__c> getUpdatedDossierItems(Set<Id> completedAgreementIds) {
        List<Dossier_item__c> dossierItems = this.dossierItemSelector.getDossierItemsByAgreementId(completedAgreementIds);

        List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : dossierItems) {
            dossierItem.Status__c = DossierConstants.COMPLETED_STATUS;
            dossierItemsToUpdate.add(dossierItem);
        }

        return dossierItemsToUpdate;
    }
}