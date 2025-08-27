public class WebsiteConnector
{
	public static List<String> fieldNames = new List<String>{
		'HERO_WP_Publish_Status__c', 'Id', 'Region_text__c', 'HERO_Intro_text__c', 'cxsrec__Job_description__c', 'HERO_Duration__c',
		'HERO_External_deadline__c', 'Startdate_text__c', 'HERO_Hours_per_week__c', 'cxsrec__Job_requirements__c', 'Hero_Job_Site__c',
		'cxsrec__Account__c', 'cxsrec__Hard_Criteria__c', 'Website_taal__c', 'Defensie_Intro__c', 'Defensie_voorwaarden__c',
		'Interne_vestiging__c', 'cxsrec__Account_name__c', 'Korte_Bedrijfsomschrijving__c', 'cxsrec__Position_name__c', 'Name',
		'cxsrec__Status__c', 'HERO_Employment_type_formula__c', 'HERO_Salary__c', 'cxsrec__Location__c', 'cxsrec__Recruiter__c',
		'cxsrec__HR_advisor__c', 'HERO_Job_Category__c', 'Publish_to_website__c', 'Website_published_URL__c',
		'RecordTypeId'//, 'RecordType.Name', 
	};

	public static void executeWebsiteJobRequest(List<String> jobIds)
	{
		System.debug('----------------------------------------- Website connector reached');
		
		if(!checkWebsiteConnectorEnabled() && !Test.isRunningTest()) {
			throw new WebsiteErrorException('Website Connector is disabled, check the "Apex Switch" Custom Metadata Type');
		}

		List<cxsrec__cxsPosition__c> jobs = getData(jobIds);

		System.debug('Jobs where data was fetched: ' + jobs.size());

		if (jobs.isEmpty()) {
			return;  // Exit early if no jobs are found
		}

		List<Map<String, Object>> processedJobs = processJobs(jobs);

		System.debug('Jobs that were processed: ' + processedJobs.size());

		if (processedJobs.isEmpty()) {
			return;  // Exit early if no jobs are processed
		}

		List<cxsrec__cxsPosition__c> jobsToUpdate = new List<cxsrec__cxsPosition__c>();

		for(Map<String, Object> processedJob : processedJobs) {
			System.debug('Now processing job id: ' + (String) processedJob.get('Id'));

			String prettyJsonString = JSON.serializePretty(processedJob);
			// System.debug('prettyJsonString: ' + prettyJsonString);

			String jsonString = JSON.serialize(processedJob);
			
			Httpresponse response = makeUnlocCallout(jsonString);

			if(response.getStatusCode() != 200 && response.getStatusCode() != 201) {
				System.debug('Something went wrong: ' + response.getStatusCode() + ': ' + String.valueOf(response.getBody()));
				throw new WebsiteErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()));
			}else{
				WebsiteResponse websiteResponse = (WebsiteResponse) JSON.deserialize(String.valueOf(response.getBody()), WebsiteResponse.class);
				System.debug('websiteResponse: ' + websiteResponse);

				if(websiteResponse.success == true
				&& !websiteResponse.data.isEmpty()
				&& processedJob.get('Website_published_URL__c') != websiteResponse.data[0].url) {
					jobsToUpdate.add(new cxsrec__cxsPosition__c(
						Id = (Id) processedJob.get('Id'),
						Website_published_URL__c = (String) websiteResponse.data[0].url
					));
				} else {
					System.debug('End of code error: ' + (String)processedJob.get('Id'));
					System.debug('prettyJsonString: ' + prettyJsonString);

					if(processedJob.get('Website_published_URL__c') != websiteResponse.data[0].url || websiteResponse.data[0].url == null){
						throw new WebsiteErrorException('End of code error: ' + (String)processedJob.get('Id') + '<br>' + JSON.serialize(websiteResponse));
					}else{
						System.debug('URL is already on the job: ' + (String)processedJob.get('Id'));
					}
				}
			}
		}

		System.debug('Amount jobs to update: ' + jobsToUpdate.size());

		System.debug('jobsToUpdate');
		System.debug(jobsToUpdate);

		if(!jobsToUpdate.isEmpty()) {
			update jobsToUpdate;
		}
	}

	// TODO Website update method. Small setup present in JobTriggerHandler & QueueableHandler
	public static void executeWebsiteUpdateJobRequest(List<Id> jobIds)
	{
		if(!checkWebsiteConnectorEnabled() && !Test.isRunningTest()) {
			throw new WebsiteErrorException('Website Connector is disabled, check the "Apex Switch" Custom Metadata Type');
		}
	}

	public static List<cxsrec__cxsPosition__c> getData(List<Id> jobIds)
	{
		 // Join the field names into a comma-separated string
		String fieldNamesString = String.join(fieldNames, ', ');

		// Dynamically build the SOQL query string
		String queryString = 'SELECT ' + fieldNamesString + ' FROM cxsrec__cxsPosition__c WHERE Id IN :jobIds';

		// Execute the query and return the result
		return Database.query(queryString);
	}

	public static List<Map<String, Object>> processJobs(List<cxsrec__cxsPosition__c> jobs)
	{
		// Map<String, String> recruiterIdPerJobIdMap = new Map<String, String>();
		Set<Id> contactIds = new Set<Id>();
		
		// First get recruiter User fields
		for(cxsrec__cxsPosition__c job : jobs) {
			// Get correct recruiter contact based on recordTypeId
			Id recruiterId = getRecruiterId(job);

			if(recruiterId != null) {
				// recruiterIdPerJobIdMap.put(job.Id, recruiterId);
				contactIds.add(recruiterId);
			} else {
				System.debug('Recruiter missing on job id: ' + job.Id);
				System.debug('Record type: ' + Schema.SObjectType.cxsrec__cxsPosition__c.getRecordTypeInfosById().get(job.RecordTypeId).getDeveloperName());
				System.debug('prettyJsonString: ' + JSON.serializePretty(job));

				throw new WebsiteErrorException('Recruiter missing on job id: ' + job.Id);
			}
		}

		Map<Id, Contact> recruiters = contactIds.isEmpty() 
			? new Map<Id, Contact>()
			: new Map<Id, Contact>([
				SELECT Id, Related_to_user__c, Related_to_user__r.Name, Related_to_user__r.Email, Related_to_user__r.MobilePhone
				FROM Contact
				WHERE Id IN :contactIds
			]);

		// Make new list of cxsrec__cxsPosition__c objects consisting only populated fields
		List<Map<String, Object>> processedJobs = new List<Map<String, Object>>();

		// Then put it all together
		for(cxsrec__cxsPosition__c job : jobs) {
			Map<String, Object> processedJob = new Map<String, Object>();

			for (String fieldName : fieldNames) {
				processedJob.put(fieldName, job.get(fieldName));
			}

			Contact recruiter = recruiters.get(getRecruiterId(job));

			if(recruiter != null) {
				processedJob.put('recruiterData_Id', (String) recruiter.Related_to_user__c);
				processedJob.put('recruiterData_Name', (String) recruiter.Related_to_user__r.Name);
				processedJob.put('recruiterData_Email', (String) recruiter.Related_to_user__r.Email);
				processedJob.put('recruiterData_MobilePhone', (String) recruiter.Related_to_user__r.MobilePhone);

				processedJobs.add(processedJob);
			}
		}

		return processedJobs;
	}

	public static Id getRecruiterId(cxsrec__cxsPosition__c job)
	{
		if (job.RecordTypeId == null) {
			return null;
		}

		String recordTypeId = Id.valueOf(job.RecordTypeId);

		String recordTypeName = Schema.SObjectType.cxsrec__cxsPosition__c.getRecordTypeInfosById().get(job.RecordTypeId).getDeveloperName();
		
		switch on recordTypeName {
			when 'Vacancy' { // Schrodingers record type; is it permanent or interim?
				return job.cxsrec__HR_advisor__c;
			}
			when 'HERO_Internal_job' { // Internal
				return job.cxsrec__Recruiter__c;
			}
			when 'HERO_W_S_job' { // W&S
				return job.cxsrec__HR_advisor__c;
			}
			when else {
				return null;
			}
		}
	}

	public static HttpResponse makeUnlocCallout(String jsonString)
	{
		Website_connector__mdt conn = Website_connector__mdt.getInstance('Hero_eu_API');

		Http http = new Http();
		HttpRequest request = new HttpRequest(); 

		request.setMethod(conn.Method__c);
		request.setTimeout(120000); 
		request.setHeader('Content-Type', 'application/json');
		request.setHeader('Accept', '*/*');
		request.setHeader('X-Auth-Token', conn.Value__c);
		
		request.setBody(jsonString);

		request.setEndpoint(conn.URL__c);

		HttpResponse response = new HttpResponse();

		// System.debug('JSON BODY: ' + jsonString);

		try {
			response = http.send(request);
		} catch (Exception e) {
			System.debug('An error occurred during HTTP callout: ' + e.getMessage());
		}

		System.debug('RESPONSE CODE: ' + response.getStatusCode());
		System.debug('RESPONSE BODY: ' + response.getBody());

		return response;
	}

	private static Boolean checkWebsiteConnectorEnabled()
	{
		return [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'WebsiteConnector'][0].Enabled__c;
	}

	public class WebsiteErrorException extends Exception {}

	public class WebsiteResponse
	{
		public Boolean success;
		public List<WebsiteResponseData> data;
	}

	public class WebsiteResponseData
	{
		public String action;
		public String site;
		public String url;
	}
}


// Code test for workbench
/*
Map<String, Schema.SObjectField> fieldMap = new Map<String, Schema.SObjectField>();

for (Schema.SObjectField field : cxsrec__cxsPosition__c.SObjectType.getDescribe().fields.getMap().values()) {
	fieldMap.put(field.getDescribe().getName(), field);
}

String fields = String.join(new List<String>(fieldMap.keySet()), ',');
cxsrec__cxsPosition__c job;

try {
	job = Database.query('SELECT ' + fields + ', RecordType.Name FROM cxsrec__cxsPosition__c WHERE Id = \'a0wAZ000001oAIZYA2\' LIMIT 1');
} catch (Exception e) {
	// Handle the exception
	System.debug('An error occurred: ' + e.getMessage());
}

switch on job.RecordTypeId {
	when '0120X000000NJoYQAW' { // Interim
		Contact recruiterContact = [SELECT Related_to_user__c FROM Contact WHERE Id = :job.cxsrec__HR_advisor__c LIMIT 1];
		User recruiter = [SELECT Name, Email, MobilePhone FROM User WHERE Id = :recruiterContact.Related_to_user__c LIMIT 1];
	}
	when '0120X000000OgusQAC' { // Internal
		Contact recruiterContact = [SELECT Related_to_user__c FROM Contact WHERE Id = :job.cxsrec__Recruiter__c LIMIT 1];
		User recruiter = [SELECT Name, Email, MobilePhone FROM User WHERE Id = :recruiterContact.Related_to_user__c LIMIT 1];
	}
	when '0120X000000OguxQAC' { // W&S
		Contact recruiterContact = [SELECT Related_to_user__c FROM Contact WHERE Id = :job.cxsrec__HR_advisor__c LIMIT 1];
		User recruiter = [SELECT Name, Email, MobilePhone FROM User WHERE Id = :recruiterContact.Related_to_user__c LIMIT 1];
	}
	when else {
	}
}

// Make new list of cxsrec__cxsPosition__c objects consisting only populated fields
Map<String, Object> processedJob = new Map<String, Object>();

for (Schema.SObjectField field : job.getSObjectType().getDescribe().fields.getMap().values()) {
	// Get the API name of the field as a string
	String fieldName = field.getDescribe().getName();
	switch on fieldName {
		// when 'HERO_External_deadline__c' {
		//  job.HERO_External_deadline__c = Date.today().addDays(10);
		// }
		// when 'Defensie_voorwaarden__c' {
		//  job.Defensie_voorwaarden__c = 'hoi';
		// }
		// when 'Defensie_Intro__c' {
		//  job.Defensie_Intro__c = 'hoi';
		// }
		// when 'Interne_vestiging__c' {
		//  job.Interne_vestiging__c = 'Alkmaar';
		// }
		// when 'Korte_Bedrijfsomschrijving__c' {
		//  job.Korte_Bedrijfsomschrijving__c = 'Werken';
		// }
		when else {
		}
	}
	// Populate the map with the field and its value
	processedJob.put(fieldName, job.get(field));
}

processedJob.put('recruiterData_Id', recruiter.Id);
processedJob.put('recruiterData_Name', recruiter.Name);
processedJob.put('recruiterData_Email', recruiter.Email);
processedJob.put('recruiterData_MobilePhone', recruiter.MobilePhone);
String jsonString = JSON.serializePretty(processedJob);
System.debug('jsonString');
System.debug(jsonString);
*/