public class YoobiCall implements Schedulable {
	public static Boolean placementIsReadyToBeUpsertedInYoobi(Placement__c pl){
		return pl.Professional__r.Email != null
			&& pl.Approver_timesheets__c != null 
			&& pl.Approver_timesheets__r.Email != null
			&& pl.Start_date__c <= Date.today()
			&& pl.Business_Central_Number__c != null
			&& pl.Time_registration_via__c == 'Yoobi'
			&& pl.End_date__c == null;
	}

	public void execute(SchedulableContext sc) {
		List<Placement__c> placements = [
			SELECT Id, Professional__c, Professional__r.Yoobi_deactivate_date__c
			FROM Placement__c 
			WHERE (Professional__r.Yoobi_deactivate_date__c = null
			AND Professional__r.Email != null
			AND Approver_timesheets__c != null 
			AND Approver_timesheets__r.Email != null
			AND Start_date__c <= :Date.today()
			AND Time_registration_via__c = 'Yoobi')
			OR (
				Professional__r.Yoobi_deactivate_date__c >= LAST_N_DAYS:7
				AND Professional__r.Yoobi_deactivate_date__c <= TODAY
				AND Time_registration_via__c = 'Yoobi'
			)
		];

		Set<Id> placementIds = new Set<Id>();
		for(Placement__c pl : placements) {
			placementIds.add(pl.Id);
		}

		AsyncUtil.runAsyncScript(placementIds, 'YoobiProjectRequest');
	}
  
	public static void upsertProjectInYoobiProfessional(Id professionalId) {
		Placement__c placement = [
			SELECT Id, Professional__r.Email, Approver_timesheets__c, Start_date__c, Business_Central_Number__c, Time_registration_via__c, Approver_timesheets__r.Email, End_date__c
			FROM Placement__c 
			WHERE Professional__c = :professionalId 
			LIMIT 1
		];
		
		if(placementIsReadyToBeUpsertedInYoobi(placement)){
			upsertProjectInYoobi(placement.Id);
		}
	}

	public static void upsertProjectInYoobi(Id placementId) {
		if(!checkYoobiIntegrationEnabled() && !Test.isRunningTest()){
			throw new YoobiCallException('Yoobi Integration is disabled, check the "Apex Switch" Custom Metadata Type');
		}

		Placement__c pl = [
			SELECT
				Id, Professional__c, Professional__r.Exists_in_Yoobi__c, Professional__r.Business_Central_Number__c, 
				Candidate_search_Name__c, Business_Central_Number__c, Name, Start_date__c, 
				Expected_end_date__c, End_date__c , Customer__c, 
				Approver_timesheets__c, Approver_timesheets__r.Business_Central_Number__c,
				Approver_timesheets__r.Email, Customer__r.Customer_business_central_number__c,
				Customer__r.Yoobi_organization_id__c, Travel_expenses__c, Travel_expenses_amount__c,
				Professional__r.Yoobi_deactivate_date__c, Professional__r.Name
			FROM Placement__c 
			WHERE Id = :placementId
		];

		System.debug('Now processing placement: ' + pl.Name + ' with id: ' + pl.Id);

		Boolean upsertedEmployee = upsertEmployeeInYoobi(pl.Professional__c);
		upsertCustomerInYoobi(pl.Customer__c);
		upsertProjectInYoobi(pl);

		if(upsertedEmployee && pl.Professional__r.Exists_in_Yoobi__c == false){
			Contact professional = new Contact(
				Id = pl.Professional__c,
				Exists_in_Yoobi__c = true
			);
			update professional;
		}
	}

	@TestVisible
	public static Boolean upsertEmployeeInYoobi(Id professionalId) {
		Contact professional = [
			SELECT Id, Business_Central_Number__c, Email, Allow_overtime_in_Yoobi__c,
			LastName, FirstName, Yoobi_deactivate_date__c, Exists_in_Yoobi__c
			FROM Contact 
			WHERE Id = :professionalId
		];
		return upsertEmployeeInYoobi(professional);
	}

	@TestVisible 
	private static Boolean upsertEmployeeInYoobi(Contact professional) {
		List<Placement__c> getPlacementsByProfessionals = [
			SELECT Id, Professional__c, 
			Start_date__c, Expected_end_date__c, 
			End_date__c
			FROM Placement__c 
			WHERE Professional__c = :professional.Id
		];

		Map<Id, Map<String, Date>> datesByProfessionalId = getDatesByProfessionalId(getPlacementsByProfessionals);
		Map<String, Date> datesForProfessional = datesByProfessionalId.get(professional.Id);

		// if(professional.Business_Central_Number__c != null && professional.Business_Central_Number__c.startsWith('R0')){
		// 	professional.Business_Central_Number__c = professional.Business_Central_Number__c.removeStart('R0');
		// }

		System.debug('Professional: ' + professional);

		DataWeave.Script script = new DataWeaveScriptResource.YoobiEmployee();
		DataWeave.Result result = script.execute(new Map<String, Object>{
			'professional' => JSON.serialize(professional), 
			'dates' => JSON.serialize(datesForProfessional)
		});

		System.debug('YoobiEmployee Dataweave result: ' + result.getValueAsString());

		String idToProcess = professional.Business_Central_Number__c != null ? professional.Business_Central_Number__c : professional.Id;
		YoobiUpsert(idToProcess, result.getValueAsString(), 'employees');

		return true;
	}

	@TestVisible
	public static void upsertCustomerInYoobi(Id customerId) {
		Account customer = [
			SELECT Id, Name, Yoobi_organization_id__c, Customer_business_central_number__c
			FROM Account 
			WHERE Id = :customerId
		];
		upsertCustomerInYoobi(customer);
	}

	private static void upsertCustomerInYoobi(Account customer) {
		List<Placement__c> placements = [
			SELECT Id, Customer__c, End_date__c,  Approver_timesheets__c, Approver_timesheets__r.LastName,  Approver_timesheets__r.FirstName, Approver_timesheets__r.Email 
			FROM Placement__c 
			WHERE Customer__c = :customer.Id 
			AND Approver_timesheets__c != null
		];
		
		DataWeave.Script script = new DataWeaveScriptResource.YoobiCustomer();
		DataWeave.Result result = script.execute(new Map<String, Object>{
			'customer' => JSON.serialize(customer), 
			'placements' => JSON.serialize(placements)
		});

		String idToProcess = customer.Yoobi_organization_id__c != null ? 
			customer.Yoobi_organization_id__c : customer.Id;
		YoobiUpsert(idToProcess, result.getValueAsString(), 'customers');
	}

	private static void upsertProjectInYoobi(Placement__c pl) {
		System.debug('Placement: ' + pl);
		System.debug('Placement.Business_Central_Number__c: ' + pl.Business_Central_Number__c);
		System.debug('Placement.Name: ' + pl.Name);
		System.debug('Placement.Professional__r.Name: ' + pl.Professional__r.Name);
		
		DataWeave.Script script = new DataWeaveScriptResource.YoobiProject();
		DataWeave.Result result = script.execute(new Map<String, Object>{
			'pl' => JSON.serialize(pl)
		});

		System.debug('YoobiProject Dataweave result: ' + result.getValueAsString());

		String projectCode = pl.Business_Central_Number__c ?? pl.Name;
		if(projectCode.startsWith('P')){
			projectCode = projectCode.removeStart('P');
		}

		YoobiUpsert(projectCode, result.getValueAsString(), 'projects');
	}

	private static Map<Id, Map<String, Date>> getDatesByProfessionalId(List<Placement__c> allRelatedPlacements) {
		Map<Id, Map<String, Date>> datesByProfessionalId = new Map<Id, Map<String, Date>>();

		for(Placement__c pl : allRelatedPlacements) {
			if(datesByProfessionalId.containsKey(pl.Professional__c)) {
				Map<String, Date> datesForProfessional = datesByProfessionalId.get(pl.Professional__c);

				if(datesForProfessional.get('Startdate') > pl.Start_date__c) {
					datesForProfessional.put('Startdate', pl.Start_date__c);
				}
				if(datesForProfessional.get('Expected_Enddate') < pl.Expected_end_date__c) {
					datesForProfessional.put('Expected_Enddate', pl.Expected_end_date__c);
				}

				if(pl.End_date__c == null) {
					datesForProfessional.put('Enddate', null);
				} else if(datesForProfessional.get('Enddate') != null && 
					datesForProfessional.get('Enddate') < pl.End_date__c) {
					datesForProfessional.put('Enddate', pl.End_date__c);
				}

			} else {
				datesByProfessionalId.put(pl.Professional__c, new Map<String, Date>{
					'Startdate' => pl.Start_date__c, 
					'Expected_Enddate' => pl.Expected_end_date__c, 
					'Enddate' => pl.End_date__c
				});
			}
		}
		return datesByProfessionalId;
	}

	private static void YoobiUpsert(String id, String body, String type) {
		try {
			Http http = new Http();
			HttpRequest request = new HttpRequest();
			
			request.setMethod('PUT');
			request.setHeader('Authorization', 'Basic ' + 
				EncodingUtil.base64Encode(Blob.valueof(
					ProfitValues.get('YoobiUsername') + ':' + ProfitValues.get('YoobiPassword')
				))
			);
			request.setHeader('Content-Type', 'application/json');
			request.setEndpoint(ProfitValues.get('YoobiURL') + type + '/' + id);
			request.setBody(body);
			
			HttpResponse response = http.send(request);

			if (response.getStatusCode() != 200 && response.getStatusCode() != 201) {
				throw new YoobiCallException(
					'Failed to upsert record in Yoobi. Status code: ' + 
					response.getStatusCode() + '. Response body: ' + response.getBody()
				);
			}
		} catch(Exception e) {
			throw new YoobiCallException('Error upserting record in Yoobi: ' + e.getMessage());
		}
	}

	public class YoobiCallException extends Exception {}

	//Custom MetaDataTable ProfitValues is filled with the Token, URL and Filter     
	private static Map<String, String> ProfitValues {
		get {
			if(ProfitValues == NULL) { 
				ProfitValues = new Map<String, String>();
				for(ProfitValues__mdt pv : [SELECT DeveloperName, Value__c  FROM ProfitValues__mdt]) {
					ProfitValues.put(pv.DeveloperName, pv.Value__c);
				}
			}
			return ProfitValues;
		} 
		set;        
	}

	private static Boolean checkYoobiIntegrationEnabled(){
		List<Apex_Switch__mdt> yoobiSwitch = [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'YoobiIntegration'];
		return yoobiSwitch[0].Enabled__c;
	}
}