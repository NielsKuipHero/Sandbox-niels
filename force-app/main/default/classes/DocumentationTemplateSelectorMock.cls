public with sharing class DocumentationTemplateSelectorMock implements DocumentationTemplateSelector{
    
    private Map<Id, List<Documentation_Template__c>> templates;
    private Map<String, List<Documentation_Template__c>> timeRegistrationTemplates;

    public DocumentationTemplateSelectorMock() {

    }

    public DocumentationTemplateSelectorMock(Map<Id, List<Documentation_Template__c>> templates){
        this.templates = templates;
    }

    public DocumentationTemplateSelectorMock(Map<Id, List<Documentation_Template__c>> templates, Map<String, List<Documentation_Template__c>> timeRegistrationTemplates){
        this.templates = templates;
        this.timeRegistrationTemplates = timeRegistrationTemplates;
    }

    public Map<Id, List<Documentation_Template__c>> getCustomerDocumentationTemplatesByCustomerId(Set<Id> customerIds){
        Map<Id, List<Documentation_Template__c>> result = new Map<Id, List<Documentation_Template__c>>();
        for(Id customerId: customerIds){
            result.put(customerId, this.templates.get(customerId));
        }
        return result;
    }
    
    public Map<Id, List<Documentation_Template__c>> getAdministrationDocumentationTemplatesByAdministrationId(Set<Id> administrationIds){
        Map<Id, List<Documentation_Template__c>> result = new Map<Id, List<Documentation_Template__c>>();
        for(Id administrationId: administrationIds){
            result.put(administrationId, this.templates.get(administrationId));
        }
        return result;
    }

    public Map<String, List<Documentation_Template__c>> getTimeregistrationDocumentationTemplatesByTimeRegistrationTypes(Set<String> timeRegistrationTypes){
        Map<String, List<Documentation_Template__c>> result = new Map<String, List<Documentation_Template__c>>();
        for(String timeRegistrationType: timeRegistrationTypes){
           result.put(timeRegistrationType, this.timeRegistrationTemplates.get(timeRegistrationType));
        }
        return result;
    }
}