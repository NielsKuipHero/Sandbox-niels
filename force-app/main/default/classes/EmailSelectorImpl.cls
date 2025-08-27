public with sharing class EmailSelectorImpl implements EmailSelector {
    public EmailTemplate getTemplateByDeveloperName(String developerName) {
        return [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = :developerName];
    }

    public OrgWideEmailAddress getOrgWideEmail(String orgWideEmailAddress) {
        return [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = :orgWideEmailAddress];
    }
}