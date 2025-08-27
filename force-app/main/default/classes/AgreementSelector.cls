public interface AgreementSelector {
    List<Agreement__c> getActiveAgreementsByPlacementId(Id placementId);
    List<Agreement__c> getAgreementsById(Set<Id> agreementIds);
    List<AggregateResult> getLatestExpiryDatesByTypeByPlacementIds(Set<Id> placementIds);
    List<Agreement__c> getAgreementsByTypeByPlacementIdsOrderedByEndDateDesc(Set<Id> placementIds);

    void insertAgreements(List<Agreement__c> agreements);
    void updateAgreements(List<Agreement__c> agreements);
}