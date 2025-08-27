public without sharing class BusinessCentralService
{
	public Map<String, Business_Central_Value__mdt> bcValues;
	public AuthProvider authProvider;
	public String bearerToken;

	public BusinessCentralService(){
		bcValues = getBCValues();
		// authProvider = getAuthProviderValues();
		// bearerToken = getBearerToken();
	}

	public HttpResponse makeBusinessCentralCallout(String calloutType, String requestBody, String systemId){
		if(!checkBCConnectorEnabled() && !Test.isRunningTest()){
			throw new BusinessCentralErrorException('Business Central Connector is disabled, check the "Apex Switch" Custom Metadata Type');
		}

		Business_Central_Value__mdt bcValue = bcValues.get(calloutType);

		Http http = new Http();
		HttpRequest request = new HttpRequest(); 
		request.setTimeout(120000); 
		request.setHeader('Content-Type', 'application/json');
		request.setHeader('Accept', '*/*');
		request.setBody(requestBody);

		if(systemId != null){
			request.setEndpoint('callout:Business_Central' + bcValue.URL__c + '(' + systemId + ')');
			request.setHeader('If-Match', '*');
			request.setMethod('PATCH');
		}else{
			request.setEndpoint('callout:Business_Central' + bcValue.URL__c);
			request.setMethod('POST');
		}

		System.debug('REQUEST: ' + request);

		HttpResponse response = new HttpResponse();

		try {
			response = http.send(request);
			response.setBody(response.getBody().remove('@'));
			System.debug('RESPONSE: body ' + response.getBody());
		} catch (Exception e) {
			System.debug('An error occurred: ' + e.getMessage());
			
			// Check if this is a named credential access issue
			if (e.getMessage().contains('Named credential') || e.getMessage().contains('endpoint') || e.getMessage().contains('permission')) {
				throw new BusinessCentralErrorException('Unable to access Business Central. Please ensure you have the required permissions for the named credential "Business_Central". Error: ' + e.getMessage());
			}
			
			// For other callout errors, throw a generic callout exception
			throw new BusinessCentralErrorException('HTTP callout failed: ' + e.getMessage());
		}

		// Additional check for response status code 0 (which indicates a failed callout)
		if (response.getStatusCode() == 0) {
			throw new BusinessCentralErrorException('HTTP callout failed - no response received. This may indicate a named credential access issue or network connectivity problem.');
		}

		System.debug('RESPONSE: ' + response);

		return response;
	}

	public Map<String, Business_Central_Value__mdt> getBCValues(){
		Map<String, Business_Central_Value__mdt> bcValues = new Map<String, Business_Central_Value__mdt>();

		for(Business_Central_Value__mdt pv : [SELECT DeveloperName, Value__c, URL__c, Method__c FROM Business_Central_Value__mdt]){
			bcValues.put(pv.DeveloperName, pv);
		}

		return bcValues;
	}

	private Boolean checkBCConnectorEnabled(){
		List<Apex_Switch__mdt> BCConnectorSwitch = [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'BusinessCentral'];
		return BCConnectorSwitch[0].Enabled__c;
	}

	public class BCResponse{
		public String odataContext;
		public String odataEtag;
		public String Id;
		public String systemId;
		public String No;
		public String number_x;
	}

	public class BusinessCentralErrorResponse{
		public BusinessCentralError error;
	}

	public class BusinessCentralError{
		public String code;
		public String message;
	}

	public class BusinessCentralErrorMessage{
		public BusinessCentralErrorMessageError Error;
	}

	public class BusinessCentralErrorMessageError{
		public String Message;
		public String No;
		public String Id;
		public String Value;
	}

	public class BusinessCentralErrorException extends Exception {}

}