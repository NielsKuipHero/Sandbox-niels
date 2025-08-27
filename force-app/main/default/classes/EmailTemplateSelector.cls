public interface EmailTemplateSelector {
    EmailTemplate getByDeveloperName(String developerName);
}