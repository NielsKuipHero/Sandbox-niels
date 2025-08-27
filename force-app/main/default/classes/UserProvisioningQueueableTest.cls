@isTest(SeeAllData=false)
public class UserProvisioningQueueableTest {

    @testSetup
    static void setupTestData() {
        // Create baseline Account and Contact
        Account acct = TestDataFactory.getSimpleAccount();
        insert acct;
        
        Contact con = TestDataFactory.getSimpleContact(acct.Id);
        con.FirstName = 'Test';
        con.Email = String.isNotBlank(con.Email)
                    ? con.Email
                    : 'test.' + Datetime.now().getTime() + '@hero.eu';
        insert con;
        
        // Ensure your UserTypeMapping__mdt records (e.g. 'Professional') exist in metadata
    }
    
    /**
     * Scenario 1: valid userType -> queueable should create a User
     * and no Log__c should be inserted.
     */
    @isTest
    static void testQueueable_Success() {
        Contact testCon = [SELECT Id FROM Contact LIMIT 1];
        String userType = 'Professional';
        
        Test.startTest();
            System.enqueueJob(
                new UserProvisioningQueueable(testCon.Id, userType)
            );
        Test.stopTest();
        
        // Verify a User was created for that Contact
        User createdUser = [
            SELECT Id, ContactId
            FROM User
            WHERE ContactId = :testCon.Id
            LIMIT 1
        ];
        System.assertNotEquals(
            null,
            createdUser,
            'UserProvisioningQueueable should insert a User for a valid userType.'
        );
        System.assertEquals(
            testCon.Id,
            createdUser.ContactId,
            'The created User must be linked to the correct Contact.'
        );
        
        // And no failure log should exist
        Integer logCount = [
            SELECT count()
            FROM Log__c
            WHERE Record_Id__c = :String.valueOf(testCon.Id)
        ];
        System.assertEquals(
            0,
            logCount,
            'No Log__c should be created when provisioning succeeds.'
        );
    }
    
    /**
     * Scenario 2: invalid userType -> provisionUser throws,
     * finalizer should insert one Log__c with Status__c = 'Failed'.
     */
    @isTest
    static void testQueueable_Failure() {
        Contact testCon = [SELECT Id FROM Contact LIMIT 1];
        String badType = 'NOT_A_TYPE';
        Exception caughtEx;
        
        Test.startTest();
            System.enqueueJob(
                new UserProvisioningQueueable(testCon.Id, badType)
            );
            // StopTest will run the queueable + finalizer, then rethrow the exception.
            try {
                Test.stopTest();
                System.assert(false, 'Expected a UserProvisioningException to be thrown');
            } catch (UserProvisioningService.UserProvisioningException e) {
                caughtEx = e;
            }
        // outside startTest/stopTest
        
        // Confirm we caught the expected exception
        System.assertNotEquals(
            null,
            caughtEx,
            'The provisioning exception should have been thrown.'
        );
        System.assertEquals(
            'User Type not valid. Check UserTypeMapping custom metadata',
            caughtEx.getMessage()
        );
        
        // Verify that exactly one Log__c was created
        List<Log__c> logs = [
            SELECT Operation__c,
                   Record_Id__c,
                   Status__c,
                   Error_Message__c
              FROM Log__c
             WHERE Record_Id__c = :String.valueOf(testCon.Id)
        ];
        System.assertEquals(
            1,
            logs.size(),
            'Finalizer should insert exactly one Log__c on failure.'
        );
        
        Log__c logEntry = logs[0];
        System.assertEquals(
            'User Provisioning',
            logEntry.Operation__c,
            'Operation__c should be "User Provisioning".'
        );
        System.assertEquals(
            String.valueOf(testCon.Id),
            logEntry.Record_Id__c,
            'Record_Id__c should match the Contact Id.'
        );
        System.assertEquals(
            'Failed',
            logEntry.Status__c,
            'Status__c should be "Failed".'
        );
        System.assert(
            logEntry.Error_Message__c.contains('User Type not valid'),
            'Error_Message__c should indicate the invalid user type.'
        );
    }
}