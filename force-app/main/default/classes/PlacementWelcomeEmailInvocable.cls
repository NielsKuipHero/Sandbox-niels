public with sharing class PlacementWelcomeEmailInvocable {
    
    /**
     * Wrapper for Flow / Process Builder input
     */
    public class Request {
        @InvocableVariable(
            label='Placement IDs'
            description='Collection of Placement record IDs to resend welcome emails for'
            required=true
        )
        public List<Id> placementIds;
    }

    /**
     * Invocable entry point for Flow / Process Builder
     */
    @InvocableMethod(
        label='Resend Welcome Email for Placements'
        description='Resends welcome emails for the specified Placement records'
    )
    public static void resendWelcomeEmails(List<Request> requests) {
        // Collect all placement IDs from requests
        Set<Id> allPlacementIds = new Set<Id>();
        for (Request req : requests) {
            if (req.placementIds != null) {
                allPlacementIds.addAll(req.placementIds);
            }
        }
        
        // Early return if no placement IDs provided
        if (allPlacementIds.isEmpty()) {
            return;
        }

        try {
            // Query placements with required fields for email service
            List<Placement__c> placements = [
                SELECT Id, Vendor_contact__c, Placement_vendor_relation__c
                FROM Placement__c 
                WHERE Id IN :allPlacementIds
                AND Vendor_contact__c != null
            ];

            // Filter out placements without vendor contacts
            if (placements.isEmpty()) {
                throw new PlacementWelcomeEmailException('No valid placements found with vendor contacts for the provided IDs.');
            }

            // Use the existing service to send welcome emails
            PlacementEmailService emailService = PlacementServiceManager.getInstance().getPlacementEmailService();
            emailService.sendWelcomeEmail(placements);

        } catch (Exception e) {
            // Provide flow-friendly error message
            throw new PlacementWelcomeEmailException('Failed to send welcome emails: ' + e.getMessage());
        }
    }

    /**
     * Custom exception for flow-friendly error handling
     */
    public class PlacementWelcomeEmailException extends Exception {}
}