public with sharing class TimesheetSelector {
	public static list<Placement__c> getTimesheetDataForPlacementByDate(Id placementId, Date entryDate){
		// Query with nested objects to assign to wrappers sobject structure directly.
		return [
			SELECT Id, Name, (
				SELECT Id, Name, Start_date__c, End_date__c, Placement__c, Approval_status__c, toLabel(Approval_status__c) translatedApprovalStatus, Comment__c, (
					SELECT
						Id, Date__c, Duration__c, RecordTypeId, RecordType.Name,
						Rate_percentage__c, Timesheet_entry_specification__c
					FROM Timesheet_Entries__r
				) FROM Timesheets__r
				WHERE Start_date__c <= :entryDate
				AND End_date__c >= :entryDate
			),
			(SELECT Id, Timesheet_entry_specification__c, Timesheet_entry_specification__r.Name FROM Placement_Timesheet_Entry_Specifications__r),
			(SELECT Id, Rate_percentage__c, Rate_percentage__r.Name FROM Placement_Rate_Percentages__r)
			FROM Placement__c
			WHERE Id = :placementId
		];
	}
}