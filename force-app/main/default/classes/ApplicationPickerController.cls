public with sharing class ApplicationPickerController {
	@AuraEnabled(cacheable=true)
	public static List<cxsrec__cxsJob_application__c> getRelevantApplications(Id jobId) {
		Set<String> statusStartsWith = new Set<String>{'9%'};

		List<cxsrec__cxsJob_application__c> applications = [
			SELECT Id, cxsrec__Status__c, cxsrec__Candidate__r.cxsrec__Nice_name__c
			FROM cxsrec__cxsJob_application__c
			WHERE cxsrec__Position__c = :jobId
			AND (NOT cxsrec__Status__c LIKE :statusStartsWith)
			ORDER BY cxsrec__Status__c DESC, cxsrec__Candidate__r.cxsrec__Nice_name__c ASC
		];

		return applications;
	}

	@AuraEnabled()
	public static List<Id> sendApplications(Id positionId, List<Id> applicationIds){
		List<Application_Picker_Event__e> applicationPickerEventsToCreate = new List<Application_Picker_Event__e>();
		Map<Id, cxsrec__cxsPosition__c> jobsToUpdate = new Map<Id, cxsrec__cxsPosition__c>();
		Map<Id, Id> applicationPerCxsAttachment = new Map<Id, Id>();
		Map<Id, Id> attachmentPerApplication = new Map<Id, Id>();
		List<cxsrec__cxsJob_application__c> applications = getApplications(applicationIds);
		
		// Get attachments relevant to application ids
		// And fill map with cxsAttachment id as key and cxsrec__Job_application__c as value
		for(cxsrec__cxsAttachment__c att : [
			SELECT Id, cxsrec__Job_application__c
			FROM cxsrec__cxsAttachment__c
			WHERE cxsrec__Job_application__c IN :applicationIds
			AND cxsrec__Type__c = 'CV'
		]){
			applicationPerCxsAttachment.put(att.Id, att.cxsrec__Job_application__c);
		}

		// POSSIBLE IMPOSSIBLE better way
		// List<Attachment> attachments = [SELECT Id, Parent.cxsrec__Job_application__c FROM Attachment WHERE Parent.cxsrec__Job_application__c IN :applicationIds AND Parent.cxsrec__Type__c = 'CV'];

		// Get attachments where cxsAttachments ids are found
		// And fill map with job application id as key and attachment id as value
		for(Attachment att : [SELECT Id, ParentId FROM Attachment WHERE ParentId IN :applicationPerCxsAttachment.keySet() AND (NOT Name LIKE '%.XML')]){
			attachmentPerApplication.put(applicationPerCxsAttachment.get(att.ParentId), att.Id);
		}

		// System.debug('applications');
		// System.debug(applications);

		for(cxsrec__cxsJob_application__c app : applications){
			Application_Picker_Event__e event = new Application_Picker_Event__e(
				Address__c = app.cxsrec__Candidate__r.cxsrec__Address_line_1__c,
				Application_Id__c = app.Id,
				Attachment_Id__c = attachmentPerApplication.get(app.Id),
				Available_From__c = app.Hero_available_from__c ?? System.today(), // TODO Available from wordt niet altijd ingevuld
				City__c = app.cxsrec__Candidate__r.cxsrec__Town_city__c,
				Country__c = app.cxsrec__Candidate__r.cxsrec__Country__c,
				Date_Of_Birth__c = app.cxsrec__Candidate__r.cxsrec__Date_of_birth__c,
				Email__c = app.cxsrec__Candidate__r.cxsrec__E_mail_address__c,
				External_Position_Id__c = app.cxsrec__Position__r.cxsrec__External_ID__c,
				First_Name__c = app.cxsrec__Candidate__r.cxsrec__First_name__c,
				Gender__c = app.cxsrec__Candidate__r.cxsrec__Gender__c,
				Hours_Per_Week__c = app.cxsrec__Candidate__r.cxsrec__Hours_per_week__c ?? 0, // TODO Hours per week onbekend want niemand vult het in omdat het niet op de page layout staat
				Last_Name__c = app.cxsrec__Candidate__r.cxsrec__Last_name__c,
				Mobile_Phone__c = app.cxsrec__Candidate__r.cxsrec__mobilePhone__c,
				Position_Id__c = app.cxsrec__Position__c,
				Position_Name__c = app.cxsrec__Position__r.Name,
				Postal_Code__c = app.cxsrec__Candidate__r.cxsrec__Postcode__c,
				Preposition__c = app.cxsrec__Candidate__r.cxsrec__Last_name_prefix__c,
				Rate_Per_Hour__c = app.HERO_Agreed_rate__c ?? 0
			);

			cxsrec__cxsPosition__c updatedJob = new cxsrec__cxsPosition__c(
				Id = app.cxsrec__Position__c,
				Platform_Event_Last_Publish_DateTime__c = System.now()
			);

			jobsToUpdate.put(updatedJob.Id, updatedJob);
			applicationPickerEventsToCreate.add(event);
		}

		Set<Id> successIds = new Set<Id>();

		// Call method to publish events
		List<Database.SaveResult> srList = EventBus.publish(applicationPickerEventsToCreate);
		// Inspect publishing result
		for(Database.SaveResult sr : srList){
			if (sr.isSuccess()) {
				System.debug('Successfully published event.');
				successIds.add(sr.getId());

				System.debug('successIds after adding');
				System.debug(successIds);
			} else {
				for(Database.Error err : sr.getErrors()) {
					System.debug('Error returned: ' + err.getStatusCode() + ' - ' + err.getMessage());
				}
			}
		}

		update jobsToUpdate.values();

		return new List<Id>(successIds);
	}

	public static List<cxsrec__cxsJob_application__c> getApplications(List<Id> applicationIds){
		String queryString = 'SELECT '
				+ 'Id, cxsrec__Position__c, cxsrec__Position__r.cxsrec__External_ID__c, Hero_available_from__c, cxsrec__Position__r.Name,'
				+ 'cxsrec__Candidate__r.cxsrec__Gender__c, cxsrec__Candidate__r.cxsrec__Date_of_birth__c,'
				+ 'cxsrec__Candidate__r.cxsrec__Country__c, cxsrec__Candidate__r.cxsrec__Address_line_1__c, cxsrec__Candidate__r.cxsrec__Postcode__c, cxsrec__Candidate__r.cxsrec__Town_city__c,'
				+ 'cxsrec__Candidate__r.cxsrec__E_mail_address__c, cxsrec__Candidate__r.cxsrec__First_name__c, cxsrec__Candidate__r.cxsrec__Last_name__c, cxsrec__Candidate__r.cxsrec__mobilePhone__c,'
				+ 'cxsrec__Candidate__r.cxsrec__Last_name_prefix__c, cxsrec__Candidate__r.cxsrec__Hours_per_week__c, HERO_Agreed_rate__c'
			+ ' FROM '
				+ 'cxsrec__cxsJob_application__c'
			+ ' WHERE '
				+ 'Id IN :applicationIds';

		List<cxsrec__cxsJob_application__c> applications;

		try {
			applications = Database.query(queryString);
		} catch (Exception e) {
			// Handle the exception
			System.debug('An error occurred: ' + e.getMessage());
		}

		return applications;
	}
}