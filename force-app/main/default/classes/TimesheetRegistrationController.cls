public with sharing class TimesheetRegistrationController {
	@AuraEnabled(cacheable=true)
	public static List<Placement__c> getPlacementsForContact(Id contactId){
		// ContactId is not available in experience cloud: https://help.salesforce.com/s/articleView?id=platform.siteforce_communities_data_code_reference.htm&type=5
		// need to fetch contact based on user
		// Might be for LWR sites: https://developer.salesforce.com/docs/atlas.en-us.exp_cloud_lwr.meta/exp_cloud_lwr/advanced_expressions.htm 
		return PlacementService.getPlacementsForContact(contactId);
	}

	@AuraEnabled(cacheable=true)
	public static TimesheetDataWrapper getTimesheetData(Id placementId, Date entryDate){
		return TimesheetService.getTimesheetDataByPlacement(placementId, entryDate);
	}

	@AuraEnabled
	public static void submitTimesheet(Id timesheetId){
		List<Id> timesheetIds = new List<Id>{timesheetId};
		TimesheetService.submitTimesheets(timesheetIds); 
	}


	// Single method wth 3 maps, in order to control the entire transaction. if one fails, we can roll back all changes. 
	@AuraEnabled
	public static Map<String,Timesheet_entry__c> saveTimesheetEntries(Map<String,Timesheet_entry__c> timesheetEntriesToInsert, Map<String,Timesheet_entry__c> timesheetEntriesToUpdate, Map<String,Timesheet_entry__c> timesheetEntriesToDelete ){
		System.debug('INPUT::: timesheetEntriesToInsert:::' + timesheetEntriesToInsert);
		System.debug('INPUT::: timesheetEntriesToUpdate:::' + timesheetEntriesToUpdate);
		System.debug('INPUT::: timesheetEntriesToDelete:::' + timesheetEntriesToDelete);
		Map<String,Timesheet_entry__c> results = new Map<String,Timesheet_entry__c>();
		results.putAll(TimesheetService.insertTimesheetEntriesByUUID(timesheetEntriesToInsert));
		results.putAll(TimesheetService.updateTimesheetEntriesByUUID(timesheetEntriesToUpdate));
		results.putAll(TimesheetService.deleteTimesheetEntriesByUUID(timesheetEntriesToDelete));
		return results;
	}
	
}