public with sharing class AgreementSelectorImpl implements AgreementSelector {
    public AgreementSelectorImpl() {

    }

    public List<Agreement__c> getActiveAgreementsByPlacementId(Id placementId) {
        return [
            SELECT Id, Name, Status__c, Hours__c, Hours_specification__c, 
            Start_date__c, Rate__c,
            Type__c
            FROM Agreement__c
            WHERE Placement__c = :placementId
            AND Active__c = true
        ];
    }

    public List<Agreement__c> getAgreementsById(Set<Id> agreementIds) {
        return [
            SELECT Id, Additional_clauses__c, Type__c, 
            Third_party_signatory__c, Third_party__c, Third_party_agreement_approver__c
            FROM Agreement__c
            WHERE Id IN :agreementIds
        ];
    }

    public List<AggregateResult> getLatestExpiryDatesByTypeByPlacementIds(Set<Id> placementIds) {
        return [
            SELECT Type__c, MAX(End_date__c) latestEndDate
            FROM Agreement__c
            WHERE Placement__c IN :placementIds
            AND Status__c = :AgreementConstants.STATUS_SIGNED
            AND End_date__c != null
            GROUP BY Placement__c, Type__c
            HAVING MAX(End_date__c) != null
        ];
    }

    public List<Agreement__c> getAgreementsByTypeByPlacementIdsOrderedByEndDateDesc(Set<Id> placementIds) {
        return [
            SELECT Id, Type__c, End_date__c, Status__c, Placement__c
            FROM Agreement__c
            WHERE Placement__c IN :placementIds
            AND End_date__c != null
            ORDER BY End_date__c DESC
        ];
    }

    public void insertAgreements(List<Agreement__c> agreements) {
        insert agreements;
    }

    public void updateAgreements(List<Agreement__c> agreements) {
        update agreements;
    }
}