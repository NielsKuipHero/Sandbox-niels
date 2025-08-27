public with sharing class AgreementDomain {
    List<Agreement__c> newAgreements;
    List<Agreement__c> oldAgreements;
    Map<Id, Agreement__c> newAgreementsMap;
    Map<Id, Agreement__c> oldAgreementsMap;

    public AgreementDomain(List<Agreement__c> newAgreements) {
        this.newAgreements = newAgreements;
    }

    public AgreementDomain(Map<Id, Agreement__c> oldAgreementsMap, Map<Id, Agreement__c> newAgreementsMap) {    
        this.oldAgreementsMap = oldAgreementsMap;
        this.newAgreementsMap = newAgreementsMap;
    }

    public class ExtensionInfo {
        public Decimal newSalesRate;
        public Decimal newPurchaseRate;
        public Decimal newHeroPremiumFee;

        public Date startDateNewRates;
        public Date mostRecentSalesRateStartDate;
        public Date mostRecentPurchaseRateStartDate;

        public Boolean newPurchaseRateSet = false;
        public Boolean newSalesRateSet = false;

        public Date newExpectedEndDate;
        
        // Flag to indicate if rates should be auto-filled (false for three-party and four-party agreements)
        public Boolean autoFillRates = false;
    }

    public class ProcessingResult {
        public Map<Id, ExtensionInfo> extensionsByPlacementId;
        public Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementId;
        public List<Agreement__c> signedAgreements;
        public List<Agreement__c> placementRelatedAgreementsWithStatusChange;

        public ProcessingResult() {
            this.extensionsByPlacementId = new Map<Id, ExtensionInfo>();
            this.agreementIdByAgreementTypeByPlacementId = new Map<Id, Map<AgreementConstants.AgreementType, Id>>();
            this.signedAgreements = new List<Agreement__c>();
            this.placementRelatedAgreementsWithStatusChange = new List<Agreement__c>();
        }
    }

    public ProcessingResult processAfterInsert() {
        ProcessingResult result = new ProcessingResult();

        for (Agreement__c agreement : this.newAgreements) {
            if (agreement.Placement__c != null) {
                AgreementConstants.AgreementType agreementType = AgreementConstants.TYPE_MAP.get(agreement.Type__c);
         
                if (!result.agreementIdByAgreementTypeByPlacementId.containsKey(agreement.Placement__c)) {
                    result.agreementIdByAgreementTypeByPlacementId.put(agreement.Placement__c, new Map<AgreementConstants.AgreementType, Id>());
                }
                result.agreementIdByAgreementTypeByPlacementId.get(agreement.Placement__c).put(agreementType, agreement.Id);
                
                if (!String.isBlank(agreement.Extension_of__c)) {
                    if (!result.extensionsByPlacementId.containsKey(agreement.Placement__c)) {
                        result.extensionsByPlacementId.put(agreement.Placement__c, new ExtensionInfo());
                    }
                    ExtensionInfo extensionInfo = result.extensionsByPlacementId.get(agreement.Placement__c);
                    processExtensionInfo(agreement, agreementType, extensionInfo);
                }

                if (agreement.Placement__c != null) {
                    result.placementRelatedAgreementsWithStatusChange.add(agreement);
                }
            }
        }

        return result;
    }

    public ProcessingResult processAfterUpdate() {
        ProcessingResult result = new ProcessingResult();
        for (Id agreementId : this.newAgreementsMap.keySet()) {
            Agreement__c oldAgreement = this.oldAgreementsMap.get(agreementId);
            Agreement__C newAgreement = this.newAgreementsMap.get(agreementId);
            if (isAgreementCompleted(oldAgreement, newAgreement)) {
                result.signedAgreements.add(newAgreement);
            }

            if (statusChangedPlacementRelated(oldAgreement, newAgreement)) {
                result.placementRelatedAgreementsWithStatusChange.add(newAgreement);
            }
        }

        return result;
    }

    /* ------------- HELPER METHODS ------------- */

    public static Boolean isPurchaseAgreement(Agreement__c agreement) {
        return agreement.Type__c == AgreementConstants.PURCHASE_AGREEMENT ||
            agreement.Type__c == AgreementConstants.THREE_PARTY_AGREEMENT ||
            agreement.Type__c == AgreementConstants.FOUR_PARTY_AGREEMENT;
    }

    public static Boolean isSalesAgreement(Agreement__c agreement) {
        return agreement.Type__c == AgreementConstants.SALES_AGREEMENT ||
            agreement.Type__c == AgreementConstants.THREE_PARTY_AGREEMENT ||
            agreement.Type__c == AgreementConstants.FOUR_PARTY_AGREEMENT;
    }

    public static Boolean isPurchaseOrSalesAgreement(Agreement__c agreement) {
        return agreement.Type__c == AgreementConstants.PURCHASE_AGREEMENT || 
            agreement.Type__c == AgreementConstants.SALES_AGREEMENT || 
            agreement.Type__c == AgreementConstants.THREE_PARTY_AGREEMENT || 
            agreement.Type__c == AgreementConstants.FOUR_PARTY_AGREEMENT;
    }

    public Boolean isAgreementCompleted(Agreement__c oldAgreement, Agreement__c newAgreement) {
        return oldAgreement.Status__c != newAgreement.Status__c
            && newAgreement.Status__c == AgreementConstants.STATUS_SIGNED;
    }

    public Boolean statusChangedPlacementRelated(Agreement__c oldAgreement, Agreement__c newAgreement) {
        return oldAgreement.Status__c != newAgreement.Status__c && newAgreement.Placement__c != null;
    }

    public List<Agreement__c> getMostRecentAgreementsWithStatusChange(List<Agreement__c> allAgreements, Set<Id> changedAgreementIds) {
        Map<String, Agreement__c> mostRecentByPlacementType = new Map<String, Agreement__c>();
        
        for (Agreement__c agreement : allAgreements) {
            String key = agreement.Placement__c + '_' + agreement.Type__c;
            
            // Only process if we haven't seen this placement/type combination yet (first = most recent due to ordering)
            if (!mostRecentByPlacementType.containsKey(key)) {
                // Only include if this agreement changed status
                if (changedAgreementIds.contains(agreement.Id)) {
                    mostRecentByPlacementType.put(key, agreement);
                }
            }
        }
        
        return mostRecentByPlacementType.values();
    }

    public static List<Agreement__c> updateLatestCongaSignTransactions(Map<Id, Id> transactionIdByAgreementId) {
        List<Agreement__c> agreementsToUpdate = new List<Agreement__c>();
        for (Id agreementId : transactionIdByAgreementId.keySet()) {
            agreementsToUpdate.add(updateLatestCongaSignTransaction(agreementId, transactionIdByAgreementId.get(agreementId)));
        }
        return agreementsToUpdate;
    }

    public static Agreement__c updateLatestCongaSignTransaction(Id agreementId, Id transactionId) {
        Agreement__c agreement = new Agreement__c(
            Id = agreementId,
            Latest_Conga_Sign_transaction__c = transactionId
        );
        return agreement;
    }

    public static Agreement__c updateAgreementStatus(Id agreementId, String status) {
        Agreement__c agreement = new Agreement__c(
            Id = agreementId,
            Status__c = status
        );

        setStatusTimestamps(agreement);
        return agreement;
    }

    @TestVisible
    private static void setStatusTimestamps(Agreement__c agreement) {
        if (agreement.Status__c == AgreementConstants.STATUS_SIGNED) {
            agreement.Timestamp_signed__c = System.now();
        }
        else if (agreement.Status__c == AgreementConstants.STATUS_DECLINED) {
            agreement.Timestamp_declined__c = System.now();
        }
        else if (agreement.Status__c == AgreementConstants.STATUS_CANCELLED) {
            agreement.Timestamp_cancelled__c = System.now();
        }
        else if (agreement.Status__c == AgreementConstants.STATUS_SENT) {
            agreement.Timestamp_sent__c = System.now();
        }
    }

    public static void processExtensionInfo(Agreement__c agreement, AgreementConstants.AgreementType agreementType, ExtensionInfo extensionInfo) {
        // Update sales rate if this agreement has a more recent sales rate based on Start_date__c
        if (agreement.Rate__c != null && (agreementType == AgreementConstants.AgreementType.SALES || 
                                         agreementType == AgreementConstants.AgreementType.THREE_PARTY || 
                                         agreementType == AgreementConstants.AgreementType.FOUR_PARTY)) {
            if (extensionInfo.newSalesRate == null || 
                (agreement.Start_date__c != null && 
                 (extensionInfo.mostRecentSalesRateStartDate == null || agreement.Start_date__c < extensionInfo.mostRecentSalesRateStartDate))) {
                extensionInfo.newSalesRate = agreement.Rate_before_offsets__c;
                extensionInfo.mostRecentSalesRateStartDate = agreement.Start_date__c;
                extensionInfo.newSalesRateSet = true;
                if (agreementType == AgreementConstants.AgreementType.SALES) {
                    extensionInfo.autoFillRates = true;
                }
            }
        }
        
        // Update purchase rate if this agreement has a more recent purchase rate based on Start_date__c
        if (agreement.Rate__c != null && (agreementType == AgreementConstants.AgreementType.PURCHASE || 
                                         agreementType == AgreementConstants.AgreementType.THREE_PARTY || 
                                         agreementType == AgreementConstants.AgreementType.FOUR_PARTY)) {
            if (extensionInfo.newPurchaseRate == null || 
                (agreement.Start_date__c != null && 
                 (extensionInfo.mostRecentPurchaseRateStartDate == null || agreement.Start_date__c < extensionInfo.mostRecentPurchaseRateStartDate))) {
                extensionInfo.newPurchaseRate = agreement.Rate_before_offsets__c;
                extensionInfo.mostRecentPurchaseRateStartDate = agreement.Start_date__c;
                extensionInfo.newPurchaseRateSet = true;
                if (agreementType == AgreementConstants.AgreementType.PURCHASE) {
                    extensionInfo.autoFillRates = true;
                    extensionInfo.newHeroPremiumFee = agreement.Hero_premium_fee__c;
                }
            }
        }
        
        // Update start date if this agreement has a more recent start date than the one currently set
        if (agreement.Start_date__c != null) {
            if (extensionInfo.startDateNewRates == null || agreement.Start_date__c < extensionInfo.startDateNewRates) {
                extensionInfo.startDateNewRates = agreement.Start_date__c;
            }
        }
        
        // Update expected end date if this agreement has a date further in the future
        if (agreement.End_date__c != null) {
            if (extensionInfo.newExpectedEndDate == null || agreement.End_date__c > extensionInfo.newExpectedEndDate) {
                extensionInfo.newExpectedEndDate = agreement.End_date__c;
            }
        }
    }

    /* filtered queries */

    public static Map<Id, Map<AgreementConstants.AgreementType, Id>> getMostRecentAgreementsByTypeByPlacementId(Set<Id> placementIds) {
        AgreementSelector agreementSelector = SelectorManager.getInstance().getAgreementSelector();
        List<Agreement__c> agreements = agreementSelector.getAgreementsByTypeByPlacementIdsOrderedByEndDateDesc(placementIds);

        Map<Id, Map<AgreementConstants.AgreementType, Id>> agreementIdByAgreementTypeByPlacementId = new Map<Id, Map<AgreementConstants.AgreementType, Id>>();

        for (Agreement__c agreement : agreements) {
            if (agreement.Placement__c != null) {
                // Initialize the map for this placement if it doesn't exist
                if (!agreementIdByAgreementTypeByPlacementId.containsKey(agreement.Placement__c)) {
                    agreementIdByAgreementTypeByPlacementId.put(agreement.Placement__c, new Map<AgreementConstants.AgreementType, Id>());
                }
                
                // Only add if we haven't seen this type for this placement yet (first = most recent due to ordering)
                AgreementConstants.AgreementType agreementType = AgreementConstants.TYPE_MAP.get(agreement.Type__c);
                if (!agreementIdByAgreementTypeByPlacementId.get(agreement.Placement__c).containsKey(agreementType)) {
                    agreementIdByAgreementTypeByPlacementId.get(agreement.Placement__c).put(agreementType, agreement.Id);
                }
            }
        }

        return agreementIdByAgreementTypeByPlacementId;
    }
}