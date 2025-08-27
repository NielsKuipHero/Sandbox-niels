public with sharing class DossierItemMethods {
    public static final Map<String, Integer> STANDARD_STATUS_ORDER = getStandardStatusOrder();
    
     /* Get only most recent non-cancelled items 
    Assumes dossierItems is ordered by version (DESC) */
    public static List<Dossier_item__c> filterMostRecentNonCancelledDossierItems(List<Dossier_item__c> dossierItems) {
        Set<Id> visitedDossierItemDefinitionIds = new Set<Id>();
        List<Dossier_item__c> updatedDossierItems = new List<Dossier_item__c>();

        for (Dossier_item__c dossierItem: dossierItems) {
            if (dossierItem.Status__c != 'Cancelled' &&
                !visitedDossierItemDefinitionIds.contains(dossierItem.Dossier_item_definition__c)) {
                updatedDossierItems.add(dossierItem);
                visitedDossierItemDefinitionIds.add(dossierItem.Dossier_item_definition__c);
            }
        }

        return updatedDossierItems;
    }

    public static List<Dossier_item__c> filterMostRecentDossierItems(List<Dossier_item__c> dossierItems) {
        List<Dossier_item__c> filteredDossierItems = new List<Dossier_item__c>();

        for (Dossier_item__c dossierItem: dossierItems) {
            if (dossierItem.Most_recent__c == true) {
                filteredDossierItems.add(dossierItem);
            }
        }

        return filteredDossierItems;
    }

    public static List<Dossier_item__c> filterMostRecentSubmittedOnly(List<Dossier_item__c> dossierItems) {
        List<Dossier_item__c> filteredDossierItems = new List<Dossier_item__c>();

        for (Dossier_item__c dossierItem: dossierItems) {
            if (dossierItem.Status__c == 'Submitted' && dossierItem.Most_recent__c == true) {
                filteredDossierItems.add(dossierItem);
            }
        }

        return filteredDossierItems;
    }

    public static Map<String, Integer> getStandardStatusOrder() {
        Map<String, Integer> statusOrder = new Map<String, Integer>();

        List<Schema.PicklistEntry> statusEntries = SchemaUtils.getPicklistEntries(Dossier_item__c.Status__c);
        for (Integer i = 0; i < statusEntries.size(); i++) {
            statusOrder.put(statusEntries[i].getValue(), i + 1);
        }

        return statusOrder;
    }
}