public with sharing class TimesheetExportController {
	public List<TimesheetExportDataWrapper.TimesheetEntries> entries {get;set;}
	public String professional {get;set;}
	public String employer {get;set;}
	public String job {get;set;}
	public String approvalStatus {get;set;}

	public Boolean anyExpensesMade {get;set;}
	public Boolean anyTravelCostMade {get;set;}
	public Boolean onCallServiceEnabled {get;set;}
	public Boolean anyOnCallServicesMade {get;set;}
	public Boolean showCosts {get;set;}
	public Boolean entrySpecificationPossible {get;set;}

	public TimesheetSummaryController.TimesheetSummary timesheetSummary {get;set;}

	public TimesheetSummaryController.TimesheetHours timesheetHours {get;set;}
	public List<TimesheetSummaryController.TimesheetPercentageRow> hoursGrouped {get;set;}

	public TimesheetSummaryController.OnCallServices onCallServicesWrapper {get;set;}

	public TimesheetSummaryController.TravelCost travelCost {get;set;}
	
	public TimesheetSummaryController.TimesheetExpenses timesheetExpenses {get;set;}
	public List<TimesheetSummaryController.TimesheetExpenseRow> expensesGrouped {get;set;}

	public Integer colspanTableHeader {get;set;}
	public Integer colspanOnCall {get;set;}
	public Integer colspanExpenses {get;set;}
	
	public String pdfTitle {get;set;}

	public TimesheetExportController() {
		// Debug current user
		System.debug('CURRENT USER: ' + UserInfo.getName() + ' - ' + UserInfo.getUserName());
		
		// Check if current user is Automated Process and needs context switch
		Boolean needsRunAs = UserInfo.getName().contains('Automated Process');
		
		// if (needsRunAs) {
		// 	// Run as Niels instead of Automated Process
		// 	User nielsUser = [SELECT Id FROM User WHERE Username = 'niels.kuip@hero.eu' AND IsActive = true LIMIT 1];
		// 	System.runAs(nielsUser) {
		// 		loadTimesheetData();
		// 	}
		// } else {
			loadTimesheetData();
		// }
	}
	
	private void loadTimesheetData() {
		String recordId = ApexPages.currentPage().getParameters().get('recordid');
		System.debug('RECORDIDDDD::::::' + recordId);

		TimesheetExportDataWrapper.TimesheetWrapper timesheets = TimesheetService.getTimesheetDataByTimesheet(recordId);
		timesheetSummary = TimesheetSummaryController.getTimesheetSummary(recordId);

		System.debug('lookie here');
		System.debug(timesheetSummary);

		entries = timesheets.entries;
		System.debug('ENTRIES::::' + entries);
		
		if (timesheets.timesheet != null) {
			professional   = timesheets.timesheet.Professional__r.Name;
			employer       = timesheets.timesheet.Placement__r.Customer__r.Name;
			job            = timesheets.timesheet.Placement__r.Name;
			approvalStatus = timesheets.timesheet.Approval_status__c;
			
			// Generate PDF title: Timesheet_{NaamProfessional}_{NaamPlaatsing}_{TimesheetStartDatum}/{TimesheetEindDatum}
			String startDateFormatted = '';
			String endDateFormatted = '';
			
			if (timesheets.timesheet.Start_date__c != null) {
				DateTime startDateTime = DateTime.newInstance(timesheets.timesheet.Start_date__c, Time.newInstance(0, 0, 0, 0));
				startDateFormatted = startDateTime.format('yyyyMMdd');
			}
			
			if (timesheets.timesheet.End_date__c != null) {
				DateTime endDateTime = DateTime.newInstance(timesheets.timesheet.End_date__c, Time.newInstance(0, 0, 0, 0));
				endDateFormatted = endDateTime.format('yyyyMMdd');
			}
			
			pdfTitle = 'Timesheet_' + professional + '_' + job + '_' + startDateFormatted + '/' + endDateFormatted + '.pdf';
		}

		anyExpensesMade = timesheets.anyExpensesMade;
		onCallServiceEnabled = timesheets.onCallServiceEnabled;
		
		anyOnCallServicesMade = timesheets.anyOnCallServicesMade;
		entrySpecificationPossible = timesheets.entrySpecificationPossible;

		timesheetHours = timesheetSummary?.timesheetHours;
		hoursGrouped = timesheetHours?.timesheetPercentageRows;

		onCallServicesWrapper = timesheetSummary?.onCallServices;

		travelCost = timesheetSummary?.travelCost;

		timesheetExpenses = timesheetSummary?.timesheetExpenses;
		expensesGrouped = timesheetExpenses?.expenses;

		// onCallServices = timesheetSummary?.onCallServices;
		showCosts = timesheetSummary.total > 0 ? true : false;

		if(timesheetSummary.travelCost != null && timesheetSummary.travelCost.totalCompensation != null) {
			anyTravelCostMade = timesheetSummary.travelCost.totalCompensation > 0 ? true : false;
		} else {
			anyTravelCostMade = false;
		}

		// if(timesheetSummary.onCallServices != null && timesheetSummary.onCallServices.numDays != null) {
		// 	anyOnCallServicesMade = timesheetSummary.onCallServices.numDays > 0 ? true : false;
		// } else {
		// 	anyOnCallServicesMade = false;
		// }

		colspanTableHeader = 5;
		colspanOnCall = 3;
		colspanExpenses = 2;

		if(entrySpecificationPossible == true) {
			colspanTableHeader++;
			colspanOnCall++;
			colspanExpenses++;
		}
	}
}