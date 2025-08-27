public with sharing class DossierItemVersionService {
    private DossierItemSelector dossierItemSelector;

    public DossierItemVersionService(DossierItemSelector dossierItemSelector) {
        this.dossierItemSelector = dossierItemSelector;
    }

    @TestVisible
    private DossierItemVersionService() {}

    public void setVersionInfoOnInsert(List<Dossier_item__c> dossierItems) {
        if (!(dossierItems == null || dossierItems.isEmpty())) {
            this.validateUniqueIds(dossierItems);
            this.setVersionAndMostRecentFields(dossierItems);
        }
    }

    private void validateUniqueIds(List<Dossier_item__c> dossierItems) {
        // Check for duplicates within the input list itself
        Map<String, Integer> uniqueIdCounts = new Map<String, Integer>();
        
        for (Dossier_item__c item : dossierItems) {
            if (item.Unique_id__c != null) {
                Integer count = uniqueIdCounts.get(item.Unique_id__c);
                uniqueIdCounts.put(item.Unique_id__c, count == null ? 1 : count + 1);
            }
        }
        
        // Add error to any items that have duplicates in the same transaction
        for (Dossier_item__c item : dossierItems) {
            if (item.Unique_id__c != null && uniqueIdCounts.get(item.Unique_id__c) > 1) {
                item.addError('Multiple dossier items with the same Unique ID cannot be created in a single operation.');
            }
        }
    }

    private void setVersionAndMostRecentFields(List<Dossier_item__c> dossierItems) {
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems, 'Unique_id__c');
        Map<String, Decimal> maxVersionByUniqueId = this.dossierItemSelector.getMaxVersionByUniqueId(uniqueIds);

        for (Dossier_item__c dossierItem : dossierItems) {
            dossierItem.Version__c = (maxVersionByUniqueId.containsKey(dossierItem.Unique_id__c)
            ? maxVersionByUniqueId.get(dossierItem.Unique_id__c) + 1
            : 1);

            dossierItem.Most_recent__c = true;
            if (dossierItem.Status__c != 'Cancelled') {
                dossierItem.Most_recent_non_cancelled__c = true;
            }
            else {
                dossierItem.Most_recent_non_cancelled__c = false;
            }
        }
    }

    public void updateVersionInfoOlderVersionsOnInsert(Map<Id, Dossier_item__c> dossierItems) {
        if (!(dossierItems == null || dossierItems.isEmpty())) {
            List<Dossier_item__c> itemsToUpdate = this.getDossierOlderVersionsToUpdateOnInsert(dossierItems);

            if (!itemsToUpdate.isEmpty()) {
                this.dossierItemSelector.updateDossierItems(itemsToUpdate);
            }
        }
    }

    @TestVisible
    private List<Dossier_item__c> getDossierOlderVersionsToUpdateOnInsert(Map<Id, Dossier_item__c> dossierItems) {
        Set<Id> newItemIds = dossierItems.keySet();
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems.values(), 'Unique_id__c');
        Map<String, Boolean> uniqueIdToCancelledStatus = this.getUniqueIdToCancelledStatus(dossierItems.values());
        Map<String, List<Dossier_item__c>> allOldVersionsByUniqueId = this.dossierItemSelector.getAllOldVersionsByUniqueId(uniqueIds, newItemIds);

        List<Dossier_item__c> itemsToUpdate = new List<Dossier_item__c>();

        for (String uniqueId : uniqueIds) {
            Boolean newItemIsCancelled = uniqueIdToCancelledStatus.get(uniqueId);
            List<Dossier_item__c> oldVersions = allOldVersionsByUniqueId.get(uniqueId);
            
            if (oldVersions != null) {
                Boolean foundMostRecent = false;
                Boolean foundMostRecentNonCancelled = newItemIsCancelled; // If new item is cancelled, we don't need to find a most recent non-cancelled
                
                for (Dossier_item__c oldVersion : oldVersions) {
                    Boolean needsUpdate = false;
                    
                    if (!foundMostRecent && oldVersion.Most_recent__c) {
                        oldVersion.Most_recent__c = false;
                        foundMostRecent = true;
                        needsUpdate = true;
                    }
                    
                    if (!foundMostRecentNonCancelled && oldVersion.Most_recent_non_cancelled__c) {
                        oldVersion.Most_recent_non_cancelled__c = false;
                        foundMostRecentNonCancelled = true;
                        needsUpdate = true;
                    }
                    
                    if (needsUpdate) {
                        itemsToUpdate.add(oldVersion);
                    }
                    
                    if (foundMostRecent && foundMostRecentNonCancelled) {
                        break;
                    }
                }
            }
        }

        return itemsToUpdate;
    }
    
    private Map<String, Boolean> getUniqueIdToCancelledStatus(List<Dossier_item__c> dossierItems) {
        Map<String, Boolean> uniqueIdToCancelledStatus = new Map<String, Boolean>();
        for (Dossier_item__c item : dossierItems) {
            uniqueIdToCancelledStatus.put(item.Unique_id__c, item.Status__c == 'Cancelled');
        }
        return uniqueIdToCancelledStatus;
    }

    public void handleDossierItemCancellation(Map<Id, Dossier_item__c> dossierItems) {
        if (!(dossierItems == null || dossierItems.isEmpty())) {
            List<Dossier_item__c> dossierItemsToUpdate = this.getUpdatedDossierItemsOnCancellation(dossierItems);

            if (!dossierItemsToUpdate.isEmpty()) {
                this.dossierItemSelector.updateDossierItems(dossierItemsToUpdate);
            }
        }
    }

    public void handleDossierItemUncancellation(Map<Id, Dossier_item__c> dossierItems) {
        if (!(dossierItems == null || dossierItems.isEmpty())) {
            List<Dossier_item__c> dossierItemsToUpdate = this.getUpdatedDossierItemsOnUncancellation(dossierItems);
            
            if (!dossierItemsToUpdate.isEmpty()) {
                this.dossierItemSelector.updateDossierItems(dossierItemsToUpdate);
            }
        }
    }

    // Assumes we only get uncancelled items where most-recent is true
    @TestVisible
    private List<Dossier_item__c> getUpdatedDossierItemsOnUncancellation(Map<Id, Dossier_item__c> dossierItems) {
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems.values(), 'Unique_id__c');
        List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
        
        for (Dossier_item__c dossierItem : dossierItems.values()) {
            dossierItemsToUpdate.add(new Dossier_item__c(
                Id = dossierItem.Id,
                Most_recent_non_cancelled__c = true
            ));
        }
        
        Set<Id> idsToSetMostRecentNonCancelled = this.getMostRecentNonCancelled(dossierItems);
        for (Id dossierItemId : idsToSetMostRecentNonCancelled) {
            dossierItemsToUpdate.add(new Dossier_item__c(
                Id = dossierItemId,
                Most_recent_non_cancelled__c = false
            ));
        }

        return dossierItemsToUpdate;
    }

    @TestVisible
    private List<Dossier_item__c> getUpdatedDossierItemsOnCancellation(Map<Id, Dossier_item__c> dossierItems) {
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems.values(), 'Unique_id__c');
        List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
        
        for (Dossier_item__c dossierItem : dossierItems.values()) {
            dossierItemsToUpdate.add(new Dossier_item__c(
                Id = dossierItem.Id,
                Most_recent_non_cancelled__c = false
            ));
        }

        // Reset most recent non cancelled, assuming current item WAS most recent non cancelled
        Set<Id> idsToSetMostRecentNonCancelled = this.getMostRecentNonCancelled(dossierItems);
        for (Id dossierItemId : idsToSetMostRecentNonCancelled) {
            dossierItemsToUpdate.add(new Dossier_item__c(
                Id = dossierItemId,
                Most_recent_non_cancelled__c = true
            ));
        }

        return dossierItemsToUpdate;
    }

    public void handleDossierItemDeletion(Map<Id, Dossier_item__c> dossierItems) {
        if (!(dossierItems == null || dossierItems.isEmpty())) {
            List<Dossier_item__c> dossierItemsToUpdate = this.getUpdatedDossierItemsOnDeletion(dossierItems);
        
            if (!dossierItemsToUpdate.isEmpty()) {
                this.dossierItemSelector.updateDossierItems(dossierItemsToUpdate);
            }
        }
    }

    @TestVisible
    private List<Dossier_item__c> getUpdatedDossierItemsOnDeletion(Map<Id, Dossier_item__c> dossierItems) {
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems.values(), 'Unique_id__c');

        // Reset most recent and most recent non cancelled, assuming current item WAS most recent AND non cancelled
        Set<Id> idsToSetMostRecent = this.getMostRecent(dossierItems);
        Set<Id> idsToSetMostRecentNonCancelled = this.getMostRecentNonCancelled(dossierItems);
        
        Set<Id> allIds = new Set<Id>();
        allIds.addAll(idsToSetMostRecent);
        allIds.addAll(idsToSetMostRecentNonCancelled);

        List<Dossier_item__c> dossierItemsToUpdate = new List<Dossier_item__c>();
        for (Id dossierItemId: allIds) {
            Boolean mostRecent = idsToSetMostRecent.contains(dossierItemId);
            Boolean mostRecentNonCancelled = idsToSetMostRecentNonCancelled.contains(dossierItemId);
            dossierItemsToUpdate.add(new Dossier_item__c(
                Id = dossierItemId,
                Most_recent__c = mostRecent,
                Most_recent_non_cancelled__c = mostRecentNonCancelled
            ));
        }

        return dossierItemsToUpdate;
    }
    
    @TestVisible
    private Set<Id> getMostRecent(Map<Id, Dossier_item__c> dossierItems) {
        Set<Id> itemsToUpdate = new Set<Id>();
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems.values(), 'Unique_id__c');
        Set<Id> idsToExclude = dossierItems.keySet();
        
        Map<String, Dossier_item__c> highestVersion = this.dossierItemSelector.getHighestVersion(uniqueIds, idsToExclude);
        
        for (String uniqueId : uniqueIds) {
            if (highestVersion.containsKey(uniqueId)) {
                Dossier_item__c item = highestVersion.get(uniqueId);
                itemsToUpdate.add(item.Id);
            }
        }
        
        return itemsToUpdate;
    }
    
    @TestVisible
    private Set<Id> getMostRecentNonCancelled(Map<Id, Dossier_item__c> dossierItems) {
        Set<Id> itemsToUpdate = new Set<Id>();
        Set<String> uniqueIds = DeveloperUtils.getStringFieldSet(dossierItems.values(), 'Unique_id__c');
        Set<Id> idsToExclude = dossierItems.keySet();
        Map<String, Dossier_item__c> highestVersionNonCancelled = 
            this.dossierItemSelector.getHighestVersionNonCancelled(uniqueIds, idsToExclude);
        for (String uniqueId : uniqueIds) {
            if (highestVersionNonCancelled.containsKey(uniqueId)) {
                Dossier_item__c item = highestVersionNonCancelled.get(uniqueId);
                itemsToUpdate.add(item.Id);
            }
        }
        
        return itemsToUpdate;
    }
}