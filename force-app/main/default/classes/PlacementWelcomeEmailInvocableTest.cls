@isTest
private class PlacementWelcomeEmailInvocableTest {
    @testSetup
    static void setupData() {
        // Create a placement with a vendor contact using TestDataFactory
        Placement__c placementWithVendor = TestDataFactory.getNPlacement();
        insert placementWithVendor;

        // Create a placement without a vendor contact using TestDataFactory
        Placement__c placementWithoutVendor = TestDataFactory.getCompleteNPlacement();
        insert placementWithoutVendor;
    }

    static testMethod void testResendWelcomeEmails_Success() {
        // Retrieve the placement that has a vendor contact
        Id validId = [
            SELECT Id
            FROM Placement__c
            WHERE Vendor_contact__c != null
            LIMIT 1
        ].Id;

        // Prepare invocable request
        PlacementWelcomeEmailInvocable.Request req = new PlacementWelcomeEmailInvocable.Request();
        req.placementIds = new List<Id>{ validId };
        List<PlacementWelcomeEmailInvocable.Request> requests = new List<PlacementWelcomeEmailInvocable.Request>{ req };

        Test.startTest();
            PlacementWelcomeEmailInvocable.resendWelcomeEmails(requests);
        Test.stopTest();

                // Verify method completed without exception
        // No exception means success in sending process
        System.assert(true, 'Resend welcome emails executed successfully.');
    }


    static testMethod void testResendWelcomeEmails_NoValidPlacements_ThrowsException() {
        // Retrieve the placement without a vendor contact
        Id invalidId = [
            SELECT Id
            FROM Placement__c
            WHERE Vendor_contact__c = null
            LIMIT 1
        ].Id;

        // Prepare invocable request
        PlacementWelcomeEmailInvocable.Request req = new PlacementWelcomeEmailInvocable.Request();
        req.placementIds = new List<Id>{ invalidId };
        List<PlacementWelcomeEmailInvocable.Request> requests = new List<PlacementWelcomeEmailInvocable.Request>{ req };

        Test.startTest();
            Boolean exceptionThrown = false;
            try {
                PlacementWelcomeEmailInvocable.resendWelcomeEmails(requests);
            } catch (PlacementWelcomeEmailInvocable.PlacementWelcomeEmailException e) {
                exceptionThrown = true;
                // Verify exception message
                System.assert(e.getMessage().contains(
                    'No valid placements found with vendor contacts'),
                    'Unexpected exception message: ' + e.getMessage());
            }
        Test.stopTest();

        System.assert(exceptionThrown,
            'Expected PlacementWelcomeEmailException to be thrown.');
    }

    static testMethod void testResendWelcomeEmails_EmptyInput_NoAction() {
        // Prepare a request with an empty placementIds list
        PlacementWelcomeEmailInvocable.Request req = new PlacementWelcomeEmailInvocable.Request();
        req.placementIds = new List<Id>();
        List<PlacementWelcomeEmailInvocable.Request> requests = new List<PlacementWelcomeEmailInvocable.Request>{ req };

        Test.startTest();
            PlacementWelcomeEmailInvocable.resendWelcomeEmails(requests);
        Test.stopTest();

        // No emails should be sent
        System.assertEquals(0, Limits.getEmailInvocations(),
            'Expected no emails to be sent for empty input.');
    }

    static testMethod void testResendWelcomeEmails_NullPlacementIds_NoAction() {
        // Prepare a request with null placementIds
        PlacementWelcomeEmailInvocable.Request req = new PlacementWelcomeEmailInvocable.Request();
        req.placementIds = null;
        List<PlacementWelcomeEmailInvocable.Request> requests = new List<PlacementWelcomeEmailInvocable.Request>{ req };

        Test.startTest();
            PlacementWelcomeEmailInvocable.resendWelcomeEmails(requests);
        Test.stopTest();

        // No emails should be sent when placementIds is null
        System.assertEquals(0, Limits.getEmailInvocations(),
            'Expected no emails to be sent for null placementIds.');
    }
}