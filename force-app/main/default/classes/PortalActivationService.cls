public with sharing class PortalActivationService {
    private PlacementSelector placementSelector;
    private AccountSelector accountSelector;
    private ContactSelector contactSelector;
    private UserSelector userSelector;
    private PortalSelector portalSelector;

    private static Set<Id> queuedContactIds = new Set<Id>();

    public PortalActivationService(PlacementSelector placementSelector, AccountSelector accountSelector, 
    ContactSelector contactSelector, UserSelector userSelector, PortalSelector portalSelector) {
        this.placementSelector = placementSelector;
        this.accountSelector = accountSelector;
        this.contactSelector = contactSelector;
        this.userSelector = userSelector;
        this.portalSelector = portalSelector;
    }

    public void activateVendors(Set<Id> vendorIds) {
        if (!(vendorIds == null || vendorIds.isEmpty())) {
            updateVendors(vendorIds); // This also triggers sending of welcome email
            List<Placement__c> placements = placementSelector.getActiveAndNewPlacementsByVendorIds(vendorIds);

            Set<Id> vendorContactIds = DeveloperUtils.getIdFieldSet(placements, 'Vendor_contact__c');
            vendorContactIds.remove(null);

            activateVendorContacts(vendorContactIds);
        }
    }

    public void activateHiringManagers(Set<Id> hiringManagerIds) {
        if (!(hiringManagerIds == null || hiringManagerIds.isEmpty())) {
            activateContacts(new Map<String, Set<Id>>{
                'Hiring_Manager' => hiringManagerIds
            });
        }
    }

    public void activateProfessionals(Set<Id> professionalIds) {
        if (!(professionalIds == null || professionalIds.isEmpty())) {
            activateContacts(new Map<String, Set<Id>>{
                'Professional' => professionalIds
            });
        }
    }

    public void activateVendorContacts(Set<Id> vendorIds) {
        if (!(vendorIds == null || vendorIds.isEmpty())) {
            activateContacts(new Map<String, Set<Id>>{
                'Vendor_Contact' => vendorIds
            });
        }
    }

    @TestVisible
    private void updateVendors(Set<Id> vendorIds) {
        List<Account> accounts = new List<Account>();
        for (Id vendorId : vendorIds) {
            Account account = new Account();
            account.Id = vendorId;
            account.Active_in_portal__c = true;
            accounts.add(account);
        }

        if (!accounts.isEmpty()) {
            accountSelector.updateAccounts(accounts);
        }
    }

    @TestVisible
    private void activateContacts(Map<String, Set<Id>> contactIdsByType) {
        Set<Id> allContactIds = new Set<Id>();
        for (Set<Id> contactIds : contactIdsByType.values()) {
            allContactIds.addAll(contactIds);
        }

        Set<Id> contactsWithRelatedUser = new Map<Id, Contact>(this.contactSelector.getContactsWithRelatedUser(allContactIds)).keySet();
        if (!(contactIdsByType == null || contactIdsByType.isEmpty())) {
            for (String type : contactIdsByType.keySet()) {
                Set<Id> contactIds = contactIdsByType.get(type);
                for (Id contactId : contactIds) {
                    System.debug('contactId: ' + contactId);
                    System.debug('contactsWithRelatedUser: ' + contactsWithRelatedUser);
                    System.debug('queuedContactIds: ' + queuedContactIds);
                    if (!contactsWithRelatedUser.contains(contactId) && !queuedContactIds.contains(contactId)) {
                        queuedContactIds.add(contactId);
                        UserProvisioningQueueable queueable = new UserProvisioningQueueable(contactId, type);
                        System.enqueueJob(queueable);
                    }
                }
            }
        }
    }
}