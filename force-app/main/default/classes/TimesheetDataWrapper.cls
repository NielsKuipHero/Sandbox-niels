public with sharing class TimesheetDataWrapper {

        @AuraEnabled
        public List<Placement__c> placements { get; set; }

        public TimesheetDataWrapper() {
            placements = new List<Placement__c>();
        }
    
}