// TODO sent reminder mail if file uploaded is older than 30 minutes ago and dossier items status is open

global class DossierItemScheduler implements Schedulable {
	private static final String OPEN_STATUS = 'Open';
	private static final Datetime CREATED_BEFORE = Test.isRunningTest() ? Datetime.now() : Datetime.now().addMinutes(-30);
	private static final Datetime CREATED_AFTER = Datetime.now().addMinutes(-60);

	global void execute(SchedulableContext sc) {
		run();
	}

	public void run() {
		remindCandidatesOfUnsubmittedDossierItems();
	}

	private void remindCandidatesOfUnsubmittedDossierItems() {
		List<Contact> contactsWithOpenItems = getContactsWithOpenDossierItems();
		
		if (!contactsWithOpenItems.isEmpty()) {
			sendReminderMail(contactsWithOpenItems);
		}
	}

	@TestVisible
	private List<Contact> getContactsWithOpenDossierItems() {
		Set<Id> dossierItemsWithOldContent = new Set<Id>();
		for (ContentDocumentLink cdl : [
			SELECT LinkedEntityId 
			FROM ContentDocumentLink 
			WHERE LinkedEntityId IN (
				SELECT Id FROM Dossier_item__c WHERE Status__c = :OPEN_STATUS
			)
			AND ContentDocument.LatestPublishedVersion.CreatedDate <= :CREATED_BEFORE
			AND ContentDocument.LatestPublishedVersion.CreatedDate >= :CREATED_AFTER
		]) {
			dossierItemsWithOldContent.add(cdl.LinkedEntityId);
		}

		Set<Id> candidateIds = new Set<Id>();
		for (Dossier_item__c item : [
			SELECT Assigned_to_candidate__c 
			FROM Dossier_item__c 
			WHERE Id IN :dossierItemsWithOldContent
		]) {
			candidateIds.add(item.Assigned_to_candidate__c);
		}

		List<Contact> contactsWithOpenItems = [
			SELECT Id, cxsrec__User__r.Email, cxsrec__User__r.LanguageLocaleKey
			FROM Contact
			WHERE Id IN (
				SELECT cxsrec__Contact__c 
				FROM cxsrec__cxsCandidate__c 
				WHERE Id IN :candidateIds
			)
			AND cxsrec__User__r.IsActive = true
			AND Do_not_remind__c = false
		];

		return contactsWithOpenItems;
	}

	/** Orchestrates the email creation and sending process*/
	private void sendReminderMail(List<Contact> contacts) {
		List<Messaging.SingleEmailMessage> emails = createEmailMessages(contacts);
		sendEmails(emails);
	}

	/** Creates email messages for each contact using appropriate language templates*/
	private List<Messaging.SingleEmailMessage> createEmailMessages(List<Contact> contacts) {
		List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
		Map<String, EmailTemplate> templatesByLanguage = getEmailTemplates();
		
		for (Contact item : contacts) {
			EmailTemplate template = getTemplateForUser(
				templatesByLanguage, 
				item.cxsrec__User__r.LanguageLocaleKey
			);
			
			if (template != null) {
				emails.add(createSingleEmail(item, template));
			}
		}
		
		return emails;
	}

	/** Retrieves all email templates that match the 'Outstanding_dossier_items' pattern*/
	@TestVisible
	private Map<String, EmailTemplate> getEmailTemplates() {
		Map<String, EmailTemplate> templatesByLanguage = new Map<String, EmailTemplate>();

		for (EmailTemplate template : [
			SELECT Id, Name 
			FROM EmailTemplate 
			WHERE Name LIKE 'Outstanding_dossier_items%'
		]) {
			templatesByLanguage.put(template.Name, template);
		}
		
		return templatesByLanguage;
	}

	/** 
	 * Selects the appropriate template based on user's language
	 * Falls back to default template if language-specific one isn't found
	*/
	@TestVisible
	private EmailTemplate getTemplateForUser(Map<String, EmailTemplate> templatesByLanguage, String userLanguage) {
		String templateName = 'Outstanding_dossier_items_' + userLanguage;
		return templatesByLanguage.get(templateName) ?? templatesByLanguage.get('Outstanding_dossier_items');
	}

	/** Creates a single email message for a contact using the specified template*/
	private Messaging.SingleEmailMessage createSingleEmail(Contact item, EmailTemplate template) {
		Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
		mail.setToAddresses(new String[]{ item.cxsrec__User__r.Email });
		mail.setTemplateId(template.Id);
		mail.setTargetObjectId(item.Id);
		mail.setOrgWideEmailAddressId([SELECT Id FROM OrgWideEmailAddress WHERE Address = 'no-reply@hero.eu'].Id);
		
		return mail;
	}

	/** Sends the prepared email messages and handles any errors*/
	private void sendEmails(List<Messaging.SingleEmailMessage> emails) {
		try {
			if (!emails.isEmpty()) {
				Messaging.sendEmail(emails);
			}
		} catch (Exception e) {
			System.debug('Failed to send emails: ' + e.getMessage());
		}
	}
}