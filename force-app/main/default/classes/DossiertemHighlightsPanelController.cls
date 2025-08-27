public with sharing class DossiertemHighlightsPanelController {
    class PlacementHighlightsInfo {
        @AuraEnabled public String placementName;
        @AuraEnabled public String professionalName;
        @AuraEnabled public String customerName;
        @AuraEnabled public String brokerName;
        @AuraEnabled public String vendorName;
        @AuraEnabled public Date startDate;
        @AuraEnabled public Date expectedEndDate;

        public PlacementHighlightsInfo(Placement__c placement) {
            this.placementName = placement?.Name;
            this.professionalName = placement?.Professional__r?.Name;
            this.customerName = placement?.Customer__r?.Name;
            this.brokerName = placement?.Broker__r?.Name;
            this.vendorName = placement?.Vendor__r?.Name;
            this.startDate = placement?.Start_date__c;
            this.expectedEndDate = placement?.Expected_end_date__c;
        }
    }
    
    @AuraEnabled(cacheable = true)
	public static PlacementHighlightsInfo getPlacement(Id recordId) {
        Placement__c placement = SelectorManager.getInstance().getPlacementSelector().getPlacementById(recordId);
        return new PlacementHighlightsInfo(placement);
	}
}