public class AzureManagementApiController {
    public static HttpResponse Callout(AzureManagementApiClass amac){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        request.setHeader('Ocp-Apim-Subscription-Key', amac.SubscriptionKey); 
        request.setEndpoint('https://hero.azure-api.net' + amac.Path);
        request.setMethod(amac.Method);
        request.setTimeout(amac.TimeoutInMs);
        if(amac.Method != 'GET') {
            request.setBody(amac.RequestBody);
        }

        HttpResponse response = http.send(request);
        return response;    
    }
}