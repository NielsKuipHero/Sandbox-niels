@isTest
private class UserInfoControllerTest {
    
    @isTest
    static void testGetCurrentUser() {
        // Create test user using TestDataFactory's getSimpleUser method
        User testUser = TestDataFactory.getSimpleUser();
        insert testUser;
        
        Test.startTest();
        System.runAs(testUser) {
            // Call the method
            User result = UserInfoController.getCurrentUser();
            
            // Verify the results
            System.assertNotEquals(null, result, 'User should not be null');
            System.assertEquals(testUser.Id, result.Id, 'Should return the current user');
        }
        Test.stopTest();
    }
}