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
@IsTest
private class AgreementGenerationServiceTest {
    @isTest
    static void testGenerateNewPurchaseAgreement() {
        Account customerParent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer Parent',
            Additional_terms_purchase_agr_vendor__c = 'Test Additional Terms',
            Additional_terms_purchase_agr_cont__c = 'Test Additional Terms'
        );
        
        Account customer = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer',
            ParentId = customerParent.Id
        );
        
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Purchase_rate__c = 100,
            Sales_rate__c = 150,
            Function_professional__c = 'Test Function',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Test Assignment Description',
            Customer__c = customer.Id,
            Placement_vendor_relation__c = 'Vendor', 
            Hero_premium_fee__c = 2,
            Additional_terms_purchase_agreement__c = 'Additional terms'
        );

        AgreementGenerationService.AgreementRequest request = new AgreementGenerationService.AgreementRequest();
        request.agreementType = AgreementConstants.PURCHASE_AGREEMENT;
        request.placementId = placement.Id;

        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(
            new PlacementSelectorImplMock(new List<Placement__c>{placement}), 
            new AgreementSelectorImplMock(), 
            new AccountSelectorImplMock(new List<Account>{customerParent, customer})
        );
        List<AgreementGenerationService.AgreementRequest> requests = new List<AgreementGenerationService.AgreementRequest>{request};
        List<Agreement__c> results = service.createNewAgreements(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        System.assertEquals(1, results.size(), 'Should have one agreement');

        Agreement__c agreement = results[0];
        System.assertEquals(AgreementConstants.PURCHASE_AGREEMENT, agreement.Type__c, 'Should be purchase agreement');
        System.assertEquals(placement.Calculated_purchase_rate__c, agreement.Rate__c, 'Rate should match');
        System.assertEquals(placement.Purchase_rate__c, agreement.Rate_before_offsets__c, 'Rate before offsets should match');
        System.assertEquals(placement.Start_date__c, agreement.Start_date__c, 'Start date should match');
        System.assertEquals(placement.Expected_end_date__c, agreement.End_date__c, 'End date should match');
        System.assertEquals(placement.Hours__c, agreement.Hours__c, 'Hours should match');
        System.assertEquals(placement.Hours_specification__c, agreement.Hours_specification__c, 'Hours specification should match');
        System.assertEquals(placement.Function_professional__c, agreement.Function_professional__c, 'Function should match');
        System.assertEquals(placement.Contract_manager__c, agreement.Contract_manager__c, 'Contract manager should match');
        System.assertEquals(placement.Administration__c, agreement.Administration__c, 'Administration should match');
        System.assertEquals(placement.Id, agreement.Placement__c, 'Placement should match');
        System.assertEquals(placement.Assignment_description__c, agreement.Assignment_description__c, 'Assignment description should match');
        System.assertEquals(placement.Additional_terms_purchase_agreement__c, agreement.Additional_clauses__c, 'Additional clauses should match');
    }
    
    @IsTest
    static void testGenerateSalesAgreement() {
        Account customer = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer',
            Additional_terms_sales_agreement__c = 'Test Additional Terms'
        );

        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Purchase_rate__c = 100,
            Sales_rate__c = 150,
            Function_professional__c = 'Test Function',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Test Assignment Description',
            Customer__c = customer.Id,
            Additional_terms_sales_agreement__c = 'Additional terms'
        );
        
        AgreementGenerationService.AgreementRequest request = new AgreementGenerationService.AgreementRequest();
        request.agreementType = AgreementConstants.SALES_AGREEMENT;
        request.placementId = placement.Id;
        
        List<AgreementGenerationService.AgreementRequest> requests = new List<AgreementGenerationService.AgreementRequest>{request};
            
        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(new PlacementSelectorImplMock(new List<Placement__c>{placement}), new AgreementSelectorImplMock(), 
        new AccountSelectorImplMock(new List<Account>{customer}));
        List<Agreement__c> results = service.createNewAgreements(requests);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c agreement = results[0];
        System.assertEquals(AgreementConstants.SALES_AGREEMENT, agreement.Type__c, 'Should be sales agreement');
        System.assertEquals(placement.Sales_rate__c, agreement.Rate__c, 'Rate should match');
        System.assertEquals(placement.Sales_rate__c, agreement.Rate_before_offsets__c, 'Rate before offsets should match');
        System.assertEquals(placement.Start_date__c, agreement.Start_date__c, 'Start date should match');
        System.assertEquals(placement.Expected_end_date__c, agreement.End_date__c, 'End date should match');
        System.assertEquals(placement.Hours__c, agreement.Hours__c, 'Hours should match');
        System.assertEquals(placement.Hours_specification__c, agreement.Hours_specification__c, 'Hours specification should match');
        System.assertEquals(placement.Function_professional__c, agreement.Function_professional__c, 'Function should match');
        System.assertEquals(placement.Contract_manager__c, agreement.Contract_manager__c, 'Contract manager should match');
        System.assertEquals(placement.Administration__c, agreement.Administration__c, 'Administration should match');
        System.assertEquals(placement.Assignment_description__c, agreement.Assignment_description__c, 'Assignment description should match');
        System.assertEquals(placement.Additional_terms_sales_agreement__c, agreement.Additional_clauses__c, 'Additional clauses should match');
    }

    @IsTest
    static void testGenerateMarginOnlyAgreement() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Purchase_rate__c = 100,
            Sales_rate__c = 150,
            Function_professional__c = 'Test Function',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Test Assignment Description'
        );
        
        AgreementGenerationService.AgreementRequest request = new AgreementGenerationService.AgreementRequest();
        request.agreementType = AgreementConstants.MARGIN_ONLY_AGREEMENT;
        request.placementId = placement.Id;
        
        List<AgreementGenerationService.AgreementRequest> requests = new List<AgreementGenerationService.AgreementRequest>{request};
            
        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(new PlacementSelectorImplMock(new List<Placement__c>{placement}), new AgreementSelectorImplMock(),
        new AccountSelectorImplMock());
        List<Agreement__c> results = service.createNewAgreements(requests);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c agreement = results[0];
        System.assertEquals(AgreementConstants.MARGIN_ONLY_AGREEMENT, agreement.Type__c, 'Should be margin only agreement');
        System.assertEquals(placement.Sales_rate__c - placement.Purchase_rate__c, agreement.Rate__c, 'Rate should be difference between sales and purchase rate');
        System.assertEquals(placement.Start_date__c, agreement.Start_date__c, 'Start date should match');
        System.assertEquals(placement.Expected_end_date__c, agreement.End_date__c, 'End date should match');
        System.assertEquals(placement.Hours__c, agreement.Hours__c, 'Hours should match');
        System.assertEquals(placement.Hours_specification__c, agreement.Hours_specification__c, 'Hours specification should match');
        System.assertEquals(placement.Function_professional__c, agreement.Function_professional__c, 'Function should match');
        System.assertEquals(placement.Contract_manager__c, agreement.Contract_manager__c, 'Contract manager should match');
        System.assertEquals(placement.Administration__c, agreement.Administration__c, 'Administration should match');
        System.assertEquals(placement.Assignment_description__c, agreement.Assignment_description__c, 'Assignment description should match');
    }
    
    
    @IsTest
    static void testGenerate4PartyAgreement() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Purchase_rate__c = 100,
            Sales_rate__c = 150,
            Function_professional__c = 'Test Function',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Test Assignment Description',
            Hero_premium_fee__c = 2
        );
        
        AgreementGenerationService.AgreementRequest request = new AgreementGenerationService.AgreementRequest();
        request.agreementType = AgreementConstants.FOUR_PARTY_AGREEMENT;
        request.thirdPartySignatory = fflib_IDGenerator.generate(User.SObjectType);
        request.thirdPartyEntity = fflib_IDGenerator.generate(Account.SObjectType);
        request.thirdPartyApprover = fflib_IDGenerator.generate(User.SObjectType);
        request.placementId = placement.Id;
        
        List<AgreementGenerationService.AgreementRequest> requests = new List<AgreementGenerationService.AgreementRequest>{request};
            
        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(new PlacementSelectorImplMock(new List<Placement__c>{placement}), new AgreementSelectorImplMock(), 
        new AccountSelectorImplMock());
        List<Agreement__c> results = service.createNewAgreements(requests);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c agreement = results[0];
        System.assertEquals(AgreementConstants.FOUR_PARTY_AGREEMENT, agreement.Type__c, 'Should be 4 party agreement');
        System.assertEquals(request.thirdPartySignatory, agreement.Third_party_signatory__c, 'Third party signatory should match');
        System.assertEquals(request.thirdPartyEntity, agreement.Third_party__c, 'Third party should match');
        System.assertEquals(request.thirdPartyApprover, agreement.Third_party_agreement_approver__c, 'Third party approver should match');
        System.assertEquals(placement.Id, agreement.Placement__c, 'Placement should match');
        System.assertEquals(placement.Calculated_purchase_rate__c, agreement.Rate__c, 'Rate should match');
        System.assertEquals(placement.Start_date__c, agreement.Start_date__c, 'Start date should match');
        System.assertEquals(placement.Expected_end_date__c, agreement.End_date__c, 'End date should match');
        System.assertEquals(placement.Hours__c, agreement.Hours__c, 'Hours should match');
        System.assertEquals(placement.Hours_specification__c, agreement.Hours_specification__c, 'Hours specification should match');
        System.assertEquals(placement.Function_professional__c, agreement.Function_professional__c, 'Function should match');
        System.assertEquals(placement.Contract_manager__c, agreement.Contract_manager__c, 'Contract manager should match');
        System.assertEquals(placement.Administration__c, agreement.Administration__c, 'Administration should match');
        System.assertEquals(placement.Assignment_description__c, agreement.Assignment_description__c, 'Assignment description should match');
    }
    
    @IsTest
    static void testGenerate3PartyAgreement() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Purchase_rate__c = 100,
            Sales_rate__c = 150,
            Function_professional__c = 'Test Function',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Test Assignment Description'
        );
        
        AgreementGenerationService.AgreementRequest request = new AgreementGenerationService.AgreementRequest();
        request.agreementType = AgreementConstants.THREE_PARTY_AGREEMENT;
        request.placementId = placement.Id;
        
        List<AgreementGenerationService.AgreementRequest> requests = new List<AgreementGenerationService.AgreementRequest>{request};
            
        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(new PlacementSelectorImplMock(new List<Placement__c>{placement}), new AgreementSelectorImplMock(), 
        new AccountSelectorImplMock());
        List<Agreement__c> results = service.createNewAgreements(requests);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c agreement = results[0];
        System.assertEquals(AgreementConstants.THREE_PARTY_AGREEMENT, agreement.Type__c, 'Should be 3 party agreement');
        System.assertEquals(placement.Calculated_purchase_rate__c, agreement.Rate__c, 'Rate should match');
        System.assertEquals(placement.Start_date__c, agreement.Start_date__c, 'Start date should match');
        System.assertEquals(placement.Expected_end_date__c, agreement.End_date__c, 'End date should match');
        System.assertEquals(placement.Hours__c, agreement.Hours__c, 'Hours should match');
        System.assertEquals(placement.Hours_specification__c, agreement.Hours_specification__c, 'Hours specification should match');
        System.assertEquals(placement.Function_professional__c, agreement.Function_professional__c, 'Function should match');
        System.assertEquals(placement.Contract_manager__c, agreement.Contract_manager__c, 'Contract manager should match');
        System.assertEquals(placement.Administration__c, agreement.Administration__c, 'Administration should match');
        System.assertEquals(placement.Assignment_description__c, agreement.Assignment_description__c, 'Assignment description should match');
        System.assertEquals(placement.Id, agreement.Placement__c, 'Placement should match');
    }
    
    @IsTest
    static void testExtendPurchaseAgreement() {
        Account parentCustomer = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer Parent',
            Additional_terms_purchase_agr_vendor__c = 'Test Additional Terms',
            Additional_terms_purchase_agr_cont__c = 'Test Additional Terms'
        );
        
        Account customer = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer',
            ParentId = parentCustomer.Id
        );
        
        Placement__c placement = new Placement__c(
            Customer__c = customer.Id,
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Placement_vendor_relation__c = 'Independent contractor',
            Hours_specification__c = 'Test Hours Specification',
            Hero_premium_fee__c = 2,
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType)
        );

        System.Formula.recalculateFormulas(new List<SObject>{placement});

        Agreement__c originalAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.PURCHASE_AGREEMENT,
            Additional_clauses__c = 'Original Additional Clauses',
            Assignment_description__c = 'Original Assignment Description'
        );

        AgreementGenerationService.RenewalRequest request = new AgreementGenerationService.RenewalRequest();
        request.agreementId = originalAgreement.Id;
        request.placementId = placement.Id;
        request.startDate = Date.today().addMonths(6).addDays(1);
        request.endDate = Date.today().addMonths(12);
        request.rate = 110; // New rate
        request.heroPremiumFee = 2;
        request.hours = 36;
        request.hoursSpecification = 'Test Hours Specification';

        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(
            new PlacementSelectorImplMock(new List<Placement__c>{placement}),
            new AgreementSelectorImplMock(new List<Agreement__c>{originalAgreement}),
            new AccountSelectorImplMock(new List<Account>{parentCustomer, customer})
        );
        List<AgreementGenerationService.RenewalRequest> requests = new List<AgreementGenerationService.RenewalRequest>{request};
        List<Agreement__c> results = service.createExtensions(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        System.assertEquals(1, results.size(), 'Should have one extension');

        Agreement__c extension = results[0];
        
        // Verify fields from original agreement
        System.assertEquals(AgreementConstants.PURCHASE_AGREEMENT, extension.Type__c, 'Should be purchase agreement');
        System.assertEquals(originalAgreement.Id, extension.Extension_of__c, 'Extension_of__c should point to original agreement');
        System.assertEquals(originalAgreement.Third_party_signatory__c, extension.Third_party_signatory__c, 'Third party signatory should be copied');
        System.assertEquals(originalAgreement.Third_party__c, extension.Third_party__c, 'Third party should be copied');
        System.assertEquals(originalAgreement.Third_party_agreement_approver__c, extension.Third_party_agreement_approver__c, 'Third party approver should be copied');
        System.assertEquals(originalAgreement.Additional_clauses__c, extension.Additional_clauses__c, 'Additional clauses should be copied');
        
        // Verify fields from request
        System.assertEquals(request.placementId, extension.Placement__c, 'Placement should match request');
        System.assertEquals(request.startDate, extension.Start_date__c, 'Start date should match request');
        System.assertEquals(request.endDate, extension.End_date__c, 'End date should match request');
        System.assertEquals(request.hours, extension.Hours__c, 'Hours should match request');
        System.assertEquals(request.hoursSpecification, extension.Hours_specification__c, 'Hours specification should match request');
        System.assertEquals(request.rate, extension.Rate_before_offsets__c, 'Rate before offsets should match request');
        System.assertEquals(request.rate - request.heroPremiumFee, extension.Rate__c, 'Rate should match request');
        
        // Verify fields from placement
        System.assertEquals(placement.Function_professional__c, extension.Function_professional__c, 'Function should match placement');
        System.assertEquals(placement.Contract_manager__c, extension.Contract_manager__c, 'Contract manager should match placement');
        System.assertEquals(placement.Administration__c, extension.Administration__c, 'Administration should match placement');
        System.assertEquals(placement.Assignment_description__c, extension.Assignment_description__c, 'Assignment description should match placement');
    }

    @IsTest
    static void testExtendSalesAgreement() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Updated Assignment Description'
        );

        Agreement__c originalAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.SALES_AGREEMENT,
            Additional_clauses__c = 'Original Additional Clauses'
        );

        AgreementGenerationService.RenewalRequest request = new AgreementGenerationService.RenewalRequest();
        request.agreementId = originalAgreement.Id;
        request.placementId = placement.Id;
        request.startDate = Date.today().addMonths(6).addDays(1);
        request.endDate = Date.today().addMonths(12);
        request.rate = 160; // New rate
        request.hours = 36;
        request.hoursSpecification = 'Test Hours Specification';

        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(
            new PlacementSelectorImplMock(new List<Placement__c>{placement}),
            new AgreementSelectorImplMock(new List<Agreement__c>{originalAgreement}),
            new AccountSelectorImplMock()
        );
        List<Agreement__c> results = service.createExtensions(new List<AgreementGenerationService.RenewalRequest>{request});
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c extension = results[0];
        System.assertEquals(AgreementConstants.SALES_AGREEMENT, extension.Type__c, 'Should be sales agreement');
        System.assertEquals(request.rate, extension.Rate_before_offsets__c, 'Rate before offsets should match new rate');
        System.assertEquals(request.startDate, extension.Start_date__c, 'Start date should match');
        System.assertEquals(request.endDate, extension.End_date__c, 'End date should match');
        System.assertEquals(originalAgreement.Id, extension.Extension_of__c, 'Extension_of__c should point to original agreement');
        System.assertEquals(originalAgreement.Additional_clauses__c, extension.Additional_clauses__c, 'Additional clauses should be copied from original agreement');
        System.assertEquals(placement.Contract_manager__c, extension.Contract_manager__c, 'Contract manager should match placement');
        System.assertEquals(placement.Administration__c, extension.Administration__c, 'Administration should match placement');
        System.assertEquals(placement.Assignment_description__c, extension.Assignment_description__c, 'Assignment description should match placement');
    }

    @IsTest
    static void testExtendMarginOnlyAgreement() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Function_professional__c = 'Test Function'
        );

        Agreement__c originalAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.MARGIN_ONLY_AGREEMENT,
            Additional_clauses__c = 'Original Additional Clauses'
        );

        AgreementGenerationService.RenewalRequest request = new AgreementGenerationService.RenewalRequest();
        request.agreementId = originalAgreement.Id;
        request.placementId = placement.Id;
        request.startDate = Date.today().addMonths(6).addDays(1);
        request.endDate = Date.today().addMonths(12);
        request.rate = 170;
        request.rate = 110;
        request.hours = 36;
        request.hoursSpecification = 'Test Hours Specification';

        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(
            new PlacementSelectorImplMock(new List<Placement__c>{placement}),
            new AgreementSelectorImplMock(new List<Agreement__c>{originalAgreement}),
            new AccountSelectorImplMock()
        );
        List<Agreement__c> results = service.createExtensions(new List<AgreementGenerationService.RenewalRequest>{request});
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c extension = results[0];
        System.assertEquals(AgreementConstants.MARGIN_ONLY_AGREEMENT, extension.Type__c, 'Should be margin only agreement');
        System.assertEquals(request.hours, extension.Hours__c, 'Hours should match request');
        System.assertEquals(request.hoursSpecification, extension.Hours_specification__c, 'Hours specification should match request');
        System.assertEquals(request.rate, extension.Rate_before_offsets__c, 'Rate before offsets should be new margin');
        System.assertEquals(request.startDate, extension.Start_date__c, 'Start date should match');
        System.assertEquals(request.endDate, extension.End_date__c, 'End date should match');
        System.assertEquals(originalAgreement.Id, extension.Extension_of__c, 'Extension_of__c should point to original agreement');
        System.assertEquals(originalAgreement.Type__c, extension.Type__c, 'Type should be copied');
        System.assertEquals(originalAgreement.Additional_clauses__c, extension.Additional_clauses__c, 'Additional clauses should be copied from original agreement');
        System.assertEquals(placement.Contract_manager__c, extension.Contract_manager__c, 'Contract manager should match placement');
        System.assertEquals(placement.Administration__c, extension.Administration__c, 'Administration should match placement');
        System.assertEquals(placement.Assignment_description__c, extension.Assignment_description__c, 'Assignment description should match placement');
        System.assertEquals(placement.Function_professional__c, extension.Function_professional__c, 'Function should match placement');
    }

    @IsTest
    static void testExtend4PartyAgreement() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Function_professional__c = 'Test Function'
        );

        Agreement__c originalAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.FOUR_PARTY_AGREEMENT,
            Additional_clauses__c = 'Original Additional Clauses',
            Third_party_signatory__c = fflib_IDGenerator.generate(User.SObjectType),
            Third_party__c = fflib_IDGenerator.generate(Account.SObjectType),
            Third_party_agreement_approver__c = fflib_IDGenerator.generate(User.SObjectType)
        );

        AgreementGenerationService.RenewalRequest request = new AgreementGenerationService.RenewalRequest();
        request.agreementId = originalAgreement.Id;
        request.placementId = placement.Id;
        request.startDate = Date.today().addMonths(6).addDays(1);
        request.endDate = Date.today().addMonths(12);
        request.rate = 110;
        request.hours = 36;
        request.hoursSpecification = 'Test Hours Specification';

        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(
            new PlacementSelectorImplMock(new List<Placement__c>{placement}),
            new AgreementSelectorImplMock(new List<Agreement__c>{originalAgreement}),
            new AccountSelectorImplMock()
        );
        List<Agreement__c> results = service.createExtensions(new List<AgreementGenerationService.RenewalRequest>{request});
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        Agreement__c extension = results[0];
        System.assertEquals(AgreementConstants.FOUR_PARTY_AGREEMENT, extension.Type__c, 'Should be 4 party agreement');
        System.assertEquals(request.rate, extension.Rate_before_offsets__c, 'Rate before offsets should match new rate');
        System.assertEquals(request.startDate, extension.Start_date__c, 'Start date should match');
        System.assertEquals(request.endDate, extension.End_date__c, 'End date should match');
        System.assertEquals(request.hours, extension.Hours__c, 'Hours should match request');
        System.assertEquals(request.hoursSpecification, extension.Hours_specification__c, 'Hours specification should match request');
        System.assertEquals(originalAgreement.Third_party_signatory__c, extension.Third_party_signatory__c, 'Third party signatory should match');
        System.assertEquals(originalAgreement.Third_party__c, extension.Third_party__c, 'Third party should match');
        System.assertEquals(originalAgreement.Third_party_agreement_approver__c, extension.Third_party_agreement_approver__c, 'Third party approver should match');
        System.assertEquals(originalAgreement.Id, extension.Extension_of__c, 'Extension_of__c should point to original agreement');
        System.assertEquals(originalAgreement.Type__c, extension.Type__c, 'Type should be copied');
        System.assertEquals(originalAgreement.Additional_clauses__c, extension.Additional_clauses__c, 'Additional clauses should be copied');
        System.assertEquals(placement.Contract_manager__c, extension.Contract_manager__c, 'Contract manager should match placement');
        System.assertEquals(placement.Administration__c, extension.Administration__c, 'Administration should match placement');
        System.assertEquals(placement.Assignment_description__c, extension.Assignment_description__c, 'Assignment description should match placement');
        System.assertEquals(placement.Function_professional__c, extension.Function_professional__c, 'Function should match placement');
    }

    @IsTest
    static void testExtend3PartyAgreement() {
        // Create placement first
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Start_date__c = Date.today(),
            Expected_end_date__c = Date.today().addMonths(6),
            Hours__c = 40,
            Hours_specification__c = 'Test Hours Specification',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Assignment_description__c = 'Updated Assignment Description'
        );

        Agreement__c originalAgreement = new Agreement__c(
            Id = fflib_IDGenerator.generate(Agreement__c.SObjectType),
            Type__c = AgreementConstants.THREE_PARTY_AGREEMENT,
            Start_date__c = Date.today(),
            End_date__c = Date.today().addMonths(6),
            Hours__c = 30,
            Hours_specification__c = 'Test Hours Specification before',
            Rate__c = 100,
            Function_professional__c = 'Test Function',
            Contract_manager__c = fflib_IDGenerator.generate(User.SObjectType),
            Administration__c = fflib_IDGenerator.generate(Administration__c.SObjectType),
            Placement__c = placement.Id,
            Additional_clauses__c = 'Original Additional Clauses'
        );

        AgreementGenerationService.RenewalRequest request = new AgreementGenerationService.RenewalRequest();
        request.agreementId = originalAgreement.Id;
        request.placementId = placement.Id;
        request.startDate = Date.today().addMonths(6).addDays(1);
        request.endDate = Date.today().addMonths(12);
        request.rate = 110; // New rate
        request.hours = 36;
        request.hoursSpecification = 'Test Hours Specification request';

        Test.startTest();
        AgreementGenerationService service = new AgreementGenerationService(
            new PlacementSelectorImplMock(new List<Placement__c>{placement}),
            new AgreementSelectorImplMock(new List<Agreement__c>{originalAgreement}),
            new AccountSelectorImplMock()
        );
        List<AgreementGenerationService.RenewalRequest> requests = new List<AgreementGenerationService.RenewalRequest>{request};
        List<Agreement__c> results = service.createExtensions(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        System.assertEquals(1, results.size(), 'Should have one extension');

        Agreement__c extension = results[0];
        
        // Verify fields from original agreement
        System.assertEquals(AgreementConstants.THREE_PARTY_AGREEMENT, extension.Type__c, 'Should be 3 party agreement');
        System.assertEquals(originalAgreement.Id, extension.Extension_of__c, 'Extension_of__c should point to original agreement');
        System.assertEquals(originalAgreement.Additional_clauses__c, extension.Additional_clauses__c, 'Additional clauses should be copied');
        
        // Verify fields from request
        System.assertEquals(request.placementId, extension.Placement__c, 'Placement should match request');
        System.assertEquals(request.startDate, extension.Start_date__c, 'Start date should match request');
        System.assertEquals(request.endDate, extension.End_date__c, 'End date should match request');
        System.assertEquals(request.hours, extension.Hours__c, 'Hours should match request');
        System.assertEquals(request.hoursSpecification, extension.Hours_specification__c, 'Hours specification should match request');
        System.assertEquals(request.rate, extension.Rate_before_offsets__c, 'Rate before offsets should match request');
        
        // Verify fields from placement
        System.assertEquals(placement.Contract_manager__c, extension.Contract_manager__c, 'Contract manager should match placement');
        System.assertEquals(placement.Administration__c, extension.Administration__c, 'Administration should match placement');
        System.assertEquals(placement.Assignment_description__c, extension.Assignment_description__c, 'Assignment description should match placement');
        System.assertEquals(placement.Function_professional__c, extension.Function_professional__c, 'Function should match placement');
    }
}