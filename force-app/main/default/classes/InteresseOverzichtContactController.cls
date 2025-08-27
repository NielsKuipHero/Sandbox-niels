public without sharing class InteresseOverzichtContactController {

    @AuraEnabled(cacheable=true)
    public static InteresseWrapper getCurrentInteresse(String contactId){
        System.debug(contactId);
        Contact contact = [SELECT AccountId, Interesselijst__c, ContactType__c FROM Contact WHERE Id = :contactId];
        List<Account_Interesse__c> accountInteresses = [SELECT Id, Interesse__r.Id, Interesse__r.Name, Contact_Opnemen_Met__r.Name FROM Account_Interesse__c WHERE Contact_Opnemen_Met__c = :contact.Id];
        
        InteresseWrapper wrapper = new InteresseWrapper();
        List<Interesse> returnInteresses =  new List<Interesse>();
        for(Account_Interesse__c ai : accountInteresses){
            Interesse i = new Interesse();
            i.Id = ai.Id;
            i.Name = ai.Interesse__r.Name;
            i.InteresseId = ai.Interesse__r.Id;
            i.ContactName = ai.Contact_Opnemen_Met__r.Name;
            returnInteresses.add(i);
        }

        if(accountInteresses.size()> 0){
            wrapper.hasInteresses = true;
        }else{
            wrapper.hasInteresses = false;
        }

        wrapper.isGeenSalesContact = contact.ContactType__c == 'Geen Salescontact' ? true : false;
        wrapper.heeftGeenInteresse = contact.Interesselijst__c == 'Geen Interesse' ? true : false;
        wrapper.interesses = returnInteresses;

        return wrapper;
    }

    @AuraEnabled
    public static InteresseWrapper noSalesContact(String contactId){
        Contact c = [SELECT Id, ContactType__c FROM Contact WHERE Id = :contactId];
        c.Interesselijst__c = 'Geen Interesse';
        c.ContactType__c = 'Geen Salescontact';
        update c;

        InteresseWrapper interessesToReturn = getCurrentInteresse(contactId);
        return interessesToReturn;
    }

    @AuraEnabled
    public static InteresseWrapper noInteresse(String contactId){
        Contact c = [SELECT Id, Interesselijst__c, ContactType__c, FirstName, LastName, AccountId, HERO_Type__c FROM Contact WHERE Id = :contactId];
        c.ContactType__c = c.ContactType__c == null ? 'Salescontact' : 'Geen Salescontact';
        c.Interesselijst__c = 'Geen Interesse';
        update c;

        Id taskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Call').getRecordTypeId();
        Task t = new Task();
        t.RecordTypeId = taskRecordTypeId;
        t.Source__c = 'Log call';
        t.HERO_Contact_Lookup__c = c.id;
        t.Contact_Type__c = c.HERO_Type__c;
        t.Priority  = 'Normal';
        t.Subject = 'Geen interesse vastgelegd door ' + c.FirstName + ' ' + c.LastName;
        t.WhoId = contactId;
        t.WhatId = c.AccountId;
        t.Status = 'Completed';
        insert t;

        InteresseWrapper interessesToReturn = getCurrentInteresse(contactId);
        return interessesToReturn;
    }

    @AuraEnabled
    public static InteresseWrapper createNieuwInteresse(String contactId, String searchTerm, Id userId){
        Contact contact = [SELECT AccountId, Interesselijst__c, HERO_Type__c, FirstName, LastName, Account.Name FROM Contact WHERE Id = :contactId];
        contact.Interesselijst__c = 'Interesse ingevoerd';
        contact.ContactType__c = 'Salescontact';
        update contact;

        String newInteresseName = '';
        List<String> wordsInSearchTerm = searchTerm.split(' ');

        for(String word : wordsInSearchTerm){
            newInteresseName += word.capitalize() + ' ';
        }

        Interesse__c interesse = new Interesse__c();
        interesse.Name = newInteresseName.trim();
        insert interesse;

        Account_Interesse__c ai = new Account_Interesse__c();
        ai.Account__c = contact.AccountId;
        ai.Interesse__c = interesse.id;
        ai.Contact_Opnemen_Met__c = contactId;
        insert ai;

        Id taskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Call').getRecordTypeId();
        Task t = new Task();
        t.RecordTypeId = taskRecordTypeId;
        t.Source__c = 'Log call';
        t.HERO_Contact_Lookup__c = contact.id;
        t.Contact_Type__c = contact.HERO_Type__c;
        t.Priority  = 'Normal';
        t.Description = interesse.Name;
        t.Subject = 'Interesse vastgelegd door ' + contact.FirstName + ' ' + contact.LastName;
        t.WhoId = contactId;
        t.WhatId = contact.AccountId;
        t.Status = 'Completed';
        insert t;

        User u = [SELECT Id, FirstName, LastName, Email FROM User WHERE Id = :userId];
        sendEmailNotification(Interesse.Name, contact.FirstName + ' ' + contact.LastName, contact.Account.Name, u.FirstName + ' ' + u.LastName, u.email);

        InteresseWrapper interessesToReturn = getCurrentInteresse(contactId);
        return interessesToReturn;
    }

    @AuraEnabled
    public static List<Interesse__c> getSearchResults(String searchTerm, String currentInteresseList){
        List<Interesse> currentInteresses = (List<Interesse>) JSON.deserialize(currentInteresseList, List<Interesse>.class);
        if(searchTerm.length() == 0){
            return new List<Interesse__c>();
        }
        Set<Id> ids = new Set<Id>();
        for(Interesse i : currentInteresses){
            ids.add(i.InteresseId);
        }
        String toSearchBy = '%' + searchTerm + '%';
        List<Interesse__c> gevondenInteresses = [SELECT id, Name FROM Interesse__c WHERE Id NOT IN :ids AND Name LIKE :toSearchBy LIMIT 5];
        return gevondenInteresses;
    }

    @AuraEnabled
    public static InteresseWrapper addInteresse(String contactId, String interesseId, Id userId){
        Contact contact = [SELECT AccountId, Account.Name, FirstName, HERO_Type__c, LastName FROM Contact WHERE Id = :contactId];
        contact.Interesselijst__c = 'Interesse ingevoerd';
        contact.ContactType__c = 'Salescontact';
        update contact;

        Interesse__c interesse = [SELECT Id, Name FROM Interesse__c WHERE Id = :interesseId];
        Account_Interesse__c ai = new Account_Interesse__c();
        ai.Account__c = contact.AccountId;
        ai.Interesse__c = interesseId;
        ai.Contact_Opnemen_Met__c = contactId;
        insert ai;

        Id taskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Call').getRecordTypeId();
        Task t = new Task();
        t.RecordTypeId = taskRecordTypeId;
        t.Source__c = 'Log call';
        t.HERO_Contact_Lookup__c = contact.id;
        t.Contact_Type__c = contact.HERO_Type__c;
        t.Description = interesse.Name;
        t.Priority  = 'Normal';
        t.Subject = 'Interesse vastgelegd door ' + contact.FirstName + ' ' + contact.LastName;
        t.WhoId = contactId;
        t.WhatId = contact.AccountId;
        t.Status = 'Completed';
        insert t;

        User u = [SELECT Id, FirstName, LastName, Email FROM User WHERE Id = :userId];
        sendEmailNotification(Interesse.Name, contact.FirstName + ' ' + contact.LastName, contact.Account.Name, u.FirstName + ' ' + u.LastName, u.Email);

        InteresseWrapper interessesToReturn = getCurrentInteresse(contactId);
        return interessesToReturn;
    }

    public static void sendEmailNotification(String interesseNaam, String contactNaam, String AccountNaam, String naamGebruiker, String emailGebruiker){
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.toAddresses = new String[] {'jeroen.de.vries@hero.eu','diana.janssen@hero.eu', 'niels.kuip@hero.eu'};
        message.setReplyTo(emailGebruiker);
        message.setSenderDisplayName('Interesselijst');
        message.subject = 'Nieuwe interesse aangemaakt';
        message.htmlbody = 'Beste Jeroen, <br><br> Er is een nieuwe Interesse aangemaakt door ' + naamGebruiker + '!  <br> Naam: ' + contactNaam + ' <br> Account: ' + AccountNaam + '<br> Interesse: ' + interesseNaam + '<br><br> Met vriendelijke groet, <br><br> Salesforce' ;
        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};

        if(!Test.isRunningTest()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        }
    }

    @AuraEnabled
    public static String deleteInteresse(String accountInteresseId){
        Account_Interesse__c ai = [SELECT Id FROM Account_Interesse__c WHERE Id = :accountInteresseId];
        delete ai;
        return 'OK';
    }

    public class InteresseWrapper{
        @AuraEnabled public Boolean hasInteresses;
        @AuraEnabled public List<Interesse> interesses;
        @AuraEnabled public Boolean heeftGeenInteresse;
        @AuraEnabled public Boolean isGeenSalesContact;
    }
    public class Interesse{
        @AuraEnabled public String Id;
        @AuraEnabled public String InteresseId;
        @AuraEnabled public String Name;
        @AuraEnabled public String ContactName;
    }
}