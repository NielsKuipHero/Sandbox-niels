public with sharing class TimesheetEntrySelector {

	public static Map<Id, Timesheet_Entry__c> getTimesheetEntriesByTimesheetIdMap(Id timesheetId){
		Map<Id, Timesheet_entry__c> entriesById = new Map<Id, Timesheet_entry__c>([
			SELECT
				Id, Date__c, Duration_Hours__c, Duration_Minutes__c, Rate_Percentage__c, Rate_Percentage__r.Name, Rate_percentage__r.Percentage__c,
				Timesheet_entry_specification__c, Timesheet_entry_specification__r.Name, Comment__c, Timesheet__c, Timesheet__r.Name,
				RecordTypeId, RecordType.Name, Is_record_type_default__c, Timesheet__r.Placement__c, toLabel(Timesheet__r.Approval_status__c),
				Timesheet__r.Start_date__c, Timesheet__r.End_date__c,
				Amount__c, toLabel(Expense_type__c), Attachment_name__c, Attachment_content_version_ID__c, Attachment_document_ID__c,
				Travel_expenses__c, Is_record_type_expense__c, Timesheet__r.Placement__r.Travel_expenses__c,
				On_call_service_specification__c, Timesheet__r.Placement__r.On_call_service__c, Is_record_type_on_call_service__c,
				Timesheet__r.Placement__r.Name, Timesheet__r.Professional__r.Name, Timesheet__r.Placement__r.Customer__r.Name
			FROM
				Timesheet_entry__c
			WHERE
				Timesheet__c = :timesheetId
			ORDER BY
				Date__c ASC, Rate_percentage__r.Percentage__c ASC, Amount__c ASC
		]);
		return entriesById;	
	}
}