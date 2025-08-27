public with sharing class PlacementController {
    // @AuraEnabled
    // public static Placement__c getPlacementDetails(Id placementId) {
    //     return [
    //         SELECT Id, Name, Contract_manager__c, Administration__c, Start_date__c, Expected_end_date__c, 
    //                Location_of_the_job__c, Status__c, Customer__c, Vendor__c,
    //                General_ledger_account__c, Maximum_liability__c, Penalty_1__c, Penalty_2__c,
    //                Term_of_notice__c, Sales_rate__c, Function_professional__c, Assignment_description__c,
    //                Candidate__c, Office__c, Purchase_rate__c, Hours__c,
    //                Hours_per_week_textual__c, Vendor__r.G_account__c,
    //                Vendor__r.Address__City__s, Vendor__r.Address__CountryCode__s, 
    //                Vendor__r.Address__PostalCode__s, Vendor__r.Address__Street__s,
    //                Vendor__r.NEN_code__c, Vendor__r.VAT_id__c, Vendor__r.CoC_number__c,
    //                Customer__r.Address__City__s, Customer__r.Address__CountryCode__s,
    //                Customer__r.Address__PostalCode__s, Customer__r.Address__Street__s,
    //                Customer_signatory__c, Customer_signatory__r.Name,
    //                Customer_agreement_approver__c, Customer_agreement_approver__r.Name,
    //                Vendor_signatory__c, Vendor_signatory__r.Name,
    //                Vendor_agreement_approver__c, Vendor_agreement_approver__r.Name,
    //                Phase__c
    //         FROM Placement__c 
    //         WHERE Id = :placementId 
    //         WITH SECURITY_ENFORCED
    //         LIMIT 1
    //     ];
    // }
  
    @AuraEnabled
    public static List<Agreement__c> getExistingAgreements(Id placementId) {
        return [
            SELECT Id, Name, Type__c, CreatedDate, Start_date__c, End_date__c, 
            Active__c, Hours_specification__c, Hours__c, Min_hours__c, Max_hours__c,
            Rate__c, Extension_of__c
            FROM Agreement__c 
            WHERE Placement__c = :placementId
            // WITH SECURITY_ENFORCED
        ];
    }
      
    @AuraEnabled
    public static Agreement__c getAgreementDetails(Id agreementId) {    
        return [
            SELECT Id, Type__c, Contract_manager__c, Administration__c, 
                   Start_date__c, End_date__c, Location_of_the_job__c,
                   Maximum_liability__c, Penalty_1__c, Penalty_2__c, Term_of_notice__c, Rate__c,
                   Function_professional__c, Assignment_description__c,
                   Third_party_signatory__c, Third_party__c, Third_party_agreement_approver__c
            FROM Agreement__c 
            WHERE Id = :agreementId
            // WITH SECURITY_ENFORCED
            LIMIT 1               
        ];
    }

    @AuraEnabled
    public static Map<String, String> getPlacementAccounts(Id placementId) {
        Placement__c placement = [
            SELECT Id, Vendor__c, Customer__c 
            FROM Placement__c 
            WHERE Id = :placementId
        ];
        return new Map<String, String>{
            'vendor' => placement.Vendor__c,
            'customer' => placement.Customer__c
        };
    }

    @AuraEnabled(cacheable=true)
    public static List<Placement__c> getPlacementAgreements(Id placementId) {
        return [
            SELECT Id, Start_date__c, Expected_end_date__c, 
                (SELECT Id, Name, Type__c, Start_date__c, End_date__c, Status__c, CreatedDate, Active__c,
                Hours_specification__c, Hours__c, Min_hours__c, Max_hours__c, Rate__c,
                Extension_of__c, Start_date_extension__c, Hero_premium_fee__c, Rate_before_offsets__c
                FROM AgreementsToPlacement__r
                ORDER BY Start_date__c DESC)
            FROM Placement__c
            WHERE Id = :placementId
        ];
    }
}