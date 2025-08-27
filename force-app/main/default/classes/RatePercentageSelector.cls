public with sharing class RatePercentageSelector {

	public static List<Rate_Percentage__c> getRatePercentagesForPlacement(id placementId){
		return [
			SELECT Id, Name, Percentage__c FROM Rate_Percentage__c 
			WHERE Id IN (
				SELECT Rate_Percentage__c FROM Placement_rate_percentage__c 
				WHERE Placement__c = :placementId
			)
		];
	}

	@AuraEnabled(cacheable=true)
	public static RatePercentageWrapper getRatePercentages(Id recordId){
		Placement__c placement = [SELECT Id, Customer__c FROM Placement__c WHERE Id = :recordId];

		List<Placement_rate_percentage__c> placementRatePercentages = [
			SELECT Id, Name, Rate_Percentage__c, Rate_Percentage__r.Is_standard__c
			FROM Placement_Rate_Percentage__c
			WHERE Placement__c = :recordId
		];

		List<Rate_Percentage__c> ratePercentages = [SELECT Id, Name FROM Rate_Percentage__c WHERE Account__c = :placement.Customer__c];
		
		RatePercentageWrapper wrapper = new RatePercentageWrapper();
		wrapper.selectedRatePercentageList = placementRatePercentages;
		wrapper.notSelectedRatePercentageList = ratePercentages;
		
		return wrapper;
	}


	//TODO remove the deletion of the placement rate percentages
	@AuraEnabled
	public static string saveRatePercentages(List<String> ratePercentageIds, String recordId){
		Map<Id, Placement_rate_percentage__c> existingPRPByRatePercentageId = new Map<Id, Placement_rate_percentage__c>();
		for(Placement_rate_percentage__c prp : [
			SELECT Id, Rate_percentage__c
			FROM Placement_Rate_Percentage__c
			WHERE Placement__c = :recordId
		]) {
			existingPRPByRatePercentageId.put(prp.Rate_percentage__c, prp);
		}
		
		List<Placement_rate_percentage__c> prpsToDelete = new List<Placement_rate_percentage__c>();
		for(Id existingRatePercentageId : existingPRPByRatePercentageId.keySet()) {
			if(!ratePercentageIds.contains(existingRatePercentageId)) {
				prpsToDelete.add(existingPRPByRatePercentageId.get(existingRatePercentageId));
			}
		}
		
		if(!prpsToDelete.isEmpty()) {
			delete prpsToDelete;
		}

		Map<Id, Rate_percentage__c> ratePercentagesById = new Map<Id, Rate_percentage__c>([SELECT Id, Name, Account__c FROM Rate_percentage__c WHERE Id IN :ratePercentageIds]);

		List<Placement_rate_percentage__c> prpToInsert = new List<Placement_rate_percentage__c>();
		for(String ratePercentageId : ratePercentageIds){
			if(!existingPRPByRatePercentageId.containsKey(ratePercentageId)) {
				Placement_rate_percentage__c newPRP = new Placement_rate_percentage__c();
				newPRP.Name = ratePercentagesById.get(ratePercentageId).Name;
				newPRP.Placement__c = recordId;
				newPRP.Rate_percentage__c = ratePercentageId;
				prpToInsert.add(newPRP);
			}
		}

		if(!prpToInsert.isEmpty()){
			insert prpToInsert;
		}
		
		return 'success';
	}
	public class RatePercentageWrapper{
		@AuraEnabled public List<Placement_rate_percentage__c> selectedRatePercentageList {get;set;}
		@AuraEnabled public List<Rate_Percentage__c> notSelectedRatePercentageList {get;set;}
	}
}