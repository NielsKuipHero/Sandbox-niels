public class ProjectInfoController {
    //Declores function for using it in Aura.
   @AuraEnabled
    public static List<ProjectClass> ApexCallout(List<string> emailaddresses){
        return ApexCalloutPrivate(emailaddresses);
    }
    
    //Declared functon for using it in Flows.
    @InvocableMethod
    public static List<ProjectClass> ApexCalloutInvoke(List<string> emailaddresses){
        return ApexCalloutPrivate(emailaddresses);
    }
   private static List<ProjectClass> ApexCalloutPrivate(list<string> emailaddresses) {
       
       for(string email : emailaddresses){          
 			
           //Declare variables for http request to the management api
			AzureManagementApiClass amac = new AzureManagementApiClass();
           	amac.Path = '/Hero/Process/Dashboarding/Customer/V1/Process/Dashboarding/Customer/ProjectInfo?hiringManagerEmail=' + email;
           	amac.Method = 'GET';
        	HttpResponse response = AzureManagementApiController.Callout(amac);  
        	
           // If the request is successful, parse the JSON response.
        	if (response.getStatusCode() == 200) {
            	// Deserializes the JSON string into collections of primitive data types.
            	ProjectInfoClass pic = (ProjectInfoClass) JSON.deserialize(response.getBody(), ProjectInfoClass.class);
            	//Todo: merge lists in plaats van overschrijven
            	return pic.projects;
        	}
       	}
       	return null;
   }  
}