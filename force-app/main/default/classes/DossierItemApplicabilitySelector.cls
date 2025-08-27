public interface DossierItemApplicabilitySelector {
    List<Dossier_item_applicability__c> getAllDossierItemApplicabilities();
    List<Dossier_item_applicability__c> getOnboardingDossierItemApplicabilities(String requiredForEveryString);
    List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForNewPlacement();
    List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForContractRenewal();
    List<Dossier_item_applicability__c> getDossierItemApplicabilitiesForExpiration();
}