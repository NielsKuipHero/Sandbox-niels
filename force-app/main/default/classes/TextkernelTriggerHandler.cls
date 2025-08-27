public class TextkernelTriggerHandler
{
	private System.TriggerOperation triggerOperation;
	private List<Textkernel1__ImportedCandidate__c> newList;
	private List<Textkernel1__ImportedCandidate__c> oldList;
	private Map<Id, Textkernel1__ImportedCandidate__c> newMap;
	private Map<Id, Textkernel1__ImportedCandidate__c> oldMap;

	public TextkernelTriggerHandler(System.TriggerOperation triggerOperation, List<Textkernel1__ImportedCandidate__c> newList, List<Textkernel1__ImportedCandidate__c> oldList, Map<Id, Textkernel1__ImportedCandidate__c> newMap, Map<Id, Textkernel1__ImportedCandidate__c> oldMap){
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
			}
			when BEFORE_UPDATE{
			}
			when AFTER_UPDATE {
				AssignCandidateToImportedCandidate(newMap, oldMap);
			}
			when AFTER_DELETE{
			}
		}
	}

	// As method name implies: find the candidate that matches the candidate in the uploaded CV
	// Per e-mail

	public static void AssignCandidateToImportedCandidate(Map<Id, Textkernel1__ImportedCandidate__c> newMap, Map<Id, Textkernel1__ImportedCandidate__c> oldMap){
		List<String> emailAddresses = new List<String>();
		List<Id> importedIds = new List<Id>();
		
		for(Textkernel1__ImportedCandidate__c candidate : newMap.values()){
			if(candidate.Textkernel1__Email1__c != null && candidate.Candidate__c == null){
				emailAddresses.add(candidate.Textkernel1__Email1__c);
				importedIds.add(candidate.Id);
			}
		}

		Map<Id, Textkernel1__ImportedCandidate__c> triggeredCandidates = new Map<Id, Textkernel1__ImportedCandidate__c>(
			[SELECT Id, Textkernel1__Email1__c, Textkernel1__Status__c FROM Textkernel1__ImportedCandidate__c WHERE Id IN :importedIds]
		);

		Map<Id, Textkernel1__ImportedCandidate__c> candidatesToUpdateMap = new Map<Id, Textkernel1__ImportedCandidate__c>();

		if(!emailAddresses.isEmpty()){
			// Building a map of Email to Candidate
			Map<String, cxsrec__cxsCandidate__c> emailToCandidateMap = new Map<String, cxsrec__cxsCandidate__c>();
			
			for(cxsrec__cxsCandidate__c candidate : [SELECT Id, cxsrec__E_mail_address__c FROM cxsrec__cxsCandidate__c WHERE cxsrec__E_mail_address__c IN :emailAddresses]){
				emailToCandidateMap.put(candidate.cxsrec__E_mail_address__c, candidate);
			}

			// Prepare the list of records to update and process documents creation
			Set<Id> ticsToCreateDoc = new Set<Id>();

			for(Textkernel1__ImportedCandidate__c importedCandidate : triggeredCandidates.values()){
				String email = importedCandidate.Textkernel1__Email1__c;
				cxsrec__cxsCandidate__c matchingCandidate = emailToCandidateMap.get(email);

				if (matchingCandidate != null) {
					importedCandidate.Candidate__c = matchingCandidate.Id;
					candidatesToUpdateMap.put(importedCandidate.Id, importedCandidate);
					ticsToCreateDoc.add(importedCandidate.Id);
				}else if(importedCandidate.Textkernel1__Status__c != 'Candidate not linked'){
					importedCandidate.Textkernel1__Status__c = 'Candidate not linked';
					candidatesToUpdateMap.put(importedCandidate.Id, importedCandidate);
				}
			}

			if(!candidatesToUpdateMap.isEmpty()){
				update candidatesToUpdateMap.values();
			}

			if(!ticsToCreateDoc.isEmpty()){
				autoCreateContent(ticsToCreateDoc);
			}
		}
	}

	@future(callout=true)
	public static void autoCreateContent(Set<Id> ticIds){
		List<Textkernel1__ImportedCandidate__c> triggeredRecords = [
			SELECT
				Id, Candidate__c, Candidate__r.cxsrec__Nice_name__c, Textkernel1__Email1__c
			FROM
				Textkernel1__ImportedCandidate__c
			WHERE
				Id IN :ticIds
		];

		Map<Id, ContentVersion> versionsByCandidateId = new Map<Id, ContentVersion>();

		for(Textkernel1__ImportedCandidate__c tic : triggeredRecords){
			if(tic.Candidate__c != null){
				PageReference pageRef = Page.HeroCV;
				pageRef.getParameters().put('candidate_id', tic.Candidate__c);
				pageRef.setRedirect(true);

				Blob content = !Test.isRunningTest() ? pageref.getContent() : Blob.valueOf('Test mode');
		
				ContentVersion contentVersion = new ContentVersion();
				contentVersion.Title = 'Hero ' + tic.Candidate__r.cxsrec__Nice_name__c + ' ' + Utility.formatDateTimeToStringDDMMYYYY(DateTime.now()) + ' ' + Datetime.now().format('HH:mm');
				contentVersion.VersionData = content;
				contentVersion.PathOnClient = 'Hero ' + tic.Candidate__r.cxsrec__Nice_name__c + '.doc';


				versionsByCandidateId.put(tic.Candidate__c, contentVersion);
			}
		}

		if(!versionsByCandidateId.isEmpty()){
			insert versionsByCandidateId.values();

			Set<Id> contentVersionIds = new Set<Id>();
			
			for(ContentVersion version : versionsByCandidateId.values()){
				contentVersionIds.add(version.Id);
			}
			
			Map<Id, ContentVersion> contentVersionsWithContentDocumentId = new Map<Id, ContentVersion>([SELECT id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds]);

			List<ContentDocumentLink> contentDocumentLinksToInsert = new List<ContentDocumentLink>();
			for(Id candidateId : versionsByCandidateId.keySet()){
				ContentDocumentLink linkMessage = new ContentDocumentLink();
				linkMessage.ContentDocumentId = contentVersionsWithContentDocumentId.get(versionsByCandidateId.get(candidateId).Id).ContentDocumentId;
				linkMessage.LinkedEntityId = candidateId;
				linkMessage.shareType = 'V';
				linkMessage.visibility = 'AllUsers';
				contentDocumentLinksToInsert.add(linkMessage);
			}

			insert contentDocumentLinksToInsert;

			// To update the files component on the page
			update triggeredRecords;
		}
	}
}