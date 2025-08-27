public with sharing class DossierItemFullfillmentService {
    private DossierItemSelector dossierItemSelector;

    public DossierItemFullfillmentService(DossierItemSelector dossierItemSelector) {
        this.dossierItemSelector = dossierItemSelector;
    }

    @TestVisible
    private DossierItemFullfillmentService() {}

    public void cancelOpenDossierItemsThatFulfillSameRequirementsOnCompletion(List<Dossier_item__c> completedItems) {
        if (!(completedItems == null || completedItems.isEmpty())) {
            List<Dossier_item__c> completedItemsThatFulfillRequirements = getCompletedItemsThatFulfillRequirements(completedItems);
            List<Dossier_item__c> redundantItems = getRedundantItems(completedItemsThatFulfillRequirements);
            List<Dossier_item__c> itemsToUpdate = new List<Dossier_item__c>();
            for (Dossier_item__c redundantItem : redundantItems) {
                Dossier_item__c itemToUpdate = DossierItemDomain.cancelItem(new Dossier_item__c(Id = redundantItem.Id));
                itemsToUpdate.add(itemToUpdate);
            }
            this.dossierItemSelector.updateDossierItems(itemsToUpdate);
        }
    }

    @TestVisible
        private List<Dossier_item__c> getCompletedItemsThatFulfillRequirements(List<Dossier_item__c> completedItems) {
        Set<Id> dossierItemIds = DeveloperUtils.getIdFieldSet(completedItems, 'Id');
        return this.dossierItemSelector.filterByFulfillsRequirements(dossierItemIds);
    }

    @TestVisible
    private List<Dossier_item__c> getRedundantItems(List<Dossier_item__c> completedItems) {
        Map<Id, Set<String>> coveredRequirementsByDossierId = getCoveredRequirementsByDossierId(completedItems);
        List<Dossier_item__c> redundantItems = this.dossierItemSelector.getOpenDossierItemsThatFulfillSameRequirements(coveredRequirementsByDossierId);

        return redundantItems;
    }

    @TestVisible
    private Map<Id, Set<String>> getCoveredRequirementsByDossierId(List<Dossier_item__c> completedItems) {
        Map<Id, Set<String>> coveredRequirementsByDossierId = new Map<Id, Set<String>>();

        for (Dossier_item__c completedItem : completedItems) {
            Set<String> coveredRequirements = DossierDomain.getFullfillsRequirementsAsSet(
                completedItem.Dossier_item_definition__r.Fulfills_requirements__c
            );

            coveredRequirementsByDossierId.put(completedItem.Dossier__c, coveredRequirements);
        }

        return coveredRequirementsByDossierId;
    }

    public static Boolean requirementsAreCoveredByOtherItems(Dossier_item__c dossierItem, Map<Id, Set<String>> coveredRequirementsByDossierId) {
        if (coveredRequirementsByDossierId == null || coveredRequirementsByDossierId.isEmpty() ||
            dossierItem.Dossier_item_definition__r.Fulfills_requirements__c == null) {
            return false;
        }

        Set<String> requirementsCoveredByItem = DossierDomain.getFullfillsRequirementsAsSet(
            dossierItem.Dossier_item_definition__r.Fulfills_requirements__c
        );
        
        // If the item has no requirements, return false
        if (requirementsCoveredByItem == null || requirementsCoveredByItem.isEmpty()) {
            return false;
        }
                
        Set<String> requirementsCoveredByOtherItems = coveredRequirementsByDossierId.get(dossierItem.Dossier__c);
        if (requirementsCoveredByOtherItems == null) {
            return false;
        }

        return requirementsCoveredByOtherItems.containsAll(requirementsCoveredByItem);
    }
}