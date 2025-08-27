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
private class PlacementFunctionsTest {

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
    }

    @isTest
    static void testGetCandidateCreationSummary() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'admin.user@example.com.invalid' LIMIT 1];
        
        System.runAs(adminUser) {
            Inkooprelatie__c vendor = new Inkooprelatie__c();
            vendor.Name = 'Test Vendor';
            vendor.Type__c = 'Independent contractor';
            insert vendor;
            
            cxsrec__cxsCandidate__c candidate = new cxsrec__cxsCandidate__c();
            candidate.cxsrec__First_name__c = 'John';
            candidate.cxsrec__Last_name__c = 'Doe';
            candidate.cxsrec__E_mail_address__c = 'john.doe@example.com';
            candidate.cxsrec__mobilePhone__c = '1234567890';
            candidate.Has_access_to_portal__c = false;
            insert candidate;
            
            cxsrec__Placement__c placement = TestDataFactory.getPlacement();
            placement.cxsrec__Candidate__c = candidate.Id;
            placement.Inkooprelatie__c = vendor.Id;
            insert placement;
            
            Test.startTest();
            PlacementFunctions.CandidateCreationSummary summary = PlacementFunctions.getCandidateCreationSummary(placement.Id);
            Test.stopTest();
            
            // Verify results
            System.assertNotEquals(null, summary, 'Summary should not be null');
            System.assertEquals(candidate.Id, summary.candidateId, 'Candidate Id should match');
            System.assertEquals(vendor.Id, summary.vendorId, 'Vendor Id should match');
            System.assertEquals('Independent contractor', summary.vendorType, 'Vendor type should match');
            System.assertEquals('john.doe@example.com', summary.candidateEmail, 'Candidate email should match');
            System.assertEquals(false, summary.hasAccessToPortal, 'Has access to portal should be false');
            System.assertEquals(true, summary.isValid, 'Summary should be valid');
            System.assertEquals(0, summary.errors.size(), 'There should be no errors');
        }
    }

    @isTest
    static void testGetCandidateCreationSummaryWithErrors() {
        User adminUser = [SELECT Id FROM User WHERE Email = 'admin.user@example.com.invalid' LIMIT 1];
        
        System.runAs(adminUser) {
            
            Inkooprelatie__c vendor = new Inkooprelatie__c();
            vendor.Name = 'Test Vendor';
            vendor.Leverancierstype__c = 'Onderneming';
            vendor.Type__c = 'Vendor';
            insert vendor;
            
            cxsrec__cxsCandidate__c candidate = new cxsrec__cxsCandidate__c();
            candidate.cxsrec__First_name__c = 'John';
            candidate.cxsrec__Last_name__c = 'Doe';
            candidate.Has_access_to_portal__c = true;
            candidate.cxsrec__mobilePhone__c = '1234567890';
            insert candidate;
            
            cxsrec__Placement__c placement = TestDataFactory.getPlacement();
            placement.cxsrec__Candidate__c = candidate.Id;
            placement.Inkooprelatie__c = vendor.Id;
            insert placement;
            
            Test.startTest();
            PlacementFunctions.CandidateCreationSummary summary = PlacementFunctions.getCandidateCreationSummary(placement.Id);
            Test.stopTest();
            
            // Verify results
            System.assertNotEquals(null, summary, 'Summary should not be null');
            System.assertEquals(false, summary.isValid, 'Summary should be invalid');
            System.assert(summary.errors.size() > 0, 'There should be errors');
            System.assert(summary.errors.contains(System.Label.Candidate_already_has_access_to_portal), 'Should have portal access error');
            System.assert(summary.errors.contains(System.Label.Candidate_email_is_required), 'Should have email required error');
            System.assert(summary.errors.contains(System.Label.Vendor_is_not_an_independent_contractor), 'Should have vendor type error');
        }
    }
}