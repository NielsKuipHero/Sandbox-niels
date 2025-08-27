public with sharing class VendorActivationController {
    public VendorActivationController() {

    }

    @AuraEnabled
    public static void activateVendor(Id vendorId) {
        PortalActivationService portalActivationService = PlacementServiceManager.getInstance().getPortalActivationService();
        portalActivationService.activateVendors(new Set<Id>{vendorId});
    }
}