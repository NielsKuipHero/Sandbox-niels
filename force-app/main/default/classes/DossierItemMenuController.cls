public virtual with sharing class DossierItemMenuController {
    // If isOverview is true, we use the status order for the overview page
    // If isOverview is false, we use the status order for the review page
    private static Map<Boolean, Map<String, Integer>> statusOrderMap = new Map<Boolean, Map<String, Integer>>{
        true => DossierConstants.STATUS_ORDER_OVERVIEW,
        false => DossierConstants.STATUS_ORDER_REVIEW
    };

    public class DossierItemCategory {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String contractingPhase;
        @AuraEnabled
        public List<Dossier_item__c> dossierItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<DossierItemCategory> getDossierItems(Id recordId, Boolean isOverview) {
        if (String.isBlank(recordId)) {
            return null;
        }

        Boolean isReview = !isOverview;

        DossierItemUiCollectionService dossierItemUiCollectionService = DossierItemServiceManager.getInstance().getDossierItemUiCollectionService();
		List<Dossier_item__c> dossierItems = dossierItemUiCollectionService.getMostRecentDossierItems(recordId);

        if (isReview) {
            dossierItems = filterDossierItemsForReview(dossierItems);
        }
        
        dossierItems.sort(new DossierItemStatusComparator(statusOrderMap.get(isOverview)));
        Map<String, List<Dossier_item__c>> dossierItemsByCategory = groupDossierItemsByCategory(dossierItems);
        return getCategoriesWithDossierItems(dossierItemsByCategory);
    }

    @TestVisible
    private static List<Dossier_item__c> filterDossierItemsForReview(List<Dossier_item__c> dossierItems) {
        List<Dossier_item__c> filteredDossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem: dossierItems) {
            if (dossierItem.Status__c == DossierConstants.SUBMITTED_STATUS) {
                filteredDossierItems.add(dossierItem);
            }
        }
        return filteredDossierItems;
    }

    @TestVisible
    private static Map<String, List<Dossier_item__c>> groupDossierItemsByCategory(List<Dossier_item__c> dossierItems) {
        Map<String, List<Dossier_item__c>> dossierItemsByCategory = new Map<String, List<Dossier_item__c>>();
        
        for (Dossier_item__c dossierItem: dossierItems) {
            String category = dossierItem.Dossier_item_definition__r.Prerequisite_for__c;
            if (!dossierItemsByCategory.containsKey(category)) {
                dossierItemsByCategory.put(category, new List<Dossier_item__c>());
            }
            dossierItemsByCategory.get(category).add(dossierItem);
        }

        return dossierItemsByCategory;
    }

    @TestVisible
    private static List<DossierItemCategory> getCategoriesWithDossierItems(Map<String, List<Dossier_item__c>> dossierItemsByCategory) {
        List<DossierItemCategory> categories = new List<DossierItemCategory>();
        for (Schema.PicklistEntry stage: DossierConstants.PHASE_PICKLIST_ENTRIES) {
            DossierItemCategory category = new DossierItemCategory();
            category.label = stage.getLabel();
            category.contractingPhase = stage.getValue();
            category.dossierItems = dossierItemsByCategory.get(stage.getValue()) ?? new List<Dossier_item__c>();
            categories.add(category);
        }

        return categories;
    }
}