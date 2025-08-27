@isTest(SeeAllData=false)
private class UserProvisioningServiceTest {

    @testSetup
    static void setupTestData() {
        // Create common Account and Contact via TestDataFactory
        Account acct = TestDataFactory.getSimpleAccount();
        insert acct;
        
        Contact con = TestDataFactory.getSimpleContact(acct.Id);
        con.FirstName = 'Test'; // Added first name as this is misisng in TestDataFactory
        con.Email = String.isNotBlank(con.Email) ? con.Email : 'test.' + Datetime.now().getTime() + '@hero.eu';
        insert con;
        
        // Make sure a UserTypeMapping__mdt record for 'CCP' exists in the org with Profile_Name__c = 'Customer Community Plus User'.
        // CMDT records cannot be inserted in tests; ensure this metadata is deployed in your org before running tests.
    }

    // Helper to fetch a Profile by name
    private static Profile getProfileByName(String profileName) {
        return [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];
    }
    
    @isTest
    static void testProvisionUser_Success() {
        // Retrieve the Contact
        Contact testCon = [SELECT Id, FirstName, LastName, Email FROM Contact LIMIT 1];
        String userType = 'Professional';
        Profile expectedProfile = getProfileByName('Professional Portal Plus');
        
        Test.startTest();
            User createdUser = UserProvisioningService.provisionUser(testCon.Id, userType);
        Test.stopTest();
        
        // Verify user was created and fields are set correctly
        System.assertNotEquals(null, createdUser.Id, 'User should have been inserted');
        System.assertEquals(testCon.Id, createdUser.ContactId, 'ContactId must match');
        System.assertEquals(testCon.Email, createdUser.Email, 'Email should propagate');
        System.assertEquals(expectedProfile.Id, createdUser.ProfileId, 'Correct profile assigned');
        
        // Username pattern: First.Last@my.hero.eu
        String expectedUsername = testCon.FirstName + '.' + testCon.LastName + '@my.hero.eu';
        System.assertEquals(
            expectedUsername.toLowerCase(),
            createdUser.Username.toLowerCase(),
            'Username should follow the expected pattern'
        );
        
        // Alias: up to 3 chars of each name, lowercase, max 8 chars
        String f3 = testCon.FirstName.substring(0, Math.min(3, testCon.FirstName.length())).toLowerCase();
        String l3 = testCon.LastName .substring(0, Math.min(3, testCon.LastName.length())).toLowerCase();
        String expectedAlias = (f3 + l3);
        if (expectedAlias.length() > 8) expectedAlias = expectedAlias.substring(0, 8);
        System.assertEquals(expectedAlias, createdUser.Alias, 'Alias must be built correctly');
        
        // Default locale & timezone
        System.assertEquals('Europe/Amsterdam', createdUser.TimeZoneSidKey);
        System.assertEquals('nl_NL', createdUser.LocaleSidKey);
        System.assertEquals('UTF-8', createdUser.EmailEncodingKey);
        System.assertEquals('nl_NL', createdUser.LanguageLocaleKey);
    }
    
    @isTest
    static void testProvisionUser_NullUserType() {
        Contact testCon = [SELECT Id FROM Contact LIMIT 1];
        
        try {
            Test.startTest();
                UserProvisioningService.provisionUser(testCon.Id, null);
            Test.stopTest();
            System.assert(false, 'Expected UserProvisioningException for null userType');
        } catch (UserProvisioningService.UserProvisioningException e) {
            System.assertEquals('User Type is required.', e.getMessage());
        }
    }
    
    @isTest
    static void testProvisionUser_InvalidUserType() {
        Contact testCon = [SELECT Id FROM Contact LIMIT 1];
        String invalidType = 'INVALID';
        
        try {
            Test.startTest();
                UserProvisioningService.provisionUser(testCon.Id, invalidType);
            Test.stopTest();
            System.assert(false, 'Expected UserProvisioningException for invalid userType');
        } catch (UserProvisioningService.UserProvisioningException e) {
            System.assertEquals(
                'User Type not valid. Check UserTypeMapping custom metadata',
                e.getMessage()
            );
        }
    }


    @isTest
    static void testProvisionUser_DuplicateUsername() {
        // Simulate DmlException by attempting to provision the same user twice
        Contact testCon = [SELECT Id FROM Contact LIMIT 1];
        String userType = 'Professional';
        // First insertion succeeds
        Test.startTest();
            User firstUser = UserProvisioningService.provisionUser(testCon.Id, userType);
        Test.stopTest();
        
        // Second insertion should throw via catch block
        try {
            UserProvisioningService.provisionUser(testCon.Id, userType);
            System.assert(false, 'Expected UserProvisioningException for duplicate username');
        } catch (UserProvisioningService.UserProvisioningException e) {
            System.assert(
                e.getMessage().startsWith('Error provisioning portal user:'),
                'Expected provisioning error message, got: ' + e.getMessage()
            );
        }
    }

}