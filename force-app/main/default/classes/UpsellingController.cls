public without sharing class UpsellingController {

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getInitData() {
        Map<String, Object> result = new Map<String, Object>();

        // Resolve current user's contact
        List<User> users = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        Id contactId = users.isEmpty() ? null : users[0].ContactId;

        // Placements not yet marked for Hero premium (mirrors flow filter)
        List<Placement__c> placements = new List<Placement__c>();
        if (contactId != null) {
            placements = [
                SELECT Id, Display_name__c, Professional_name__c
                FROM Placement__c
                WHERE Vendor_contact__c = :contactId
                AND Hero_premium__c = null
            ];
        }

        List<Premium_bundle__c> bundles = [
            SELECT Id, Description__c, Sort_order__c, Is_make_your_own_choice_bundle__c, Discount__c, Highlight__c
            FROM Premium_bundle__c
            WHERE Is_active__c = true
            ORDER BY Sort_order__c ASC
        ];

        List<Premium_service__c> services = [
            SELECT Id, Name, Description__c, Price__c, Type__c, Sort_order__c
            FROM Premium_service__c
            WHERE Is_active__c = true
            AND Type__c != 'Discount'
            ORDER BY Sort_order__c ASC
        ];

        List<Premium_bundle_service__c> bundleServices = new List<Premium_bundle_service__c>();
        if (!bundles.isEmpty()) {
            Set<Id> bundleIds = new Set<Id>();
            for (Premium_bundle__c b : bundles) bundleIds.add(b.Id);

            bundleServices = [
                SELECT Id, Premium_bundle__c, Premium_service__c
                FROM Premium_bundle_service__c
                WHERE Premium_bundle__c IN :bundleIds
            ];
        }

        List<Premium_service__c> discountServices = [
            SELECT Id
            FROM Premium_service__c
            WHERE Type__c = 'Discount'
            LIMIT 1
        ];

        result.put('placements', placements);
        result.put('bundles', bundles);
        result.put('services', services);
        result.put('bundleServices', bundleServices);
        result.put('discountServiceId', discountServices.isEmpty() ? null : discountServices[0].Id);

        return result;
    }

    @AuraEnabled
    public static Map<String, Object> saveSelections(List<Id> placementIds, Id selectedBundleId, List<Id> selectedServiceIds, String interest) {
        Map<String, Object> result = new Map<String, Object>();
        result.put('success', true);
        result.put('createdCount', 0);
        result.put('updatedPlacements', 0);
        result.put('totalPrice', 0);

        if (placementIds == null || placementIds.isEmpty()) {
            throw new AuraHandledException('At least one placement must be selected');
        }

        List<Placement__c> placementsToUpdate = new List<Placement__c>();

        if (interest == 'NOT_INTERESTED') {
            for (Id placementId : placementIds) {
                placementsToUpdate.add(new Placement__c(Id = placementId, Hero_premium__c = 'Not interested'));
            }
            if (!placementsToUpdate.isEmpty()) {
                update placementsToUpdate;
                result.put('updatedPlacements', placementsToUpdate.size());
            }
            result.put('message', 'Interest recorded: no interest in premium services.');
            return result;
        }

        // INTERESTED branch
        Set<Id> serviceIdSet = selectedServiceIds != null ? new Set<Id>(selectedServiceIds) : new Set<Id>();
        if (serviceIdSet.isEmpty()) {
            throw new AuraHandledException('No services selected');
        }

        Map<Id, Premium_service__c> servicesById = new Map<Id, Premium_service__c>([
            SELECT Id, Name, Price__c
            FROM Premium_service__c
            WHERE Id IN :serviceIdSet
        ]);

        List<Placement_premium_services__c> toInsert = new List<Placement_premium_services__c>();
        Decimal totalPrice = 0;
        
        for (Id placementId : placementIds) {
            for (Id serviceId : serviceIdSet) {
                Premium_service__c s = servicesById.get(serviceId);
                toInsert.add(new Placement_premium_services__c(
                    Placement__c = placementId,
                    Premium_service__c = serviceId,
                    Name = s?.Name,
                    Price__c = s?.Price__c,
                    Premium_bundle__c = selectedBundleId
                ));
                if (s?.Price__c != null) {
                    totalPrice += s.Price__c;
                }
            }
        }

        // Apply bundle discount as negative line per placement if applicable
        if (selectedBundleId != null) {
            Premium_bundle__c bundle = [SELECT Id, Discount__c FROM Premium_bundle__c WHERE Id = :selectedBundleId LIMIT 1];
            Premium_service__c discountService = [SELECT Id FROM Premium_service__c WHERE Type__c = 'Discount' LIMIT 1];
            if (bundle?.Discount__c != null && bundle.Discount__c != 0 && discountService != null) {
                for (Id placementId : placementIds) {
                    toInsert.add(new Placement_premium_services__c(
                        Placement__c = placementId,
                        Premium_service__c = discountService.Id,
                        Name = 'Discount',
                        Price__c = 0 - bundle.Discount__c,
                        Premium_bundle__c = selectedBundleId
                    ));
                }
                totalPrice -= bundle.Discount__c;
            }
        }

        if (!toInsert.isEmpty()) {
            insert toInsert;
            result.put('createdCount', toInsert.size());
        }

        placementsToUpdate.clear();
        for (Id placementId : placementIds) {
            placementsToUpdate.add(new Placement__c(Id = placementId, Hero_premium__c = 'Services purchased'));
        }
        if (!placementsToUpdate.isEmpty()) {
            update placementsToUpdate;
            result.put('updatedPlacements', placementsToUpdate.size());
        }

        result.put('totalPrice', totalPrice);

        // Optional: keep Hero_premium_services__c picklist mapping up-to-date via existing service
        try {
            PlacementPremiumServicesService svc = new PlacementPremiumServicesService(
                new PlacementPremiumServiceSelectorImpl(),
                new PlacementSelectorImpl()
            );
            svc.updatePlacementHeroPremiumServices(new Set<Id>(placementIds));
        } catch (Exception e) {
            // do not fail the transaction for this enrichment
        }

        result.put('message', 'Premium services saved.');
        return result;
    }
}