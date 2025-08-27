public with sharing class DocumentationTemplateSelectorImpl implements DocumentationTemplateSelector{
    public DocumentationTemplateSelectorImpl() {
    }

    public Map<Id, List<Documentation_Template__c>> getCustomerDocumentationTemplatesByCustomerId(Set<Id> customerIds){
        Map<Id, List<Documentation_Template__c>> templatesByCustomerId = new Map<Id, List<Documentation_Template__c>>();
        
        for(Documentation_Template__c template:[SELECT Id, Category__c, Content__c, Item__c, Type__c, Url__c, Account__c FROM Documentation_Template__c WHERE Account__c IN :customerIds]){
            if(!templatesByCustomerId.containsKey(template.Account__c)){
                templatesByCustomerId.put(template.Account__c, new List<Documentation_Template__c>());
            }
            templatesByCustomerId.get(template.Account__c).add(template);
        }

        return templatesByCustomerId;
    }

    public Map<Id, List<Documentation_Template__c>> getAdministrationDocumentationTemplatesByAdministrationId(Set<Id> administrationIds){
        Map<Id, List<Documentation_Template__c>> templatesByAdministrationId = new Map<Id, List<Documentation_Template__c>>();
        
        for(Documentation_Template__c template:[SELECT Id, Category__c, Content__c, Item__c, Type__c, Url__c, Administration__c FROM Documentation_Template__c WHERE Administration__c IN :administrationIds]){
            if(!templatesByAdministrationId.containsKey(template.Administration__c)){
                templatesByAdministrationId.put(template.Administration__c, new List<Documentation_Template__c>());
            }
            templatesByAdministrationId.get(template.Administration__c).add(template);
        }

        return templatesByAdministrationId;
    }

    public Map<String, List<Documentation_Template__c>> getTimeregistrationDocumentationTemplatesByTimeRegistrationTypes(Set<String> timeRegistrationTypes){
        Map<String, List<Documentation_Template__c>> templatesByPlacementId = new Map<String, List<Documentation_Template__c>>();
        
        for(Documentation_Template__c template:[SELECT Id, Category__c, Content__c, Item__c, Type__c, Url__c, Time_registration_via__c FROM Documentation_Template__c WHERE Time_registration_via__c IN :timeRegistrationTypes]){
            if(!templatesByPlacementId.containsKey(template.Time_registration_via__c)){
                templatesByPlacementId.put(template.Time_registration_via__c, new List<Documentation_Template__c>());
            }
            templatesByPlacementId.get(template.Time_registration_via__c).add(template);
        }

        return templatesByPlacementId;
    }
}