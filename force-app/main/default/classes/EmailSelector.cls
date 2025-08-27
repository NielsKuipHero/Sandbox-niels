public interface EmailSelector {
    EmailTemplate getTemplateByDeveloperName(String developerName);
    OrgWideEmailAddress getOrgWideEmail(String orgWideEmailAddress);
}