public with sharing class TalentpoolOverzichtJAController {

    @AuraEnabled(cacheable=true)
    public static TalentpoolWrapper getCurrentTalentpools(String jobApplicationId){
        cxsrec__cxsJob_application__c ja = [SELECT cxsrec__Candidate__c FROM cxsrec__cxsJob_application__c WHERE Id = :jobApplicationId];
        TalentpoolWrapper wrapper = new TalentpoolWrapper();
        List<cxsrec__cxsPerson_in_Talentpool__c> personInTalentpools = [SELECT Id, cxsrec__Talentpool__r.Id, cxsrec__Talentpool__r.Name FROM cxsrec__cxsPerson_in_Talentpool__c WHERE cxsrec__Candidate__c = :ja.cxsrec__Candidate__c];
        List<Talentpool> returnTalentpools =  new List<Talentpool>();
        for(cxsrec__cxsPerson_in_Talentpool__c pit : personInTalentpools){
            Talentpool tp = new Talentpool();
            tp.Id = pit.Id;
            tp.Name = pit.cxsrec__Talentpool__r.Name;
            tp.TalentpoolId = pit.cxsrec__Talentpool__r.Id;
            returnTalentpools.add(tp);
        }
        if(personInTalentpools.size()> 0){
            wrapper.hasTalentpools = true;
        }else{
            wrapper.hasTalentpools = false;
        }

        wrapper.talentpools = returnTalentpools;
        return wrapper;
    }

    @AuraEnabled
    public static List<cxsrec__cxsTalentpool__c> getSearchResults(String searchTerm, String currentTalentpoolList){
        List<Talentpool> currentTalentpools = (List<Talentpool>) JSON.deserialize(currentTalentpoolList, List<Talentpool>.class);
        Set<Id> ids = new Set<Id>();
        for(Talentpool tp : currentTalentpools){
            ids.add(tp.TalentpoolId);
        }
        String toSearchBy = '%' + searchTerm + '%';
        List<cxsrec__cxsTalentpool__c> foundTalentpools = [SELECT id, Name FROM cxsrec__cxsTalentpool__c WHERE Id NOT IN :ids AND Name LIKE :toSearchBy LIMIT 5];
        return foundTalentpools;
    }

    @AuraEnabled
    public static TalentpoolWrapper addTalentpool(String jobApplicationId, String talentpoolId){
        cxsrec__cxsJob_application__c ja = [SELECT cxsrec__Candidate__c FROM cxsrec__cxsJob_application__c WHERE Id = :jobApplicationId];
        cxsrec__cxsPerson_in_Talentpool__c pit = new cxsrec__cxsPerson_in_Talentpool__c();
        pit.cxsrec__Candidate__c = ja.cxsrec__Candidate__c;
        pit.cxsrec__Talentpool__c = talentpoolId;
        insert pit;

        TalentpoolWrapper talentpoolsToReturn = getCurrentTalentpools(jobApplicationId);
        return talentpoolsToReturn;
    }

    @AuraEnabled
    public static String deleteTalentpool(String personInTalentpoolId){
        cxsrec__cxsPerson_in_Talentpool__c pit = [SELECT Id FROM cxsrec__cxsPerson_in_Talentpool__c WHERE Id = :personInTalentpoolId];
        delete pit;
        return 'OK';
    }

    public class TalentpoolWrapper{
        @AuraEnabled public Boolean hasTalentpools;
        @AuraEnabled public List<Talentpool> talentpools;
    }
    public class Talentpool{
        @AuraEnabled public String Id;
        @AuraEnabled public String TalentpoolId;
        @AuraEnabled public String Name;
    }
}