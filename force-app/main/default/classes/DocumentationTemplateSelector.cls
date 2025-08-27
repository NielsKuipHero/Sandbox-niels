public interface DocumentationTemplateSelector {
    Map<Id, List<Documentation_Template__c>> getCustomerDocumentationTemplatesByCustomerId(Set<Id> customerIds);
    Map<Id, List<Documentation_Template__c>> getAdministrationDocumentationTemplatesByAdministrationId(Set<Id> customerIds);
    Map<String, List<Documentation_Template__c>> getTimeregistrationDocumentationTemplatesByTimeRegistrationTypes(Set<String> timeRegistrationTypes);
}