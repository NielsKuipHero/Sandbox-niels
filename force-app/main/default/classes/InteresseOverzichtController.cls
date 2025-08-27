public without sharing class InteresseOverzichtController {

    @AuraEnabled(cacheable=true)
    public static InteresseWrapper getCurrentInteresse(String accountId){
        InteresseWrapper wrapper = new InteresseWrapper();
        List<Account_Interesse__c> accountInteresses = [SELECT Id, Interesse__r.Id, Interesse__r.Name, Contact_Opnemen_Met__r.Name FROM Account_Interesse__c WHERE Account__c = :accountId];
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

        wrapper.interesses = returnInteresses;

        return wrapper;
    }

    @AuraEnabled
    public static List<Interesse__c> getSearchResults(String searchTerm, String currentInteresseList){
        List<Interesse> currentInteresses = (List<Interesse>) JSON.deserialize(currentInteresseList, List<Interesse>.class);
        Set<Id> ids = new Set<Id>();
        for(Interesse i : currentInteresses){
            ids.add(i.InteresseId);
        }
        String toSearchBy = '%' + searchTerm + '%';
        List<Interesse__c> gevondenInteresses = [SELECT id, Name FROM Interesse__c WHERE Id NOT IN :ids AND Name LIKE :toSearchBy LIMIT 5];
        return gevondenInteresses;
    }

    @AuraEnabled
    public static InteresseWrapper addInteresse(String accountId, String interesseId){
        Interesse__c interesse = [SELECT Id, Name FROM Interesse__c WHERE Id = :interesseId];
        Account_Interesse__c ai = new Account_Interesse__c();
        ai.Account__c = accountId;
        ai.Interesse__c = interesseId;
        insert ai;

        InteresseWrapper interessesToReturn = getCurrentInteresse(accountId);
        System.debug(interessesToReturn);
        return interessesToReturn;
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
    }
    public class Interesse{
        @AuraEnabled public String Id;
        @AuraEnabled public String InteresseId;
        @AuraEnabled public String Name;
        @AuraEnabled public String ContactName;
    }
}