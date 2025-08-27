public class FlowVariableReplacer {
	@InvocableMethod(label='Replace template variables' description='Replaces {{{variable}}} in email template with actual value')
	public static List<String> replaceTemplateVariables(List<ReplaceRequest> requests) {
		List<String> results = new List<String>();
		
		for(ReplaceRequest req : requests) {
			String modifiedBody = req.templateBody;
			Map<String,String> replacementsMap = req.getReplacements();
			
			// Replace each variable in the map
			for(String key : replacementsMap.keySet()) {
				String placeholder = '{{{' + key + '}}}';
				modifiedBody = modifiedBody.replace(placeholder, replacementsMap.get(key));
			}
			
			results.add(modifiedBody);
		}
		
		return results;
	}
	
	public class ReplaceRequest {
		@InvocableVariable(required=true)
		public String templateBody;
		
		@InvocableVariable(required=true)
		public String replacementsString;  // Format: "key1=value1;key2=value2"
		
		// Helper method to parse the replacements string into a map
		private Map<String,String> getReplacements() {
			Map<String,String> replacementsMap = new Map<String,String>();
			
			if (String.isNotBlank(replacementsString)) {
				for(String pair : replacementsString.split(';')) {
					List<String> keyValue = pair.split('=');

					if (keyValue.size() == 2) {
						replacementsMap.put(keyValue[0], keyValue[1]);
					}
				}
			}

			return replacementsMap;
		}
	}
}