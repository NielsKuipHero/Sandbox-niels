public with sharing class TemplateDocumentationGenerator implements DocumentationGenerator{
    
    private Documentation_Template__c documentationTemplate;
    private Id placementId;
    
    public TemplateDocumentationGenerator(Documentation_Template__c documentationTemplate, Id placementId) {
        this.documentationTemplate = documentationTemplate;
        this.placementId = placementId;
    }

    public Documentation__c generate(){
        Documentation__c documentation = new Documentation__c();
        documentation.Documentation_template__c = documentationTemplate.Id;
        documentation.Category__c = documentationTemplate.Category__c;
        documentation.Content__c = documentationTemplate.Content__c;
        documentation.Item__c = documentationTemplate.Item__c;
        documentation.Type__c = documentationTemplate.Type__c;
        documentation.Url__c = documentationTemplate.Url__c;
        documentation.Placement__c = this.placementId;
        return documentation;
    }
}