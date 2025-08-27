public with sharing class PlacementService {
    public static list<Placement__c> getPlacementsForContact (Id contactId){
        System.debug('getPlacementsForContact');
        System.debug('contactId: ' + contactId);

        PlacementSelectorImpl placementSelector = new PlacementSelectorImpl();
        System.debug('gonna return placements from getPlacementsForContact(): ' + placementSelector.getPlacementsByProfessionalId(contactId));
        return placementSelector.getPlacementsByProfessionalId(contactId);
    }
}