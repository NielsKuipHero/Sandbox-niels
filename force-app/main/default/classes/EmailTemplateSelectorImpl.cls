public with sharing class EmailTemplateSelectorImpl implements EmailTemplateSelector {
    public EmailTemplate getByDeveloperName(String developerName) {
        return [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = :developerName];
    }
}