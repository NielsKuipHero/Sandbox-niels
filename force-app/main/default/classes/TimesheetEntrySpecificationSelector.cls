public with sharing class TimesheetEntrySpecificationSelector {
	
	public static List<Timesheet_entry_specification__c> getTimesheetEntrySpecificationForPlacement(id placementId){
		return [
			SELECT Id, Name, Specification_code__c FROM Timesheet_entry_specification__c 
			WHERE Id IN (
				SELECT Timesheet_entry_specification__c FROM Placement_timesheet_entry_specification__c 
				WHERE Placement__c = :placementId
			)
		];
	}

	@AuraEnabled(cacheable=true)
	public static EntrySpecificationWrapper getTSESpecifications(Id recordId){
		Placement__c placement = [SELECT Id, Customer__c FROM Placement__c WHERE Id = :recordId];

		List<Placement_timesheet_entry_specification__c> placementTSESpecifications = [
			SELECT Id, Name, Timesheet_entry_specification__c, Timesheet_entry_specification__r.Is_Standard__c
			FROM Placement_timesheet_entry_specification__c 
			WHERE Placement__c = :recordId
		];

		List<Timesheet_entry_specification__c> tSESpecification = [SELECT Id, Name FROM Timesheet_entry_specification__c WHERE Account__c = :placement.Customer__c];

		EntrySpecificationWrapper wrapper = new EntrySpecificationWrapper();
		wrapper.selectedTSESList = placementTSESpecifications;
		wrapper.notSelectedTSESList = tSESpecification;
		return wrapper;
	}

	@AuraEnabled
	public static string saveTSESpecificaties(List<String> TSESpecificatieIds, String recordId){
		Map<Id, Placement_timesheet_entry_specification__c> existingPTSEBySpecificationId = new Map<Id, Placement_timesheet_entry_specification__c>();
		for(Placement_timesheet_entry_specification__c ptse : [
			SELECT Id, Timesheet_entry_specification__c
			FROM Placement_timesheet_entry_specification__c
			WHERE Placement__c = :recordId
		]) {
			existingPTSEBySpecificationId.put(ptse.Timesheet_entry_specification__c, ptse);
		}
		
		List<Placement_timesheet_entry_specification__c> ptsesToDelete = new List<Placement_timesheet_entry_specification__c>();
		for(Id existingSpecificationId : existingPTSEBySpecificationId.keySet()) {
			if(!TSESpecificatieIds.contains(existingSpecificationId)) {
				ptsesToDelete.add(existingPTSEBySpecificationId.get(existingSpecificationId));
			}
		}
		
		if(!ptsesToDelete.isEmpty()) {
			delete ptsesToDelete;
		}

		Map<Id, Timesheet_entry_specification__c> TSESpecificationsById = new Map<Id, Timesheet_entry_specification__c>([SELECT Id, Name, Account__c FROM Timesheet_entry_specification__c WHERE Id IN :TSESpecificatieIds]);

		List<Placement_timesheet_entry_specification__c> TSESToInsert = new List<Placement_timesheet_entry_specification__c>();
		for(String specificationId : TSESpecificatieIds){
			if(!existingPTSEBySpecificationId.containsKey(specificationId)) {
				Placement_timesheet_entry_specification__c newTSES = new Placement_timesheet_entry_specification__c();
				newTSES.Name = TSESpecificationsById.get(specificationId).Name;
				newTSES.Placement__c = recordId;
				newTSES.Timesheet_entry_specification__c = specificationId;
				TSESToInsert.add(newTSES);
			}
		}

		if(!TSESToInsert.isEmpty()){
			insert TSESToInsert;
		}
		
		return 'success';
	}

	public class EntrySpecificationWrapper{
		@AuraEnabled public List<Placement_timesheet_entry_specification__c> selectedTSESList {get;set;}
		@AuraEnabled public List<Timesheet_entry_specification__c> notSelectedTSESList {get;set;}
	}
}