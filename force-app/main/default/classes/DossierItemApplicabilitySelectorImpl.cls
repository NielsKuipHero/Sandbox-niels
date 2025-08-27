public with sharing class DossierItemApplicabilitySelectorImpl implements DossierItemApplicabilitySelector {
    public List<Dossier_item_applicability__c> getAllDossierItemApplicabilities() {
        return [
            SELECT Id, Name, Customer__c, Vendor_type__c, Placement__c, Dossier_item_definition__c, Dossier_item_definition__r.Required_for_every__c,
            Dossier_item_definition__r.Name,
            Applies_to__c, Creation_criteria__c, Renewal_criteria__c, Renewal_is_conditional__c, 
            Dossier_item_definition__r.Fulfills_requirements__c, Dossier_item_definition__r.Assign_to__c
            FROM Dossier_item_applicability__c
            WHERE Is_active__c = true
        ];
    }

    public List<Dossier_item_applicability__c> getOnboardingDossierItemApplicabilities(String requiredForEveryString) {
        return [
            SELECT Id, Customer__c, Vendor_type__c, Placement__c, Dossier_item_definition__c, Dossier_item_definition__r.Required_for_every__c,
            Applies_to__c, Creation_criteria__c, Renewal_criteria__c, Renewal_is_conditional__c, 
            Dossier_item_definition__r.Fulfills_requirements__c, Dossier_item_definition__r.Assign_to__c
            FROM Dossier_item_applicability__c
            WHERE Is_active__c = true
            AND Dossier_item_definition__r.Required_for_every__c = :requiredForEveryString
            AND Dossier_item_definition__r.Create_only_if_active_relation__c = false
        ];
    }

    public List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForNewPlacement() {
        return [
            SELECT Id, Customer__c, Vendor_type__c, Placement__c, Dossier_item_definition__c, Dossier_item_definition__r.Required_for_every__c,
            Applies_to__c, Creation_criteria__c, Renewal_criteria__c, Renewal_is_conditional__c, 
            Dossier_item_definition__r.Renew_on__c, Dossier_item_definition__r.Fulfills_requirements__c, Dossier_item_definition__r.Assign_to__c
            FROM Dossier_item_applicability__c
            WHERE Is_active__c = true
            AND (Dossier_item_definition__r.Renew_on__c = :DossierDomain.RENEW_ON_NEW_PLACEMENT
            OR Dossier_item_definition__r.Renew_on__c = :DossierDomain.RENEW_ON_NEW_PLACEMENT_IF_EXPIRED)
        ];
    }

    public List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForContractRenewal() {
        return [
            SELECT Id, Customer__c, Vendor_type__c, Placement__c, Dossier_item_definition__c, Dossier_item_definition__r.Required_for_every__c,
            Applies_to__c, Creation_criteria__c, Renewal_criteria__c, Renewal_is_conditional__c, 
            Dossier_item_definition__r.Renew_on__c, Dossier_item_definition__r.Fulfills_requirements__c, Dossier_item_definition__r.Assign_to__c
            FROM Dossier_item_applicability__c
            WHERE Is_active__c = true
            AND (Dossier_item_definition__r.Renew_on__c = :DossierDomain.RENEW_ON_PLACEMENT_EXTENSION
            OR Dossier_item_definition__r.Renew_on__c = :DossierDomain.RENEW_ON_PLACEMENT_EXTENSION_IF_EXPIRED)
        ];
    }

    public List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForExpiration() {
        return [
            SELECT Id, Customer__c, Vendor_type__c, Placement__c, Dossier_item_definition__c, Dossier_item_definition__r.Required_for_every__c,
            Applies_to__c, Creation_criteria__c, Renewal_criteria__c, Renewal_is_conditional__c, 
            Dossier_item_definition__r.Fulfills_requirements__c, Dossier_item_definition__r.Assign_to__c
            FROM Dossier_item_applicability__c
            WHERE Is_active__c = true
            AND Dossier_item_definition__r.Renew_on__c = :DossierDomain.RENEW_ON_EXPIRATION
        ];
    }
}