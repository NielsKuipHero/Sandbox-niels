public with sharing class PlacementAgreementService {
    PlacementSelector placementSelector;
    AgreementSelector agreementSelector;

    class PlacementAgreementServiceException extends Exception {}

    @TestVisible
    private static final Map<String, String> placementAgreementStatusByAgreementStatus = new Map<String, String>{
        AgreementConstants.STATUS_DRAFT => PlacementConstants.AGREEMENT_STATUS_DRAFTED,
        AgreementConstants.STATUS_SENT => PlacementConstants.AGREEMENT_STATUS_SENT,
        AgreementConstants.STATUS_SIGNED => PlacementConstants.AGREEMENT_STATUS_SIGNED,
        AgreementConstants.STATUS_DECLINED => PlacementConstants.AGREEMENT_STATUS_DECLINED,
        AgreementConstants.STATUS_CANCELLED => PlacementConstants.AGREEMENT_STATUS_NOT_STARTED
    };

    public PlacementAgreementService() {
        this.placementSelector = SelectorManager.getInstance().getPlacementSelector();
        this.agreementSelector = SelectorManager.getInstance().getAgreementSelector();
    }

    public void updatePlacementAgreementStatusOnAgreementStatusChange(List<Agreement__c> agreements) {
        Map<Id, List<Agreement__c>> agreementsByPlacementId = getAgreementsByPlacementId(agreements);
        Map<Id, List<Agreement__c>> placementRelatedMostRecentAgreementsWithStatusUpdates = getPlacementRelatedMostRecentAgreementsWithStatusUpdates(agreementsByPlacementId);
        List<Placement__c> placementsToUpdate = new List<Placement__c>();

        for (Id placementId : placementRelatedMostRecentAgreementsWithStatusUpdates.keySet()) {
            List<Agreement__c> placementAgreements = placementRelatedMostRecentAgreementsWithStatusUpdates.get(placementId);
            
            placementsToUpdate.add(updatePlacementAgreementStatus(placementId, placementAgreements));
        }

        if (!placementsToUpdate.isEmpty()) {
            placementSelector.updatePlacements(placementsToUpdate);
        }
    }

    public void updatePlacementAgreementExpiryDatesOnSigned(List<Agreement__c> agreements) {
        Map<Id, Agreement__c> agreementsByPlacementId = new Map<Id, Agreement__c>();
        
        for (Agreement__c agreement : agreements) {
            if (agreement.Status__c == AgreementConstants.STATUS_SIGNED && agreement.Placement__c != null) {
                agreementsByPlacementId.put(agreement.Placement__c, agreement);
            }
        }
        
        if (!agreementsByPlacementId.isEmpty()) {
            List<Placement__c> placements = placementSelector.getPlacementsByIds(agreementsByPlacementId.keySet());
            List<Placement__c> placementsToUpdate = new List<Placement__c>();
            
            for (Placement__c placement : placements) {
                Agreement__c signedAgreement = agreementsByPlacementId.get(placement.Id);
                if (shouldUpdatePlacementExpiryDate(placement, signedAgreement)) {
                    Placement__c placementToUpdate = new Placement__c(Id = placement.Id);
                    updatePlacementExpiryDate(placementToUpdate, signedAgreement);
                    placementsToUpdate.add(placementToUpdate);
                }
            }
            
            if (!placementsToUpdate.isEmpty()) {
                placementSelector.updatePlacements(placementsToUpdate);
            }
        }
    }

    @TestVisible
    private Placement__c updatePlacementAgreementStatus(Id placementId, List<Agreement__c> placementAgreements) {
        Placement__c placementToUpdate = new Placement__c(Id = placementId);
 
        for (Agreement__c agreement : placementAgreements) {
            String newPlacementStatus = PlacementAgreementService.placementAgreementStatusByAgreementStatus.get(agreement.Status__c);

            if (AgreementDomain.isPurchaseAgreement(agreement)) {
                placementToUpdate.Purchase_agreement_status__c = newPlacementStatus;
            }
            
            if (AgreementDomain.isSalesAgreement(agreement)) {
                placementToUpdate.Sales_agreement_status__c = newPlacementStatus;
            }
        }

        return placementToUpdate;
    }

    @TestVisible
    private Map<Id, List<Agreement__c>> getAgreementsByPlacementId(List<Agreement__c> agreements) {
        Map<Id, List<Agreement__c>> agreementsByPlacementId = new Map<Id, List<Agreement__c>>();

        for (Agreement__c agreement : agreements) {
            if (agreement.Placement__c != null) {
                if (!agreementsByPlacementId.containsKey(agreement.Placement__c)) {
                    agreementsByPlacementId.put(agreement.Placement__c, new List<Agreement__c>());
                }
                agreementsByPlacementId.get(agreement.Placement__c).add(agreement);
            }
        }

        return agreementsByPlacementId;
    }

    @TestVisible
    private Map<Id, List<Agreement__c>> getPlacementRelatedMostRecentAgreementsWithStatusUpdates(Map<Id, List<Agreement__c>> agreementsByPlacementId) {
        Map<Id, Map<AgreementConstants.AgreementType, Id>> mostRecentAgreementsByTypeByPlacementId = AgreementDomain.getMostRecentAgreementsByTypeByPlacementId(agreementsByPlacementId.keySet());
        Map<Id, List<Agreement__c>> placementRelatedMostRecentAgreementsWithStatusUpdates = new Map<Id, List<Agreement__c>>();

        Set<Id> mostRecentAgreementIds = new Set<Id>();
        for (Id placementId : mostRecentAgreementsByTypeByPlacementId.keySet()) {
            Map<AgreementConstants.AgreementType, Id> agreementIdByType = mostRecentAgreementsByTypeByPlacementId.get(placementId);
            for (AgreementConstants.AgreementType agreementType : agreementIdByType.keySet()) {
                Id agreementId = agreementIdByType.get(agreementType);
                mostRecentAgreementIds.add(agreementId);
            }
        }

        // Filter the input agreements to only include those that are the most recent
        for (Id placementId : agreementsByPlacementId.keySet()) {
            List<Agreement__c> placementAgreements = agreementsByPlacementId.get(placementId);
            for (Agreement__c agreement : placementAgreements) {
                if (mostRecentAgreementIds.contains(agreement.Id)) {
                    if (!placementRelatedMostRecentAgreementsWithStatusUpdates.containsKey(placementId)) {
                        placementRelatedMostRecentAgreementsWithStatusUpdates.put(placementId, new List<Agreement__c>());
                    }
                    placementRelatedMostRecentAgreementsWithStatusUpdates.get(placementId).add(agreement);
                }
            }
        }

        return placementRelatedMostRecentAgreementsWithStatusUpdates;
    }

    public void updatePlacementsOnExtension(Map<Id, AgreementDomain.ExtensionInfo> extensionsByPlacementId) {
        Map<Id, Placement__c> placementsWithExtensionInfo = new Map<Id, Placement__c>(placementSelector.getPlacementsByIds(extensionsByPlacementId.keySet()));
        List<Placement__c> placementsToUpdate = getPlacementsToUpdateExtensionInfo(extensionsByPlacementId, placementsWithExtensionInfo);

        placementSelector.updatePlacements(placementsToUpdate);
    }

    @testVisible
    private List<Placement__c> getPlacementsToUpdateExtensionInfo(Map<Id, AgreementDomain.ExtensionInfo> extensionsByPlacementId,
    Map<Id, Placement__c> placementsWithExtensionInfo) {
        List<Placement__c> placementsToUpdate = new List<Placement__c>();
        
        for (Id placementId : extensionsByPlacementId.keySet()) {
            Placement__c placement = placementsWithExtensionInfo.get(placementId);
            AgreementDomain.ExtensionInfo extensionInfo = extensionsByPlacementId.get(placementId);
            
            if (placement != null && extensionInfo != null) {
                Boolean hasChanges = false;
                
                if (placement.Intent_to_extend__c != PlacementConstants.INTENT_TO_EXTEND_UNKNOWN) {
                    placement.Intent_to_extend__c = PlacementConstants.INTENT_TO_EXTEND_UNKNOWN;
                    hasChanges = true;
                }
                
                // Update expected end date if the extension has a date further in the future
                if (extensionInfo.newExpectedEndDate != null && 
                    (placement.Expected_end_date__c == null || placement.Expected_end_date__c < extensionInfo.newExpectedEndDate)) {
                    placement.Expected_end_date__c = extensionInfo.newExpectedEndDate;
                    hasChanges = true;
                }

                // Update rates if the extension has a more recent start date
                if (extensionInfo.startDateNewRates != null && 
                    (placement.Date_start_new_rates__c == null || (extensionInfo.startDateNewRates < placement.Date_start_new_rates__c))) {
                    placement.Date_start_new_rates__c = extensionInfo.startDateNewRates;
                    placement.Start_date_extension__c = extensionInfo.startDateNewRates;
                    hasChanges = true;

                    // Only auto-fill rates if the flag is true (not for three-party or four-party agreements)
                    if (extensionInfo.autoFillRates) {
                        if (extensionInfo.newPurchaseRateSet) {
                            placement.New_purchase_rate__c = extensionInfo.newPurchaseRate;
                            placement.New_hero_premium_fee__c = extensionInfo.newHeroPremiumFee;
                        }
                        if (extensionInfo.newSalesRateSet) {
                            placement.New_sale_rate__c = extensionInfo.newSalesRate;
                        }
                    }
                    else {
                        placement.New_purchase_rate__c = null;
                        placement.New_hero_premium_fee__c = null;
                        placement.New_sale_rate__c = null;
                    }
                }

                if (hasChanges) {
                    placementsToUpdate.add(placement);
                }
            }
        }
        
        return placementsToUpdate;
    }

    @TestVisible
    private Boolean shouldUpdatePlacementExpiryDate(Placement__c placement, Agreement__c signedAgreement) {
        if (signedAgreement.End_date__c == null) {
            return false;
        }
        
        if (signedAgreement.Type__c == AgreementConstants.THREE_PARTY_AGREEMENT || 
            signedAgreement.Type__c == AgreementConstants.FOUR_PARTY_AGREEMENT) {
            return placement.Purchase_agreement_expires_on__c == null || 
                   signedAgreement.End_date__c > placement.Purchase_agreement_expires_on__c ||
                   placement.Sales_agreement_expires_on__c == null || 
                   signedAgreement.End_date__c > placement.Sales_agreement_expires_on__c;
        } else if (signedAgreement.Type__c == AgreementConstants.PURCHASE_AGREEMENT) {
            return placement.Purchase_agreement_expires_on__c == null || 
                   signedAgreement.End_date__c > placement.Purchase_agreement_expires_on__c;
        } else if (signedAgreement.Type__c == AgreementConstants.SALES_AGREEMENT) {
            return placement.Sales_agreement_expires_on__c == null || 
                   signedAgreement.End_date__c > placement.Sales_agreement_expires_on__c;
        }
        
        return false;
    }
    
    @TestVisible
    private void updatePlacementExpiryDate(Placement__c placementToUpdate, Agreement__c signedAgreement) {
        if (signedAgreement.Type__c == AgreementConstants.THREE_PARTY_AGREEMENT || 
            signedAgreement.Type__c == AgreementConstants.FOUR_PARTY_AGREEMENT) {
            placementToUpdate.Purchase_agreement_expires_on__c = signedAgreement.End_date__c;
            placementToUpdate.Sales_agreement_expires_on__c = signedAgreement.End_date__c;
        } else if (signedAgreement.Type__c == AgreementConstants.PURCHASE_AGREEMENT) {
            placementToUpdate.Purchase_agreement_expires_on__c = signedAgreement.End_date__c;
        } else if (signedAgreement.Type__c == AgreementConstants.SALES_AGREEMENT) {
            placementToUpdate.Sales_agreement_expires_on__c = signedAgreement.End_date__c;
        }
    }
    
    @TestVisible
    private void recalculatePlacementExpiryDate(Placement__c placementToUpdate, Id placementId) {
        List<AggregateResult> latestExpiryDates = agreementSelector.getLatestExpiryDatesByTypeByPlacementIds(new Set<Id>{placementId});
        
        Date latestPurchaseExpiry = null;
        Date latestSalesExpiry = null;
        
        for (AggregateResult result : latestExpiryDates) {
            String agreementType = (String) result.get('Type__c');
            Date latestEndDate = (Date) result.get('latestEndDate');
            
            if (agreementType == AgreementConstants.THREE_PARTY_AGREEMENT || 
                agreementType == AgreementConstants.FOUR_PARTY_AGREEMENT) {
                if (latestPurchaseExpiry == null || latestEndDate > latestPurchaseExpiry) {
                    latestPurchaseExpiry = latestEndDate;
                }
                if (latestSalesExpiry == null || latestEndDate > latestSalesExpiry) {
                    latestSalesExpiry = latestEndDate;
                }
            } else if (agreementType == AgreementConstants.PURCHASE_AGREEMENT) {
                if (latestPurchaseExpiry == null || latestEndDate > latestPurchaseExpiry) {
                    latestPurchaseExpiry = latestEndDate;
                }
            } else if (agreementType == AgreementConstants.SALES_AGREEMENT) {
                if (latestSalesExpiry == null || latestEndDate > latestSalesExpiry) {
                    latestSalesExpiry = latestEndDate;
                }
            }
        }
        
        placementToUpdate.Purchase_agreement_expires_on__c = latestPurchaseExpiry;
        placementToUpdate.Sales_agreement_expires_on__c = latestSalesExpiry;
    }
}