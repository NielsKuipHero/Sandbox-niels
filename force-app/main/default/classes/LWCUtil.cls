global with sharing class LWCUtil {
	@AuraEnabled
	public static String getIconName(String sobjectApiName) {
		String iconName;
		List<Schema.DescribeTabSetResult> tabSetDesc = Schema.DescribeTabs();

		List<Schema.DescribeTabResult> tabDesc = new List<Schema.DescribeTabResult>();
		for(Schema.DescribeTabSetResult tsr : tabSetDesc) { 
			tabDesc.addAll(tsr.getTabs());
		}

		List<Schema.DescribeIconResult> iconDesc = new List<Schema.DescribeIconResult>();
		for(Schema.DescribeTabResult tr : tabDesc) {
			if( sobjectApiName == tr.getSobjectName() ) {
				// System.debug('we got a match');

				if( tr.isCustom() ) {
					iconDesc.addAll(tr.getIcons());
				} else {
					iconName = 'standard:' + sobjectApiName.toLowerCase();
				}
			}
		}

		for (Schema.DescribeIconResult ir : iconDesc) {
			if (ir.getContentType() == 'image/svg+xml') {
				iconName = 'custom:' + ir.getUrl().substringBetween('custom/','.svg').substringBefore('_');
				break;
			}
		}
		
		return iconName;
	}

	// @AuraEnabled
	// public static String getIconName(String sobjectApiName) {
	// 	String iconName;
	// 	Boolean isCustomTab = false;

	// 	// Query the TabDefinition object to find the tab related to the given SObject
	// 	List<TabDefinition> tabDefinitions = [
	// 		SELECT Id, Name, SobjectName, Custom
	// 		FROM TabDefinition
	// 		WHERE SobjectName = :sobjectApiName
	// 	];

	// 	// If a matching tab definition is found
	// 	if (!tabDefinitions.isEmpty()) {
	// 		TabDefinition tabDef = tabDefinitions[0];

	// 		// Check if the tab is custom or standard
	// 		isCustomTab = tabDef.Custom;

	// 		if (isCustomTab) {
	// 			// For custom tabs, we can use a generic custom icon placeholder
	// 			iconName = 'custom:custom1'; // Fallback to a generic custom icon
	// 		} else {
	// 			// For standard tabs, construct the icon name
	// 			iconName = 'standard:' + sobjectApiName.toLowerCase();
	// 		}
	// 	} else {
	// 		// Fallback if the SObject tab is not found
	// 		iconName = 'standard:default';
	// 	}

	// 	return iconName;
	// }
}