public with sharing class EmailSelectorImplMock implements EmailSelector {
    private Map<String, EmailTemplate> templatesByDeveloperName;
    private Map<String, OrgWideEmailAddress> orgWideEmailsByAddress;

    public EmailSelectorImplMock(Map<String, EmailTemplate> templatesByDeveloperName, Map<String, OrgWideEmailAddress> orgWideEmailsByAddress) {
        this.templatesByDeveloperName = templatesByDeveloperName;
        this.orgWideEmailsByAddress = orgWideEmailsByAddress;
    }

    public EmailTemplate getTemplateByDeveloperName(String developerName) {
        return templatesByDeveloperName.get(developerName);
    }

    public OrgWideEmailAddress getOrgWideEmail(String orgWideEmailAddress) {
        return orgWideEmailsByAddress.get(orgWideEmailAddress);
    }
}