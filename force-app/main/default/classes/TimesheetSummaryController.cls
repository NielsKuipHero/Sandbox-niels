public with sharing class TimesheetSummaryController {
	public class TimesheetSummaryControllerException extends Exception {}

	public class TimesheetPercentageRow {
		@AuraEnabled public String ratePercentageName {get;set;}
		@AuraEnabled public Decimal percentage {get;set;}
		@AuraEnabled public Decimal totalHours {get;set;}
		@AuraEnabled public Decimal totalEarnings {get;set;}
		@AuraEnabled public String specification {get;set;}
		public String totalHoursFormatted {get;set;}
	}

	public class TimesheetHours {
		@AuraEnabled public Decimal totalHours = 0;
		@AuraEnabled public Decimal rate;
		@AuraEnabled public Decimal total = 0;
		@AuraEnabled public List<TimesheetPercentageRow> timesheetPercentageRows;
		public String totalHoursFormatted {get;set;}
		public Boolean hasHours {
			get {
				return (totalHours > 0);
			}
			private set;
		}
	}

	@AuraEnabled(cacheable=true)
	public static TimesheetHours getTimesheetHours(Id timesheetId){
		//if (String.isBlank(timesheetId))
		//	return null;

		List<AggregateResult> ratePercentageTotals = [
			SELECT Rate_percentage__r.Name ratePercentageName, 
				   MAX(Rate_percentage__r.Percentage__c) percentage, 
				   SUM(Duration__c) totalMinutes, 
				   MAX(Timesheet__r.Placement__r.Purchase_rate__c) ratePerHour,
				   Timesheet_entry_specification__r.Name specification
			FROM Timesheet_entry__c 
			WHERE Timesheet__c = :timesheetId 
			AND Is_record_type_default__c = true
			AND (Rate_percentage__c != null AND Rate_percentage__c != '')
			GROUP BY Rate_percentage__r.Name, Timesheet_entry_specification__r.Name
			HAVING SUM(Duration__c) > 0
		];

		TimesheetHours summary = new TimesheetHours();

		if (ratePercentageTotals == null || ratePercentageTotals.size() == 0)
			return summary;
		
		summary.rate = (Decimal)ratePercentageTotals[0].get('ratePerHour');
		summary.timesheetPercentageRows = new List<TimesheetPercentageRow>();

		for (AggregateResult entry: ratePercentageTotals) {
			TimesheetPercentageRow row = new TimesheetPercentageRow();
			row.totalHours = 0;
			row.totalEarnings = 0;

			if (entry.get('ratePercentageName') == null) {
				throw new TimesheetSummaryControllerException('Hours logged but no ratepercentage selected for timesheet with Id ' + timesheetId);
			}

			row.ratePercentageName = (String)entry.get('ratePercentageName');
			row.percentage = (Decimal)entry.get('percentage') / 100;
			row.totalHours = (entry.get('totalMinutes') != null) ? ((Decimal)entry.get('totalMinutes') / 60) : 0;
			row.totalEarnings = row.totalHours * (Decimal)entry.get('ratePerHour') * row.percentage;
			row.totalHoursFormatted = row.totalHours.format();
			row.specification = (String)entry.get('specification');

			summary.totalHours += row.totalHours;
			summary.total += row.totalEarnings;
			summary.totalHoursFormatted = summary.totalHours.format();
			summary.TimesheetPercentageRows.add(row);
		}

		return summary;
	}

	public class TravelCost {
		@AuraEnabled public Integer numDays {get;set;}
		@AuraEnabled public Decimal kilometersPerDay {get;set;}
		@AuraEnabled public Decimal totalKilometers {get;set;}
		@AuraEnabled public Decimal compensationPerKilometer {get;set;}
		@AuraEnabled public Decimal totalCompensation {get;set;}
		public String kilometersPerDayFormatted {get;set;}
		public String totalKilometersFormatted {get;set;}
		public String compensationPerKilometerFormatted {get;set;}
		public String totalCompensationFormatted {get;set;}
		public Boolean hasCompensation {
			get {
				return (totalCompensation > 0);
			}
			private set;
		}

		TravelCost() {
			numDays = 0;
			totalKilometers = 0;
			totalCompensation = 0;
		}
	}

	@AuraEnabled(cacheable=true)
	public static TravelCost getTravelCost(Id timesheetId) {
		//if (String.isBlank(timesheetId))
		//	return null;
		TravelCost travelCost = new TravelCost();

		if (String.isBlank(timesheetId)) return travelCost;

		List<Placement__c> placements = [
			SELECT Travel_expenses__c, Travel_expenses_amount__c, Travel_distance_per_day__c 
			FROM Placement__c
			WHERE Id 
			IN (SELECT Placement__c FROM Timesheet__c WHERE Id = :timesheetId)
			AND Travel_expenses__c = true
			LIMIT 1
		];
		
		if (placements == null || placements.size() == 0)
			return null;

		List<AggregateResult> travelDays = [SELECT COUNT_DISTINCT(Date__c) numDays FROM Timesheet_entry__c WHERE Timesheet__c = :timesheetId AND Travel_expenses__c = true];

		Placement__c placement = placements[0];

		travelCost.compensationPerKilometer = placement.Travel_expenses_amount__c == null ? 0 : placement.Travel_expenses_amount__c;
		travelCost.kilometersPerDay = placement.Travel_distance_per_day__c == null ? 0 : placement.Travel_distance_per_day__c;
		travelCost.numDays = (Integer)travelDays[0].get('numDays');

		travelCost.totalKilometers = travelCost.kilometersPerDay * travelCost.numDays;
		travelCost.totalCompensation = travelCost.totalKilometers * travelCost.compensationPerKilometer;
		
		travelCost.kilometersPerDayFormatted = travelCost.kilometersPerDay.format();
		travelCost.totalKilometersFormatted = travelCost.totalKilometers.format();
		travelCost.compensationPerKilometerFormatted = formatNumber(travelCost.compensationPerKilometer);
		travelCost.totalCompensationFormatted = formatNumber(travelCost.totalCompensation);

		return travelCost;
	}

	public class OnCallServices {
		@AuraEnabled public Integer total {get;set;}
		@AuraEnabled public List<OnCallService> services{get;set;}
		public Boolean hasOnCallServices {
			get {
				return (total > 0);
			}
			private set;
		}

		OnCallServices() {
			total = 0;
		}
	}

	public class OnCallService {
		@AuraEnabled public String name {get;set;}
		@AuraEnabled public Integer total {get;set;}
	}

	@AuraEnabled(cacheable=true)
	public static OnCallServices getOnCallServices(Id timesheetId) {
		OnCallServices summary = new OnCallServices();

		if (String.isBlank(timesheetId))
			return summary;
		
		List<Placement__c> placements = [
			SELECT On_call_service__c
			FROM Placement__c
			WHERE Id 
			IN (SELECT Placement__c FROM Timesheet__c WHERE Id = :timesheetId)
			AND On_call_service__c = true
			LIMIT 1
		];

		if (placements == null || placements.size() == 0)
			return null;
		
		List<Timesheet_entry__c> services = [
			SELECT toLabel(On_call_service_specification__c)
			FROM Timesheet_entry__c 
			WHERE Timesheet__c = :timesheetId 
			AND Is_record_type_on_call_service__c = true
			AND On_call_service_specification__c != null
			ORDER BY On_call_service_specification__c ASC
		];

		Map<String, Integer> countPerServiceSpecification = new Map<String, Integer>();

		for (Timesheet_entry__c entry : services) {
			String spec = (String) entry.get('On_call_service_specification__c');

			if(spec != null) {
				if(countPerServiceSpecification.containsKey(spec)) {
					countPerServiceSpecification.put(spec, countPerServiceSpecification.get(spec) + 1);
				} else {
					countPerServiceSpecification.put(spec, 1);
				}
			}
		}

		summary.total = 0;
		summary.services = new List<OnCallService>();

		for(String spec : countPerServiceSpecification.keySet()) {
			OnCallService service = new OnCallService();
			service.name = spec;
			service.total = countPerServiceSpecification.get(spec);

			summary.total += service.total;
			summary.services.add(service);
		}

		return summary;
	}

	public class TimesheetExpenseRow {
		@AuraEnabled public String expenseType {get;set;}
		@AuraEnabled public Decimal totalExpenses {get;set;}
		@AuraEnabled public Integer numEntries;
		public String totalExpensesFormatted {get;set;}
	}

	public class TimesheetExpenses {
		@AuraEnabled public Decimal totalExpenses = 0;
		@AuraEnabled public List<TimesheetExpenseRow> expenses;
		public String totalExpensesFormatted{get;set;}

		public Boolean hasExpenses {
			get {
				return (totalExpenses > 0);
			}
			private set;
		}
	}

	@AuraEnabled(cacheable=true)
	public static TimesheetExpenses getExpenses(Id timesheetId) {
		if (String.isBlank(timesheetId))
			return null;
		
		List<AggregateResult> expensesPerType = [
			SELECT SUM(Amount__c) totalExpenses, toLabel(Expense_type__c) expenseType, COUNT(Id) numEntries 
			FROM Timesheet_entry__c 
			WHERE Timesheet__c = :timesheetId 
			AND Is_record_type_expense__c = true
			GROUP BY Expense_type__c
		];

		if (expensesPerType == null || expensesPerType.size() == 0)
			return null;

		TimesheetExpenses expenseSummary = new TimesheetExpenses();

		expenseSummary.expenses = new List<TimesheetExpenseRow>();
		for (AggregateResult entry: expensesPerType) {
			TimesheetExpenseRow exp = new TimesheetExpenseRow();

			if (entry.get('expenseType') == null || entry.get('totalExpenses') == null || entry.get('numEntries') == null) {
				continue;
			}

			exp.expenseType = (String)entry.get('expenseType');
			exp.totalExpenses = (Decimal)entry.get('totalExpenses');
			exp.numEntries = (Integer)entry.get('numEntries');
			exp.totalExpensesFormatted = formatNumber(exp.totalExpenses);

			expenseSummary.totalExpenses += exp.totalExpenses;
			expenseSummary.expenses.add(exp);
		}

		expenseSummary.totalExpensesFormatted = formatNumber(expenseSummary.totalExpenses);

		return expenseSummary;
	}

	public class TimesheetSummary {
		@AuraEnabled public TimesheetExpenses timesheetExpenses;
		@AuraEnabled public TravelCost travelCost;
		@AuraEnabled public OnCallServices onCallServices;
		@AuraEnabled public TimesheetHours timesheetHours;
		@AuraEnabled public Decimal total;
		public String totalFormatted {get;set;}

		public Boolean isEmpty() {
			return (
				(timesheetExpenses == null || !timesheetExpenses.hasExpenses)
				&& (travelCost == null || !travelCost.hasCompensation)
				&& (onCallServices == null || !onCallServices.hasOnCallServices)
				&& (timesheetHours == null || !timesheetHours.hasHours)
			);
		}

	}

	@AuraEnabled(cacheable=true)
	public static TimesheetSummary getTimesheetSummary(Id timesheetId) {
		//if (String.isBlank(timesheetId))
		//	return null;

		TimesheetSummary timesheetSummary = new TimesheetSummary();

		// timesheetSummary.timesheetExpenses = getExpenses(timesheetId);
		timesheetSummary.timesheetHours = getTimesheetHours(timesheetId);
		timesheetSummary.travelCost = getTravelCost(timesheetId);
		timesheetSummary.onCallServices = getOnCallServices(timesheetId);

		timesheetSummary.total = 0;
		timesheetSummary.total += (timesheetSummary?.timesheetExpenses?.totalExpenses) ?? 0;
		// timesheetSummary.total += (timesheetSummary?.timesheetHours?.total) ?? 0;
		timesheetSummary.total += (timesheetSummary?.travelCost?.totalCompensation) ?? 0;

		timesheetSummary.totalFormatted = formatNumber(timesheetSummary.total);

		return timesheetSummary;
	}

	public class TimesheetSummaryBC {
		public TravelCost travelCost;
		public TimesheetHours timesheetHours;
		public OnCallServices onCallServices;
		public List<Timesheet_entry__c> expenses;
		public Placement__c placement;
		public Timesheet__c timesheet;

		public Boolean isEmpty() {
			return (
				(expenses.size() == 0)
				&& (travelCost == null || !travelCost.hasCompensation)
				&& (onCallServices == null || !onCallServices.hasOnCallServices)
				&& (timesheetHours == null || !timesheetHours.hasHours)
			);
		}
	}

	@AuraEnabled(cacheable=true)
	public static TimesheetSummaryBC getTimesheetSummaryBC(Id timesheetId) {
		if (String.isBlank(timesheetId))
			return null;

		TimesheetSummaryBC timesheetSummary = new TimesheetSummaryBC();

		timesheetSummary.placement = [
			SELECT Start_date__c
			FROM Placement__c 
			WHERE Id IN (
				SELECT Placement__c FROM Timesheet__c WHERE Id = :timesheetId
			) 
			LIMIT 1
		];

		timesheetSummary.timesheet = [
			SELECT Start_date__c
			FROM Timesheet__c 
			WHERE Id = :timesheetId
			LIMIT 1
		];

		timesheetSummary.expenses = [
			SELECT Amount__c, Expense_type__c
			FROM Timesheet_entry__c 
			WHERE Timesheet__c = :timesheetId 
			AND Is_record_type_expense__c = true 
		];

		timesheetSummary.onCallServices = getOnCallServices(timesheetId);
		timesheetSummary.timesheetHours = getTimesheetHours(timesheetId);
		timesheetSummary.travelCost = getTravelCost(timesheetId);

		return timesheetSummary;
	}

	public static String formatNumber(Decimal param) {
		param = param.setScale(2, RoundingMode.HALF_UP);

		String input = param.format();

		// Updated Regex pattern to match number with thousand separators and optional decimal part
		Pattern p = Pattern.compile('^\\d{1,3}(\\.\\d{3})*(,\\d{1,2})?$');
		Matcher m = p.matcher(input);
		
		if (m.matches()) {
			if (input.contains(',')) {
				// Split the number at the comma
				String[] parts = input.split(',');
				String wholePart = parts[0];
				String fractionalPart = parts[1];
				
				// Handle different lengths of the fractional part
				if (fractionalPart.length() == 1) {
					return wholePart + ',' + fractionalPart + '0';
				} else if (fractionalPart.length() == 2) {
					return input;  // Already in correct format
				}
			} else {
				return input + ',00';  // No comma, add ,00
			}
		}

		return null;
	}
}