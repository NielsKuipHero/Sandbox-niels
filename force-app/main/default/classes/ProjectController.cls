public class ProjectController {
    //Declores function for using it in Aura.
   @AuraEnabled
    public static List<ProjectClass> GetList(List<string> emailaddresses){
        return ApexCalloutPrivate(emailaddresses);
    }
    
    //Declared functon for using it in Flows.
    @InvocableMethod
    public static List<ProjectClass> GetListInvoke(List<string> emailaddresses){
        return ApexCalloutPrivate(emailaddresses);
    }
    //Set new business date to Activate prolongation in Salesforce
    @AuraEnabled
    public static List<ProjectResponseClass> SetBusinessDate(List<ProjectClass> projects){
        List<ProjectResponseClass> retvalue =  SetBusinessDatePrivate(projects);
        System.debug(retvalue);
        return retvalue;
    }

    @AuraEnabled
    public static List<ProjectResponseClass> SetEndDate(List<ProjectClass> projects){
        List<ProjectResponseClass> retvalue =  SetEndDatePrivate(projects);
        System.debug(retvalue);
        return retvalue;
    }
    //Internal method for callout
   private static List<ProjectClass> ApexCalloutPrivate(list<string> emailaddresses) {
       
       for(string email : emailaddresses){          
 			
           //Declare variables for http request to the management api
            AzureManagementApiClass amac = new AzureManagementApiClass();
            amac.Path = '/Hero/Data/Profit-Salesforce/V2/connectors/Project.Portal?filterfieldids=HiringManagerEmailAddress,IsFinished&operatortypes=1,1&filtervalues=' + email +',false';
           	//amac.Path = '/Hero/Process/Dashboarding/Customer/V1/Process/Dashboarding/Customer/ProjectInfo?hiringManagerEmail=' + email;
           	amac.Method = 'GET';
        	HttpResponse response = AzureManagementApiController.Callout(amac);  
        	
           // If the request is successful, parse the JSON response.
        	if (response.getStatusCode() == 200) {
            	// Deserializes the JSON string into collections of primitive data types.
                List<ProjectClass> pclist = (List<ProjectClass>) JSON.deserialize(response.getBody(), List<ProjectClass>.class);
                //ProjectInfoClass pic = (ProjectInfoClass) JSON.deserialize(response.getBody(), ProjectInfoClass.class);
            	//Todo: merge lists in plaats van overschrijven
            	return pclist;
        	}
       	}
       	return null;
   }  

    private static List<ProjectResponseClass> SetBusinessDatePrivate(list<ProjectClass> Projects) {
    List<ProjectResponseClass> returnlist = new List<ProjectResponseClass>();

    for(ProjectClass project : Projects){      
        //Get curentuser    
        String email = '';
        String userName = UserInfo.getUserName();
        User activeUser = [Select Email From User where Username = : userName limit 1];
        String userEmail = activeUser.Email;
      //  if(activeUser.Email == 'vincent.boots@hero.eu') {
     //       email = 'martien@heromail.eu';
       // } else {
            email = activeUser.Email;
       // }
        //Declare variables for http request to the management api
         AzureManagementApiClass amac = new AzureManagementApiClass();
         amac.path = '/Hero/Process/Prolongation/Portal/V1/Process/Prolongation/Portal/SetBusinessDateProject';
         amac.Method = 'PUT';
         amac.RequestBody = '{ "ProjectId": "' + project.projectId + '" , "HiringManagerEmailAddress": "' + email + '",  "BusinessDate": "' +  project.dateBusinessNew.format('yyyy-MM-dd') + '" }';
         System.debug(amac.RequestBody);
         HttpResponse response = AzureManagementApiController.Callout(amac);  
         
         ProjectResponseClass prc = new ProjectResponseClass();
        // If the request is successful, parse the JSON response.
         if (response.getStatusCode() == 200) {
            // System.Debug(project);
             prc.statusCode = response.getStatusCode();
             prc.response = 'Project '+ project.description +' wordt bijgewerkt. Nieuwe BusinessDatum ' + project.dateBusinessNew.format('dd-MM-yyyy') +' is doorgegeven.';
         }
         else {
            prc.statusCode = response.getStatusCode();
            prc.response = 'Project '+ project.description +' kan niet worden bijgewerkt.';
        }
        returnlist.add(prc);
        }
        System.Debug(returnlist);
        return returnlist;
} 
    private static List<ProjectResponseClass> SetEndDatePrivate(list<ProjectClass> Projects) {
    List<ProjectResponseClass> returnlist = new List<ProjectResponseClass>();

    for(ProjectClass project : Projects){      
        //Get curentuser    
        String email = '';
        String userName = UserInfo.getUserName();
        User activeUser = [Select Email From User where Username = : userName limit 1];
        String userEmail = activeUser.Email;
       // if(activeUser.Email == 'vincent.boots@hero.eu') {
       //     email = 'martien@heromail.eu';
      //  } else {
            email = activeUser.Email;
       // }
        //Declare variables for http request to the management api
         AzureManagementApiClass amac = new AzureManagementApiClass();
         amac.path = '/Hero/Process/Prolongation/Portal/V1/Process/Prolongation/Portal/SetEndDateProject';
         amac.Method = 'PUT';
         amac.RequestBody = '{ "ProjectId": "' + project.projectId + '" , "HiringManagerEmailAddress": "' + email + '",  "EndsOnDate": "' +  project.dateBusinessNew.format('yyyy-MM-dd') + '" }';
         System.debug(amac.RequestBody);
         HttpResponse response = AzureManagementApiController.Callout(amac);  
         
         ProjectResponseClass prc = new ProjectResponseClass();
        // If the request is successful, parse the JSON response.
         if (response.getStatusCode() == 200) {
            // System.Debug(project);
             prc.statusCode = response.getStatusCode();
             prc.response = 'Project '+ project.description +' wordt bijgewerkt. Einddatum ' + project.dateBusinessNew.format('dd-MM-yyyy') +' is doorgegeven.';
         }
         else {
            prc.statusCode = response.getStatusCode();
            prc.response = 'Project '+ project.description +' kan niet worden bijgewerkt.';
        }
        returnlist.add(prc);
        }
        return returnlist;
}  

}