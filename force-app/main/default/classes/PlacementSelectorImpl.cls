public with sharing class PlacementSelectorImpl implements PlacementSelector {
	public PlacementSelectorImpl() {

	}

	public Placement__c getPlacementById(Id placementId){
        return [SELECT Id, Name, Administration__r.Business_Central_Name__c, Administration_internal_settlement__r.Business_Central_Name__c, 
         Sales_rate__c, Customer__r.ParentId, Customer__r.Parent.Customer_business_central_number__c, Customer__r.Parent.Customer_Business_Central_Id__c,
        Broker__c, Broker__r.BillingCity, Broker__r.BillingCountry, Broker__r.BillingPostalCode, Broker__r.BillingStreet, 
        Broker__r.Customer_business_central_id__c, Broker__r.Customer_business_central_number__c, Broker__r.CoC_number__c, Broker__r.Id, Broker__r.Name, Broker__r.VAT_registration_number__c,
        Business_Central_Id__c, Business_Central_Number__c, Contract_Type__c, Cost_center__c, 
        Customer__c, Customer__r.BillingCity, Customer__r.BillingCountry, Customer__r.BillingPostalCode, Customer__r.BillingStreet, 
        Customer__r.Customer_business_central_id__c, Customer__r.Customer_business_central_number__c, Customer__r.CoC_number__c, Customer__r.Id, Customer__r.Name, Customer__r.VAT_registration_number__c, 
        Date_start_new_rates__c, End_date__c, Expected_end_date__c, Fee_second_vendor__c, Fee_vendor__c, General_ledger_account__c, Hero_Premium_fee__c, 
        Hero_Premium_services__c, Purchase_rate__c, Hours__c, Internal_settlement__c, Job__r.Warme_stoel__c, Margin_internal_settlement__c, 
        Professional__c, Professional__r.Business_Central_Id__c, Professional__r.Business_Central_Number__c, Professional__r.Email, Professional__r.Id, Professional__r.Name, New_purchase_rate__c, New_sale_rate__c, 
        No_VAT_on_hours__c, Office__c, Only_use_salesmargin_fee__c, Miscellaneous_compensation__c, Purchase_margin_fee__c, 
        Margin_only_vendor_second__c, Margin_only_vendor_second__r.BillingCity, Margin_only_vendor_second__r.BillingCountry, Margin_only_vendor_second__r.BillingPostalCode, Margin_only_vendor_second__r.BillingStreet, 
        Margin_only_vendor_second__r.Bank_account_number__c, Margin_only_vendor_second__r.Vendor_business_central_id__c, Margin_only_vendor_second__r.Vendor_business_central_number__c, Margin_only_vendor_second__r.E_mail_selfbilling__c, 
        Margin_only_vendor_second__r.G_account__c, Margin_only_vendor_second__r.G_account_percentage__c, Margin_only_vendor_second__r.Id, Margin_only_vendor_second__r.Name, Margin_only_vendor_second__r.NEN_Code__c, 
        Margin_only_vendor_second__r.Vendor_type__c, Margin_only_vendor__c, Margin_only_vendor__r.BillingCity, Margin_only_vendor__r.BillingCountry, Margin_only_vendor__r.BillingPostalCode, Margin_only_vendor__r.BillingStreet, 
        Margin_only_vendor__r.Bank_account_number__c, Margin_only_vendor__r.Vendor_business_central_id__c, Margin_only_vendor__r.Vendor_business_central_number__c, Margin_only_vendor__r.E_mail_selfbilling__c, Margin_only_vendor__r.G_account__c, 
        Margin_only_vendor__r.G_account_percentage__c, Margin_only_vendor__r.Id, Margin_only_vendor__r.Name, Margin_only_vendor__r.NEN_Code__c, Margin_only_vendor__r.Vendor_type__c,
        Time_registration_via__c, Start_date__c, Status__c, Travel_expenses__c, Travel_expenses_amount__c, Type__c, Vendor_contact__c,
        Vendor__c, Vendor__r.BillingCity, Vendor__r.BillingCountry, Vendor__r.BillingPostalCode, Vendor__r.BillingStreet, Vendor__r.Bank_account_number__c, 
        Vendor__r.Vendor_business_central_id__c, Vendor__r.Vendor_business_central_number__c, Vendor__r.E_mail_selfbilling__c, Vendor__r.G_account__c, Vendor__r.G_account_percentage__c, Vendor__r.Id, Vendor__r.Name, 
        Vendor__r.NEN_Code__c, Vendor__r.Vendor_type__c
        FROM Placement__c WHERE Id = :PlacementId];
    }
	
	public List<Placement__c> getPlacementsByIds(Set<Id> placementIds) {
		return [
			SELECT Id, Name, Customer__c, Customer__r.Name,Vendor__c, Vendor__r.Vendor_type__c, Broker__c, 
			Professional__c, Professional__r.Name, Vendor_contact__c, Margin_only_vendor__c, Margin_only_vendor_second__c,
			Start_date_extension__c, Date_start_new_rates__c, Expected_end_date__c, Intent_to_extend__c, 
			Purchase_agreement_expires_on__c, Sales_agreement_expires_on__c
			FROM Placement__c 
			WHERE Id IN :placementIds
		];
	}

	public List<Placement__c> getActiveAndNewPlacementsByVendorIds(Set<Id> vendorIds) {
		return [
			SELECT Id, Customer__c, Vendor__c, Vendor__r.Vendor_type__c, 
			Broker__c, Professional__c, Vendor_contact__c
			FROM Placement__c 
			WHERE Vendor__c IN :vendorIds
			AND (Status__c IN :PlacementConstants.ACTIVE_STATUSES
			OR Status__c = :PlacementConstants.newStatus)
		];
	}

	public list<Placement__c> getPlacementsByProfessionalId(Id contactId){
		List<Placement__c> placements = [
			SELECT
				Id, Name, Start_date__c, Expected_end_date__c, End_date__c, Status__c, toLabel(Status__c) translatedStatus, Travel_expenses__c, Display_name__c, (
					SELECT Id, Timesheet_entry_specification__c, Timesheet_entry_specification__r.Name
					FROM Placement_Timesheet_Entry_Specifications__r
				), (
					SELECT Id, Rate_percentage__c, Rate_percentage__r.Name, Rate_percentage__r.Is_default__c
					FROM Placement_Rate_Percentages__r
				)
			FROM Placement__c
			WHERE Professional__c = :contactId
		];
		
		return placements;
	}
	
	public Map<Id, Map<String, Object>> getMaxInsuranceRequirementsByVendorIds(Set<Id> vendorIds) {
		List<AggregateResult> results = [
			SELECT Vendor__c,
				   MAX(Business_liability_min_incident_coverage__c) maxBusIncident,
				   MAX(Business_liability_min_yearly_coverage__c) maxBusYearly,
				   MAX(Prof_liability_min_incident_coverage__c) maxProfIncident,
				   MAX(Prof_liability_min_yearly_coverage__c) maxProfYearly,
				   MAX(Numeric_max_business_insurance_req__c) numericMaxBusinessInsuranceReq,
				   MAX(Numeric_max_prof_insurance_req__c) numericMaxProfessionalInsuranceReq
			FROM Placement__c
			WHERE Vendor__c IN :vendorIds
			AND (Status__c IN :PlacementConstants.ACTIVE_STATUSES OR Status__c = :PlacementConstants.newStatus)
			GROUP BY Vendor__c
		];

		Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorId = new Map<Id, Map<String, Object>>();

		for (AggregateResult result : results) {
			Id vendorId = (Id) result.get('Vendor__c');
			Map<String, Object> maxInsuranceRequirements = new Map<String, Object>{
				'maxBusIncident' => result.get('maxBusIncident'),
				'maxBusYearly' => result.get('maxBusYearly'),
				'maxProfIncident' => result.get('maxProfIncident'),
				'maxProfYearly' => result.get('maxProfYearly'),
				'numericMaxBusinessInsuranceReq' => result.get('numericMaxBusinessInsuranceReq'),
				'numericMaxProfessionalInsuranceReq' => result.get('numericMaxProfessionalInsuranceReq')
			};

			maxInsuranceRequirementsByVendorId.put(vendorId, maxInsuranceRequirements);
		}

		return maxInsuranceRequirementsByVendorId;
	}

	public List<Placement__c> getActivePlacementsByEntityFieldMap(Map<String, Set<Id>> entityIdsByFieldNameOnPlacement) {
		return [
			SELECT Id, Vendor__c, Vendor__r.Vendor_type__c, Customer__c, Broker__c, 
			Professional__c, Margin_only_vendor__c, Margin_only_vendor_second__c
			FROM Placement__c 
			WHERE (Id IN :entityIdsByFieldNameOnPlacement.get('Id')
			OR (Professional__c != null AND Professional__c IN :entityIdsByFieldNameOnPlacement.get('Professional__c'))
			OR (Vendor__c != null AND Vendor__c IN :entityIdsByFieldNameOnPlacement.get('Vendor__c'))
			OR (Customer__c != null AND Customer__c IN :entityIdsByFieldNameOnPlacement.get('Customer__c'))
			OR (Broker__c != null AND Broker__c IN :entityIdsByFieldNameOnPlacement.get('Broker__c'))
			OR (Margin_only_vendor__c != null AND Margin_only_vendor__c IN :entityIdsByFieldNameOnPlacement.get('Margin_only_vendor__c'))
			OR (Margin_only_vendor_second__c != null AND Margin_only_vendor_second__c IN :entityIdsByFieldNameOnPlacement.get('Margin_only_vendor_second__c')))
			AND Status__c = :PlacementConstants.activeStatus
		];
	}

	public List<Placement__c> getPlacementsByEntityFieldMap(Map<String, Set<Id>> entityIdsByFieldNameOnPlacement) {
		return [
			SELECT Id, Vendor__c, Vendor__r.Vendor_type__c, Customer__c, Broker__c, 
			Professional__c, Margin_only_vendor__c, Margin_only_vendor_second__c
			FROM Placement__c 
			WHERE (Id IN :entityIdsByFieldNameOnPlacement.get('Id')
			OR (Professional__c != null AND Professional__c IN :entityIdsByFieldNameOnPlacement.get('Professional__c'))
			OR (Vendor__c != null AND Vendor__c IN :entityIdsByFieldNameOnPlacement.get('Vendor__c'))
			OR (Customer__c != null AND Customer__c IN :entityIdsByFieldNameOnPlacement.get('Customer__c'))
			OR (Broker__c != null AND Broker__c IN :entityIdsByFieldNameOnPlacement.get('Broker__c'))
			OR (Margin_only_vendor__c != null AND Margin_only_vendor__c IN :entityIdsByFieldNameOnPlacement.get('Margin_only_vendor__c'))
			OR (Margin_only_vendor_second__c != null AND Margin_only_vendor_second__c IN :entityIdsByFieldNameOnPlacement.get('Margin_only_vendor_second__c')))
		];
	}

	public List<Placement__c> getPlacementsForActivation() {
		return [
			SELECT Id, Start_date__c, Expected_end_date__c, Status__c
			FROM Placement__c
			WHERE Start_date__c <= TODAY
			AND Status__c != :PlacementConstants.cancelledStatus
			AND Status__c != :PlacementConstants.activeStatus
			AND Expected_end_date__c > TODAY
			AND (End_date__c = null OR End_date__c > TODAY)
		];
	}

	public List<Placement__c> getPlacementsForEnd() {
		return [
			SELECT Id, End_date__c, Status__c, Expected_end_date__c
			FROM Placement__c
			WHERE End_date__c = TODAY
			AND Status__c != :PlacementConstants.endedStatus
			AND Status__c != :PlacementConstants.cancelledStatus
		];
	}

	public List<Placement__c> getActivePlacementsWithStartDateTodayAndHeroPortalTimesheet() {
		return [
			SELECT Id, Approver_timesheets__c, Secondary_approver_timesheets__c
			FROM Placement__c
			WHERE Start_date__c = TODAY
			AND Time_registration_via__c = 'Hero portal'
			AND Status__c = :PlacementConstants.activeStatus
		];
	}

	public Map<Id, Placement__c> getPlacementsForAgreementGeneration(Set<Id> placementIds) {
		Map<Id, Placement__c> placements = new Map<Id, Placement__c>([
			SELECT Id,
				Additional_terms_purchase_agreement__c,
				Additional_terms_sales_agreement__c, 
				Start_date__c, 
				Expected_end_date__c, 
				Purchase_rate__c,
				Sales_rate__c,
				Calculated_purchase_rate__c,
				Hours__c, 
				Hours_specification__c,
				Min_hours__c,
				Max_hours__c,
				Function_professional__c,
				Contract_manager__c, 
				Administration__c,
				Assignment_description__c,
				Customer__c,
				Customer_signatory__c,
				Customer_agreement_approver__c,
				Vendor__c,
				Vendor_signatory__c,
				Vendor_agreement_approver__c,
				Placement_vendor_relation__c,
				Hero_premium_fee__c
			FROM Placement__c
			WHERE Id IN :placementIds
		]);

		return placements;
	}

	public Map<Id, Placement__c> getPlacementsForDocumentationGeneration(Set<Id> placementIds) {
		//TODO: add fields
		Map<Id, Placement__c> placements = new Map<Id, Placement__c>([
			SELECT Id, Time_registration_via__c
			FROM Placement__c
			WHERE Id IN :placementIds
		]);

		return placements;
	}

	public List<Placement__c> getPlacementsForWelcomeEmail(Set<Id> placementIds) {
		return [
            SELECT Id, Ready_for_welcome_email__c, Timestamp_welcome_email_sent__c,
                   Professional__c, Vendor_contact__c, Placement_vendor_relation__c
            FROM Placement__c 
            WHERE Id IN :placementIds 
            AND Ready_for_welcome_email__c = true
            AND Timestamp_welcome_email_sent__c = null
            FOR UPDATE
        ];
	}

	public List<Placement__c> getPlacementsForDossierItemCreation(Set<Id> placementIds) {
		return [
            SELECT Id, Dossier_items_generated__c, Status__c
            FROM Placement__c 
            WHERE Id IN :placementIds 
            AND Dossier_items_generated__c = false
            FOR UPDATE
        ];
	}

	public void updatePlacement(Placement__c placement) {
		update placement;
	}

	public void updatePlacements(List<Placement__c> placements) {
		update placements;
	}
}