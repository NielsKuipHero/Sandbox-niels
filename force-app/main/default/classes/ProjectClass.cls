public class ProjectClass {
	 @AuraEnabled
    public string projectId {get;set;}
	 @AuraEnabled 
    public string description {get;set;}
     @AuraEnabled @InvocableVariable
    public string functionDescription;
	 @AuraEnabled @InvocableVariable
    public decimal SalesRate;
     @AuraEnabled @InvocableVariable
    public datetime dateBegin;
     @AuraEnabled @InvocableVariable 
    public datetime dateBusiness;
    @AuraEnabled 
    public datetime dateBusinessNew {get;set;}
    @AuraEnabled 
    public integer salesPhase;
    @AuraEnabled
    public  datetime dateEnd;
    
}