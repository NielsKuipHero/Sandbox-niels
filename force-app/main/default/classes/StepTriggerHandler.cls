public without sharing class StepTriggerHandler{
	private static final String VENDOR_TYPE_VENDOR = 'Vendor';
	private static final String VENDOR_TYPE_INDEPENDENT = 'Independent contractor';
	private static final Integer WORKFLOW_EVENT_UNIQUE_NUMBER = 92;
	private System.TriggerOperation triggerOperation;
	private List<cxsrec__cxsStep__c> newList;
	private List<cxsrec__cxsStep__c> oldList;
	private Map<Id, cxsrec__cxsStep__c> newMap;
	private Map<Id, cxsrec__cxsStep__c> oldMap;
 
	public StepTriggerHandler(System.TriggerOperation triggerOperation, List<cxsrec__cxsStep__c> newList, List<cxsrec__cxsStep__c> oldList, Map<Id, cxsrec__cxsStep__c> newMap, Map<Id, cxsrec__cxsStep__c> oldMap){
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;
	}
	
	public void execute(){
		switch on this.triggerOperation {
			when BEFORE_INSERT {
			}
			when AFTER_INSERT {
				this.createStaffingPlacement();
			}
			when BEFORE_UPDATE {
			}
			when AFTER_UPDATE {
			}
			when BEFORE_DELETE{
			}
			when AFTER_DELETE {
			}
		}
	}
	
	private void createStaffingPlacement(){
		List<cxsrec__cxsStep__c> steps = getPlacementCreationSteps();

		if(steps.isEmpty()) {
			return;
		}

		Map<Id, Contact> existingContactsByCandidateId = getExistingProfessionalsByCandidateId(steps);
		Map<Id, Contact> professionalsByStepId = new Map<Id, Contact>();
		Map<Id, Contact> newContactByCandidateId = new Map<Id, Contact>();
		Map<Id, Account> accountToCreateByCandidateId = new Map<Id, Account>();
		List<Contact> professionalsToUpdate = new List<Contact>();
		Map<Id, Account> accountsToUpdateVendorType = new Map<Id, Account>();
		newContactByCandidateId.putAll(existingContactsByCandidateId);

		for(cxsrec__cxsStep__c step : steps) {
			ensureVendorAccountMarking(step, accountsToUpdateVendorType);

			Contact professional = resolveProfessional(step, newContactByCandidateId);
			decideAccountForProfessional(step, professional, accountToCreateByCandidateId, professionalsToUpdate, accountsToUpdateVendorType);

			professionalsByStepId.put(step.Id, professional);
		}

		if(!accountsToUpdateVendorType.isEmpty()) {
			update accountsToUpdateVendorType.values();
		}

		if(!accountToCreateByCandidateId.isEmpty()) {
			insert accountToCreateByCandidateId.values();
		}

		List<Contact> newContacts = getNewContacts(newContactByCandidateId.values());
		if(!newContacts.isEmpty()) {
			insert newContacts;
			linkNewContactsToCandidates(newContactByCandidateId);
			// Ensure contractor accounts created earlier get their PoC set now that Contact Ids exist
			ensurePointOfContactForContractorAccounts(accountToCreateByCandidateId, newContactByCandidateId);
		}

		assignNewVendorAccountsToProfessionals(accountToCreateByCandidateId, newContactByCandidateId, professionalsToUpdate);
		if(!professionalsToUpdate.isEmpty()) {
			update dedupeContactsById(professionalsToUpdate);
		}

		refreshProfessionalAccountIds(professionalsByStepId);
		createPlacements(steps, professionalsByStepId);
	}

	private void ensureVendorAccountMarking(cxsrec__cxsStep__c step, Map<Id, Account> accountsToUpdateVendorType){
		Id recruitmentAgencyAccountId = step.cxsrec__Job_application__r.cxsrec__Recruitment_agency_contact__r.AccountId;
		if(recruitmentAgencyAccountId != null){
			accountsToUpdateVendorType.put(
				recruitmentAgencyAccountId, 
				new Account(
					Id = recruitmentAgencyAccountId, 
					Vendor_type__c = VENDOR_TYPE_VENDOR,
					Is_a_vendor__c = true,
					Point_of_contact_contracting__c = step.cxsrec__Job_application__r.cxsrec__Recruitment_agency_contact__c
				)
			);
		}
	}

	private Contact resolveProfessional(cxsrec__cxsStep__c step, Map<Id, Contact> newContactByCandidateId){
		Id candidateId = step.cxsrec__Job_application__r.cxsrec__Candidate__c;
		Contact professional = newContactByCandidateId.get(candidateId);
		if(professional == null){
			professional = createProfessionalFromStep(step);
			newContactByCandidateId.put(candidateId, professional);
		}
		return professional;
	}

	private void decideAccountForProfessional(
		cxsrec__cxsStep__c step,
		Contact professional,
		Map<Id, Account> accountToCreateByCandidateId,
		List<Contact> professionalsToUpdate,
		Map<Id, Account> accountsToUpdateVendorType
	){
		Id candidateId = step.cxsrec__Job_application__r.cxsrec__Candidate__c;
		Id recruitmentAgencyAccountId = step.cxsrec__Job_application__r.cxsrec__Recruitment_agency_contact__r.AccountId;

		Boolean isIndependentContractor = (step.Placement_vendor_relation__c == VENDOR_TYPE_INDEPENDENT);
		if(isIndependentContractor){
			if(professional.AccountId == null){
				Account newAccount = new Account(
					Name = professional.FirstName + ' ' + professional.LastName,
					Vendor_type__c = VENDOR_TYPE_INDEPENDENT,
					Is_a_vendor__c = true,
					Point_of_contact_contracting__c = professional.Id
				);
				accountToCreateByCandidateId.put(candidateId, newAccount);
			}else{
				// Ensure existing contractor account has the professional as point of contact
				if(professional.AccountId != null){
					accountsToUpdateVendorType.put(
						professional.AccountId,
						new Account(
							Id = professional.AccountId,
							Vendor_type__c = VENDOR_TYPE_INDEPENDENT,
							Is_a_vendor__c = true,
							Point_of_contact_contracting__c = professional.Id
						)
					);
				}
			}
		}else{
			if(professional.AccountId != recruitmentAgencyAccountId){
				professional.AccountId = recruitmentAgencyAccountId;
				if(professional.Id != null){
					professionalsToUpdate.add(professional);
				}
			}
		}
	}

	private List<Contact> getNewContacts(Iterable<Contact> contacts){
		List<Contact> newContacts = new List<Contact>();
		for(Contact c : contacts){
			if(c.Id == null){
				newContacts.add(c);
			}
		}
		return newContacts;
	}

	private void linkNewContactsToCandidates(Map<Id, Contact> newContactByCandidateId){
		List<cxsrec__cxsCandidate__c> candidatesToUpdate = new List<cxsrec__cxsCandidate__c>();
		for(Id candidateId : newContactByCandidateId.keySet()){
			Contact professional = newContactByCandidateId.get(candidateId);
			if(professional.Id != null){
				candidatesToUpdate.add(new cxsrec__cxsCandidate__c(
					Id = candidateId,
					cxsrec__Contact__c = professional.Id
				));
			}
		}
		if(!candidatesToUpdate.isEmpty()){
			update candidatesToUpdate;
		}
	}

	private void assignNewVendorAccountsToProfessionals(
		Map<Id, Account> accountToCreateByCandidateId,
		Map<Id, Contact> newContactByCandidateId,
		List<Contact> professionalsToUpdate
	){
		for(Id candidateId : accountToCreateByCandidateId.keySet()){
			Contact professional = newContactByCandidateId.get(candidateId);
			if(professional != null){
				professional.AccountId = accountToCreateByCandidateId.get(candidateId).Id;
				professionalsToUpdate.add(professional);
			}
		}
	}

	private void refreshProfessionalAccountIds(Map<Id, Contact> professionalsByStepId){
		Set<Id> contactIds = new Set<Id>();
		for(Contact professional : professionalsByStepId.values()){
			if(professional.Id != null){
				contactIds.add(professional.Id);
			}
		}
		if(contactIds.isEmpty()){
			return;
		}
		Map<Id, Contact> updatedContacts = new Map<Id, Contact>([
			SELECT Id, AccountId
			FROM Contact
			WHERE Id IN :contactIds
		]);
		for(Id stepId : professionalsByStepId.keySet()){
			Contact professional = professionalsByStepId.get(stepId);
			if(professional.Id != null && updatedContacts.containsKey(professional.Id)){
				professional.AccountId = updatedContacts.get(professional.Id).AccountId;
			}
		}
	}

	private void createPlacements(List<cxsrec__cxsStep__c> steps, Map<Id, Contact> professionalsByStepId){
		if(steps.isEmpty()){
			return;
		}
		Map<String, Object> parameters = new Map<String, Object>{
			'steps' => JSON.serialize(steps),
			'professionalsByStepId' => JSON.serialize(professionalsByStepId)
		};
		DataWeave.Script script = new DataWeaveScriptResource.StepsToPlacements();
		DataWeave.Result result = script.execute(parameters);
		List<Placement__c> placementsToCreate = (List<Placement__c>)result.getValue();
		insert placementsToCreate;
	}

	private void ensurePointOfContactForContractorAccounts(
		Map<Id, Account> accountToCreateByCandidateId,
		Map<Id, Contact> newContactByCandidateId
	){
		List<Account> accountsNeedingPocUpdate = new List<Account>();
		for(Id candidateId : accountToCreateByCandidateId.keySet()){
			Account contractorAccount = accountToCreateByCandidateId.get(candidateId);
			Contact professional = newContactByCandidateId.get(candidateId);
			if(contractorAccount != null && contractorAccount.Id != null && professional != null && professional.Id != null){
				accountsNeedingPocUpdate.add(new Account(
					Id = contractorAccount.Id,
					Point_of_contact_contracting__c = professional.Id,
					Vendor_type__c = VENDOR_TYPE_INDEPENDENT,
					Is_a_vendor__c = true
				));
			}
		}
		if(!accountsNeedingPocUpdate.isEmpty()){
			update accountsNeedingPocUpdate;
		}
	}

	private Map<Id, Contact> getExistingProfessionalsByCandidateId(List<cxsrec__cxsStep__c> steps){
		Map<Id, Contact> existingProfessionalsByCandidateId = new Map<Id, Contact>();
		Map<Id, Id> contactToCandidateMap = new Map<Id, Id>();
		
		for(cxsrec__cxsStep__c step : steps) {
			Id contactId = step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c;
			Id candidateId = step.cxsrec__Job_application__r.cxsrec__Candidate__c;
			if(contactId != null && candidateId != null) {
				contactToCandidateMap.put(contactId, candidateId);
			}
		}
		
		for(Contact professional : [
			SELECT Id, Name, Email, Phone, AccountId, FirstName, LastName
			FROM Contact
			WHERE Id IN :contactToCandidateMap.keySet()
		]){
			Id candidateId = contactToCandidateMap.get(professional.Id);
			if(candidateId != null) {
				existingProfessionalsByCandidateId.put(candidateId, professional);
			}
		}
		return existingProfessionalsByCandidateId;
	}

	private Contact createProfessionalFromStep(cxsrec__cxsStep__c step){
		return new Contact(
			FirstName = step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__First_name__c,
			LastName = step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Last_name__c,
			Email = step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__E_mail_address__c,
			Phone = step.cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__mobilePhone__c
		);
	}

	private List<cxsrec__cxsStep__c> getPlacementCreationSteps(){
		return [
			SELECT
				Id, HERO_End_date__c, HERO_Start_date__c, Reiskosten__c, Kandidaat_is__c, Kostenplaats__c, Reiskosten_bedrag__c, HERO_Other_relevant_details__c,
				Werkt_klant_met_broker__c, cxsrec__Job_application__c, cxsrec__Job_application__r.HERO_Agreed_rate__c, cxsrec__Job_application__r.HERO_Rental_Rate__c,
				cxsrec__Job_application__r.Number_of_hours_job__c, cxsrec__Job_application__r.Vestiging__c, cxsrec__Job_application__r.Project_description__c,
				cxsrec__Job_application__r.cxsrec__Position__c, cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c, 
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c, 
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c,
				cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c,
				cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Contact__c,
				cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__First_name__c, cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__Last_name__c, 
				cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__E_mail_address__c, cxsrec__Job_application__r.cxsrec__Candidate__r.cxsrec__mobilePhone__c,
				cxsrec__Job_application__r.cxsrec__Recruitment_agency_contact__c, cxsrec__Job_application__r.cxsrec__Recruitment_agency_contact__r.AccountId,
				cxsrec__Job_application__r.cxsrec__Candidate__c,
				Placement_vendor_relation__c
			FROM cxsrec__cxsStep__c
			WHERE Id IN :DeveloperUtils.getIdFieldSet(this.newList, 'Id')
			AND cxsrec__Workflow_event__r.cxsrec__Unique_number__c = :WORKFLOW_EVENT_UNIQUE_NUMBER
		];
	}

	private List<Contact> dedupeContactsById(List<Contact> contacts){
		Map<Id, Contact> byId = new Map<Id, Contact>();
		for(Contact c : contacts){
			if(c.Id != null){
				byId.put(c.Id, c);
			}
		}
		return byId.values();
	}
}