/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class UserFunctionsTest {

    @TestSetup
    static void setup() {
        UserRole adminRole = [SELECT Id FROM UserRole WHERE Name = 'Admin user' LIMIT 1];
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User adminUser = new User(
            FirstName = 'Admin',
            LastName = 'User',
            Email = 'admin.user@example.com.invalid',
            Username = 'admin.user@example.com.invalid',
            ProfileId = adminProfile.Id,
            UserRoleId = adminRole.Id,
            Alias = 'AU',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );

        insert adminUser;

        Id psgId = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'Professional_permissions' LIMIT 1].Id;

        Test.calculatePermissionSetGroup(psgId);
    }

    @isTest
    static void testCreateProfessionalUserFromContact() {
        // Create test data
        List<Contact> contacts = new List<Contact>();

        User adminUser = [SELECT Id FROM User WHERE Email = 'admin.user@example.com.invalid' LIMIT 1];

        System.runAs(adminUser) {
            Account account = new Account(Name = 'Test Account');
            insert account;
        }

        Account account = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];

        contacts.add(new Contact(
            FirstName = 'John', 
            LastName = 'Doe', 
            Email = 'john.doe@example.com', 
            AccountId = account.Id));
        contacts.add(new Contact(FirstName = 'Jane', LastName = 'Smith', Email = 'jane.smith@example.com', AccountId = account.Id));
        insert contacts;


        Test.startTest();
        List<User> users = UserFunctions.createProfessionalUserFromContact(contacts);
        Test.stopTest();

        System.assertEquals(2, users.size(), 'Two users should have been created.');

        for (User u : users) {
            Contact c = contacts.get(users.indexOf(u));
            System.assertEquals(c.Id, u.ContactId, 'ContactId should match.');
            System.assertEquals(c.Email, u.Email, 'Email should match.');
            System.assertEquals(c.FirstName, u.FirstName, 'FirstName should match.');
            System.assertEquals(c.LastName, u.LastName, 'LastName should match.');
            System.assertEquals(c.FirstName.substring(0, 1) + c.LastName.substring(0, 1), u.Alias, 'Alias should match.');
            System.assertEquals(c.Email, u.Username, 'Username should match.');
            System.assertEquals('Professional login', [SELECT Name FROM Profile WHERE Id = :u.ProfileId].Name, 'Profile should be Professional login.');
        }
    }

    // @isTest
    // static void testGetGroupMembers() {
    //     List<User> users = new List<User>();
    //     User adminUser = [SELECT Id FROM User WHERE Email = 'admin.user@example.com.invalid' LIMIT 1];
        
    //     System.runAs(adminUser) {
    //         Profile contractsProfile = [SELECT Id FROM Profile WHERE Name = 'Contractmedewerker' LIMIT 1];
            
    //         users.add(TestDataFactory.getContractsUser('john.doe@example.com.invalid' + String.valueOf(Math.random())));
    //         users.add(TestDataFactory.getContractsUser('jane.smith@example.com.invalid' + String.valueOf(Math.random())));

    //         Test.startTest();
    //         UserFunctions.createGroupsAndPermissionSets(users);
    //         Test.stopTest();
    //     }

    //     Set<Id> userIds = DeveloperUtils.getIdFieldSet(users, 'Id');
    //     System.debug('userIds: ' + userIds);
    //     Id groupId = [SELECT Id FROM Group WHERE DeveloperName = 'Contracts_agents' AND Type = 'Regular' LIMIT 1].Id;
    //     List<GroupMember> groupMembers = [
    //         SELECT Id, GroupId, UserOrGroupId 
    //         FROM GroupMember 
    //         WHERE GroupId = :groupId AND UserOrGroupId IN :userIds];
    //     System.assertEquals(2, groupMembers.size(), 'Two group members should have been created.');

    //     Id expectedGroupId = [SELECT Id FROM Group WHERE DeveloperName = 'Contracts_agents' AND Type = 'Regular' LIMIT 1].Id;
    //     for (GroupMember gm : groupMembers) {
    //         System.assert(userIds.contains(gm.UserOrGroupId), 'UserOrGroupId should match one of the test users.');
    //         System.assertEquals(expectedGroupId, gm.GroupId, 'GroupId should match the expected group.');
    //     }
    // }
}