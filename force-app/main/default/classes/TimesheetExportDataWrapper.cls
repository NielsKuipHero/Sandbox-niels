global class TimesheetExportDataWrapper {
    // Wrapper for Timesheet export data
    global class TimesheetWrapper {
        @AuraEnabled public List<TimesheetEntries> entries;
        @AuraEnabled public List<Placement_rate_percentage__c> ratePercentages;
        @AuraEnabled public List<Placement_timesheet_entry_specification__c> entrySpecifications;
        @AuraEnabled public Timesheet__c timesheet;
        @AuraEnabled public User u;
        @AuraEnabled public String name;
        @AuraEnabled public String timesheetId;
        @AuraEnabled public Boolean travelCostEnabled;
        @AuraEnabled public Boolean onCallServiceEnabled;
        @AuraEnabled public Boolean locked;
        @AuraEnabled public Boolean disabledFieldFormatting;
        @AuraEnabled public Boolean reopenPossible;
        @AuraEnabled public Boolean exportPossible;
        @AuraEnabled public Boolean entrySpecificationPossible;
        // Timesheet export variables
        @AuraEnabled public Boolean anyExpensesMade;
        @AuraEnabled public Boolean anyOnCallServicesMade;
    }

    global class TimesheetEntries {
        @AuraEnabled public Date day { get; set; }
        public String dayFormatted { get; set; }
        @AuraEnabled public String typeOfDay { get; set; }
        // @AuraEnabled public Boolean onCallService { get; set; }
        @AuraEnabled public Boolean travelExpensesBoolean { get; set; }
        @AuraEnabled public Boolean onCallServicesMade { get; set; }
        @AuraEnabled public Boolean expensesMade { get; set; }
        @AuraEnabled public List<Timesheet_entry__c> timelogs { get; set; }
        @AuraEnabled public List<Timesheet_entry__c> oncallservices { get; set; }
        @AuraEnabled public List<Timesheet_entry__c> expenses { get; set; }
    }

    global class DMLResult {
        @AuraEnabled public Boolean insertEntries { get; set; }
        @AuraEnabled public Boolean updateEntries { get; set; }
        @AuraEnabled public Boolean deleteEntries { get; set; }
    }

    global class RelatedTimesheet {
        @AuraEnabled public Boolean Active { get; set; }
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public String Status { get; set; }
    }
}