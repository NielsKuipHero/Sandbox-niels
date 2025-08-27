public with sharing class LWCUtils {
    // Cache for tab descriptions to avoid repeated Schema.DescribeTabs() calls
    private static List<Schema.DescribeTabSetResult> tabSetDescCache;
    
    @AuraEnabled
    public static String getIconName(String sobjectApiName) {
        if (String.isBlank(sobjectApiName)) {
            throw new AuraHandledException('SObject API Name cannot be blank');
        }
        
        String iconName;
        List<Schema.DescribeTabResult> tabDesc = new List<Schema.DescribeTabResult>();
        List<Schema.DescribeIconResult> iconDesc = new List<Schema.DescribeIconResult>();

        // Use cached tab descriptions or fetch if not cached
        if (tabSetDescCache == null) {
            tabSetDescCache = Schema.DescribeTabs();
        }

        for(Schema.DescribeTabSetResult tsr : tabSetDescCache) { 
            tabDesc.addAll(tsr.getTabs()); 
        }

        for(Schema.DescribeTabResult tr : tabDesc) {
            if( sobjectApiName == tr.getSobjectName() ) {
                if( tr.isCustom() ) {
                    iconDesc.addAll(tr.getIcons());
                } else {
                    return 'standard:' + sobjectApiName.toLowerCase();
                }
            }
        }

        for (Schema.DescribeIconResult ir : iconDesc) {
            if (ir.getContentType() == 'image/svg+xml') {
                return 'custom:' + ir.getUrl().substringBetween('custom/','.svg').substringBefore('_');
            }
        }
        
        throw new AuraHandledException('Icon not found for ' + sobjectApiName);
    }
}