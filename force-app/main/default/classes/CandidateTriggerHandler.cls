public class CandidateTriggerHandler {
    private System.TriggerOperation triggerOperation;
    private List<cxsrec__cxsCandidate__c> newList;
    private List<cxsrec__cxsCandidate__c> oldList;
    private Map<Id, cxsrec__cxsCandidate__c> newMap;
    private Map<Id, cxsrec__cxsCandidate__c> oldMap;

    public CandidateTriggerHandler(System.TriggerOperation triggerOperation, List<cxsrec__cxsCandidate__c> newList, List<cxsrec__cxsCandidate__c> oldList, Map<Id, cxsrec__cxsCandidate__c> newMap, Map<Id, cxsrec__cxsCandidate__c> oldMap) {
        this.triggerOperation = triggerOperation;
        this.newList = newList;
        this.newMap = newMap;
        this.oldMap = oldMap;
        this.oldList = oldList;
    }
    
    public void execute() {
        
        switch on this.triggerOperation {
            when BEFORE_INSERT{
            }
            when AFTER_INSERT{
                createDossier();
            }
            when BEFORE_UPDATE{
            }
            when AFTER_UPDATE{
                checkUpdateYoobiProject(newMap, oldMap);
                removeJobAlertRegistrations(newMap, oldMap);
                checkSendToBC(newMap, oldMap);
            }
            when BEFORE_DELETE{
                deleteDossier();
            }
        }
    }

    private void createDossier() {
		List<Dossier__c> dossiersToCreate = new List<Dossier__c>();

		for (cxsrec__cxsCandidate__c cand: newList) {
			dossiersToCreate.add(new Dossier__c(
				Candidate__c = cand.Id
			));
		}

		insert dossiersToCreate;
	}

    private void deleteDossier(){
        List<Dossier__c> dossiersToDelete = [
            SELECT Id FROM Dossier__c WHERE Candidate__c IN :this.oldMap.keySet()
        ];
        delete dossiersToDelete;
    }

    public static void checkUpdateYoobiProject(Map<Id, cxsrec__cxsCandidate__c> newMap, Map<Id, cxsrec__cxsCandidate__c> oldMap){
		Set<Id> idsToUpsert = new Set<Id>();
  
        Set<String> fieldsToCompare = new Set<String>{
			'Yoobi_deactivate_date__c', 'Allow_overtime_in_Yoobi__c'
		};

        for(cxsrec__cxsCandidate__c candidate : newMap.values()){
			if(candidate.Yoobi_deactivate_date__c >= Date.today().addDays(-30) || candidate.Yoobi_deactivate_date__c == null){
				if(Utility.hasChanged(fieldsToCompare, candidate, oldMap.get(candidate.Id))){	
					idsToUpsert.add(candidate.Id);
				}
			}
		}
 
		List<Async_Request__c> asyncRequestList = new List<Async_Request__c>();
 
		if(idsToUpsert.size() > 0){
			AsyncUtil.runAsyncScript(idsToUpsert, 'YoobiProjectRequestCandidate');
		}
	}


    public static void removeJobAlertRegistrations(Map<Id, cxsrec__cxsCandidate__c> newMap, Map<Id, cxsrec__cxsCandidate__c> oldMap){
        Set<String> candidateEmails = new Set<string>();
        System.debug('Test');
        for(Id candidateId: newMap.keySet()){
            if((newMap.get(candidateId).cxsrec__Anonymize_date__c != null 
            && newMap.get(candidateId).cxsrec__Anonymize_date__c != oldMap.get(candidateId).cxsrec__Anonymize_date__c)
            || (newMap.get(candidateId).cxsrec__Opt_out_for_new_jobs__c
            && newMap.get(candidateId).cxsrec__Opt_out_for_new_jobs__c != oldMap.get(candidateId).cxsrec__Opt_out_for_new_jobs__c)
            || (newMap.get(candidateId).cxsrec__Opt_out_for_newsletters__c
            && newMap.get(candidateId).cxsrec__Opt_out_for_newsletters__c != oldMap.get(candidateId).cxsrec__Opt_out_for_newsletters__c)){
                System.debug('Check');
                candidateEmails.add(oldMap.get(candidateId).cxsrec__E_mail_address__c);
            }
        }
        
        List<cxsrec__cxsJob_alert_registration__c> jars = [SELECT id, cxsrec__Email__c FROM cxsrec__cxsJob_alert_registration__c WHERE cxsrec__Email__c IN :candidateEmails];
        if(jars.size() > 0){
            System.debug(jars);
            delete jars;
        }
    }

    public static void checkSendToBC(Map<Id, cxsrec__cxsCandidate__c> newMap, Map<Id, cxsrec__cxsCandidate__c> oldMap){
		Set<Id> idsToProcess = new Set<Id>();
  
		//After profit is no longer connected, we will insert each record individually.
		//The code below is used to insert individual records. 
		//Sincerely, Niels Kuip (SF-bludger)

		// for(cxsrec__cxsCandidate__c candidate : newMap.values()){
		// 	if(candidate.Business_Central_Id__c == null
		// 	&& candidate.Profit_Id__c != null){
		// 		idsToProcess.add(candidate.Id);
		// 	}
		// }
 
		for(Id recordId : newMap.keySet()){
			if (newMap.get(recordId).Business_Central_Id__c != null && candidateHasChanged(newMap.get(recordId), oldMap.get(recordId))){
				idsToProcess.add(recordId);
			}
		}
 
		if(idsToProcess.size() > 0){
			AsyncUtil.runAsyncScript(idsToProcess, 'BCUpsertResource');
		}
	}

	private static Boolean candidateHasChanged(cxsrec__cxsCandidate__c newCandidate, cxsrec__cxsCandidate__c oldCandidate){
		Boolean hasChanged = false;
		Set<String> fieldsToCompare = new Set<String>{
			'cxsrec__Nice_name__c', 'cxsrec__E_mail_address__c'
		};

		for(String field : fieldsToCompare) {
            if(newCandidate.get(field) != oldCandidate.get(field)) {
				hasChanged = true;
				break; // Exit loop as soon as one change is detected
			}
		}

		return hasChanged;
	}
}