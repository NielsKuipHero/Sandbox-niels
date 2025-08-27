public with sharing class DossierItemSelectorImpl implements DossierItemSelector {    
    public List<Dossier_item__c> getDossierItemsByDossierId(Set<Id> dossierIds) {
        return [
            SELECT Id, Status__c, Most_recent__c FROM Dossier_item__c WHERE Dossier__c IN :dossierIds
        ];
    }
    
    public void updateDossierItems(List<Dossier_item__c> dossierItems) {
        update dossierItems;
    }

    public void deleteDossierItems(List<Dossier_item__c> dossierItems) {
        delete dossierItems;
    }

    public void insertDossierItems(List<Dossier_item__c> dossierItems) {
        insert dossierItems;
    }

    public void insertDossierItemApplicability(List<Dossier_item_applicability__c> applicabilities) {
        insert applicabilities;
    }

    public String getDefinitionName(Id dossierItemId) {
        Dossier_item__c dossierItem = [SELECT Dossier_item_definition__r.Unique_name__c FROM Dossier_item__c WHERE Id = :dossierItemId];
        return dossierItem.Dossier_item_definition__r.Unique_name__c;
    }

    public List<Dossier_item__c> getDossierItemsByIds(Set<Id> dossierItemIds) {
        return [
            SELECT Id, Status__c, Most_recent__c, Submitted_by__c, Submitted_by__r.ContactId 
            FROM Dossier_item__c 
            WHERE Id IN :dossierItemIds];
    }

    public Map<String, Decimal> getMaxVersionByUniqueId(Set<String> uniqueIds) {
        Map<String, Decimal> maxVersionByUniqueId = new Map<String, Decimal>();
        for (AggregateResult result : [
            SELECT Unique_id__c, MAX(Version__c) maxVersion 
            FROM Dossier_item__c 
            WHERE Unique_id__c IN :uniqueIds 
            GROUP BY Unique_id__c
        ]) {
            maxVersionByUniqueId.put(
                (String)result.get('Unique_id__c'), 
                (Decimal)result.get('maxVersion')
            );
        }

        return maxVersionByUniqueId;
    }

    public Map<String, Dossier_item__c> getHighestVersionNonCancelled(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude) {
        Map<String, Dossier_item__c> highestVersionNonCancelled = new Map<String, Dossier_item__c>();
        for (Dossier_item__c dossierItem : [
            SELECT Id, Status__c, Most_recent__c, Unique_id__c 
            FROM Dossier_item__c 
            WHERE Unique_id__c IN :uniqueIds 
            AND Status__c != 'Cancelled'
            AND Id NOT IN :dossierItemIdsToExclude
            ORDER BY Version__c DESC
        ]) {
            if (!highestVersionNonCancelled.containsKey(dossierItem.Unique_id__c)) {
                highestVersionNonCancelled.put(dossierItem.Unique_id__c, dossierItem);
            }
        }

        return highestVersionNonCancelled;
    }

    public Map<String, Dossier_item__c> getHighestVersion(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude) {
        Map<String, Dossier_item__c> highestVersion = new Map<String, Dossier_item__c>();
        for (Dossier_item__c dossierItem : [
            SELECT Id, Status__c, Most_recent__c, Unique_id__c
            FROM Dossier_item__c 
            WHERE Unique_id__c IN :uniqueIds 
            AND Id NOT IN :dossierItemIdsToExclude
            ORDER BY Version__c DESC
        ]) {
            if (!highestVersion.containsKey(dossierItem.Unique_id__c)) {
                highestVersion.put(dossierItem.Unique_id__c, dossierItem);
            }
        }

        return highestVersion;
    }

    public Map<String, List<Dossier_item__c>> getAllOldVersionsByUniqueId(Set<String> uniqueIds, Set<Id> dossierItemIdsToExclude) {
        Map<String, List<Dossier_item__c>> allOldVersionsByUniqueId = new Map<String, List<Dossier_item__c>>();
        for (Dossier_item__c dossierItem : [
            SELECT Id, Status__c, Most_recent__c, Most_recent_non_cancelled__c, Unique_id__c
            FROM Dossier_item__c 
            WHERE Unique_id__c IN :uniqueIds 
            AND Id NOT IN :dossierItemIdsToExclude
            ORDER BY Version__c DESC
        ]) {
            if (!allOldVersionsByUniqueId.containsKey(dossierItem.Unique_id__c)) {
                allOldVersionsByUniqueId.put(dossierItem.Unique_id__c, new List<Dossier_item__c>());
            }

            allOldVersionsByUniqueId.get(dossierItem.Unique_id__c).add(dossierItem);
        }

        return allOldVersionsByUniqueId;
    }

    public Map<String, List<Dossier_item__c>> getDossierItemsByUniqueId(Set<String> uniqueIds) {
        Map<String, List<Dossier_item__c>> dossierItemsByUniqueId = new Map<String, List<Dossier_item__c>>();
        for (Dossier_item__c dossierItem : [
            SELECT Id, Status__c, Most_recent__c, Unique_id__c, Name,
                Dossier_item_definition__c, Dossier__c, Dossier__r.Related_entity_id__c
            FROM Dossier_item__c
            WHERE Unique_id__c IN :uniqueIds
            ORDER BY Version__c DESC
        ]) {
            if (!dossierItemsByUniqueId.containsKey(dossierItem.Unique_id__c)) {
                dossierItemsByUniqueId.put(dossierItem.Unique_id__c, new List<Dossier_item__c>());
            }

            dossierItemsByUniqueId.get(dossierItem.Unique_id__c).add(dossierItem);
        }

        return dossierItemsByUniqueId;
    }

    public List<Dossier_item__c> getCurrentDossierItemsThatDoNotWarrantCreation(Set<Id> dossierIds) {
        return [
            SELECT Id, Status__c, Most_recent__c, Most_recent_non_cancelled__c, Unique_id__c, Name,
                Dossier_item_definition__c, Dossier__c, Dossier__r.Related_entity_id__c,
                Dossier_item_definition__r.Fulfills_requirements__c
            FROM Dossier_item__c
            WHERE Dossier__c IN :dossierIds
            AND Status__c != 'Cancelled'
            AND Most_recent__c = true
            ORDER BY Version__c DESC
        ];
    }

    public List<Dossier_item__c> getDossierItemsForNewPlacement(Set<Id> relatedEntityIds) {
        return [
            SELECT Id, Name, Dossier_item_definition__c, Dossier__c,
            Status__c, Most_recent_non_cancelled__c, 
            Dossier_item_applicability__r.Renewal_is_conditional__c,
            Dossier_item_applicability__r.Renewal_criteria__c,
            Renewal_status__c, Dossier__r.Related_entity_id__c
            FROM Dossier_item__c
            WHERE (Renewal_status__c = 'Renew on new placement')
            AND Dossier_item_definition__r.Type__c = 'Dossier'
        ];
    }

    public List<Dossier_item__c> getDossierItemsForExpiration() {
        return [
            SELECT Id, Name, Dossier_item_definition__c, Dossier__c,
            Status__c, Most_recent_non_cancelled__c, 
            Dossier_item_applicability__r.Renewal_is_conditional__c,
            Dossier_item_applicability__r.Renewal_criteria__c,
            Renewal_status__c, Dossier__r.Related_entity_id__c,
            Dossier_item_definition__r.Required_for_every__c
            FROM Dossier_item__c
            WHERE (Renewal_status__c = 'Renew')
        ];
    }

    public List<Dossier_item__c> getDossierItemsForContractRenewal(Set<Id> relatedEntityIds) {
        return [
            SELECT Id, Name, Dossier_item_definition__c, Dossier__c,
            Status__c, Most_recent_non_cancelled__c, 
            Dossier_item_applicability__r.Renewal_is_conditional__c,
            Dossier_item_applicability__r.Renewal_criteria__c,
            Renewal_status__c, Dossier__r.Related_entity_id__c
            FROM Dossier_item__c
            WHERE (Renewal_status__c = 'Renew on placement extension')
            AND Dossier__r.Related_entity_id__c IN :relatedEntityIds
        ];
    }

    public List<Dossier_item__c> getMostRecentDossierItemsByEntityIds(Set<Id> entityIds) {

        return [
            SELECT Id, Name, Dossier_item_definition__c, Dossier__c,
            Status__c, Most_recent_non_cancelled__c, Dossier__r.Related_entity_id__c,
            Dossier_item_definition__r.Prerequisite_for__c,
            Dossier_item_definition__r.Required_for_every__c,
            Dossier_item_definition__r.Accepted_file_types__c,
            Dossier_item_definition__r.Archive_item_needs_start_end_date__c,
            Dossier_item_definition__r.Requires_approval__c,
            Dossier_item_definition__r.Has_downloadable_document__c,
            Dossier_item_definition__r.Type__c,
            Requested_by__c, Timestamp_requested__c,
            Submitted_by__c, Timestamp_submitted__c,
            Approved_by__c, Timestamp_approval__c,
            Rejected_by__c, Timestamp_rejected__c,
            Completed_by__c, Timestamp_completed__c,
            Cancelled_by__c, Timestamp_cancelled__c,
            Reopened_by__c, Timestamp_reopened__c,
            toLabel(Cancel_reason__c) reasonCancelled, toLabel(Reason_not_applicable__c) reasonNotApplicable
            FROM Dossier_item__c
            WHERE Dossier__r.Related_entity_id__c IN :entityIds
            AND Most_recent__c = true
        ];
    }

    public List<Dossier_item__c> getOpenDossierItemsThatFulfillSameRequirements(Map<Id, Set<String>> requirementsByDossierId) {
        if (requirementsByDossierId == null || requirementsByDossierId.isEmpty()) {
            return new List<Dossier_item__c>();
        }

        // Build a dynamic query as a string
        List<Dossier_item__c> dossierItems  = [
            SELECT Id, Name, Dossier_item_definition__c, Dossier__c, 
            Status__c, Most_recent__c, End_date__c, 
            Dossier_item_definition__r.Fulfills_requirements__c, 
            Dossier__r.Related_entity_id__c 
            FROM Dossier_item__c 
            WHERE Dossier__c IN :requirementsByDossierId.keySet() 
            AND Status__c = 'Open' 
            AND Most_recent__c = true 
            AND Dossier_item_definition__r.Fulfills_requirements__c != null
        ];

        List<Dossier_item__c> redundantItems = new List<Dossier_item__c>();

        if (dossierItems.size() > 0) {
            for (Dossier_item__c dossierItem : dossierItems) {
                if (DossierItemFullfillmentService.requirementsAreCoveredByOtherItems(dossierItem, requirementsByDossierId)) {
                    redundantItems.add(dossierItem);
                }
            }
        }

        return redundantItems;
    }

    public List<Dossier_item__c> filterByFulfillsRequirements(Set<Id> dossierItemIds) {
        return [
            SELECT Id, Name, Dossier_item_definition__c, Dossier__c,
            Status__c, Most_recent__c, End_date__c,
            Dossier_item_definition__r.Fulfills_requirements__c,
            Dossier__r.Related_entity_id__c
            FROM Dossier_item__c
            WHERE Id IN :dossierItemIds
            AND Dossier_item_definition__r.Fulfills_requirements__c != null
        ];
    }

    public List<Dossier_item_reminder_exception__c> getActiveDossierItemReminderExceptions() {
        return [
            SELECT Id, Assigned_to_account__c, Assigned_to_contact__c,
            End_date__c
            FROM Dossier_item_reminder_exception__c
            WHERE End_date__c >= :System.today()
        ];
    }

    public List<Dossier_item__c> getDossierItemsForReminders(Integer daysToRemind) {
        Date cutoffDate = System.today().addDays(-daysToRemind);
        return [
            SELECT Id, Name, Assigned_to__c, Assigned_to_account__c, 
            Assigned_to_account__r.Point_of_contact_contracting__c,
            Timestamp_requested__c, Timestamp_reopened__c, Timestamp_rejected__c
            FROM Dossier_item__c
            WHERE Most_recent__c = true
            AND (
                (Status__c = :DossierConstants.OPEN_STATUS
                    AND (
                        (Timestamp_reopened__c != null AND Timestamp_reopened__c < :cutoffDate) OR
                        (Timestamp_reopened__c = null AND Timestamp_requested__c < :cutoffDate)
                    )
                )
                OR (Status__c = :DossierConstants.REJECTED_STATUS
                    AND (Timestamp_rejected__c != null AND Timestamp_rejected__c < :cutoffDate)
                )
            )
            AND (
                (Assigned_to_account__c != null AND Assigned_to_account__r.Active_in_portal__c = true)
                OR
                (Assigned_to__c != null AND Assigned_to__r.Related_to_active_user__c = true)
            )
        ];
    }

    public List<Dossier_item__c> getAccessibleMostRecentNonCancelledDossierItems() {
        if(UserInfo.getUserId() == '0056700000COuuIAAT'){
            return new List<Dossier_item__c>();
        }
        return [
            SELECT
                Id, Name, Status__c, toLabel(Status__c) translatedStatus,
                Submitted_by__r.Name, 
                Timestamp_submitted__c,
                Approved_by__r.Name, 
                Timestamp_approval__c,
                Mutation_request__c,
                Reason_rejected_clarification__c,
                Requirements_display__c,
                Dossier_item_definition__c,
                Dossier_item_definition__r.Declaration_of_truthfulness_required__c,
                Dossier_item_definition__r.Submit_type__c,
                Dossier_item_definition__r.Requirements__c,
                Dossier_item_definition__r.Reason_requested__c,
                Dossier_item_definition__r.Required_for_every__c,
                Dossier_item_definition__r.Accepted_file_types__c,
                Dossier_item_definition__r.Has_downloadable_document__c,
                Dossier_item_definition__r.Assignee_can_cancel__c,
                Dossier_item_definition__r.Renew_on__c,
                Dossier_item_definition__r.Fulfills_requirements__c,
                Dossier_item_definition__r.Requires_approval__c,
                Dossier_item_applicability__c,
                Dossier_item_applicability__r.Share_with_customer__c,
                Dossier__r.NPlacement__c,
                Dossier__r.NPlacement__r.Name,
                Dossier__r.NPlacement__r.Display_name__c,
                Dossier__r.NPlacement__r.Professional__c,
                Dossier__r.NPlacement__r.Professional__r.Name,
                Dossier__r.Professional__c,
                Dossier__r.Professional__r.Name
            FROM Dossier_item__c 
            WHERE Status__c != :DossierConstants.CANCELLED_STATUS
            AND Most_recent__c = true
            WITH SECURITY_ENFORCED
        ];
    }

    // For non-applicable dossier items
    public List<Dossier_item_definition__c> getDossierItemDefinitionsByIds(Set<Id> definitionIds) {
        return [
            SELECT Id, Required_for_every__c, Name
            FROM Dossier_item_definition__c
            WHERE Id IN :definitionIds
        ];
    }

    public List<Dossier_item__c> getDossierItemsByAssignedToAccountId(Set<Id> accountIds) {
        return [
            SELECT Id, Assigned_to__c, Assigned_to_account__c
            FROM Dossier_item__c
            WHERE Assigned_to_account__c IN :accountIds
        ];
    }

    public List<Dossier_item__c> getDossierItemsByAgreementId(Set<Id> agreementIds) {
        return [
            SELECT Id, Agreement__c
            FROM Dossier_item__c
            WHERE Agreement__c IN :agreementIds
        ];
    }

    public List<Dossier_item__c> getPurchaseAndSalesAgreementsByPlacementId(Set<Id> placementIds) {
        return [
            SELECT Dossier__r.NPlacement__c, Dossier_item_definition__r.Unique_name__c, Agreement__c,
            Dossier_item_definition__c, Dossier__c, Dossier_item_applicability__c, Assigned_to__c, Assigned_to_account__c,
            Specification__c
            FROM Dossier_item__c
            WHERE Dossier__r.NPlacement__c IN :placementIds
            AND Dossier_item_definition__r.Unique_name__c IN ('Inkoopcontract', 'Verkoopcontract')
            AND Most_recent__c = true
        ];
    }
}