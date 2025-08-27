public with sharing class PlacementFieldService {
	private AccountSelector accountSelector;
	private PlacementSelector placementSelector;

	public PlacementFieldService(AccountSelector accountSelector, PlacementSelector placementSelector) {
		this.accountSelector = accountSelector;
		this.placementSelector = placementSelector;
	}

	public void setRelationsIndependentContractor(List<Placement__c> placements) {
		if (!(placements == null || placements.isEmpty())) {
			for (Placement__c placement : placements) {
				this.setIndependentContractorFields(placement);
			}
		}
	}

	public void setupFields(List<Placement__c> placements) {
		List<Placement__c> placementsToUpdate = new List<Placement__c>();
		for(Placement__c placement : placements) {
			placementsToUpdate.add(placement.clone(true, true, false, false));
		}
		this.updateFields(placementsToUpdate);
	
		// Defer the placement updates to prevent trigger recursion
		if (!placementsToUpdate.isEmpty()) {
			this.placementSelector.updatePlacements(placementsToUpdate);
		}
	}

	@TestVisible
	private void updateFields(List<Placement__c> placements) {
		Set<Id> customerIds = DeveloperUtils.getIdFieldSet(placements, 'Customer__c');
		AccountDomain accountDomain = new AccountDomain(customerIds, this.accountSelector);
		Map<Id, Account> accountSpecificFieldsByCustomerId = accountDomain.getAccountsFromHierarchy();

		Set<Id> placementIds = DeveloperUtils.getIdFieldSet(placements, 'Id');
		Map<Id, Placement__c> placementsWithRelations = new Map<Id, Placement__c>(this.placementSelector.getPlacementsByIds(placementIds));
		
		for (Placement__c placement : placements) {
			Placement__c placementWithRelations = placementsWithRelations.get(placement.Id);
			Account customer = accountSpecificFieldsByCustomerId.get(placement.Customer__c);
			
			if (customer != null) {
				this.setCustomerDependentFields(placement, customer, placementWithRelations);
			}

			this.setCommonFields(placement, placementWithRelations);
		}
	}

	private void setCommonFields(Placement__c placement, Placement__c placementWithRelations) {
		placement.Candidate_search_name__c = placementWithRelations.Professional__r.Name;
		placement.Initial_end_date__c = placement.Initial_end_date__c ?? placement.Expected_end_date__c;
	}

	private void setIndependentContractorFields(Placement__c placement) {
		placement.Vendor_contact__c = placement.Professional__c;
		placement.Vendor_agreement_approver__c = placement.Professional__c;
		placement.Vendor_signatory__c = placement.Professional__c;
	}

	private void setCustomerDependentFields(Placement__c placement, Account customer, Placement__c placementWithRelations) {
		this.setBasicFields(placement, customer, placementWithRelations);
		this.setPaymentTerms(placement, customer);
		this.setInsuranceFields(placement, customer);
		this.setTimesheetFields(placement, customer);
		this.setAdditionalClauses(placement, customer);
	}

	private void setBasicFields(Placement__c placement, Account customer, Placement__c placementWithRelations) {
		placement.Notes__c = placement.Notes__c ?? customer.Standard_rate_agreements__c;
		placement.Term_of_notice__c = placement.Term_of_notice__c ?? customer.Standard_notice_period_customer__c;
		placement.Contract_manager__c = placement.Contract_manager__c ?? customer.Contract_manager__c;
		placement.Broker__c = placement.Broker__c ?? customer.Standard_broker__c;
		placement.Pre_employment_screening_required__c = placement.Pre_employment_screening_required__c ?? customer.Pre_employment_screening_required__c;
		// placement.Hero_premium__c = placement.Hero_premium__c ?? customer.Hero_premium__c;
	}

	private void setPaymentTerms(Placement__c placement, Account customer) {
		if (placement.Type__c == 'Broker' && placement.Payment_term__c == null) {
			placement.Payment_term__c = customer.Standard_payment_term_brokering__c;
		} else if (placement.Type__c == 'Interim' && placement.Payment_term__c == null) {
			placement.Payment_term__c = customer.Standard_payment_term_interim__c;
		}

		if (placement.Purchase_rate__c == null && placement.Sales_rate__c != null) {
			placement.Purchase_rate__c = placement.Sales_rate__c - customer.Standard_MSP_margin__c;
		}
		
		if (placement.Sales_rate__c == null && placement.Purchase_rate__c != null) {
			placement.Sales_rate__c = placement.Purchase_rate__c + customer.Standard_MSP_margin__c;
		}
	}

	private void setInsuranceFields(Placement__c placement, Account customer) {
		if (placement.Prof_liability_insurance_required__c == null) {
			placement.Prof_liability_insurance_required__c = customer.Prof_liability_insurance_required__c ?? 'No';
		}

		if (placement.Business_liability_insurance_required__c == null) {
			placement.Business_liability_insurance_required__c = customer.Business_liability_insurance_required__c ?? 'No';
		}

		if (placement.Business_liability_min_incident_coverage__c == null) { 
			placement.Business_liability_min_incident_coverage__c = customer.Business_liability_min_incident_coverage__c ?? 0;
		}

		if (placement.Business_liability_min_yearly_coverage__c == null) {
			placement.Business_liability_min_yearly_coverage__c = customer.Business_liability_min_yearly_coverage__c ?? 0;
		}
		
		if (placement.Prof_liability_min_incident_coverage__c == null) {
			placement.Prof_liability_min_incident_coverage__c = customer.Prof_liability_min_incident_coverage__c ?? 0;
		}

		if (placement.Prof_liability_min_yearly_coverage__c == null) {
			placement.Prof_liability_min_yearly_coverage__c = customer.Prof_liability_min_yearly_coverage__c ?? 0;
		}

		placement.Maximum_liability_per_year__c = placement.Maximum_liability_per_year__c ?? customer.Maximum_liability_per_year__c;
		placement.Maximum_liability_per_incident__c = placement.Maximum_liability_per_incident__c ?? customer.Maximum_liability_per_incident__c;

	}

	private void setTimesheetFields(Placement__c placement, Account customer) {
		placement.Timesheet_approval_type__c = placement.Timesheet_approval_type__c ?? customer.Standard_timesheet_approval_type__c;
		placement.Timesheet_date_notation__c = placement.Timesheet_date_notation__c ?? customer.Standard_timesheet_date_notation__c;
		placement.Timesheet_size__c = placement.Timesheet_size__c ?? customer.Standard_timesheet_size__c;
		placement.Time_registration_via__c = placement.Time_registration_via__c ?? customer.Time_registration_via__c;
	}

	private void setAdditionalClauses(Placement__c placement, Account customer) {
		if (placement.Additional_terms_purchase_agreement__c == null && !PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR.equals(placement.Placement_vendor_relation__c)) {
			placement.Additional_terms_purchase_agreement__c = customer.Additional_terms_purchase_agr_vendor__c;
		}

		if (placement.Additional_terms_purchase_agreement__c == null && PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR.equals(placement.Placement_vendor_relation__c)) {
            placement.Additional_terms_purchase_agreement__c =  customer.Additional_terms_purchase_agr_cont__c;
        }

		placement.Additional_terms_sales_agreement__c = placement.Additional_terms_sales_agreement__c ?? customer.Additional_terms_sales_agreement__c;
	}
}