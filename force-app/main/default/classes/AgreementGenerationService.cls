public with sharing class AgreementGenerationService {
    public class AgreementRequest {
        @AuraEnabled public Id placementId;
        @AuraEnabled public String agreementType;
        @AuraEnabled public Id thirdPartySignatory;
        @AuraEnabled public Id thirdPartyEntity;
        @AuraEnabled public Id thirdPartyApprover;
    }

    public class RenewalRequest {
        @AuraEnabled public Id placementId;
        @AuraEnabled public Id agreementId;
        @AuraEnabled public Id thirdPartySignatory;
        @AuraEnabled public Id thirdPartyEntity;
        @AuraEnabled public Id thirdPartyApprover;
        @AuraEnabled public Decimal rate;
        @AuraEnabled public Decimal heroPremiumFee;
        @AuraEnabled public Date startDate;
        @AuraEnabled public Date endDate;
        @AuraEnabled public Decimal minHours;
        @AuraEnabled public Decimal maxHours;
        @AuraEnabled public Decimal hours;
        @AuraEnabled public String hoursSpecification;
    }

    public class ContractGenerationException extends Exception {}

    private PlacementSelector placementSelector;
    private AgreementSelector agreementSelector;
    private AccountSelector accountSelector;

    public AgreementGenerationService(PlacementSelector placementSelector, AgreementSelector agreementSelector, AccountSelector accountSelector) {
        this.placementSelector = placementSelector;
        this.agreementSelector = agreementSelector;
        this.accountSelector = accountSelector;
    }

    public void generateAgreements(List<AgreementRequest> requests) {
        if (requests == null || requests.isEmpty()) {
            throw new ContractGenerationException('No agreement requests provided');
        }

        List<Agreement__c> allAgreementsToCreate = createNewAgreements(requests);

        if (!allAgreementsToCreate.isEmpty()) {
            this.agreementSelector.insertAgreements(allAgreementsToCreate);
        }
    }

    @TestVisible
    private List<Agreement__c> createNewAgreements(List<AgreementRequest> requests) {
        Set<Id> placementIds = new Set<Id>();
        for (AgreementRequest request : requests) {
            if (!String.isBlank(request.placementId)) {
                placementIds.add(request.placementId);
            }
        }

        Map<Id, Placement__c> placements = this.placementSelector.getPlacementsForAgreementGeneration(placementIds);

        Map<Id, Account> accounts = getAccounts(placements.values());
        List<Agreement__c> allAgreementsToCreate = new List<Agreement__c>();

        for (AgreementRequest request : requests) {
            Placement__c placement = placements.get(request.placementId);
            Agreement__c agreement = createNewAgreement(request, placement, accounts.get(placement.Customer__c));

            if (agreement != null) {
                allAgreementsToCreate.add(agreement);
            }
        }

        return allAgreementsToCreate;
    }

    private Agreement__c createNewAgreement(AgreementRequest request, Placement__c placement, Account customer) {
        if (request == null || request.agreementType == null) {
            return null;
        }

        PlacementConstants.VendorTypeForAgreement vendorType = PlacementDomain.getVendorType(placement);
        
        Agreement__c agreement = new Agreement__c(
            Placement__c = placement?.Id,
            Customer__c = placement.Customer__c,
            Customer_signatory__c = placement.Customer_signatory__c,
            Customer_agreement_approver__c = placement.Customer_agreement_approver__c,
            Vendor__c = placement.Vendor__c,
            Vendor_signatory__c = placement.Vendor_signatory__c,
            Vendor_agreement_approver__c = placement.Vendor_agreement_approver__c,
            Status__c = AgreementConstants.STATUS_DRAFT,
            Start_date__c = placement.Start_date__c,
            End_date__c = placement.Expected_end_date__c,
            Hours__c = placement.Hours__c,
            Min_hours__c = placement.Min_hours__c,
            Max_hours__c = placement.Max_hours__c,
            Hours_specification__c = placement.Hours_specification__c,
            Function_professional__c = placement.Function_professional__c,
            Contract_manager__c = placement.Contract_manager__c,
            Administration__c = placement.Administration__c,
            Assignment_description__c = placement.Assignment_description__c,
            Additional_clauses__c = getClauses(request.agreementType, placement),
            Hero_premium_fee__c = placement.Hero_premium_fee__c
        );

        if (AgreementConstants.PURCHASE_AGREEMENT.equals(request.agreementType)) {
            agreement.Type__c = AgreementConstants.PURCHASE_AGREEMENT;
            agreement.Rate_before_offsets__c = placement.Purchase_rate__c;
            agreement.Rate__c = calculateRate(AgreementConstants.PURCHASE_AGREEMENT, placement);
        } else if (AgreementConstants.SALES_AGREEMENT.equals(request.agreementType)) {
            agreement.Type__c = AgreementConstants.SALES_AGREEMENT;
            agreement.Rate_before_offsets__c = placement.Sales_rate__c;
            agreement.Rate__c = calculateRate(AgreementConstants.SALES_AGREEMENT, placement);
        } else if (AgreementConstants.MARGIN_ONLY_AGREEMENT.equals(request.agreementType)) {
            agreement.Type__c = AgreementConstants.MARGIN_ONLY_AGREEMENT;
            agreement.Rate__c = calculateRate(AgreementConstants.MARGIN_ONLY_AGREEMENT, placement);
            agreement.Rate_before_offsets__c = agreement.Rate__c;
        }
        else if (AgreementConstants.THREE_PARTY_AGREEMENT.equals(request.agreementType)) {
            agreement.Type__c = AgreementConstants.THREE_PARTY_AGREEMENT;
            agreement.Rate__c = calculateRate(AgreementConstants.THREE_PARTY_AGREEMENT, placement);
            agreement.Rate_before_offsets__c = agreement.Rate__c;
        } else if (AgreementConstants.FOUR_PARTY_AGREEMENT.equals(request.agreementType)) {
            if (request.thirdPartySignatory == null || request.thirdPartyEntity == null || request.thirdPartyApprover == null) {
                throw new ContractGenerationException('4 Party Agreement requires third party fields');
            }
            agreement.Type__c = AgreementConstants.FOUR_PARTY_AGREEMENT;
            agreement.Rate__c = calculateRate(AgreementConstants.FOUR_PARTY_AGREEMENT, placement);
            agreement.Rate_before_offsets__c = agreement.Rate__c;
            agreement.Third_party_signatory__c = request.thirdPartySignatory;
            agreement.Third_party__c = request.thirdPartyEntity;
            agreement.Third_party_agreement_approver__c = request.thirdPartyApprover;
        } else if (AgreementConstants.FRAMEWORK_AGREEMENT_PURCHASE.equals(request.agreementType)) {
            throw new ContractGenerationException('Framework agreement Purchase is not yet implemented');
        } else if (AgreementConstants.FRAMEWORK_AGREEMENT_SALES.equals(request.agreementType)) {
            throw new ContractGenerationException('Framework agreement Sales is not yet implemented');
        } else {
            throw new ContractGenerationException('Unknown agreement type: ' + request.agreementType);
        }

        return agreement;
    }


    public void generateExtensions(List<RenewalRequest> requests) {
        if (requests == null || requests.isEmpty()) {
            throw new ContractGenerationException('No renewal requests provided');
        }
        
        List<Agreement__c> allAgreementsToCreate = createExtensions(requests);

        if (!allAgreementsToCreate.isEmpty()) {
            this.agreementSelector.insertAgreements(allAgreementsToCreate);
        }
    }

    @TestVisible
    private List<Agreement__c> createExtensions(List<RenewalRequest> requests) {
        Set<Id> agreementIds = new Set<Id>();
        Set<Id> placementIds = new Set<Id>();
        for (RenewalRequest request : requests) {
            if (!String.isBlank(request.agreementId)) {
                agreementIds.add(request.agreementId);
            }
            if (!String.isBlank(request.placementId)) {
                placementIds.add(request.placementId);
            }
        }

        Map<Id, Agreement__c> agreements = new Map<Id, Agreement__c>(this.agreementSelector.getAgreementsById(agreementIds));
        Map<Id, Placement__c> placements = this.placementSelector.getPlacementsForAgreementGeneration(placementIds);
  
        List<Agreement__c> allAgreementsToCreate = new List<Agreement__c>();
        
        for (RenewalRequest request : requests) {
            Agreement__c agreement = agreements.get(request.agreementId);
            if (agreement == null) {
                throw new ContractGenerationException('Agreement not found: ' + request.agreementId);
            }

            Agreement__c newAgreement = createExtension(request, agreement, placements.get(request.placementId));
            if (newAgreement != null) {
                allAgreementsToCreate.add(newAgreement);
            }
        }

        return allAgreementsToCreate;
    }

    private Agreement__c createExtension(RenewalRequest request, Agreement__c agreement, Placement__c placement) {
        if (request == null || agreement == null) {
            return null;
        }

        Agreement__c extension = new Agreement__c();

        // Status
        extension.Status__c = AgreementConstants.STATUS_DRAFT;

        // Fields from previous agreement
        extension.Extension_of__c = agreement.Id;
        extension.Type__c = agreement.Type__c;
        extension.Third_party_signatory__c = agreement.Third_party_signatory__c;
        extension.Third_party__c = agreement.Third_party__c;
        extension.Third_party_agreement_approver__c = agreement.Third_party_agreement_approver__c;
        extension.Additional_clauses__c = agreement.Additional_clauses__c;

        // Fields from request
        extension.Placement__c = request.placementId;
        extension.Start_date__c = request.startDate;
        extension.End_date__c = request.endDate;
        extension.Hours__c = request.hours;
        extension.Min_hours__c = request.minHours;
        extension.Max_hours__c = request.maxHours;
        extension.Hours_specification__c = request.hoursSpecification;
        extension.Rate_before_offsets__c = request.rate;
        extension.Hero_premium_fee__c = request.heroPremiumFee;
        
        // Calculate the rate with offsets based on agreement type
        extension.Rate__c = calculateRateExtension(agreement.Type__c, request.rate, request.heroPremiumFee);

        // Fields from placement
        extension.Contract_manager__c = placement.Contract_manager__c;
        extension.Administration__c = placement.Administration__c;
        extension.Assignment_description__c = placement.Assignment_description__c;
        extension.Function_professional__c = placement.Function_professional__c;
        extension.Customer__c = placement.Customer__c;
        extension.Customer_signatory__c = placement.Customer_signatory__c;
        extension.Customer_agreement_approver__c = placement.Customer_agreement_approver__c;
        extension.Vendor__c = placement.Vendor__c;
        extension.Vendor_signatory__c = placement.Vendor_signatory__c;
        extension.Vendor_agreement_approver__c = placement.Vendor_agreement_approver__c;

        return extension;
    }

    private Decimal calculateRate(String agreementType, Placement__c placement) {
        if (AgreementConstants.PURCHASE_AGREEMENT.equals(agreementType)) {
            return placement.Calculated_purchase_rate__c;
        } else if (AgreementConstants.SALES_AGREEMENT.equals(agreementType)) {
            return placement.Sales_rate__c;
        } else if (AgreementConstants.MARGIN_ONLY_AGREEMENT.equals(agreementType)) {
            return placement.Sales_rate__c - placement.Purchase_rate__c;
        } else if (AgreementConstants.THREE_PARTY_AGREEMENT.equals(agreementType)) {
            return placement.Calculated_purchase_rate__c;
        } else if (AgreementConstants.FOUR_PARTY_AGREEMENT.equals(agreementType)) {
            return placement.Calculated_purchase_rate__c;
        } else if (AgreementConstants.FRAMEWORK_AGREEMENT_PURCHASE.equals(agreementType)) {
            return placement.Calculated_purchase_rate__c;
        } else if (AgreementConstants.FRAMEWORK_AGREEMENT_SALES.equals(agreementType)) {
            return placement.Sales_rate__c;
        } else {
            throw new ContractGenerationException('Unknown agreement type: ' + agreementType);
        }
    }

    private Decimal calculateRateExtension(String agreementType, Decimal newRate, Decimal heroPremiumFee) {
        if (AgreementConstants.PURCHASE_AGREEMENT.equals(agreementType)) {
            return newRate - (heroPremiumFee ?? 0);
        } else if (AgreementConstants.SALES_AGREEMENT.equals(agreementType)) {
            return newRate;
        } else if (AgreementConstants.MARGIN_ONLY_AGREEMENT.equals(agreementType)) {
            return newRate;
        } else if (AgreementConstants.THREE_PARTY_AGREEMENT.equals(agreementType)) {
            return newRate;
        } else if (AgreementConstants.FOUR_PARTY_AGREEMENT.equals(agreementType)) {
            return newRate;
        } else if (AgreementConstants.FRAMEWORK_AGREEMENT_PURCHASE.equals(agreementType)) {
            return newRate;
        } else if (AgreementConstants.FRAMEWORK_AGREEMENT_SALES.equals(agreementType)) {
            return newRate;
        } else {
            throw new ContractGenerationException('Unknown agreement type: ' + agreementType);
        }
    }

    private String getClauses(String agreementType, Placement__c placement) {
        if (AgreementConstants.PURCHASE_AGREEMENT.equals(agreementType)) {
            return placement.Additional_terms_purchase_agreement__c;
        } else if (AgreementConstants.SALES_AGREEMENT.equals(agreementType)) {
            return placement.Additional_terms_sales_agreement__c;
        } else {
            return '';
        }
    }

    //Todo: remove? does not seem to be used
    //private String getClausesForExtension(Agreement__c agreement, PlacementConstants.VendorTypeForAgreement vendorType, Account customer) {
    //    if (agreement.Type__c.equals(AgreementConstants.PURCHASE_AGREEMENT) || 
    //        agreement.Type__c.equals(AgreementConstants.SALES_AGREEMENT)) {
    //        return getClauses(agreement.Type__c, vendorType, customer);
    //    }
    //    else {
    //        return agreement.Additional_clauses__c;
    //    }
    //}
    
    // private Decimal calculateRate(String agreementType, RenewalRequest request) {
    //     if (AgreementConstants.PURCHASE_AGREEMENT.equals(agreementType)) {
    //         return request.purchaseRate;
    //     } else if (AgreementConstants.SALES_AGREEMENT.equals(agreementType)) {
    //         return request.salesRate;
    //     } else if (AgreementConstants.MARGIN_ONLY_AGREEMENT.equals(agreementType)) {
    //         return request.salesRate != null && request.purchaseRate != null ? 
    //             request.salesRate - request.purchaseRate : null;
    //     } else if (AgreementConstants.THREE_PARTY_AGREEMENT.equals(agreementType)) {
    //         return request.purchaseRate;
    //     } else if (AgreementConstants.FOUR_PARTY_AGREEMENT.equals(agreementType)) {
    //         return request.purchaseRate;
    //     } else if (AgreementConstants.FRAMEWORK_AGREEMENT_PURCHASE.equals(agreementType)) {
    //         return request.purchaseRate;
    //     } else if (AgreementConstants.FRAMEWORK_AGREEMENT_SALES.equals(agreementType)) {
    //         return request.salesRate;
    //     } else {
    //         throw new ContractGenerationException('Unknown agreement type: ' + agreementType);
    //     }
    // }

    @TestVisible
    private Map<Id, Account> getAccounts(List<Placement__c> placements) {
        Set<Id> accountIds = DeveloperUtils.getIdFieldSet(placements, 'Customer__c');
        accountIds.remove(null);

        AccountDomain accountDomainInstance = new AccountDomain(accountIds, this.accountSelector);
        return accountDomainInstance.getAccountsWithInheritance(new Set<String>(AccountConstants.accountSpecificFieldNames));
    }
}