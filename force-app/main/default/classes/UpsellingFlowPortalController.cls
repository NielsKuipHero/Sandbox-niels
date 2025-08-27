public without sharing class UpsellingFlowPortalController {
    @AuraEnabled(cacheable=true)
    public static Boolean hasPlacementsForUpsell(Id userId) {
        if (userId == null) return false;
        // Query for the user's ContactId
        User u = [SELECT ContactId FROM User WHERE Id = :userId LIMIT 1];
        if (u.ContactId == null) return false;
        return [SELECT Id FROM Placement__c WHERE Vendor_contact__c = :u.ContactId AND Hero_premium__c = null LIMIT 1].size() > 0;
    }
}