public with sharing class EmailTemplateSelectorImplMock implements EmailTemplateSelector {
    private Map<String, EmailTemplate> templatesByDeveloperName;

    public EmailTemplateSelectorImplMock(Map<String, EmailTemplate> templatesByDeveloperName) {
        this.templatesByDeveloperName = templatesByDeveloperName;
    }

    public EmailTemplate getByDeveloperName(String developerName) {
        return templatesByDeveloperName.get(developerName);
    }
}