public class AzureManagementApiClass {
    public string Path {get;set;}
    public string Method {get; set;}
    public integer TimeoutInMs {get;set;}
    public string SubscriptionKey {get;set;}
    public string RequestBody {get;set;}
    
    public AzureManagementApiClass(){
        SubscriptionKey = '3284615bf8a449c0b703dd654c69286c';
        TimeoutInMs = 15000;
    }

}