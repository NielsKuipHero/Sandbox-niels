public with sharing class AgreementGenerationComponentController {
    public class TypePicklist {
        @AuraEnabled public String label;
        @AuraEnabled public String value;

        public TypePicklist(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    @AuraEnabled
    public static List<TypePicklist> getAgreementTypePicklistEntries() {
        List<TypePicklist> typePicklistEntries = new List<TypePicklist>();
        for (Schema.PicklistEntry entry : AgreementConstants.TYPE_PICKLIST_ENTRIES) {
            typePicklistEntries.add(new TypePicklist(entry.getLabel(), entry.getValue()));
        }
        return typePicklistEntries;
    }

    @AuraEnabled
    public static void generateAgreementsFromRequests(List<Object> rawRequests) {
        List<AgreementGenerationService.AgreementRequest> requests = new List<AgreementGenerationService.AgreementRequest>();
        for(Object rawRequest : rawRequests) {
            String jsonStr = JSON.serialize(rawRequest);
            AgreementGenerationService.AgreementRequest typed = (AgreementGenerationService.AgreementRequest)JSON.deserialize(jsonStr, AgreementGenerationService.AgreementRequest.class);
            requests.add(typed);
        }
        
        PlacementServiceManager.getInstance().getAgreementGenerationService().generateAgreements(requests);
    }

    @AuraEnabled
    public static void generateExtensionsFromRequests(List<Object> rawRequests) {
        List<AgreementGenerationService.RenewalRequest> requests = new List<AgreementGenerationService.RenewalRequest>();
        for(Object rawRequest : rawRequests) {
            String jsonStr = JSON.serialize(rawRequest);
            AgreementGenerationService.RenewalRequest typed = (AgreementGenerationService.RenewalRequest)JSON.deserialize(jsonStr, AgreementGenerationService.RenewalRequest.class);
            requests.add(typed);
        }

        PlacementServiceManager.getInstance().getAgreementGenerationService().generateExtensions(requests);
    }
    

    @AuraEnabled(cacheable=true)
    public static List<Agreement__c> getExistingAgreements(Id placementId) {
        if (String.isBlank(placementId)) {
            return null;
        }

        return SelectorManager.getInstance().getAgreementSelector().getActiveAgreementsByPlacementId(placementId);
    }
}