@IsTest
private class SharingServiceTest {
    @IsTest
    static void testShareAccountWithTypedConfig() {
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account for Sharing'
        );
        User testUser = new User(
            Id = fflib_IDGenerator.generate(User.SObjectType),
            LastName = 'Testing'
        );
        
        Test.startTest();
        
        SharingService.AccountShareConfig accountConfig = new SharingService.AccountShareConfig('None', 'None');
        
        SharingService.SharingConfig config = new SharingService.SharingConfig(
            Account.class,
            SharingService.AccessLevel.READ,
            'Manual',
            accountConfig
        );
        
        Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
            testAccount.Id => new Set<Id>{ testUser.Id }
        };
        
        List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, config);
        
        System.assertEquals(1, shares.size(), 'There should be exactly one manual share record');
        System.assertEquals('Read', shares[0].AccountAccessLevel, 'Access level should be Read');
        System.assertEquals('None', shares[0].CaseAccessLevel, 'Case access level should be None');
        System.assertEquals('None', shares[0].OpportunityAccessLevel, 'Opportunity access level should be None');
        
        Test.stopTest();
    }
    
    @IsTest
    static void testShareAccountWithCustomFields() {
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account for Sharing'
        );
        User testUser = new User(
            Id = fflib_IDGenerator.generate(User.SObjectType),
            LastName = 'Testing'
        );
        
        Test.startTest();
        
        SharingService.AccountShareConfig accountConfig = new SharingService.AccountShareConfig('Edit', 'Edit');
        
        SharingService.SharingConfig config = new SharingService.SharingConfig(
            Account.class,
            SharingService.AccessLevel.EDIT,
            'Manual',
            accountConfig
        );
        
        Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
            testAccount.Id => new Set<Id>{ testUser.Id }
        };
        
        List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, config);
        
        System.assertEquals(1, shares.size(), 'There should be exactly one manual share record');
        System.assertEquals('Edit', shares[0].AccountAccessLevel, 'Account access level should be Edit');
        System.assertEquals('Edit', shares[0].CaseAccessLevel, 'Case access level should be Edit');
        System.assertEquals('Edit', shares[0].OpportunityAccessLevel, 'Opportunity access level should be Edit');
        
        Test.stopTest();
    }
    
    @IsTest
    static void testShareAccountWithoutRequiredFields() {
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account for Sharing'
        );
        User testUser = new User(
            Id = fflib_IDGenerator.generate(User.SObjectType),
            LastName = 'Testing'
        );
        
        Test.startTest();
        
        SharingService.SharingConfig config = new SharingService.SharingConfig(
            Account.class,
            SharingService.AccessLevel.EDIT,
            'Manual'
        );
        
        Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
            testAccount.Id => new Set<Id>{ testUser.Id }
        };
        
        try {
            List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, config);
            System.assert(false, 'Should have thrown an exception for missing required fields');
        } catch (SharingService.SharingException e) {
            System.assert(e.getMessage().contains('Missing required fields for AccountShare'), 
                         'Exception should mention missing required fields');
            System.assert(e.getMessage().contains('CaseAccessLevel') && e.getMessage().contains('OpportunityAccessLevel'), 
                         'Exception should list the missing fields');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testShareAccountMultipleRecordsMultipleUsers() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 3; i++) {
            accounts.add(new Account(
                Id = fflib_IDGenerator.generate(Account.SObjectType),
                Name = 'Test Account ' + i
            ));
        }
        
        List<User> users = new List<User>();
        
        for (Integer i = 0; i < 2; i++) {
            users.add(new User(
                Id = fflib_IDGenerator.generate(User.SObjectType),
                Alias = 'tst' + i,
                Email = 'testuser' + i + '@example.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'Testing' + i,
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = fflib_IDGenerator.generate(Profile.SObjectType),
                TimeZoneSidKey = 'America/Los_Angeles',
                UserName = 'testuser' + i + DateTime.now().getTime() + '@example.com'
            ));
        }
        
        Test.startTest();
        
        SharingService.AccountShareConfig accountConfig = new SharingService.AccountShareConfig('None', 'None');
        
        SharingService.SharingConfig config = new SharingService.SharingConfig(
            Account.class,
            SharingService.AccessLevel.EDIT,
            'Manual',
            accountConfig
        );
        
        Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>();
        for (Account acc : accounts) {
            recipientIdsByRecordId.put(acc.Id, new Set<Id>());
            for (User u : users) {
                recipientIdsByRecordId.get(acc.Id).add(u.Id);
            }
        }
        
        List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, config);
        
        System.assertEquals(6, shares.size(), 'There should be 6 manual share records');
        
        for (AccountShare share : shares) {
            System.assertEquals('Edit', share.AccountAccessLevel, 'Access level should be Edit');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testDeleteShares() {
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account for Sharing'
        );
        User testUser = new User(
            Id = fflib_IDGenerator.generate(User.SObjectType),
            LastName = 'Testing'
        );
        
        SharingService.AccountShareConfig accountConfig = new SharingService.AccountShareConfig('None', 'None');
        
        SharingService.SharingConfig config = new SharingService.SharingConfig(
            Account.class,
            SharingService.AccessLevel.READ,
            'Manual',
            accountConfig
        );
        
        Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
            testAccount.Id => new Set<Id>{ testUser.Id }
        };
        
        List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, config);

        System.assertEquals(1, shares.size(), 'Share should have been created');
        
        Test.startTest();
        SObjectSelectorImplMock mock = new SObjectSelectorImplMock(shares);
        SelectorManager.getInstance().setSObjectSelector(mock);
        
        SharingService.deleteShares(
            new List<Id>{ testAccount.Id },
            new List<Id>{ testUser.Id },
            config
        );
        
        System.assertEquals(1, mock.dmlTracker.recordsDeleted, 'Share should have been deleted');
        Test.stopTest();
    }
    
    @IsTest
    static void testSharingConfigValidation() {
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account for Sharing'
        );
        User testUser = new User(
            Id = fflib_IDGenerator.generate(User.SObjectType),
            LastName = 'Testing'
        );
        
        Test.startTest();
        
        try {
            SharingService.SharingConfig invalidConfig = new SharingService.SharingConfig(
                Account.class,
                null,
                'Manual'
            );
            
            Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
                testAccount.Id => new Set<Id>{ testUser.Id }
            };
            
            List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, invalidConfig);
            
            System.assert(false, 'Should have thrown an exception for null AccessLevel');
        } catch (SharingService.SharingException e) {
            System.assert(e.getMessage().contains('Access level is required'), 
                         'Exception should mention required access level');
        }
        
        try {
            SharingService.SharingConfig invalidConfig = new SharingService.SharingConfig(
                Account.class,
                SharingService.AccessLevel.READ,
                ''
            );
            
            Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
                testAccount.Id => new Set<Id>{ testUser.Id }
            };
            
            List<AccountShare> shares = (List<AccountShare>) SharingService.getShares(recipientIdsByRecordId, invalidConfig);
            
            System.assert(false, 'Should have thrown an exception for blank sharing reason');
        } catch (SharingService.SharingException e) {
            System.assert(e.getMessage().contains('Sharing reason is required'), 
                         'Exception should mention required sharing reason');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testShareCustomObject() {
        Timesheet__c customObj = new Timesheet__c(
            Id = fflib_IDGenerator.generate(Timesheet__c.SObjectType)
        );
        
        User testUser = new User(
            Id = fflib_IDGenerator.generate(User.SObjectType)
        );
        
        Test.startTest();
        
        SharingService.SharingConfig config = new SharingService.SharingConfig(
            Timesheet__c.class,
            SharingService.AccessLevel.READ,
            'Manual'
        );
        
        Map<Id, Set<Id>> recipientIdsByRecordId = new Map<Id, Set<Id>>{
            customObj.Id => new Set<Id>{ testUser.Id }
        };
        
        List<Timesheet__Share> shares = (List<Timesheet__Share>) SharingService.getShares(recipientIdsByRecordId, config);

        System.assertEquals(1, shares.size(), 'There should be exactly one manual share record');
        System.assertEquals('Read', shares[0].AccessLevel, 'Access level should be Read');
        
        Test.stopTest();
    }
}