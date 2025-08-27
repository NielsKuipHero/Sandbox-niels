public with sharing class DossierItemApplicabilitySelectorImplMock implements DossierItemApplicabilitySelector, SelectorMock {
    public List<Dossier_item_applicability__c> dossierItemApplicabilities;

    public DossierItemApplicabilitySelectorImplMock(List<Dossier_item_applicability__c> dossierItemApplicabilities) {
        this.dossierItemApplicabilities = dossierItemApplicabilities;
    }

    public List<Dossier_item_applicability__c> getAllDossierItemApplicabilities() {
        return this.dossierItemApplicabilities;
    }

    public List<Dossier_item_applicability__c> getOnboardingDossierItemApplicabilities(String requiredForEveryString) {
        List<Dossier_item_applicability__c> onboardingDossierItemApplicabilities = new List<Dossier_item_applicability__c>();
        for (Dossier_item_applicability__c dossierItemApplicability : this.dossierItemApplicabilities) {
            if (requiredForEveryString.equals(dossierItemApplicability.Dossier_item_definition__r.Required_for_every__c)
            && dossierItemApplicability.Is_active__c == true
            && dossierItemApplicability.Dossier_item_definition__r.Create_only_if_active_relation__c == false) {
                onboardingDossierItemApplicabilities.add(dossierItemApplicability);
            }
        }
        return onboardingDossierItemApplicabilities;
    }

    public List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForNewPlacement() {
        List<Dossier_item_applicability__c> newPlacementDossierItemApplicabilities = new List<Dossier_item_applicability__c>();
        for (Dossier_item_applicability__c dossierItemApplicability : this.dossierItemApplicabilities) {
            if (dossierItemApplicability.Is_active__c == true
                && (dossierItemApplicability.Dossier_item_definition__r.Renew_on__c == DossierDomain.RENEW_ON_NEW_PLACEMENT
                || dossierItemApplicability.Dossier_item_definition__r.Renew_on__c == DossierDomain.RENEW_ON_NEW_PLACEMENT_IF_EXPIRED)) {
                newPlacementDossierItemApplicabilities.add(dossierItemApplicability);
            }
        }
        return newPlacementDossierItemApplicabilities;
    }

    public List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForContractRenewal() {
        List<Dossier_item_applicability__c> contractRenewalDossierItemApplicabilities = new List<Dossier_item_applicability__c>();
        for (Dossier_item_applicability__c dossierItemApplicability : this.dossierItemApplicabilities) {
            if (dossierItemApplicability.Is_active__c == true
                && (dossierItemApplicability.Dossier_item_definition__r.Renew_on__c == DossierDomain.RENEW_ON_PLACEMENT_EXTENSION
                || dossierItemApplicability.Dossier_item_definition__r.Renew_on__c == DossierDomain.RENEW_ON_PLACEMENT_EXTENSION_IF_EXPIRED)) {
                contractRenewalDossierItemApplicabilities.add(dossierItemApplicability);
            }
        }
        return contractRenewalDossierItemApplicabilities;
    }

    public List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForExpiration() {
        List<Dossier_item_applicability__c> expirationDossierItemApplicabilities = new List<Dossier_item_applicability__c>();
        for (Dossier_item_applicability__c dossierItemApplicability : this.dossierItemApplicabilities) {
            if (dossierItemApplicability.Is_active__c == true
                && dossierItemApplicability.Dossier_item_definition__r.Renew_on__c == DossierDomain.RENEW_ON_EXPIRATION) {
                expirationDossierItemApplicabilities.add(dossierItemApplicability);
            }
        }
        return expirationDossierItemApplicabilities;
    }

    public void clearState() {
        this.dossierItemApplicabilities = null;
    }
}