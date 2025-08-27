public class DocumentationGenerationService {
	
    public class DocumentationRequest{
        public Id placementId;
        public Id customerId;
        public Id administrationId;

        public DocumentationRequest(){
        }

        public DocumentationRequest(Id placementId, Id customerId, Id administrationId){
            this.placementId = placementId;
            this.customerId = customerId;
            this.administrationId = administrationId;
        }
    }

    public class DocumentationGenerationException extends Exception {}


    private PlacementSelector placementSelector;
    private DocumentationTemplateSelector documentationTemplateSelector;
    private DocumentationSelector documentationSelector;

    public DocumentationGenerationService(PlacementSelector placementSelector, DocumentationTemplateSelector documentationTemplateSelector, DocumentationSelector documentationSelector){
        this.placementSelector = placementSelector;
        this.documentationTemplateSelector = documentationTemplateSelector;
        this.documentationSelector = documentationSelector;
    }

    public void generateDocumentation(List<DocumentationRequest> requests){
        if (!(requests == null || requests.isEmpty())) {
            List<Documentation__c> allDocumentationsToCreate = createNewDocumentations(requests);

            if (!allDocumentationsToCreate.isEmpty()) {
                this.documentationSelector.insertDocumentations(allDocumentationsToCreate);
            }
        }
    }

    public void deleteDocumentation(Set<Id> placementIds) {
        if (!(placementIds == null || placementIds.isEmpty())) {
            System.debug('placementIds: ' + placementIds);
            List<Documentation__c> documentationsToDelete = this.documentationSelector.getDocumentationsForPlacements(placementIds);
            System.debug('documentationsToDelete: ' + documentationsToDelete);
            this.documentationSelector.deleteDocumentations(documentationsToDelete);
        }
    }

    private List<Documentation__c> createNewDocumentations(List<DocumentationRequest> requests) {
        Set<Id> placementIds = new Set<Id>();
        Set<Id> customerIds = new Set<Id>();
        Set<Id> administrationIds = new Set<Id>();

        for (DocumentationRequest request : requests) {
            if (!String.isBlank(request.placementId)) {
                placementIds.add(request.placementId);
            }
            if (!String.isBlank(request.customerId)) {
                customerIds.add(request.customerId);
            }
            if (!String.isBlank(request.administrationId)) {
                administrationIds.add(request.administrationId);
            }
        }

        Map<Id, Placement__c> placements = this.placementSelector.getPlacementsForDocumentationGeneration(placementIds);
        Map<Id, List<Documentation_Template__c>> customerTemplates = this.documentationTemplateSelector.getCustomerDocumentationTemplatesByCustomerId(customerIds);
        Map<Id, List<Documentation_Template__c>> administrationTemplates = this.documentationTemplateSelector.getAdministrationDocumentationTemplatesByAdministrationId(administrationIds);
        Map<Id, List<Documentation_Template__c>> timeRegistrationTemplates = getTimeRegistrationTemplates(placements);

        List<Documentation__c> allDocumentationsToCreate = new List<Documentation__c>();

        for (DocumentationRequest request : requests) {
            Placement__c placement = placements.get(request.placementId);

            if(request.customerId != null){
                List<Documentation__c> documentationsFromCustomerTemplates = createNewDocumentationsFromTemplates(placement, customerTemplates.get(request.customerId));

                if (documentationsFromCustomerTemplates.size() > 0) {
                    allDocumentationsToCreate.addAll(documentationsFromCustomerTemplates);
                }
            }

            if(request.administrationId != null){
                List<Documentation__c> documentationsFromAdministrationTemplates = createNewDocumentationsFromTemplates(placement, administrationTemplates.get(request.administrationId));

                if (documentationsFromAdministrationTemplates.size() > 0) {
                    allDocumentationsToCreate.addAll(documentationsFromAdministrationTemplates);
                }
            }

            if (timeRegistrationTemplates.containsKey(request.placementId)) {
                List<Documentation__c> documentationsFromPlacementTemplates = createNewDocumentationsFromTemplates(placement, timeRegistrationTemplates.get(request.placementId));

                if (documentationsFromPlacementTemplates.size() > 0) {
                    allDocumentationsToCreate.addAll(documentationsFromPlacementTemplates);
                }
            }
        }

        return allDocumentationsToCreate;
    }

    private Map<Id, List<Documentation_Template__c>> getTimeRegistrationTemplates(Map<Id, Placement__c> placements) {
        Set<String> timeRegistrationTypes = DeveloperUtils.getStringFieldSet(placements.values(), 'Time_registration_via__c');
        timeRegistrationTypes.remove(null);
        Map<String, List<Documentation_Template__c>> timeRegistrationTemplates = this.documentationTemplateSelector.getTimeregistrationDocumentationTemplatesByTimeRegistrationTypes(timeRegistrationTypes);
        Map<Id, List<Documentation_Template__c>> placementTemplates = new Map<Id, List<Documentation_Template__c>>();

        for(Id placementId : placements.keySet()){
            Placement__c placement = placements.get(placementId);
            List<Documentation_template__c> templates = timeRegistrationTemplates.get(placement.Time_registration_via__c);

            if (templates != null) {
                if (!placementTemplates.containsKey(placementId)){
                    placementTemplates.put(placementId, new List<Documentation_Template__c>());
                }
                placementTemplates.get(placementId).addAll(templates);
            }
        }

        return placementTemplates;
    }

    private List<Documentation__c> createNewDocumentationsFromTemplates(Placement__c placement, List<Documentation_Template__c> templates) {
        List<Documentation__c> documentations = new List<Documentation__c>();
        
        if (templates == null || templates.isEmpty()) {
            return documentations;
        }

        for (Documentation_Template__c template : templates) {
            documentations.add(new TemplateDocumentationGenerator(template, placement.Id).generate());
        }
        
        return documentations;
    }
}