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
private class PlacementControllerTest {
    private static User contractsUser;

    @TestSetup
    static void setupTestData() {
        // Create and insert Contracts user
        User contractsUser = TestDataFactory.getContractsUser('contractmedewerker1789@iaoudn.invalid');

        System.runAs(contractsUser) {
            // Create test placement with all required fields
            Placement__c placement = TestDataFactory.getNPlacement();
            placement.Start_date__c = Date.today();
            placement.Expected_end_date__c = Date.today().addMonths(6);
            insert placement;
            
            // Create test agreements with all queried fields
            Agreement__c salesAgreement = new Agreement__c(
                Placement__c = placement.Id,
                Type__c = 'Sales agreement',
                Start_date__c = Date.today().addDays(-2),
                End_date__c = Date.today().addMonths(6),
                Hours__c = 40,
                Hours_specification__c = 'per week',
                Min_hours__c = 32,
                Max_hours__c = 45,
                Rate__c = 100.00,
                Status__c = 'Concept'
            );

            Agreement__c purchaseAgreement = new Agreement__c(
                Placement__c = placement.Id,
                Type__c = 'Purchase agreement',
                Start_date__c = Date.today().addDays(-2),
                End_date__c = Date.today().addMonths(6),
                Hours__c = 40,
                Hours_specification__c = 'per week',
                Min_hours__c = 32,
                Max_hours__c = 45,
                Rate__c = 80.00,
                Status__c = 'Concept'
            );

            insert new List<Agreement__c>{salesAgreement, purchaseAgreement};

            // Create an extension agreement to test Extension_of__c field
            Agreement__c extensionAgreement = new Agreement__c(
                Placement__c = placement.Id,
                Type__c = 'Sales agreement',
                Start_date__c = Date.today().addMonths(6).addDays(1),
                End_date__c = Date.today().addMonths(12),
                Hours__c = 36,
                Hours_specification__c = 'per week',
                Min_hours__c = 32,
                Max_hours__c = 40,
                Rate__c = 110.00,
                Extension_of__c = salesAgreement.Id,
                Status__c = 'Concept'
            );
            
            insert extensionAgreement;
        }
    }

    @isTest
    static void testGetExistingAgreements() {
        User testUser = [SELECT Id FROM User WHERE Email = 'contractmedewerker1789@iaoudn.invalid'];
        System.runAs(testUser) {
            // Get the test placement
            Placement__c placement = [SELECT Id FROM Placement__c LIMIT 1];
            
            Test.startTest();
            List<Agreement__c> agreements = PlacementController.getExistingAgreements(placement.Id);
            Test.stopTest();
            
            // Verify results
            System.assertEquals(3, agreements.size(), 'Should return 3 agreements (2 original + 1 extension)');
        }
    }
    
    @isTest
    static void testGetAgreementDetails() {
        User testUser = [SELECT Id FROM User WHERE Email = 'contractmedewerker1789@iaoudn.invalid'];
        System.runAs(testUser) {
            // Get a test agreement
            Agreement__c testAgreement = [SELECT Id FROM Agreement__c LIMIT 1];
            
            Test.startTest();
            Agreement__c agreement = PlacementController.getAgreementDetails(testAgreement.Id);
            Test.stopTest();
            
            // Verify results
            System.assertNotEquals(null, agreement, 'Should return agreement details');
            System.assertEquals(testAgreement.Id, agreement.Id, 'Should return correct agreement');
        }
    }
    
    @isTest
    static void testGetPlacementAccounts() {
        User testUser = [SELECT Id FROM User WHERE Email = 'contractmedewerker1789@iaoudn.invalid'];
        System.runAs(testUser) {
            // Get the test placement
            Placement__c placement = [SELECT Id, Vendor__c, Customer__c FROM Placement__c LIMIT 1];
            
            Test.startTest();
            Map<String, String> accounts = PlacementController.getPlacementAccounts(placement.Id);
            Test.stopTest();
            
            // Verify results
            System.assertEquals(placement.Vendor__c, accounts.get('vendor'), 'Should return correct vendor account');
            System.assertEquals(placement.Customer__c, accounts.get('customer'), 'Should return correct customer account');
        }
    }
    
    @isTest
    static void testGetPlacementAgreements() {
        User testUser = [SELECT Id FROM User WHERE Email = 'contractmedewerker1789@iaoudn.invalid'];
        System.runAs(testUser) {
            // Get the test placement with all related agreements
            Placement__c placement = [
                SELECT Id, Start_date__c, Expected_end_date__c,
                    (SELECT Id, Name, Type__c, Start_date__c, End_date__c, Status__c, CreatedDate, Active__c,
                    Hours_specification__c, Hours__c, Min_hours__c, Max_hours__c, Rate__c, Rate_before_offsets__c,
                    Extension_of__c, Start_date_extension__c
                    FROM AgreementsToPlacement__r
                    ORDER BY Start_date__c DESC)
                FROM Placement__c 
                LIMIT 1
            ];
            
            Test.startTest();
            List<Placement__c> result = PlacementController.getPlacementAgreements(placement.Id);
            Test.stopTest();
            
            // Verify placement fields
            System.assertNotEquals(null, result, 'Should return a result');
            System.assertEquals(1, result.size(), 'Should return 1 placement');
            Placement__c resultPlacement = result[0];
            System.assertEquals(placement.Start_date__c, resultPlacement.Start_date__c, 'Start date should match');
            System.assertEquals(placement.Expected_end_date__c, resultPlacement.Expected_end_date__c, 'Expected end date should match');
            
            // Verify agreements
            List<Agreement__c> agreements = resultPlacement.AgreementsToPlacement__r;
            System.assertEquals(3, agreements.size(), 'Should return 3 agreements (2 original + 1 extension)');
            
            // Verify all fields for each agreement
            for(Agreement__c agreement : agreements) {
                System.assertNotEquals(null, agreement.Id, 'Agreement Id should not be null');
                System.assertNotEquals(null, agreement.Name, 'Agreement Name should not be null');
                System.assertNotEquals(null, agreement.Type__c, 'Agreement Type should not be null');
                System.assertNotEquals(null, agreement.Start_date__c, 'Agreement Start date should not be null');
                System.assertNotEquals(null, agreement.End_date__c, 'Agreement End date should not be null');
                System.assertNotEquals(null, agreement.CreatedDate, 'Agreement Created date should not be null');
                System.assertNotEquals(null, agreement.Status__c, 'Agreement Status should not be null');
                System.assertEquals('Concept', agreement.Status__c, 'Agreement Status should be Draft');
                
                // Fields that might be null but should be queried
                System.assertNotEquals(null, agreement.Hours__c, 'Hours should not be null');
                System.assertNotEquals(null, agreement.Hours_specification__c, 'Hours specification should not be null');
                System.assertNotEquals(null, agreement.Min_hours__c, 'Min hours should not be null');
                System.assertNotEquals(null, agreement.Max_hours__c, 'Max hours should not be null');
                System.assertNotEquals(null, agreement.Rate__c, 'Rate should not be null');
                
                // Check extension-specific fields for the extension agreement
                if(agreement.Start_date__c > Date.today().addMonths(6)) {
                    System.assertNotEquals(null, agreement.Extension_of__c, 'Extension agreement should have Extension_of__c set');
                    System.assertNotEquals(null, agreement.Start_date_extension__c, 'Extension agreement should have Start_date_extension__c set');
                }
            }
        }
    }
}