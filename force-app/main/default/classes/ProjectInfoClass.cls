public class ProjectInfoClass {
    @AuraEnabled @InvocableVariable
    public string customerId;
    @AuraEnabled @InvocableVariable
    public string customerName;
    @AuraEnabled @InvocableVariable
    public List<ProjectClass> projects;
}