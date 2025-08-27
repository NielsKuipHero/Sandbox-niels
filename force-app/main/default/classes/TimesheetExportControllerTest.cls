@isTest
public class TimesheetExportControllerTest {
	@isTest
	public static void testTimesheetExportController() {

		Account acc = TestDataFactory.getAccount();
		insert acc;
	
		Contact c = TestDataFactory.getContact();
		c.AccountId = acc.Id;
		c.Phone = '+31612345678';
		insert c;

		Test.startTest();
		
		User u = TestDataFactory.getProfessionalPortalPlusUser(c.id);
		insert u;

		
		Timesheet__c timesheet = TestDataFactory.getTimesheetComplete(c.Id);
		insert timesheet;

		List<Timesheet_entry__c> entries = TestDataFactory.getTimesheetEntries(timesheet.Id);
		
		Timesheet_entry__c expenseEntry = TestDataFactory.getTimesheetEntry();
		expenseEntry.Timesheet__c = timesheet.Id;
		expenseEntry.Date__c = System.today().addDays(1);
		expenseEntry.RecordTypeId = SchemaUtils.getRecordTypeId('Timesheet_entry__c', 'Expense');
		entries.add(expenseEntry);
		
		insert entries;

		// TimesheetExportDataWrapper wrapper = TimesheetRegistrationController.getTimesheetData(timesheet.Id,expenseEntry.Date__c);
		TimesheetExportDataWrapper.TimesheetWrapper wrapper = TimesheetService.getTimesheetDataByTimesheet(timesheet.Id);

		String professionalName = wrapper.entries[0].timelogs[0].Timesheet__r.Professional__r.Name;


		PageReference thePage = new PageReference('/apex/TimesheetExport');
		thePage.getParameters().put('recordid', timesheet.Id);
		Test.setCurrentPage(thePage);


		TimesheetExportController controller = new TimesheetExportController();
		Test.stopTest();

		Assert.areEqual(professionalName, controller.professional);
	}
}