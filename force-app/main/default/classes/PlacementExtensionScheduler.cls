public class PlacementExtensionScheduler implements Schedulable, Database.Batchable<sObject> {
    
    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 200);
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Query for placements where Start_date_extension__c is today
        return Database.getQueryLocator([
            SELECT Id, Name, Start_date_extension__c, Expected_end_date__c,
                   New_purchase_rate__c, New_sale_rate__c, Date_start_new_rates__c,
                   New_hero_premium_fee__c
            FROM Placement__c 
            WHERE Start_date_extension__c = TODAY
            AND Status__c != :PlacementConstants.endedStatus 
            AND Status__c != :PlacementConstants.cancelledStatus
        ]);
    }
    
    public void execute(Database.BatchableContext bc, List<Placement__c> placements) {
        if (placements.isEmpty()) {
            return;
        }
        
        Set<Id> placementIds = new Map<Id, Placement__c>(placements).keySet();
        
        Map<Id, List<Agreement__c>> nextAgreementsByPlacementId = findNextAgreements(placementIds);
        
        List<Placement__c> placementsToUpdate = new List<Placement__c>();
        
        for (Placement__c placement : placements) {
            List<Agreement__c> nextAgreements = nextAgreementsByPlacementId.get(placement.Id);
            
            AgreementDomain.ExtensionInfo extensionInfo = null;
            if (nextAgreements != null && !nextAgreements.isEmpty()) {
                extensionInfo = processNextAgreements(nextAgreements);
            }
            
            // Update placement with extension info (or clear if no extensions)
            Placement__c updatedPlacement = updatePlacementWithExtensionInfo(placement, extensionInfo);
            
            placementsToUpdate.add(updatedPlacement);
        }
        
        if (!placementsToUpdate.isEmpty()) {
            try {
                SelectorManager.getInstance().getPlacementSelector().updatePlacements(placementsToUpdate);
            } catch (Exception e) {
                System.debug('Error updating placements: ' + e.getMessage());
            }
        }
    }
    
    public void finish(Database.BatchableContext bc) {
    }
    
    @TestVisible
    private Map<Id, List<Agreement__c>> findNextAgreements(Set<Id> placementIds) {
        Map<Id, List<Agreement__c>> nextAgreementsByPlacementId = new Map<Id, List<Agreement__c>>();
        
        // Query for agreements that are extensions of existing agreements for these placements
        // Include agreements that start today or in the future
        List<Agreement__c> nextAgreements = [
            SELECT Id, Placement__c, Type__c, Rate__c, 
                    Start_date__c, Rate_before_offsets__c, Hero_premium_fee__c,
                    Start_date_extension__c, End_date__c, Extension_of__c,
                    Status__c
            FROM Agreement__c 
            WHERE Placement__c IN :placementIds
            AND Extension_of__c != null
            AND Start_date__c > TODAY
            ORDER BY Start_date__c ASC
        ];
        
        // Group agreements by placement
        for (Agreement__c agreement : nextAgreements) {
            if (!nextAgreementsByPlacementId.containsKey(agreement.Placement__c)) {
                nextAgreementsByPlacementId.put(agreement.Placement__c, new List<Agreement__c>());
            }
            nextAgreementsByPlacementId.get(agreement.Placement__c).add(agreement);
        }
        
        return nextAgreementsByPlacementId;
    }
    
    @TestVisible
    private AgreementDomain.ExtensionInfo processNextAgreements(List<Agreement__c> nextAgreements) {
        AgreementDomain.ExtensionInfo extensionInfo = new AgreementDomain.ExtensionInfo();
        
        for (Agreement__c agreement : nextAgreements) {
            AgreementConstants.AgreementType agreementType = AgreementConstants.TYPE_MAP.get(agreement.Type__c);
            AgreementDomain.processExtensionInfo(agreement, agreementType, extensionInfo);
        }
        
        return extensionInfo;
    }
    
    @TestVisible
    private Placement__c updatePlacementWithExtensionInfo(Placement__c placement, AgreementDomain.ExtensionInfo extensionInfo) {
         // Update current rates from the new rates
        if (placement.New_purchase_rate__c != null) {
            placement.Purchase_rate__c = placement.New_purchase_rate__c;
            placement.Hero_premium_fee__c = placement.New_hero_premium_fee__c;
        }
        if (placement.New_sale_rate__c != null) {
            placement.Sales_rate__c = placement.New_sale_rate__c;
        }
        
        if (extensionInfo != null && extensionInfo.startDateNewRates != null) {
            // Apply extension info from future agreements
            placement.Date_start_new_rates__c = extensionInfo.startDateNewRates;
            placement.Start_date_extension__c = extensionInfo.startDateNewRates;
            
            if (extensionInfo.newPurchaseRateSet) {
                placement.New_purchase_rate__c = extensionInfo.newPurchaseRate;
                placement.New_hero_premium_fee__c = extensionInfo.newHeroPremiumFee;
            }
            if (extensionInfo.newSalesRateSet) {
                placement.New_sale_rate__c = extensionInfo.newSalesRate;
            }
        } else {
            // Clear extension fields if no extensions exist
            placement.Date_start_new_rates__c = null;
            placement.New_purchase_rate__c = null;
            placement.New_sale_rate__c = null;
            placement.New_hero_premium_fee__c = null;
        }
        
        return placement;
    }
}