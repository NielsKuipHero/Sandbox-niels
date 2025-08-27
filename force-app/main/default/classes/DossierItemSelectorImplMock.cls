public with sharing class DossierItemSelectorImplMock implements DossierItemSelector, SelectorMock {
    public SelectorUtils.DMLTracker dmlTracker;
    public List<Dossier_item__c> insertedDossierItems = new List<Dossier_item__c>();

    private List<Dossier_item__c> dossierItems;
    private Map<String, Decimal> maxVersionByUniqueId;
    private List<Dossier_item_reminder_exception__c> dossierItemReminderExceptions;
    private List<Dossier_item_definition__c> dossierItemDefinitions;

    public DossierItemSelectorImplMock() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
    }

    public DossierItemSelectorImplMock(List<Dossier_item__c> dossierItems) {
        this();
        this.dossierItems = dossierItems;
    }

    public void setDossierItemReminderExceptions(List<Dossier_item_reminder_exception__c> dossierItemReminderExceptions) {
        this.dossierItemReminderExceptions = dossierItemReminderExceptions;
    }

    public void setDossierItemDefinitions(List<Dossier_item_definition__c> definitions) {
        this.dossierItemDefinitions = definitions;
    }

    public DossierItemSelectorImplMock(Map<String, Decimal> maxVersionByUniqueId) {
        this();
        this.maxVersionByUniqueId = maxVersionByUniqueId;
    }

    public List<Dossier_item__c> getDossierItemsByDossierId(Set<Id> dossierIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierIds.contains(dossierItem.Dossier__c)) {
                dossierItems.add(dossierItem);
            }
        }

        return dossierItems;
    }

    public void updateDossierItems(List<Dossier_item__c> dossierItems) {
        this.dmlTracker.recordsUpdated += dossierItems.size();
    }

    public void deleteDossierItems(List<Dossier_item__c> dossierItems) {
        this.dmlTracker.recordsDeleted += dossierItems.size();
    }

    public void insertDossierItems(List<Dossier_item__c> dossierItems) {
        this.dmlTracker.recordsInserted += dossierItems.size();
        this.insertedDossierItems.addAll(dossierItems);
    }

    public void insertDossierItemApplicability(List<Dossier_item_applicability__c> applicabilities) {
        this.dmlTracker.recordsInserted += applicabilities.size();
    }

    public String getDefinitionName(Id dossierItemId) {
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierItem.Id == dossierItemId) {
                return dossierItem.Dossier_item_definition__r.Unique_name__c;
            }
        }
        return null;
    }

    public List<Dossier_item__c> getDossierItemsByIds(Set<Id> dossierItemIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierItemIds.contains(dossierItem.Id)) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }

    public Map<String, Decimal> getMaxVersionByUniqueId(Set<String> uniqueIds) {
        return this.maxVersionByUniqueId;
    }

    public Map<String, Dossier_item__c> getHighestVersion(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude) {
        Map<String, Dossier_item__c> highestVersion = new Map<String, Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (uniqueIds.contains(dossierItem.Unique_id__c) && !dossierItemIdsToExclude.contains(dossierItem.Id)) {
                highestVersion.put(dossierItem.Unique_id__c, dossierItem);
            }
        }
        return highestVersion;
    }

    public Map<String, Dossier_item__c> getHighestVersionNonCancelled(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude) {
        Map<String, Dossier_item__c> highestVersionNonCancelled = new Map<String, Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (uniqueIds.contains(dossierItem.Unique_id__c) && !dossierItemIdsToExclude.contains(dossierItem.Id) && dossierItem.Status__c != 'Cancelled') {
                highestVersionNonCancelled.put(dossierItem.Unique_id__c, dossierItem);
            }
        }
        return highestVersionNonCancelled;
    }

    public Map<String, List<Dossier_item__c>> getAllOldVersionsByUniqueId(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude) {
        Map<String, List<Dossier_item__c>> allVersions = new Map<String, List<Dossier_item__c>>();
        
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (uniqueIds.contains(dossierItem.Unique_id__c) && !dossierItemIdsToExclude.contains(dossierItem.Id)) {
                if (!allVersions.containsKey(dossierItem.Unique_id__c)) {
                    allVersions.put(dossierItem.Unique_id__c, new List<Dossier_item__c>());
                }

                allVersions.get(dossierItem.Unique_id__c).add(dossierItem);
            }
        }

        return allVersions;
    }

    public Map<String, List<Dossier_item__c>> getDossierItemsByUniqueId(Set<String> uniqueIds) {
        Map<String, List<Dossier_item__c>> dossierItemsByUniqueId = new Map<String, List<Dossier_item__c>>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (uniqueIds.contains(dossierItem.Unique_id__c)) {
                if (!dossierItemsByUniqueId.containsKey(dossierItem.Unique_id__c)) {
                    dossierItemsByUniqueId.put(dossierItem.Unique_id__c, new List<Dossier_item__c>());
                }

                dossierItemsByUniqueId.get(dossierItem.Unique_id__c).add(dossierItem);
            }
        }

        return dossierItemsByUniqueId;
    }

    public List<Dossier_item_reminder_exception__c> getActiveDossierItemReminderExceptions() {
        List<Dossier_item_reminder_exception__c> exceptions = new List<Dossier_item_reminder_exception__c>();
        if (this.dossierItemReminderExceptions == null) {
            return exceptions;
        }

        for (Dossier_item_reminder_exception__c dossierItemReminderException : this.dossierItemReminderExceptions) {
            if (dossierItemReminderException.End_date__c >= System.today()) {
                exceptions.add(dossierItemReminderException);
            }
        }
        return exceptions;
    }

    public List<Dossier_item__c> getDossierItemsForReminders(Integer daysToRemind) {
        List<Dossier_item__c> dossierItemsToRemind = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierItem.Most_recent__c
                && (
                    (dossierItem.Status__c == 'Open'
                        && (
                            (dossierItem.Timestamp_reopened__c != null && dossierItem.Timestamp_reopened__c < System.today() - daysToRemind) ||
                            (dossierItem.Timestamp_reopened__c == null && dossierItem.Timestamp_requested__c < System.today() - daysToRemind)
                        )
                    )
                    || 
                    (
                        dossierItem.Status__c == 'Rejected'
                        && dossierItem.Timestamp_rejected__c < System.today() - daysToRemind
                    )
                )
                && (
                    (dossierItem.Assigned_to_account__c != null && dossierItem.Assigned_to_account__r.Active_in_portal__c == true)
                    || (dossierItem.Assigned_to__c != null)
                )
            ) {
                dossierItemsToRemind.add(dossierItem);
            }
        }
        return dossierItemsToRemind;
    }

    public List<Dossier_item__c> getCurrentDossierItemsThatDoNotWarrantCreation(Set<Id> dossierIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierIds.contains(dossierItem.Dossier__c) 
                && dossierItem.Status__c != 'Cancelled'
                && dossierItem.Most_recent__c
            ) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }
    
    public List<Dossier_item__c> getDossierItemsForExpiration() {
        return dossierItems;
    }

    public List<Dossier_item__c> getDossierItemsForNewPlacement(Set<Id> relatedEntityIds) {
        return dossierItems;
    }
    
    public List<Dossier_item__c> getDossierItemsForContractRenewal(Set<Id> relatedEntityIds) {
        return dossierItems;
    }

    public List<Dossier_item__c> getMostRecentDossierItemsByEntityIds(Set<Id> entityIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (entityIds.contains(dossierItem.Dossier__r.Related_entity_id__c) && dossierItem.Most_recent__c) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }

    public List<Dossier_item__c> getOpenDossierItemsThatFulfillSameRequirements(Map<Id, Set<String>> requirementsByDossierId) {
        List<Dossier_item__c> redundantItems = new List<Dossier_item__c>();
        
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (
                dossierItem.Status__c == 'Open'
                && dossierItem.Most_recent__c
                && DossierItemFullfillmentService.requirementsAreCoveredByOtherItems(dossierItem, requirementsByDossierId)
            ) {
                redundantItems.add(dossierItem);
            }
        }

        return redundantItems;
    }

    public List<Dossier_item__c> filterByFulfillsRequirements(Set<Id> dossierItemIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierItemIds.contains(dossierItem.Id) && dossierItem.Dossier_item_definition__r?.Fulfills_requirements__c != null) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }

    public List<Dossier_item__c> getAccessibleMostRecentNonCancelledDossierItems() {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (dossierItem.Status__c != 'Cancelled' && dossierItem.Most_recent__c) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }

    public void clearState() {
        this.dossierItems = null;
        this.dmlTracker = new SelectorUtils.DMLTracker();
        this.insertedDossierItems.clear();
    }

    public List<Dossier_item_definition__c> getDossierItemDefinitionsByIds(Set<Id> definitionIds) {
        List<Dossier_item_definition__c> definitions = new List<Dossier_item_definition__c>();
        for (Dossier_item_definition__c definition : this.dossierItemDefinitions) {
            if (definitionIds.contains(definition.Id)) {
                definitions.add(definition);
            }
        }
        return definitions;
    }

    public List<Dossier_item__c> getDossierItemsByAssignedToAccountId(Set<Id> accountIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (accountIds.contains(dossierItem.Assigned_to_account__c)) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }

    public List<Dossier_item__c> getDossierItemsByAgreementId(Set<Id> agreementIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (agreementIds.contains(dossierItem.Agreement__c)) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }

    public List<Dossier_item__c> getPurchaseAndSalesAgreementsByPlacementId(Set<Id> placementIds) {
        List<Dossier_item__c> dossierItems = new List<Dossier_item__c>();
        for (Dossier_item__c dossierItem : this.dossierItems) {
            if (placementIds.contains(dossierItem.Dossier__r.NPlacement__c) && 
                (dossierItem.Dossier_item_definition__r.Unique_name__c == 'Inkoopcontract' || 
                 dossierItem.Dossier_item_definition__r.Unique_name__c == 'Verkoopcontract')) {
                dossierItems.add(dossierItem);
            }
        }
        return dossierItems;
    }
}