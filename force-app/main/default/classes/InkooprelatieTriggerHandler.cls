public class InkooprelatieTriggerHandler {
    private System.TriggerOperation triggerOperation;
	private List<Inkooprelatie__c> newList;
	private List<Inkooprelatie__c> oldList;
	private Map<Id, Inkooprelatie__c> newMap;
	private Map<Id, Inkooprelatie__c> oldMap;

	public InkooprelatieTriggerHandler(System.TriggerOperation triggerOperation, List<Inkooprelatie__c> newList, List<Inkooprelatie__c> oldList, Map<Id, Inkooprelatie__c> newMap, Map<Id, Inkooprelatie__c> oldMap) {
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
				fillStandardFields(newList);
			}
			when AFTER_UPDATE {
				checkSendToBC(newMap, oldMap);
                checkUpdateInProfit(newMap,oldMap);
			}
			when BEFORE_DELETE{
				deleteDossier();
			}
		}
	}

	private void createDossier() {
		List<Dossier__c> dossiersToCreate = new List<Dossier__c>();

		for (Inkooprelatie__c ink: newList) {
			dossiersToCreate.add(new Dossier__c(
				Inkooprelatie__c = ink.Id
			));
		}

		insert dossiersToCreate;
	}

	public static void fillStandardFields(List<Inkooprelatie__c> newList){
		for(Inkooprelatie__c inkRel : newList){
			inkRel.Naam_entiteit__c = inkRel.Naam_entiteit__c == null ? inkRel.Name : inkRel.Naam_entiteit__c;
			if(!Test.isRunningTest() && UserInfo.isCurrentUserLicensed('APXT_Redlining')){
				inkRel.Raamovereenkomst_inkoop_Clausule_Set__c = inkRel.Raamovereenkomst_inkoop_Clausule_Set__c == null ? LABEL.StandardRaamovereenkomstInkoop : inkRel.Raamovereenkomst_inkoop_Clausule_Set__c;
				inkRel.Modelovereenkomst_Clausule_Set__c = inkRel.Modelovereenkomst_Clausule_Set__c == null ? LABEL.StandardModelOvereenkomst : inkRel.Modelovereenkomst_Clausule_Set__c;
			}
			inkRel.Type__c = inkRel.Leverancierstype__c == 'Onderneming' ? 'Vendor' : 'Independent contractor';
			inkRel.Adres__CountryCode__s = inkRel.Adres__CountryCode__s == null ? 'NL' : inkRel.Adres__CountryCode__s;
		}
	}

	public static void checkUpdateInProfit( Map<Id, Inkooprelatie__c> newMap, Map<Id, Inkooprelatie__c> oldMap){
        Set<Id> InkooprelatiesToUpdateInProfit = new Set<Id>();
        for(Id inkId : newMap.keySet()){
            Inkooprelatie__c newInk = newMap.get(inkId);
            Inkooprelatie__c oldInk = oldMap.get(inkId);
			if(newInk.Profit_Id__c != null){
				if(newInk.Name != oldInk.Name ||
					newInk.Adres__CountryCode__s != oldInk.Adres__CountryCode__s ||
					newInk.Adres__Street__s != oldInk.Adres__Street__s ||
					newInk.Adres__PostalCode__s != oldInk.Adres__PostalCode__s ||
					newInk.Adres__City__s != oldInk.Adres__City__s ||
					newInk.NEN_Code__c !=  oldInk.NEN_Code__c ||
					newInk.KVK_Nummer__c != oldInk.KVK_Nummer__c)
					{
						InkooprelatiesToUpdateInProfit.add(newInk.Id);
					}
			}
            
        }

        if(InkooprelatiesToUpdateInProfit.size() > 0){
            List<Async_Request__c> requests = Utility.getAsyncRequest(InkooprelatiesToUpdateInProfit, 'ProfitUpdateInkooprelatieRequest');
            insert requests;
			QueueableHandler.enqueueRecords(null);
        }
    }

	public static void checkSendToBC(Map<Id, Inkooprelatie__c> newMap, Map<Id, Inkooprelatie__c> oldMap){
		Set<Id> idsToProcess = new Set<Id>();
  
		//After profit is no longer connected, we will insert each record individually.
		//The code below is used to insert individual records. 
		//Sincerely, Niels Kuip (SF-bludger)

		// for(Inkooprelatie__c inkRel : newMap.values()){
		// 	if(inkRel.Business_Central_Id__c == null
		// 	&& inkRel.Profit_Id__c != null){
		// 		idsToProcess.add(inkRel.Id);
		// 	}
		// }
 
		for(Id recordId : newMap.keySet()){
			if (newMap.get(recordId).Business_Central_Id__c != null && inkooprelatieHasChanged(newMap.get(recordId), oldMap.get(recordId))){
				idsToProcess.add(recordId);
			}
		}
 
		if(idsToProcess.size() > 0){
			AsyncUtil.runAsyncScript(idsToProcess, 'BCUpsertVendor');
		}
	}

	private static Boolean inkooprelatieHasChanged(Inkooprelatie__c newInkRel, Inkooprelatie__c oldInkRel){
		Boolean hasChanged = false;
		Set<String> fieldsToCompare = new Set<String>{
			'Name', 'Adres__CountryCode__s', 'Adres__Street__s', 'Adres__PostalCode__s', 'Adres__City__s', 'KvK_nummer__c', 'NEN_Code__c', 'BTW_nummer__c', 'Bank_account_number__c', 'SelfBilling_email__c'
		};

		for(String field : fieldsToCompare) {
			if(newInkRel.get(field) != oldInkRel.get(field)) {
				hasChanged = true;
				break; // Exit loop as soon as one change is detected
			}
		}

		return hasChanged;
	}

	private void deleteDossier(){
		List<Dossier__c> dossiersToDelete = [
			SELECT Id FROM Dossier__c WHERE Inkooprelatie__c IN :this.oldMap.keySet()
		];
		delete dossiersToDelete;
	}
}