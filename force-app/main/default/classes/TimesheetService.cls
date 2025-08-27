public with sharing class TimesheetService{

	
	public static TimesheetDataWrapper getTimesheetDataByPlacement(Id placementId, Date entryDate){
		TimesheetDataWrapper timesheetData = new TimesheetDataWrapper();
		List<Placement__c> placements = TimesheetSelector.getTimesheetDataForPlacementByDate(placementId, entryDate);
		timesheetData.placements = placements;  // Direct assignment of query results
		return timesheetData;
	}
	
	public static Map<String,Timesheet_entry__c> insertTimesheetEntriesByUUID(Map<String,Timesheet_entry__c> timesheetEntries){
		// Create a list of records from the map's values for bulk insertion.
		List<Timesheet_entry__c> entriesToInsert = new List<Timesheet_entry__c>();
		for (String key : timesheetEntries.keySet()) {
			entriesToInsert.add(timesheetEntries.get(key));
		}
		
		insert entriesToInsert;
		return timesheetEntries;
	}

	public static Map<String,Timesheet_entry__c> updateTimesheetEntriesByUUID(Map<String,Timesheet_entry__c> timesheetEntries){
		// Create a list of records from the map's values for bulk insertion.
		List<Timesheet_entry__c> entriesToUpdate = new List<Timesheet_entry__c>();
		for (String key : timesheetEntries.keySet()) {
			entriesToUpdate.add(timesheetEntries.get(key));
		}
		
		update entriesToUpdate;
		return timesheetEntries;
	}

	public static Map<String,Timesheet_entry__c> deleteTimesheetEntriesByUUID(Map<String,Timesheet_entry__c> timesheetEntries){
		// Create a list of records from the map's values for bulk insertion.
		List<Timesheet_entry__c> entriesToDelete = new List<Timesheet_entry__c>();
		for (String key : timesheetEntries.keySet()) {
			entriesToDelete.add(timesheetEntries.get(key));
		}
		
		delete entriesToDelete;

		// Ensure the results do not contain the original entries - adding an empty object per UUID. 
		Map<String, Timesheet_entry__c> resultMap = new Map<String, Timesheet_entry__c>();
		for (String uuid : timesheetEntries.keySet()) {
			resultMap.put(uuid, new Timesheet_entry__c());
		}

		return resultMap;
	}
	
	public static void submitTimesheets(List<Id> timesheetIds) {
		// Loop through records, start an approval orchestration flow, and set status to submitted
		List<Timesheet__c> tsToSubmit = new List<Timesheet__c>();
		
		for (Id tsId : timesheetIds) {
			try {
				startApprovalFlow(tsId);
				// Only updating the Approval_status__c field to 'Submitted'
			} catch (Exception e) {
				// Optionally log the exception
			}
			tsToSubmit.add(new Timesheet__c(Id = tsId, Approval_status__c = 'Submitted'));
		}
		
		update tsToSubmit;
		
		try{
			createTimesheetShares(timesheetIds);
		}catch (Exception e){
			// Do nothing - so status is updated. 
			System.debug('Failed to create Timesheet shares. Error: ' + e.getMessage());
		}
	}



	public static void startApprovalFlow(Id TimesheetId){
		//? Determine whether this needs to be in its own service / utility class
		//? Get Approval flow API name via Custom Metadata Mapping?

		// Prepare input variables if needed
		Map<String, Object> Inputs = new Map<String, Object>{
			'recordId' => TimesheetId,
			'submitter' => UserInfo.getUserId()
		};

		// Create an instance of the orchestration flow interview
		Flow.Interview OrchestrationInterview = Flow.Interview.createInterview('Timesheet_Approval_Process', Inputs);

		// Start the orchestration flow
		if (!Test.isRunningTest()) {
			OrchestrationInterview.start();
		}
	}


	public static TimesheetExportDataWrapper.TimesheetWrapper getTimesheetDataByTimesheet(Id timesheetId) {
		
		TimesheetExportDataWrapper.TimesheetWrapper tsWrapper = new TimesheetExportDataWrapper.TimesheetWrapper();
		tsWrapper.entries = new List<TimesheetExportDataWrapper.TimesheetEntries>();
		
		// Retrieve entries using selector
		Map<Id, Timesheet_entry__c> entriesById = TimesheetEntrySelector.getTimesheetEntriesByTimesheetIdMap(timesheetId);
			
		// ── 2) Fetch the parent Timesheet__c record in full (once) so we can put it into the wrapper:
		Timesheet__c parentTs = [
			SELECT
				Id,
				Name,
				Professional__r.Name,
				Placement__c,
				Placement__r.Name,
				Placement__r.Customer__r.Name,
				Approval_status__c,
				Placement__r.Travel_expenses__c,
				Placement__r.On_call_service__c,
				Start_date__c,
				End_date__c
			FROM Timesheet__c
			WHERE Id = :timesheetId
		];
		tsWrapper.timesheet               = parentTs;
		System.debug('TIMESHEET:::::' + parentTs);
		tsWrapper.timesheetId             = parentTs.Id;
		tsWrapper.name                    = parentTs.Name;
		tsWrapper.travelCostEnabled       = parentTs.Placement__r.Travel_expenses__c;
		tsWrapper.onCallServiceEnabled    = parentTs.Placement__r.On_call_service__c;
		tsWrapper.reopenPossible          = (parentTs.Approval_status__c == 'Submitted');
		tsWrapper.exportPossible          = true; // since we have at least one entry
	
		// ── 3) Pull ratePercentages and entrySpecifications based on parentTs.Placement__c:
		tsWrapper.ratePercentages = [
			SELECT Id, Name, Rate_Percentage__c
			FROM Placement_rate_percentage__c
			WHERE Placement__c = :parentTs.Placement__c
		];
		List<Placement_timesheet_entry_specification__c> entrySpecifications = [
			SELECT Id, Name, Timesheet_entry_specification__c
			FROM Placement_timesheet_entry_specification__c
			WHERE Placement__c = :parentTs.Placement__c
		];
		tsWrapper.entrySpecificationPossible = (entrySpecifications.size() > 0);
		tsWrapper.entrySpecifications        = entrySpecifications;

		// Check if entries exist
		if(entriesById.isEmpty()){
			return tsWrapper; // or handle accordingly
		}
		
		// Build map to group timesheet entries per day
		Map<Date, List<Timesheet_entry__c>> recordsPerDay = new Map<Date, List<Timesheet_entry__c>>();
		System.debug('== Building recordsPerDay map ==');
		for (Timesheet_entry__c entry : entriesById.values()) {
			System.debug('Processing entry: ' + entry + ' | Date__c: ' + entry.Date__c);
			if (entry.Date__c != null) {
				if (!recordsPerDay.containsKey(entry.Date__c)) {
					recordsPerDay.put(entry.Date__c, new List<Timesheet_entry__c>());
				}
				recordsPerDay.get(entry.Date__c).add(entry);
			} else {
				System.debug('Skipped an entry with null Date__c: ' + entry);
			}
		}
		System.debug('recordsPerDay map: ' + recordsPerDay);
		
		// Process each date key and create TimesheetEntries objects
		for (Date dateKey : recordsPerDay.keySet()) {
			Boolean travelExpenseCheck = false;
			
			List<Timesheet_entry__c> timelogs = new List<Timesheet_entry__c>();
			List<Timesheet_entry__c> oncallservices = new List<Timesheet_entry__c>();
			List<Timesheet_entry__c> expenses = new List<Timesheet_entry__c>();
			
			for (Timesheet_entry__c entry : recordsPerDay.get(dateKey)) {
				if (entry.Travel_expenses__c == true) {
					travelExpenseCheck = true;
				}
				if (entry.Is_record_type_expense__c) {
					expenses.add(entry);
				} else if (entry.Is_record_type_on_call_service__c) {
					oncallservices.add(entry);
				} else {
					timelogs.add(entry);
				}
			}
			
			TimesheetExportDataWrapper.TimesheetEntries entriesObj = new TimesheetExportDataWrapper.TimesheetEntries();
			entriesObj.day = dateKey;
			entriesObj.dayFormatted = DeveloperUtils.getLocalizedDateString(DateTime.newInstance(dateKey.year(), dateKey.month(), dateKey.day()));
			
			// Determine type of day
			Integer daysBetween = dateKey.toStartofWeek().daysBetween(dateKey);
			String typeOfDay = 'workday';
			if (daysBetween == 5) {
				typeOfDay = 'saturday';
			} else if (daysBetween == 6) {
				typeOfDay = 'sunday';
			}
			entriesObj.typeOfDay = typeOfDay;
			entriesObj.travelExpensesBoolean = travelExpenseCheck;
			entriesObj.timelogs = timelogs;
			entriesObj.oncallservices = oncallservices;
			entriesObj.onCallServicesMade = oncallservices.size() > 0;
			entriesObj.expenses = expenses;
			entriesObj.expensesMade = expenses.size() > 0;
			
			tsWrapper.entries.add(entriesObj);

			// Update overall flags on the wrapper
			if (tsWrapper.anyExpensesMade != true && entriesObj.expensesMade) {
				tsWrapper.anyExpensesMade = true;
			}
			if (tsWrapper.anyOnCallServicesMade != true && entriesObj.onCallServicesMade) {
				tsWrapper.anyOnCallServicesMade = true;
			}
		}
		
		// Final assignments using the first entry
		tsWrapper.timesheetId = parentTs.Id;
		tsWrapper.name = parentTs.Name;

		return tsWrapper;
	}

	public static void createTimesheetShares(List<Id> timesheetIds) {
		if (timesheetIds == null || timesheetIds.isEmpty()) {
			return;
		}
	
		// 1) One query to grab Timesheet → Placement → secondary approver contact
		Map<Id, Timesheet__c> tsMap = new Map<Id, Timesheet__c>(
			[   
				SELECT Id,
					   Placement__c,
					   Placement__r.Approver_timesheets__c, //quering first / primary approver in case we want to do that without sharing sets later on. 
					   Placement__r.Secondary_approver_timesheets__c
				FROM   Timesheet__c
				WHERE  Id IN :timesheetIds
			]
		);
		if (tsMap.isEmpty()) {
			return;
		}
	
		// 2) Build Set<Id> of all those Contact IDs
		Set<Id> contactIds = new Set<Id>();
		for (Timesheet__c ts : tsMap.values()) {
			Id cId = ts.Placement__r.Secondary_Approver_Timesheets__c;
			if (cId != null) {
				contactIds.add(cId);
			}
		}
		if (contactIds.isEmpty()) {
			return;
		}
	
		// 3) One query to get User.Id by ContactId
		Map<Id, Id> contactToUserId = new Map<Id, Id>();
		for (User u : [
			SELECT Id, ContactId
			FROM   User
			WHERE  ContactId IN :contactIds
		]) {
			contactToUserId.put(u.ContactId, u.Id);
		}
		if (contactToUserId.isEmpty()) {
			return;
		}
	
		// 4) Assemble the share-map in a single pass
		Map<Id, Set<Id>> recipientsByRecord = new Map<Id, Set<Id>>();
		for (Timesheet__c ts : tsMap.values()) {
			Id cId = ts.Placement__r.Secondary_Approver_Timesheets__c;
			Id uId = contactToUserId.get(cId);
			if (uId != null) {
				recipientsByRecord.put(ts.Id, new Set<Id>{ uId });
			}
		}
		if (recipientsByRecord.isEmpty()) {
			return;
		}
		System.debug('RECIPIENTSBYRECORD::::::'+recipientsByRecord);
		// 5) Share
		SharingService.shareRecords(
			recipientsByRecord,
			new SharingService.SharingConfig(
				Type.forName('Timesheet__c'),
				SharingService.AccessLevel.READ,
				'Approver__c'
			)
		);
	}
}