public class JobTriggerHandler {
	private System.TriggerOperation triggerOperation;
	private List<cxsrec__cxsPosition__c> newList;
	private List<cxsrec__cxsPosition__c> oldList;
	private Map<Id, cxsrec__cxsPosition__c> newMap;
	private Map<Id, cxsrec__cxsPosition__c> oldMap;
	
	public JobTriggerHandler(System.TriggerOperation triggerOperation, List<cxsrec__cxsPosition__c> newList, List<cxsrec__cxsPosition__c> oldList, Map<Id, cxsrec__cxsPosition__c> newMap, Map<Id, cxsrec__cxsPosition__c> oldMap) {
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList; 
	}
	
	public void execute() {
		
		switch on this.triggerOperation {
			when BEFORE_INSERT {
				checkLinkedinProofName(newList);
				urenPerWeekBerekening(newList);
				changeNewInternetBooleanAccordingToOldInternetBoolean(newList);
			}
			when AFTER_INSERT {
				checkBeschikbaarheid(newList, null);
				notifyWebsite(newMap, oldMap);
			}
			when BEFORE_UPDATE{
				checkLinkedinProofName(newList);
				urenPerWeekBerekening(newList);
				ifStatusIsClosedSetPublishToFalse(newList, oldMap);
				changeOldInternetBooleanAccordingToNewInternetBoolean(newList);
			}
			when AFTER_UPDATE {
				if(AntiRecursionCheck.firstRunJob) {
					checkBeschikbaarheid(newList, oldMap);
					AntiRecursionCheck.firstRunJob = false;
				}

				notifyWebsite(newMap, oldMap);
			}
			when AFTER_DELETE{
				
			}
		}
	}

	public static void urenPerWeekBerekening(List<cxsrec__cxsPosition__c> newList) {
		for (cxsrec__cxsPosition__c job : newList) {
			if(job.HERO_Hours_per_week__c != null) {
				if(job.HERO_Hours_per_week__c.contains('-')) {
					job.Minimaal_aantal_uur__c = Integer.valueOf(job.HERO_Hours_per_week__c.substringBefore(' - '));
					job.Maximaal_aantal_uur__c = Integer.valueOf(job.HERO_Hours_per_week__c.substringAfter(' - '));
				} else {
					job.Minimaal_aantal_uur__c =  Integer.valueOf(job.HERO_Hours_per_week__c);
					job.Maximaal_aantal_uur__c = Integer.valueOf(job.HERO_Hours_per_week__c);
				}
			}
		
			if(job.Maximaal_aantal_uur__c >= job.Minimaal_aantal_uur__c && job.Maximaal_aantal_uur__c != null && job.Minimaal_aantal_uur__c != null) {
				if (job.Maximaal_aantal_uur__c == job.Minimaal_aantal_uur__c ) {
					job.Uren_per_week__c = job.Maximaal_aantal_uur__c + ' uur per week';
				} else { 
					job.Uren_per_week__c = job.Minimaal_aantal_uur__c  + ' t/m ' + job.Maximaal_aantal_uur__c + ' uur per week';
				}
			} else { 
				if (job.Maximaal_aantal_uur__c == null && job.Minimaal_aantal_uur__c != null ) {
					job.Uren_per_week__c =  'Minimaal ' + job.Minimaal_aantal_uur__c + ' uur per week';
				} else if( job.Minimaal_aantal_uur__c == null && job.Maximaal_aantal_uur__c != null ) {
					job.Uren_per_week__c = 'Maximaal ' + job.Maximaal_aantal_uur__c + ' uur per week';
				} else {
					job.Uren_per_week__c = '';
				}
			}
		}
	}


	public static void checkBeschikbaarheid(List<cxsrec__cxsPosition__c> newList, Map<Id, cxsrec__cxsPosition__c> oldMap) {
		List<cxsrec__cxsPosition__c> jobsToEmail = new List<cxsrec__cxsPosition__c>();
		List<cxsrec__cxsPosition__c> jobsToEmailTeams = new List<cxsrec__cxsPosition__c>();

		Set<Id> jobsToUpdateIds = new Set<Id>();
		if(oldMap == null) {
			for(cxsrec__cxsPosition__c job : newList) {
				if(job.cxsrec__Status__c == 'Beschikbaar om over te nemen') {
					jobsToEmail.add(job);
				}

				jobsToEmailTeams.add(job);
			}
		}else{
			for(cxsrec__cxsPosition__c job : newList) {
				if(job.cxsrec__Status__c == 'Beschikbaar om over te nemen' && job.cxsrec__Status__c != oldMap.get(job.id).cxsrec__Status__c) {
					jobsToEmail.add(job);
				}else if((job.cxsrec__Status__c == 'Expected' || job.cxsrec__Status__c == 'Open' || job.cxsrec__Status__c == 'Filled') && oldMap.get(job.id).cxsrec__Status__c == 'Beschikbaar om over te nemen') {
					jobsToUpdateIds.add(job.Id);
				}

				if(job.HERO_Stage__c != oldMap.get(job.Id).HERO_Stage__c
				&& job.HERO_Stage__c == 'Closed') {
					jobsToEmailTeams.add(job);
				}
			}
		}
		
		List<cxsrec__cxsPosition__c> jobsToUpdate = [SELECT Id FROM cxsrec__cxsPosition__c WHERE Id IN :jobsToUpdateIds];

		for(cxsrec__cxsPosition__c job : jobsToUpdate) {
			job.Opnieuw_opgepakt_op__c = DateTime.now();
		}

		if(jobsToUpdate.size() > 0) {
			update jobsToUpdate;
		}
		if(jobsToEmail.size() > 0) {
			sendEmailBeschikbaar(jobsToEmail);
		}


		if(checkMailTeamsEnabled() || Test.isRunningTest()) {
		   if(jobsToEmailTeams.size() > 0) {
				sendMailToTeams(jobsToEmailTeams);
			}
		}
	}

	public static void sendEmailBeschikbaar(List<cxsrec__cxsPosition__c> jobsToEmail) {
		Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage>();
		for(cxsrec__cxsPosition__c job : jobsToEmail) {
			Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
			message.toAddresses = new String[] {LABEL.JobBeschikbaarMailAdres};
			message.setOrgWideEmailAddressId(LABEL.OrgWideEmailAanvragen);
			message.subject = 'Nieuwe aanvraag beschikbaar gemaakt om over te nemen door een ander team!';
			message.htmlbody = 'Hallo collega\'s! <br><br> Er is een nieuwe aanvraag beschikbaar gemaakt om door een ander team overgenomen te worden, dus wees er snel bij! <br> Er wordt gezocht naar een <a href="https://heroint.lightning.force.com/';
			message.htmlbody += job.Id + '">'+ job.cxsrec__Position_name__c + '</a> voor ' + job.cxsrec__Account_name__c  + ' te ' + job.cxsrec__Location__c + '.';
			message.htmlbody += '<br> <br> Startdatum van doorlooptijd: ' + Utility.formatDateTimeToStringDDMMYYYY(job.cxsrec__Start_date__c) + ' en externe deadline: ';
			message.htmlbody += job.HERO_External_deadline__c != null ? Utility.formatDateTimeToStringDDMMYYYY(job.HERO_External_deadline__c) + '.' : 'geen.';
			message.htmlbody += '<br><br> Als je graag aan de slag gaat met deze aanvraag, druk dan op de "Claim aanvraag" knop!<br>Neem ook even contact op met de oorspronkelijke accountmanager.';
			message.htmlbody += '<br><br> Met vriendelijke groet, <br><br> Hero';
			messages.add(message);
		}

		if(!Test.isRunningTest() && messages.size() > 0) {
			Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
		}
	}

	public static void sendMailToTeams(List<cxsrec__cxsPosition__c> sendMailToTeams)
	{
		Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();

		for(cxsrec__cxsPosition__c job : sendMailToTeams) {
			Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
			message.setUseSignature(false);

			String mailTo = 'a5a5cd14.hero.eu@emea.teams.ms';
			String branch = 'Vestiging onbekend';

			if(String.isNotBlank(job.Vestiging__c)) {
				branch = job.Vestiging__c;
				String branchLabel = 'TeamsMail' + branch;

				if (System.Label.translationExists('', 'TeamsMail' + branch, 'en')) {
					mailTo = System.Label.get('', 'TeamsMail' + branch);
				}
			}

			// mailTo = 'a5a5cd14.hero.eu@emea.teams.ms'; // Force mail to be Hero ICT Test kanaal

			message.toAddresses = new String[] {mailTo};

			//message.setOrgWideEmailAddressId(LABEL.OrgWideEmailAanvragen);
			message.subject = branch + ': ' + (job.HERO_Stage__c == 'Closed' ? 'aanvraag gesloten' : 'nieuwe aanvraag');
			message.htmlbody = '';

			if(job.HERO_Stage__c == 'Closed') {
				message.htmlbody += '<strong>Reden sluiting</strong>: ' + job.cxsrec__Status__c + '<br><br>';

				if(String.isNotBlank(job.HERO_Notes__c)) {
					message.htmlbody += '<strong>Opmerking</strong>: ' + job.HERO_Notes__c + '<br><br>';
				}
			}

			if(String.isBlank(job.Vestiging__c)) {
				// System.debug(job.Vestiging__c);
				message.htmlbody += '<strong style="color: red;">Vestiging onbekend</strong>. Controleer of de vestiging is ingevoerd bij de aanvraag. En/of controleer of er een Custom Label is ingevoerd met het juiste teams email adres<br><br>';
				message.htmlbody += '<strong>Job ID:</strong> ' + job.Id + '<br><br>';
			}

			message.htmlbody += '<table>';
				message.htmlbody += '<tr><td style="width: 200px;"><strong>Functietitel:</strong></td><td>' + job.HERO_Customer_Job_Name__c + '</td></tr>';
				message.htmlbody += '<tr><td><strong>Datum van aanvraag:</strong></td><td>' + Utility.formatDateTimeToStringDDMMYYYY(job.cxsrec__Job_start_date__c) + '</td></tr>';
				message.htmlbody += '<tr><td><strong>Klantnaam:</strong></td><td>' + job.cxsrec__Account_name__c + '</td></tr>';
				message.htmlbody += '<tr><td><strong>Team:</strong></td><td>' + job.Team__c + '</td></tr>';
				message.htmlbody += '<tr><td><strong>Aantal uur + periode:</strong></td><td>' + job.HERO_Hours_per_week__c + ' uur + ' + job.HERO_Duration__c + '</td></tr>';
			message.htmlbody += '</table><br>';

			messages.add(message);
		}

		if(!Test.isRunningTest() && messages.size() > 0) {
			Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
		}
	}
	
	public static void checkLinkedinProofName(List<cxsrec__cxsPosition__c> newList) {
		for(cxsrec__cxsPosition__c job : newList) {
			if(job.RecordTypeId != Label.PortalRecordTypeJob) {
				checkname(job.cxsrec__Position_name__c, job);
				if(job.Name_is_not_external_friendly__c) {
					if(String.isNotBlank(job.LinkedIn_Job_Title__c)) {
						checkname(job.LinkedIn_Job_Title__c, job);
					}
				}else{
					job.LinkedIn_Job_Title__c = job.cxsrec__Position_name__c;
				}
			}
		}
	}

	public static void checkName(String name, cxsrec__cxsPosition__c Job) {
        if (String.isBlank(name)) {
            job.Name_is_not_external_friendly__c = true;
            return;
        }
            
		List<String> characters = name.split('');
		List<String> words = new List<String>();
		String word = '';
		Integer wordCount = 0;
		Boolean foundNotExternalFriendly = false;
		for(String ch : characters) {
			if(ch != ' ' && ch != ',' && ch != '-' && ch != ':' && ch != ';') {
				word += ch;
				wordCount++;
				if(CH == 'M') {
					wordCount++;
				}
				if(wordCount >= 19) {
					foundNotExternalFriendly = true;
				} 
			}else{
				words.add(word);
				word = '';
				wordCount = 0;
			}
		}
		if(foundNotExternalFriendly) {
			job.Name_is_not_external_friendly__c = true;
		}
		else{
			job.Name_is_not_external_friendly__c = false;
		}
	}

	public static void ifStatusIsClosedSetPublishToFalse(List<cxsrec__cxsPosition__c> newList, Map<Id, cxsrec__cxsPosition__c> oldMap) {
		Set<Id> idsToClose = new Set<Id>();

		Set<String> statussesToLookFor = new Set<String>{
			'Expected', 'Cancelled', 'Filled'
		};

		Set<String> stagesToLookFor = new Set<String>{
			'Theoretically filled', 'Filled', 'Closed'
		};

		Map<Id, Schema.RecordTypeInfo> rtMap = cxsrec__cxsPosition__c.sobjectType.getDescribe().getRecordTypeInfosById();

		for(cxsrec__cxsPosition__c job : newList) {
			cxsrec__cxsPosition__c oldJob = new cxsrec__cxsPosition__c();
			
			if(oldMap != null && oldMap.get(job.Id) != null) {
				oldJob = oldMap.get(job.Id);
			}

			String recordTypeName = rtMap.get(job.RecordTypeId).getDeveloperName();
					
			if(recordTypeName == 'HERO_Internal_job') {
				if(statussesToLookFor.contains(job.cxsrec__Status__c) && job.Publish_to_website__c == true
				&& oldJob != null && oldJob.Publish_to_website__c == true) {
					job.Publish_to_website__c = false;
					idsToClose.add(job.Id);
				}
			} else {
				if(stagesToLookFor.contains(job.HERO_Stage__c) && job.Publish_to_website__c == true 
				&& oldJob != null && oldJob.Publish_to_website__c == true) {
					job.Publish_to_website__c = false;
					idsToClose.add(job.Id);
				}
			}
		}

		System.debug('idsToClose here');
		System.debug(idsToClose);
	}

	// cxsrec__Channel_Internet__c can be enabled during job creation
	// If it's true, we need Publish_to_website__c to also be true
	public static void changeNewInternetBooleanAccordingToOldInternetBoolean(List<cxsrec__cxsPosition__c> newList) {
		for(cxsrec__cxsPosition__c job : newList) {
			if(job.cxsrec__Channel_Internet__c == true && job.Publish_to_website__c == false) {
				job.Publish_to_website__c = true;
			}
		}
	}

	// cxsrec__Channel_Internet__c is still necessary for people to reply to vacancies 
	// Therefore if Publish_to_website__c is true, we need cxsrec__Channel_Internet__c to also be true
	// I am not proud of this
	public static void changeOldInternetBooleanAccordingToNewInternetBoolean(List<cxsrec__cxsPosition__c> newList) {
		for(cxsrec__cxsPosition__c job : newList) {
			if(job.Publish_to_website__c == true && job.cxsrec__Channel_Internet__c == false) {
				job.cxsrec__Channel_Internet__c = true;
			}

			if(job.Publish_to_website__c == false && job.cxsrec__Channel_Internet__c == true) {
				job.cxsrec__Channel_Internet__c = false;
			}
		}
	}

	public static void notifyWebsite(Map<Id, cxsrec__cxsPosition__c> newMap, Map<Id, cxsrec__cxsPosition__c> oldMap) {
		Set<Id> idsToProcess = new Set<Id>();

		Set<String> fieldsToCompare = new Set<String>{
			'HERO_WP_Publish_Status__c', 'Region_text__c', 'HERO_Intro_text__c', 'cxsrec__Job_description__c', 'HERO_Duration__c', 'HERO_External_deadline__c',
			'Startdate_text__c', 'HERO_Hours_per_week__c', 'cxsrec__Job_requirements__c', 'Hero_Job_Site__c', 'RecordTypeId', 'cxsrec__Account__c', 'cxsrec__Hard_Criteria__c',
			'Website_taal__c', 'Defensie_Intro__c', 'Defensie_voorwaarden__c', 'Interne_vestiging__c', 'cxsrec__Account_name__c', 'Korte_Bedrijfsomschrijving__c',
			'cxsrec__Position_name__c', 'Name', 'cxsrec__Status__c', 'HERO_Employment_type_formula__c', 'HERO_Salary__c', 'cxsrec__Location__c',
			'cxsrec__Recruiter__c', 'HERO_Job_Category__c', 'HERO_Stage__c', 'Publish_to_website__c', 'HERO_Still_searching__c'
		};

		for(Id recordId : newMap.keySet()) {
			cxsrec__cxsPosition__c newJob = newMap.get(recordId);
			cxsrec__cxsPosition__c oldJob = new cxsrec__cxsPosition__c();

			System.debug('RecordId: ' + String.valueOf(newJob.Id));
			System.debug('Publish_to_website__c: ' + String.valueOf(newJob.Publish_to_website__c));
			
			if(oldMap != null && oldMap.get(recordId) != null) {
				oldJob = oldMap.get(recordId);
			}

			Boolean hasRelevantChange = false;

			if(oldJob == null && newJob.Publish_to_website__c == true) {
				hasRelevantChange = true;
			}

			if(hasRelevantChange == false) {
				for(String field : fieldsToCompare) {
					if(newJob.get(field) != oldJob.get(field)) {
						hasRelevantChange = true;
						break;
					}
				}
			}

			if(hasRelevantChange == true) {
				if(WebsiteConnector.getRecruiterId(newJob) == null) {
					System.debug('No recruiter found, async will not start');
					continue;
				}

				if(newJob.Publish_to_website__c == true
				||(oldJob != null && newJob.Publish_to_website__c == false && oldJob.Publish_to_website__c == true)) {
					idsToProcess.add(recordId);
				}
			}
		}
		
		System.debug('idsToProcess here');
		System.debug(idsToProcess);

		if(idsToProcess.size() > 0) {
			AsyncUtil.runAsyncScript(idsToProcess, 'WebsiteJobRequest');
		}
	}

	private static Boolean checkMailTeamsEnabled() {
		List<Apex_Switch__mdt> MailTeamsSwitch = [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'MailTeams'];
		return MailTeamsSwitch[0].Enabled__c;
	}

	private static Boolean checkWebsiteConnectorEnabled() {
		return [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'WebsiteConnector'][0].Enabled__c;
	}

	public class WebsiteErrorException extends Exception {}

	public class TooLongException extends Exception {}
}