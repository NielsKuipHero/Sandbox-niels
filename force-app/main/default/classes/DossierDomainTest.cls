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
private class DossierDomainTest {

    @isTest
    static void testStatusMethods() {
        // Test conversion from string to enum
        System.assertEquals(DossierConstants.STATUS.OPEN, DossierDomain.getStatus('Open'));
        System.assertEquals(DossierConstants.STATUS.SUBMITTED, DossierDomain.getStatus('Submitted'));
        System.assertEquals(DossierConstants.STATUS.APPROVED, DossierDomain.getStatus('Approved'));
        System.assertEquals(DossierConstants.STATUS.CANCELLED, DossierDomain.getStatus('Cancelled'));
        System.assertEquals(DossierConstants.STATUS.COMPLETED, DossierDomain.getStatus('Completed'));
        System.assertEquals(DossierConstants.STATUS.NON_APPLICABLE, DossierDomain.getStatus('Not applicable'));
        
        // Test conversion from enum to string
        System.assertEquals('Open', DossierDomain.getStatusString(DossierConstants.STATUS.OPEN));
        System.assertEquals('Submitted', DossierDomain.getStatusString(DossierConstants.STATUS.SUBMITTED));
        System.assertEquals('Approved', DossierDomain.getStatusString(DossierConstants.STATUS.APPROVED));
        System.assertEquals('Cancelled', DossierDomain.getStatusString(DossierConstants.STATUS.CANCELLED));
        System.assertEquals('Completed', DossierDomain.getStatusString(DossierConstants.STATUS.COMPLETED));
        System.assertEquals('Not applicable', DossierDomain.getStatusString(DossierConstants.STATUS.NON_APPLICABLE));
    }
    
    @isTest
    static void testRequiredForMethods() {
        // Test conversion from string to enum
        System.assertEquals(DossierConstants.REQUIRED_FOR.VENDOR, DossierDomain.getRequiredFor('Vendor'));
        System.assertEquals(DossierConstants.REQUIRED_FOR.BROKER, DossierDomain.getRequiredFor('Broker'));
        System.assertEquals(DossierConstants.REQUIRED_FOR.CUSTOMER, DossierDomain.getRequiredFor('Customer'));
        System.assertEquals(DossierConstants.REQUIRED_FOR.PROFESSIONAL, DossierDomain.getRequiredFor('Professional'));
        System.assertEquals(DossierConstants.REQUIRED_FOR.PLACEMENT, DossierDomain.getRequiredFor('Placement'));
        System.assertEquals(DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR, DossierDomain.getRequiredFor('Margin only vendor'));
        
        // Test conversion from enum to string
        System.assertEquals('Vendor', DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.VENDOR));
        System.assertEquals('Broker', DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.BROKER));
        System.assertEquals('Customer', DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.CUSTOMER));
        System.assertEquals('Professional', DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.PROFESSIONAL));
        System.assertEquals('Placement', DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.PLACEMENT));
        System.assertEquals('Margin only vendor', DossierDomain.getRequiredForString(DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR));
    }
    
    @isTest
    static void testRoleMethods() {
        // Test conversion from string to enum
        System.assertEquals(DossierConstants.ROLE.VENDOR, DossierDomain.getRole('Vendor'));
        System.assertEquals(DossierConstants.ROLE.MARGIN_ONLY_VENDOR, DossierDomain.getRole('Margin only vendor'));
        System.assertEquals(DossierConstants.ROLE.SECOND_MARGIN_ONLY_VENDOR, DossierDomain.getRole('Second margin only vendor'));
        System.assertEquals(DossierConstants.ROLE.BROKER, DossierDomain.getRole('Broker'));
        System.assertEquals(DossierConstants.ROLE.CUSTOMER, DossierDomain.getRole('Customer'));
        System.assertEquals(DossierConstants.ROLE.PROFESSIONAL, DossierDomain.getRole('Professional'));
        System.assertEquals(DossierConstants.ROLE.PLACEMENT, DossierDomain.getRole('Placement'));
        
        // Test conversion from enum to string
        System.assertEquals('Vendor', DossierDomain.getRoleString(DossierConstants.ROLE.VENDOR));
        System.assertEquals('Margin only vendor', DossierDomain.getRoleString(DossierConstants.ROLE.MARGIN_ONLY_VENDOR));
        System.assertEquals('Second margin only vendor', DossierDomain.getRoleString(DossierConstants.ROLE.SECOND_MARGIN_ONLY_VENDOR));
        System.assertEquals('Broker', DossierDomain.getRoleString(DossierConstants.ROLE.BROKER));
        System.assertEquals('Customer', DossierDomain.getRoleString(DossierConstants.ROLE.CUSTOMER));
        System.assertEquals('Professional', DossierDomain.getRoleString(DossierConstants.ROLE.PROFESSIONAL));
        System.assertEquals('Placement', DossierDomain.getRoleString(DossierConstants.ROLE.PLACEMENT));
    }
    
    @isTest
    static void testGetCorrespondingRole() {
        // Test mapping from REQUIRED_FOR to ROLE
        System.assertEquals(DossierConstants.ROLE.VENDOR, 
                          DossierDomain.getCorrespondingRole(DossierConstants.REQUIRED_FOR.VENDOR));
        System.assertEquals(DossierConstants.ROLE.BROKER, 
                          DossierDomain.getCorrespondingRole(DossierConstants.REQUIRED_FOR.BROKER));
        System.assertEquals(DossierConstants.ROLE.CUSTOMER, 
                          DossierDomain.getCorrespondingRole(DossierConstants.REQUIRED_FOR.CUSTOMER));
        System.assertEquals(DossierConstants.ROLE.PROFESSIONAL, 
                          DossierDomain.getCorrespondingRole(DossierConstants.REQUIRED_FOR.PROFESSIONAL));
        System.assertEquals(DossierConstants.ROLE.PLACEMENT, 
                          DossierDomain.getCorrespondingRole(DossierConstants.REQUIRED_FOR.PLACEMENT));
        System.assertEquals(DossierConstants.ROLE.MARGIN_ONLY_VENDOR, 
                          DossierDomain.getCorrespondingRole(DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR));
        
        // Test exception for invalid input
        try {
            // This should throw an exception as null is not a valid REQUIRED_FOR value
            DossierConstants.ROLE role = DossierDomain.getCorrespondingRole(null);
            System.assert(false, 'Expected DossierException was not thrown');
        } catch (DossierDomain.DossierException e) {
            System.assert(e.getMessage().contains('Invalid required for'), 
                         'Exception message should contain "Invalid required for"');
        }
    }
    
    @isTest
    static void testPhaseMethods() {
        // Test conversion from string to enum
        System.assertEquals(DossierConstants.PHASE.CONTRACTING, DossierDomain.getPhase('Contracting'));
        System.assertEquals(DossierConstants.PHASE.INVOICING, DossierDomain.getPhase('Invoicing'));
        System.assertEquals(DossierConstants.PHASE.OTHER, DossierDomain.getPhase('Other'));
        
        // Test phase info map initialization
        Map<String, String> phaseInfoMap = DossierConstants.PHASE_INFO_BY_REQUIRED_FOR;
        System.assertNotEquals(null, phaseInfoMap, 'Phase info map should be initialized');
        System.assertEquals('Dossier_phase_info_vendor__r', phaseInfoMap.get('Vendor'));
        System.assertEquals('Dossier_phase_info_margin_only__r', phaseInfoMap.get('Margin only vendor'));
        System.assertEquals('Dossier_phase_info_broker__r', phaseInfoMap.get('Broker'));
        System.assertEquals('Dossier_phase_info_customer__r', phaseInfoMap.get('Customer'));
        System.assertEquals('Dossier_phase_info_professional__r', phaseInfoMap.get('Professional'));
        System.assertEquals('Dossier_phase_info_placement__r', phaseInfoMap.get('Placement'));
    }
    
    @isTest
    static void testGetFullfillsRequirementsAsSet() {
        // Test with null input
        Set<String> result1 = DossierDomain.getFullfillsRequirementsAsSet(null);
        System.assertEquals(0, result1.size(), 'Set should be empty for null input');
        
        // Test with empty string
        Set<String> result2 = DossierDomain.getFullfillsRequirementsAsSet('');
        System.assertEquals(0, result2.size(), 'Set should be empty for empty string');
        
        // Test with whitespace string
        Set<String> result3 = DossierDomain.getFullfillsRequirementsAsSet('  ');
        System.assertEquals(0, result3.size(), 'Set should be empty for whitespace string');
        
        // Test with single value
        Set<String> result4 = DossierDomain.getFullfillsRequirementsAsSet('G-Account');
        System.assertEquals(1, result4.size(), 'Set should have one element');
        System.assert(result4.contains('G-Account'), 'Set should contain "G-Account"');
        
        // Test with multiple values
        Set<String> result5 = DossierDomain.getFullfillsRequirementsAsSet('G-Account;Tax Compliance;KYC');
        System.assertEquals(3, result5.size(), 'Set should have three elements');
        System.assert(result5.contains('G-Account'), 'Set should contain "G-Account"');
        System.assert(result5.contains('Tax Compliance'), 'Set should contain "Tax Compliance"');
        System.assert(result5.contains('KYC'), 'Set should contain "KYC"');
    }
    
    @isTest
    static void testPrerequisiteCount() {
        // Test initialization of PrerequisiteCount
        DossierDomain.PrerequisiteCount count = new DossierDomain.PrerequisiteCount();
        System.assertEquals(0, count.total, 'Total should be initialized to 0');
        System.assertEquals(0, count.open, 'Open should be initialized to 0');
        System.assertEquals(0, count.submitted, 'Submitted should be initialized to 0');
        System.assertEquals(0, count.approved, 'Approved should be initialized to 0');
    }
    
    @isTest
    static void testDossierPhaseProgress() {
        // Test initialization of DossierPhaseProgress
        DossierDomain.DossierPhaseProgress progress = new DossierDomain.DossierPhaseProgress();
        
        // Verify contractingProgress
        System.assertNotEquals(null, progress.contractingProgress, 'Contracting progress should be initialized');
        System.assertEquals(0, progress.contractingProgress.total, 'Contracting total should be initialized to 0');
        System.assertEquals(0, progress.contractingProgress.open, 'Contracting open should be initialized to 0');
        System.assertEquals(0, progress.contractingProgress.submitted, 'Contracting submitted should be initialized to 0');
        System.assertEquals(0, progress.contractingProgress.approved, 'Contracting approved should be initialized to 0');
        
        // Verify invoicingProgress
        System.assertNotEquals(null, progress.invoicingProgress, 'Invoicing progress should be initialized');
        System.assertEquals(0, progress.invoicingProgress.total, 'Invoicing total should be initialized to 0');
        System.assertEquals(0, progress.invoicingProgress.open, 'Invoicing open should be initialized to 0');
        System.assertEquals(0, progress.invoicingProgress.submitted, 'Invoicing submitted should be initialized to 0');
        System.assertEquals(0, progress.invoicingProgress.approved, 'Invoicing approved should be initialized to 0');
        
        // Verify otherProgress
        System.assertNotEquals(null, progress.otherProgress, 'Other progress should be initialized');
        System.assertEquals(0, progress.otherProgress.total, 'Other total should be initialized to 0');
        System.assertEquals(0, progress.otherProgress.open, 'Other open should be initialized to 0');
        System.assertEquals(0, progress.otherProgress.submitted, 'Other submitted should be initialized to 0');
        System.assertEquals(0, progress.otherProgress.approved, 'Other approved should be initialized to 0');
    }
    
    @isTest
    static void testPhaseProgressResult() {
        // Test initialization and properties of PhaseProgressResult
        DossierDomain.PhaseProgressResult result = new DossierDomain.PhaseProgressResult();
        System.assertEquals(null, result.result, 'Result list should be null by default');
        System.assertEquals(null, result.dossierItemDefinitions, 'Dossier item definitions map should be null by default');
    }

    @isTest
	static void testGetRequiredForId() {
		Placement__c placement = new Placement__c(
			Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
			Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
			Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
			Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
			Professional__c = fflib_IDGenerator.generate(Contact.SObjectType),
			Margin_only_vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
			Margin_only_vendor_second__c = fflib_IDGenerator.generate(Account.SObjectType)
		);

		Set<Id> requiredForIds = DossierDomain.getRequiredForIds(placement, DossierConstants.REQUIRED_FOR.CUSTOMER);
		System.assertEquals(1, requiredForIds.size());
		System.assertEquals(placement.Customer__c, requiredForIds.iterator().next());

		requiredForIds = DossierDomain.getRequiredForIds(placement, DossierConstants.REQUIRED_FOR.VENDOR);
		System.assertEquals(1, requiredForIds.size());
		System.assertEquals(placement.Vendor__c, requiredForIds.iterator().next());

		requiredForIds = DossierDomain.getRequiredForIds(placement, DossierConstants.REQUIRED_FOR.BROKER);
		System.assertEquals(1, requiredForIds.size());
		System.assertEquals(placement.Broker__c, requiredForIds.iterator().next());

		requiredForIds = DossierDomain.getRequiredForIds(placement, DossierConstants.REQUIRED_FOR.PROFESSIONAL);
		System.assertEquals(1, requiredForIds.size());
		System.assertEquals(placement.Professional__c, requiredForIds.iterator().next());

		requiredForIds = DossierDomain.getRequiredForIds(placement, DossierConstants.REQUIRED_FOR.PLACEMENT);
		System.assertEquals(1, requiredForIds.size());
		System.assertEquals(placement.Id, requiredForIds.iterator().next());

		requiredForIds = DossierDomain.getRequiredForIds(placement, DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR);
		System.assertEquals(2, requiredForIds.size());
		System.assert(requiredForIds.contains(placement.Margin_only_vendor__c));
		System.assert(requiredForIds.contains(placement.Margin_only_vendor_second__c));
	}
}