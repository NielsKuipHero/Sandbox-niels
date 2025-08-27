public with sharing class PlacementFunctions {

    public class CandidateCreationSummary {
        @AuraEnabled
        public Integer licensesAvailable { get; set; }
        @AuraEnabled
        public Id candidateId { get; set; }
        @AuraEnabled
        public Id vendorId { get; set; }
        @AuraEnabled
        public String vendorType { get; set; }
        @AuraEnabled
        public String candidateEmail { get; set; }
        @AuraEnabled
        public List<String> errors { get; set; }
        @AuraEnabled
        public Boolean isValid { get; set; }
        @AuraEnabled
        public Boolean hasAccessToPortal { get; set; }
    }

    @AuraEnabled(cacheable=true)
    public static CandidateCreationSummary getCandidateCreationSummary(Id placementId) {
        if (String.isBlank(placementId)) {
            return null;
        }
        CandidateCreationSummary summary = new CandidateCreationSummary();
        summary.licensesAvailable = [SELECT TotalLicenses FROM UserLicense WHERE MasterLabel = 'Customer Community Login'].TotalLicenses;

        cxsrec__Placement__c placement = [
            SELECT cxsrec__Candidate__c, cxsrec__Candidate__r.cxsrec__E_mail_address__c, 
            Inkooprelatie__c, Inkooprelatie__r.Type__c, cxsrec__Candidate__r.Has_access_to_portal__c
            FROM cxsrec__Placement__c
            WHERE Id = :placementId
        ];
        summary.candidateId = placement.cxsrec__Candidate__c;
        summary.vendorId = placement.Inkooprelatie__c;
        summary.vendorType = placement.Inkooprelatie__r?.Type__c;
        summary.candidateEmail = placement.cxsrec__Candidate__r?.cxsrec__E_mail_address__c;
        summary.hasAccessToPortal = (placement.cxsrec__Candidate__r?.Has_access_to_portal__c) ?? false;
        summary.errors = getErrors(summary);
        summary.isValid = summary.errors.isEmpty();
        return summary;
    }

    private static List<String> getErrors(CandidateCreationSummary summary) {
        List<String> errors = new List<String>();
        
        if (summary.licensesAvailable == 0) {
            errors.add(System.Label.No_licenses_available);
        }
        if (String.isBlank(summary.candidateId)) {
            errors.add(System.Label.Candidate_is_required);
        }
        if (String.isBlank(summary.vendorId)) {
            errors.add(System.Label.Vendor_is_required);
        }
        if (String.isBlank(summary.candidateEmail)) {
            errors.add(System.Label.Candidate_email_is_required);
        }
        if (summary.vendorType == 'Vendor') {
            errors.add(System.Label.Vendor_is_not_an_independent_contractor);
        }
        if (summary.hasAccessToPortal == true) {
            errors.add(System.Label.Candidate_already_has_access_to_portal);
        }
        return errors;
    }
}