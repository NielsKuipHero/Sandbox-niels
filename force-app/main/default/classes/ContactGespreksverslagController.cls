public class ContactGespreksverslagController {

    @AuraEnabled(cacheable=true)
    public static Wrapper getWrapper(Id recordId){
        Contact c = [SELECT Id, HERO_Type__c, FirstName, LastName, Nieuwsbrief__c, Fan_van_AZ__c, Fan_van_andere_club__c FROM Contact WHERE Id = :recordId];

        Wrapper wrapper = new Wrapper();
        wrapper.contactType = returnDutchType(c.HERO_Type__c);
        wrapper.nieuwsbrief = c.Nieuwsbrief__c;
        wrapper.fanVanAZ = c.Fan_van_AZ__c;
        wrapper.contactName = c.FirstName + ' ' + c.LastName;
        wrapper.fanVanAndereClub = c.Fan_van_andere_club__c;
        return wrapper;
    }

    @AuraEnabled
    public static void handleSave(String contactId, String note, String contactType, String fanVanAZ, String fanVanAndereClub, Boolean nieuwsbrief, Boolean taakVoorSalesSupport){
        Contact c = [SELECT Id, FirstName, LastName, AccountId FROM Contact WHERE Id = :contactId];
        c.Fan_van_AZ__c = fanVanAZ;
        c.Fan_van_andere_club__c = fanVanAndereClub != 'Geen' ? fanVanAndereClub : null;
        String contactTypeTranslated;
        switch on contactType {
            when 'Koud' {
                contactTypeTranslated = 'Cold';
            }
            when 'Lauw' {
                contactTypeTranslated = 'Tepid';
            }
            when 'Warm' {
                contactTypeTranslated = 'Warm';
            }
            when 'Heet' {
                contactTypeTranslated = 'Hot';
            }
            when else {
                contactTypeTranslated = contactType;
            }
        }
        //c.Nieuwsbrief__c = nieuwsbrief;
        update c;

        if(note != null){
            Gespreksverslag__c verslag = new Gespreksverslag__c();
            Id verslagRecordTypeId = Schema.SObjectType.Gespreksverslag__c.getRecordTypeInfosByName().get('Contact').getRecordTypeId();
            verslag.RecordTypeId = verslagRecordTypeId;
            verslag.Notitie__c = note;
            verslag.Contact_1__c = contactId;
            verslag.Datum_gesprek__c = DateTime.now();
            verslag.Gesprek_Met__c = c.FirstName + ' ' + c.LastName;
            verslag.Type__c = 'Telefoongesprek';
            verslag.Name = 'Telefoongesprek met ' + c.FirstName + ' ' + c.LastName;
            insert verslag;

            system.debug(taakVoorSalesSupport);
            Id taskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Call').getRecordTypeId();
            Task t = new Task();
            t.RecordTypeId = taskRecordTypeId;
            t.Source__c = 'Log Call';
            t.HERO_Contact_Lookup__c = contactId;
            t.Description = note.stripHtmlTags();
            t.Contact_Type__c = returnEnglishType(contactType);
            t.Taak_voor_Sales_Support__c = taakVoorSalesSupport;
            t.Priority  = 'Normal';
            t.Subject = 'Gesprek met ' + c.FirstName + ' ' + c.LastName;
            t.WhoId = contactId;
            t.WhatId = c.AccountId;
            t.Status = 'Completed';
            insert t;
        }
    }

    public static String returnEnglishType(String contactType){
        switch on contactType {
            when 'Koud' {
               return 'Cold';
            }
            when 'Lauw' {
                return 'Tepid';
            }
            when 'Warm' {
                return 'Warm';
            }
            when 'Heet' {
                return 'Hot';
            }
            when else{
                return null;
            }
        }
    }

    public static String returnDutchType(String contactType){
        switch on contactType {
            when 'Cold' {
               return 'Koud';
            }
            when 'Tepid' {
                return 'Lauw';
            }
            when 'Warm' {
                return 'Warm';
            }
            when 'Hot' {
                return 'Heet';
            }
            when else{
                return null;
            }
        }
    }


    public class Wrapper{
        @AuraEnabled public String contactType;
        @AuraEnabled public Boolean nieuwsbrief;
        @AuraEnabled public String fanVanAZ;
        @AuraEnabled public String contactName;
        @AuraEnabled public String fanVanAndereClub;
    }
}