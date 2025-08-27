public with sharing class PlacementSelectorImplMock implements PlacementSelector, SelectorMock {
    public SelectorUtils.DMLTracker dmlTracker;
    public Map<String, Integer> calledMethods;

    private Placement__c placement;
    private Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorIds;
    private List<Placement__c> placements;

    Map<Id, Placement__c> updatedPlacements;
    
    public PlacementSelectorImplMock() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
        this.calledMethods = new Map<String, Integer>();
    }

    public PlacementSelectorImplMock(Placement__c placement) {
        this();
        this.placement = placement;
    }

    public PlacementSelectorImplMock(List<Placement__c> placements) {
        this();
        this.placements = placements;
    }

    public PlacementSelectorImplMock(Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorIds) {
        this();
        this.maxInsuranceRequirementsByVendorIds = maxInsuranceRequirementsByVendorIds;
    }

    public Placement__c getPlacementById(Id PlacementId){
        return placement;
    }

    public List<Placement__c> getPlacementsByIds(Set<Id> placementIds) {
        return placements;
    }

    public List<Placement__c> getPlacementsByProfessionalId(Id contactId){
        List<Placement__c> placementsToReturn = new List<Placement__c>();
        
        for (Placement__c placement : placements) {
            if (placement.Professional__c == contactId) {
                placementsToReturn.add(placement);
            }
        }
        
        return placementsToReturn;
    }

    public List<Placement__c> getActiveAndNewPlacementsByVendorIds(Set<Id> vendorIds) {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            if (vendorIds.contains(placement.Vendor__c) && (PlacementConstants.ACTIVE_STATUSES.contains(placement.Status__c) || placement.Status__c == PlacementConstants.newStatus)) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }
    
    public Map<Id, Map<String, Object>> getMaxInsuranceRequirementsByVendorIds(Set<Id> vendorIds) {
        return maxInsuranceRequirementsByVendorIds;
    }

    public List<Placement__c> getActivePlacementsByEntityFieldMap(Map<String, Set<Id>> entityIdsByFieldNameOnPlacement) {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            Boolean matchFound = false;

            for (String fieldName : entityIdsByFieldNameOnPlacement.keySet()) {
                Id entityId;
                switch on fieldName {
                    when 'Professional__c' {
                        entityId = placement.Professional__c;
                    }
                    when 'Vendor__c' {
                        entityId = placement.Vendor__c;
                    }
                    when 'Customer__c' {
                        entityId = placement.Customer__c;
                    }
                    when 'Broker__c' {
                        entityId = placement.Broker__c;
                    }
                    when 'Margin_only_vendor__c' {
                        entityId = placement.Margin_only_vendor__c;
                    }
                    when 'Placement__c' {
                        entityId = placement.Id;
                    }
                }

                if (entityId != null && entityIdsByFieldNameOnPlacement.get(fieldName).contains(entityId)
                    && PlacementConstants.ACTIVE_STATUSES.contains(placement.Status__c)
                ) {
                    matchFound = true;
                    break;
                }
            }

            if (matchFound) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public List<Placement__c> getPlacementsByEntityFieldMap(Map<String, Set<Id>> entityIdsByFieldNameOnPlacement) {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            Boolean matchFound = false;

            for (String fieldName : entityIdsByFieldNameOnPlacement.keySet()) {
                Id entityId;
                switch on fieldName {
                    when 'Professional__c' {
                        entityId = placement.Professional__c;
                    }
                    when 'Vendor__c' {
                        entityId = placement.Vendor__c;
                    }
                    when 'Customer__c' {
                        entityId = placement.Customer__c;
                    }
                    when 'Broker__c' {
                        entityId = placement.Broker__c;
                    }
                    when 'Margin_only_vendor__c' {
                        entityId = placement.Margin_only_vendor__c;
                    }
                    when 'Placement__c' {
                        entityId = placement.Id;
                    }
                }

                if (entityId != null && entityIdsByFieldNameOnPlacement.get(fieldName).contains(entityId)
                    && (PlacementConstants.ACTIVE_STATUSES.contains(placement.Status__c) || placement.Status__c == PlacementConstants.newStatus)
                ) {
                    matchFound = true;
                    break;
                }
            }

            if (matchFound) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public List<Placement__c> getPlacementsForActivation() {
        List<Placement__c> placementsToReturn = new List<Placement__c>();
        for (Placement__c placement : placements) {
            if (placement.Start_date__c <= Date.today() 
            && placement.Status__c != PlacementConstants.cancelledStatus 
            && placement.Status__c != PlacementConstants.activeStatus
            && placement.Expected_end_date__c > Date.today()
            && (placement.End_date__c == null || placement.End_date__c > Date.today())
            ) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public List<Placement__c> getPlacementsForEnd() {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            if (placement.End_date__c == Date.today() && placement.Status__c != PlacementConstants.endedStatus && placement.Status__c != PlacementConstants.cancelledStatus) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public List<Placement__c> getActivePlacementsWithStartDateTodayAndHeroPortalTimesheet() {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            if (placement.Start_date__c == Date.today() && placement.Time_registration_via__c == 'Hero portal' && PlacementConstants.ACTIVE_STATUSES.contains(placement.Status__c)) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public Map<Id, Placement__c> getPlacementsForAgreementGeneration(Set<Id> placementIds) {
        Map<Id, Placement__c> placementsToReturn = new Map<Id, Placement__c>();

        for (Placement__c placement : placements) {
            if (placementIds.contains(placement.Id)) {  
                placementsToReturn.put(placement.Id, placement);
            }
        }

        return placementsToReturn;
    }

    public Map<Id, Placement__c> getPlacementsForDocumentationGeneration(Set<Id> placementIds) {
        Map<Id, Placement__c> placementsToReturn = new Map<Id, Placement__c>();

        for (Placement__c placement : placements) {
            if (placementIds.contains(placement.Id)) {  
                placementsToReturn.put(placement.Id, placement);
            }
        }

        return placementsToReturn;
    }

    public List<Placement__c> getPlacementsForWelcomeEmail(Set<Id> placementIds) {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            if (placementIds.contains(placement.Id) && placement.Ready_for_welcome_email__c && placement.Timestamp_welcome_email_sent__c == null) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public List<Placement__c> getPlacementsForDossierItemCreation(Set<Id> placementIds) {
        List<Placement__c> placementsToReturn = new List<Placement__c>();

        for (Placement__c placement : placements) {
            if (placementIds.contains(placement.Id) && !placement.Dossier_items_generated__c) {
                placementsToReturn.add(placement);
            }
        }

        return placementsToReturn;
    }

    public void updatePlacement(Placement__c placements) {
        dmlTracker.recordsUpdated += 1;
        if(!calledMethods.containsKey('updatePlacement')){
            calledMethods.put('updatePlacement', 0);
        }
        calledMethods.put('updatePlacement', calledMethods.get('updatePlacement') + 1);
    }

    public void updatePlacements(List<Placement__c> placements) {
        dmlTracker.recordsUpdated += placements.size();
        if(!calledMethods.containsKey('updatePlacements')){
            calledMethods.put('updatePlacements', 0);
        }
        calledMethods.put('updatePlacements', calledMethods.get('updatePlacements') + 1);
    }

    public void clearState() {
        this.placement = null;
        this.maxInsuranceRequirementsByVendorIds = null;
        this.placements = null;
        this.dmlTracker = new SelectorUtils.DMLTracker();
        this.calledMethods = new Map<String, Integer>();
    }
}