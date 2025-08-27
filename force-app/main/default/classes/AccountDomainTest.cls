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
private class AccountDomainTest {
    @isTest
    static void testGetAccountsWithInheritance() {
        Account parent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Parent',
            ParentId = null,
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Prof_liability_min_incident_coverage__c = 1,
            Prof_liability_min_yearly_coverage__c = 2,
            Business_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_min_incident_coverage__c = 1,
            Business_liability_min_yearly_coverage__c = 2
        );

        Account child = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Child',
            ParentId = parent.Id,
            VAT_registration_number__c = '1234567890'
        );

        AccountDomain accountDomain = new AccountDomain(new Set<Id>{child.Id}, new AccountSelectorImplMock(new Map<Id, Account>{
            child.Id => child,
            parent.Id => parent
        }));

        Map<Id, Account> accountsById = accountDomain.getAccountsWithInheritance(new Set<String>(AccountConstants.accountSpecificFieldNames));
        Account result = accountsById.get(child.Id);

        System.assertEquals(parent.Prof_liability_insurance_required__c, result.Prof_liability_insurance_required__c);
        System.assertEquals(parent.Prof_liability_min_incident_coverage__c, result.Prof_liability_min_incident_coverage__c);
        System.assertEquals(parent.Prof_liability_min_yearly_coverage__c, result.Prof_liability_min_yearly_coverage__c);
        System.assertEquals(parent.Business_liability_insurance_required__c, result.Business_liability_insurance_required__c);
        System.assertEquals(parent.Business_liability_min_incident_coverage__c, result.Business_liability_min_incident_coverage__c);
        System.assertEquals(parent.Business_liability_min_yearly_coverage__c, result.Business_liability_min_yearly_coverage__c);
        System.assertEquals(child.Name, result.Name);
        System.assertEquals(child.VAT_registration_number__c, result.VAT_registration_number__c);
    }

    @isTest
    static void testGetAccountById() {
        Account parent1 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Parent 1',
            ParentId = null,
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Prof_liability_min_incident_coverage__c = 1,
            Prof_liability_min_yearly_coverage__c = 2,
            Business_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_min_incident_coverage__c = 1,
            Business_liability_min_yearly_coverage__c = 2
        );

        Account parent2 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Parent 2',
            ParentId = parent1.Id,
            Prof_liability_insurance_required__c = 'No',
            Prof_liability_min_incident_coverage__c = 3,
            Prof_liability_min_yearly_coverage__c = 4,
            VAT_registration_number__c = '1234567890'
        );

        Account child = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Child',
            ParentId = parent2.Id
        );

        AccountDomain accountDomain = new AccountDomain(new Set<Id>{child.Id}, new AccountSelectorImplMock(new Map<Id, Account>{
            child.Id => child,
            parent2.Id => parent2,
            parent1.Id => parent1
        }));

        Map<Id, Account> accountsById = accountDomain.getAccountsFromHierarchy();
        Account result = accountsById.get(child.Id);

        System.assertEquals(parent2.Prof_liability_insurance_required__c, result.Prof_liability_insurance_required__c);
        System.assertEquals(parent2.Prof_liability_min_incident_coverage__c, result.Prof_liability_min_incident_coverage__c);
        System.assertEquals(parent2.Prof_liability_min_yearly_coverage__c, result.Prof_liability_min_yearly_coverage__c);
        System.assertEquals(parent2.VAT_registration_number__c, result.VAT_registration_number__c);
        System.assertEquals(parent1.Business_liability_insurance_required__c, result.Business_liability_insurance_required__c);
        System.assertEquals(parent1.Business_liability_min_incident_coverage__c, result.Business_liability_min_incident_coverage__c);
        System.assertEquals(parent1.Business_liability_min_yearly_coverage__c, result.Business_liability_min_yearly_coverage__c);
    }

    @isTest
    static void testGetAccountByIdWithMultipleAccounts() {
        Account topParent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Top Parent',
            ParentId = null,
            Addendum__c = 'Yes',
            Maximum_liability__c = 1000000,
            Competition_clause_applicable__c = 'Yes'
        );
        
        Account midParent1 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Mid Parent 1',
            ParentId = topParent.Id,
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Prof_liability_min_incident_coverage__c = 5000000,
            Prof_liability_min_yearly_coverage__c = 10000000
        );
        
        
        Account child1 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Child 1',
            ParentId = midParent1.Id,
            VAT_registration_number__c = 'VAT12345'
        );
        
        Account child2 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Child 2',
            ParentId = topParent.Id,
            External_customer_system_portal__c = 'Portal System'
        );
        
        Set<Id> accountIds = new Set<Id>{child1.Id, child2.Id};
        AccountDomain accountDomain = new AccountDomain(accountIds, new AccountSelectorImplMock(new Map<Id, Account>{
            child1.Id => child1,
            child2.Id => child2,
            midParent1.Id => midParent1,
            topParent.Id => topParent
        }));
        
        Map<Id, Account> accountsById = accountDomain.getAccountsFromHierarchy();
        Account result1 = accountsById.get(child1.Id);
        System.assertEquals(midParent1.Prof_liability_insurance_required__c, result1.Prof_liability_insurance_required__c);
        System.assertEquals(midParent1.Prof_liability_min_incident_coverage__c, result1.Prof_liability_min_incident_coverage__c);
        System.assertEquals(midParent1.Prof_liability_min_yearly_coverage__c, result1.Prof_liability_min_yearly_coverage__c);
        System.assertEquals(child1.VAT_registration_number__c, result1.VAT_registration_number__c);
        System.assertEquals(topParent.Addendum__c, result1.Addendum__c);
        System.assertEquals(topParent.Maximum_liability__c, result1.Maximum_liability__c);
        System.assertEquals(topParent.Competition_clause_applicable__c, result1.Competition_clause_applicable__c);
        
        Account result2 = accountsById.get(child2.Id);
        System.assertEquals(topParent.Business_liability_insurance_required__c, result2.Business_liability_insurance_required__c);
        System.assertEquals(topParent.Business_liability_min_incident_coverage__c, result2.Business_liability_min_incident_coverage__c);
        System.assertEquals(topParent.Business_liability_min_yearly_coverage__c, result2.Business_liability_min_yearly_coverage__c);
        System.assertEquals(topParent.E_mail_selfbilling__c, result2.E_mail_selfbilling__c);
        System.assertEquals(child2.External_customer_system_portal__c, result2.External_customer_system_portal__c);
        System.assertEquals(topParent.Addendum__c, result2.Addendum__c);
        System.assertEquals(topParent.Maximum_liability__c, result2.Maximum_liability__c);
        System.assertEquals(topParent.Competition_clause_applicable__c, result2.Competition_clause_applicable__c);
    }

    @isTest
    static void testChildWithOwnSettingsStaysIntact() {
        // Create parent account with insurance settings
        Account parent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Parent Account',
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Prof_liability_min_incident_coverage__c = 5000000,
            Prof_liability_min_yearly_coverage__c = 10000000,
            Business_liability_insurance_required__c = 'Yes (adequate)',
            Business_liability_min_incident_coverage__c = 2000000,
            Business_liability_min_yearly_coverage__c = 4000000,
            Addendum__c = 'Yes',
            Maximum_liability__c = 500000,
            Competition_clause_applicable__c = 'Yes'
        );
        
        // Create child account with its own settings that should override parent's
        Account child = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Child With Own Settings',
            ParentId = parent.Id,
            Prof_liability_insurance_required__c = 'Yes (no minimum coverage)',
            Prof_liability_min_incident_coverage__c = 1000000,
            Prof_liability_min_yearly_coverage__c = 2000000,
            Business_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_min_incident_coverage__c = 3000000,
            Business_liability_min_yearly_coverage__c = 6000000,
            VAT_registration_number__c = 'CHILD-VAT-123'
        );
        
        Set<Id> accountIds = new Set<Id>{child.Id};
        AccountDomain accountDomain = new AccountDomain(accountIds, new AccountSelectorImplMock(new Map<Id, Account>{
            child.Id => child,
            parent.Id => parent
        }));
        
        Map<Id, Account> accountsById = accountDomain.getAccountsFromHierarchy();
        Account result = accountsById.get(child.Id);

        // Child's own settings should be preserved
        System.assertEquals(child.Prof_liability_insurance_required__c, result.Prof_liability_insurance_required__c);
        System.assertEquals(child.Prof_liability_min_incident_coverage__c, result.Prof_liability_min_incident_coverage__c);
        System.assertEquals(child.Prof_liability_min_yearly_coverage__c, result.Prof_liability_min_yearly_coverage__c);
        System.assertEquals(child.Business_liability_insurance_required__c, result.Business_liability_insurance_required__c);
        System.assertEquals(child.Business_liability_min_incident_coverage__c, result.Business_liability_min_incident_coverage__c);
        System.assertEquals(child.Business_liability_min_yearly_coverage__c, result.Business_liability_min_yearly_coverage__c);
        System.assertEquals(child.VAT_registration_number__c, result.VAT_registration_number__c);

        // Parent's settings should be used for fields not defined on child
        System.assertEquals(parent.Addendum__c, result.Addendum__c);
        System.assertEquals(parent.Maximum_liability__c, result.Maximum_liability__c);
        System.assertEquals(parent.Competition_clause_applicable__c, result.Competition_clause_applicable__c);
    }

    @isTest
    static void testCircularHierarchy() {
        Id child1Id = fflib_IDGenerator.generate(Account.SObjectType);
        Account topParent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Top Parent',
            ParentId = child1Id,
            Addendum__c = 'Yes',
            Maximum_liability__c = 1000000,
            Competition_clause_applicable__c = 'Yes'
        );
        
        Account midParent1 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Mid Parent 1',
            ParentId = topParent.Id,
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Prof_liability_min_incident_coverage__c = 5000000,
            Prof_liability_min_yearly_coverage__c = 10000000
        );
        
        
        Account child1 = new Account(
            Id = child1Id,
            Name = 'Child 1',
            ParentId = midParent1.Id,
            VAT_registration_number__c = 'VAT12345'
        );
        
        Account child2 = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Child 2',
            ParentId = topParent.Id,
            External_customer_system_portal__c = 'Portal System'
        );
        
        Set<Id> accountIds = new Set<Id>{child1.Id, child2.Id};
        AccountDomain accountDomain = new AccountDomain(accountIds, new AccountSelectorImplMock(new Map<Id, Account>{
            child1.Id => child1,
            child2.Id => child2,
            midParent1.Id => midParent1,
            topParent.Id => topParent
        }));
        
        try {
            Map<Id, Account> accountsById = accountDomain.getAccountsFromHierarchy();
            System.assert(false, 'Expected AccountDomainException to be thrown');
        }
        catch (AccountDomain.AccountDomainException e) {
            System.assert(e.getMessage().contains('Circular account hierarchy detected'));
        }
    }

    

}