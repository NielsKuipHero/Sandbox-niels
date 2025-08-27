public class VerkooprelatieTriggerHandler {
    private System.TriggerOperation triggerOperation;
	private List<Verkooprelatie__c> newList;
	private List<Verkooprelatie__c> oldList;
	private Map<Id, Verkooprelatie__c> newMap;
	private Map<Id, Verkooprelatie__c> oldMap;

	public VerkooprelatieTriggerHandler(System.TriggerOperation triggerOperation, List<Verkooprelatie__c> newList, List<Verkooprelatie__c> oldList, Map<Id, Verkooprelatie__c> newMap, Map<Id, Verkooprelatie__c> oldMap) {
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;
	}
	
	public void execute() {
		switch on this.triggerOperation {
			when BEFORE_INSERT {
				fillStandardFields(newList);
			}
			when AFTER_INSERT {
				createDossier();
			}
			when BEFORE_UPDATE{
			}
			when AFTER_UPDATE {
                checkUpdateInProfit(newMap,oldMap);
				checkSendToBC(newMap, oldMap);
			}
			when BEFORE_DELETE{
				deleteDossier();
			}
		}
	}

	private void createDossier() {
		List<Dossier__c> dossiersToCreate = new List<Dossier__c>();

		for (Verkooprelatie__c verk: newList) {
			dossiersToCreate.add(new Dossier__c(
				Opdrachtgever__c = verk.Id
			));
		}

		insert dossiersToCreate;
	}

	private void deleteDossier(){
		List<Dossier__c> dossiersToDelete = [
			SELECT Id FROM Dossier__c WHERE Verkooprelatie__c IN :this.oldMap.keySet() OR Opdrachtgever__c IN :this.oldMap.keySet()
		];
		delete dossiersToDelete;
	}

	public static void fillStandardFields(List<Verkooprelatie__c> newList){
		for(Verkooprelatie__c vrkRel : newList){
			vrkRel.Naam_entiteit__c = vrkRel.Naam_entiteit__c == null ? vrkRel.Name : vrkRel.Naam_entiteit__c;
			if(!Test.isRunningTest() && UserInfo.isCurrentUserLicensed('APXT_Redlining')){
				vrkRel.Raamovereenkomst_verkoop_clausule_set__c = vrkRel.Raamovereenkomst_verkoop_clausule_set__c == null ? LABEL.StandardRaamovereenkomstVerkoop : vrkRel.Raamovereenkomst_verkoop_clausule_set__c;
			}
		}
	}

    public static void checkUpdateInProfit( Map<Id, Verkooprelatie__c> newMap, Map<Id, Verkooprelatie__c> oldMap){
        Set<Id> verkooprelatiesToUpdateInProfit = new Set<Id>();
        for(Id vrId : newMap.keySet()){
            Verkooprelatie__c newVr = newMap.get(vrId);
            Verkooprelatie__c oldVr = oldMap.get(vrId);
			if(newVr.Profit_Id__c != null){
				if(newVr.Name != oldVr.Name ||
					newVr.Adres__CountryCode__s != oldVr.Adres__CountryCode__s ||
					newVr.Adres__Street__s != oldVr.Adres__Street__s ||
					newVr.Adres__PostalCode__s != oldVr.Adres__PostalCode__s ||
					newVr.Adres__City__s != oldVr.Adres__City__s ||
					newVr.KVK_Nummer__c != oldVr.KVK_Nummer__c)
				{
					verkooprelatiesToUpdateInProfit.add(newVr.Id);
				}
			}
        }

        if(verkooprelatiesToUpdateInProfit.size() > 0){
            List<Async_Request__c> requests = Utility.getAsyncRequest(verkooprelatiesToUpdateInProfit, 'ProfitUpdateVerkooprelatieRequest');
            insert requests;
			QueueableHandler.enqueueRecords(null);
        }
    }


	public static void checkSendToBC(Map<Id, Verkooprelatie__c> newMap, Map<Id, Verkooprelatie__c> oldMap){
		Set<Id> idsToProcess = new Set<Id>();
  
		//After profit is no longer connected, we will insert each record individually.
		//The code below is used to insert individual records. 
		//Sincerely, Niels Kuip (SF-bludger)

		// for(Verkooprelatie__c vrkRel : newMap.values()){
		// 	if(vrkRel.Business_Central_Id__c == null
		// 	&& vrkRel.Profit_Id__c != null){
		// 		idsToProcess.add(vrkRel.Id);
		// 	}
		// }
 
		for(Id recordId : newMap.keySet()){
			if (newMap.get(recordId).Business_Central_Id__c != null && verkooprelatieHasChanged(newMap.get(recordId), oldMap.get(recordId))){
				idsToProcess.add(recordId);
			}
		}
 
		if(idsToProcess.size() > 0){
			AsyncUtil.runAsyncScript(idsToProcess, 'BCUpsertCustomer');
		}
	}

	private static Boolean verkooprelatieHasChanged(Verkooprelatie__c newVrkRel, Verkooprelatie__c oldVrkRel){
		Boolean hasChanged = false;
		Set<String> fieldsToCompare = new Set<String>{
			'Name', 'Adres__CountryCode__s', 'Adres__Street__s', 'Adres__PostalCode__s', 'Adres__City__s', 'KVK_Nummer__c'
		};

		for(String field : fieldsToCompare) {
			if(newVrkRel.get(field) != oldVrkRel.get(field)) {
				hasChanged = true;
				break; // Exit loop as soon as one change is detected
			}
		}

		return hasChanged;
	}
}