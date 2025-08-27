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
private class PlacementFieldServiceTest {

    @isTest
    static void testSetupFieldsIndependentContractor() {
        Account customerParent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer Parent',
            Standard_rate_agreements__c = 'Test Rate Agreement',
            Standard_payment_term_brokering__c = 'Test Payment Term',
            Standard_payment_term_interim__c = 'Test Payment Term',
            Standard_notice_period_customer__c = 'Test Notice Period',
            Standard_MSP_margin__c = 3.25,
            Standard_broker__c = fflib_IDGenerator.generate(Account.SObjectType),
            Prof_liability_insurance_required__c = 'Yes (minimum coverage)',
            Business_liability_insurance_required__c = 'Yes (adequate coverage)',
            Prof_liability_min_incident_coverage__c = 10,
            Prof_liability_min_yearly_coverage__c = 15,
            Business_liability_min_incident_coverage__c = 20,
            Business_liability_min_yearly_coverage__c = 25,
            Time_registration_via__c = 'Test Time Registration Via', 
            Standard_timesheet_approval_type__c = 'Test Timesheet Approval Type',
            Standard_timesheet_date_notation__c = 'Test Timesheet Date Notation',
            Standard_timesheet_size__c = 30,
            Pre_employment_screening_required__c = 'Yes',
            Maximum_liability_per_year__c = 1000000,
            Maximum_liability_per_incident__c = 1000000,
            Additional_terms_purchase_agr_cont__c = 'Test Additional Terms Purchase Agreement',
            Additional_terms_purchase_agr_vendor__c = 'Test Additional Terms Purchase Agreement Vendor',
            Additional_terms_sales_agreement__c = 'Test Additional Terms Sales Agreement'
        );

        Account customerChild = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Customer Child',
            ParentId = customerParent.Id
        );

        Account vendor = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Vendor',
            Vendor_type__c = 'Independent contractor'
        );

        Contact professional = new Contact(
            Id = fflib_IDGenerator.generate(Contact.SObjectType),
            FirstName = 'Test',
            LastName = 'Professional',
            AccountId = vendor.Id
        );
        
        System.Formula.recalculateFormulas(new List<Contact>{ professional });


        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Type__c = 'Interim',
            Customer__c = customerChild.Id,
            Customer__r = customerChild,
            Vendor__c = vendor.Id,
            Vendor__r = vendor,
            Purchase_rate__c = 100,
            Sales_rate__c = 132.5,
            Professional__c = professional.Id,
            Professional__r = professional,
            Expected_end_date__c = Date.today() + 30
        );

        AccountSelector accountSelector = new AccountSelectorImplMock(new List<Account>{ customerParent, customerChild, vendor });
        PlacementSelector placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{ placement });   

        PlacementFieldService placementFieldService = new PlacementFieldService(accountSelector, placementSelector);
        
        placementFieldService.setRelationsIndependentContractor(new List<Placement__c>{ placement });
        placementFieldService.updateFields(new List<Placement__c>{ placement });

        System.assertEquals(customerChild.Id, placement.Customer__c, 'Customer should be set');
        System.assertEquals(vendor.Id, placement.Vendor__c, 'Vendor should be set');
        System.assertEquals(professional.Id, placement.Professional__c, 'Professional should be set');
        System.assertEquals(customerParent.Standard_rate_agreements__c, placement.Notes__c, 'Notes should be set');
        System.assertEquals(customerParent.Standard_payment_term_interim__c, placement.Payment_term__c, 'Payment term should be set');
        System.assertEquals(customerParent.Standard_notice_period_customer__c, placement.Term_of_notice__c, 'Term of notice should be set');
        System.assertEquals(customerParent.Contract_manager__c, placement.Contract_manager__c, 'Contract manager should be set');
        System.assertEquals(customerParent.Standard_broker__c, placement.Broker__c, 'Broker should be set');
        System.assertEquals(customerParent.Pre_employment_screening_required__c, placement.Pre_employment_screening_required__c, 'Pre employment screening required should be set');
        System.assertEquals(customerParent.Prof_liability_insurance_required__c, placement.Prof_liability_insurance_required__c, 'Prof liability insurance required should be set');
        System.assertEquals(customerParent.Business_liability_insurance_required__c, placement.Business_liability_insurance_required__c, 'Business liability insurance required should be set');
        System.assertEquals(customerParent.Standard_timesheet_approval_type__c, placement.Timesheet_approval_type__c, 'Timesheet approval type should be set');
        System.assertEquals(customerParent.Standard_timesheet_date_notation__c, placement.Timesheet_date_notation__c, 'Timesheet date notation should be set');
        System.assertEquals(customerParent.Standard_timesheet_size__c, placement.Timesheet_size__c, 'Timesheet size should be set');
        System.assertEquals(customerParent.Time_registration_via__c, placement.Time_registration_via__c, 'Time registration via should be set');
        System.assertEquals(professional.Id, placement.Vendor_contact__c, 'Vendor contact should be set');
        System.assertEquals(professional.Id, placement.Vendor_agreement_approver__c, 'Vendor agreement approver should be set');
        System.assertEquals(professional.Id, placement.Vendor_signatory__c, 'Vendor signatory should be set');
        System.assertEquals(professional.Name, placement.Candidate_search_name__c, 'Candidate search name should be set');
        System.assertEquals(Date.today() + 30, placement.Initial_end_date__c, 'Initial end date should be set');

        System.debug('Maximum_liability_per_year__c placement: ' + placement.Maximum_liability_per_year__c);
        System.debug('Maximum_liability_per_year__c customerParent: ' + customerParent.Maximum_liability_per_year__c);
        System.debug('Maximum_liability_per_incident__c placement: ' + placement.Maximum_liability_per_incident__c);
        System.debug('Maximum_liability_per_incident__c customerParent: ' + customerParent.Maximum_liability_per_incident__c);

        System.assertEquals(1000000, placement.Maximum_liability_per_year__c, 'Maximum liability per year should be set');
        System.assertEquals(1000000, placement.Maximum_liability_per_incident__c, 'Maximum liability per incident should be set');
        // System.assertEquals(customerParent.Additional_terms_purchase_agr_cont__c, placement.Additional_terms_purchase_agreement__c, 'Additional_terms_purchase_agr_cont__c should be set');
        System.assertEquals(customerParent.Additional_terms_purchase_agr_vendor__c, placement.Additional_terms_purchase_agreement__c, 'Additional_terms_purchase_agr_vendor__c should be set');
        System.assertEquals(customerParent.Additional_terms_sales_agreement__c, placement.Additional_terms_sales_agreement__c, 'Additional terms sales agreement should be set');
    }
}