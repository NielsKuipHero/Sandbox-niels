public  class ProjectResponseClass {
    @AuraEnabled
    public Integer statusCode {get;set;}
    @AuraEnabled
    public String response {get;set;}
}