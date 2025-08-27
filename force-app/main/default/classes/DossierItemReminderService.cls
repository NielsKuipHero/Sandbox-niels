public with sharing class DossierItemReminderService {
    private DossierItemSelector dossierItemSelector;
    private DossierEmailService dossierEmailService;
    private PortalSelector portalSelector;

    @TestVisible
    private static final Integer DAYS_TO_REMIND = 3;

    @TestVisible
    private class ReminderExceptions {
        private Set<Id> accountsToExclude;
        private Set<Id> contactsToExclude;

        public ReminderExceptions() {
            this.accountsToExclude = new Set<Id>();
            this.contactsToExclude = new Set<Id>();
        }

        public void add(Dossier_item_reminder_exception__c reminderException) {
            if (reminderException.Assigned_to_account__c != null) {
                this.accountsToExclude.add(reminderException.Assigned_to_account__c);
            }
            if (reminderException.Assigned_to_contact__c != null) {
                this.contactsToExclude.add(reminderException.Assigned_to_contact__c);
            }
        }

        public Set<Id> getAccountsToExclude() {
            return this.accountsToExclude;
        }

        public Set<Id> getContactsToExclude() {
            return this.contactsToExclude;
        }
    }

    @TestVisible
    private class ReminderContact {
        private Set<Id> accountContactIds;
        private Set<Id> contactIds;

        public ReminderContact(Set<Id> accountContactIds, Set<Id> contactIds) {
            this.accountContactIds = accountContactIds;
            this.contactIds = contactIds;
        }

        public void removeAccountContacts(Set<Id> accountContactIds) {
            this.accountContactIds.removeAll(accountContactIds);
        }

        public void removeContacts(Set<Id> contactIds) {
            this.contactIds.removeAll(contactIds);
        }

        public Set<Id> getContactsToRemind() {
            return this.contactIds;
        }

        public Set<Id> getVendorContactsToRemind() {
            return this.accountContactIds;
        }
    }


    public DossierItemReminderService(DossierItemSelector dossierItemSelector, 
    DossierEmailService dossierEmailService, PortalSelector portalSelector) {
        this.dossierItemSelector = dossierItemSelector;
        this.dossierEmailService = dossierEmailService;
        this.portalSelector = portalSelector;
    }

    @TestVisible
    private DossierItemReminderService(DossierItemSelector dossierItemSelector, 
    PortalSelector portalSelector) {
        this.dossierItemSelector = dossierItemSelector;
        this.dossierEmailService = null;
        this.portalSelector = portalSelector;
    }

    @TestVisible
    private DossierItemReminderService(DossierItemSelector dossierItemSelector) {
        this(dossierItemSelector, null);
    }

    public void sendReminders() {
        List<Dossier_item__c> dossierItems = getDossierItemsToRemind();
        Set<Id> accountContactIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();

        for (Dossier_item__c dossierItem : dossierItems) {
            if (dossierItem.Assigned_to_account__c != null) {
                accountContactIds.add(dossierItem.Assigned_to_account__r.Point_of_contact_contracting__c);
            }
            if (dossierItem.Assigned_to__c != null) {
                contactIds.add(dossierItem.Assigned_to__c);
            }
        }

        ReminderContact reminderContact = getContactsToRemind(accountContactIds, contactIds);

        this.dossierEmailService.sendDossierItemReminderEmail(reminderContact.getContactsToRemind(), reminderContact.getVendorContactsToRemind());
    }

    @TestVisible
    private List<Dossier_item__c> getDossierItemsToRemind() {

        List<Dossier_item__c> dossierItems = dossierItemSelector.getDossierItemsForReminders(
            DAYS_TO_REMIND
        );

        
        return dossierItems;
    }

    @TestVisible
    private ReminderExceptions getReminderExceptions() {
        List<Dossier_item_reminder_exception__c> dontRemindList = dossierItemSelector.getActiveDossierItemReminderExceptions();
        ReminderExceptions reminderExceptions = new ReminderExceptions();
        
        for (Dossier_item_reminder_exception__c reminderException : dontRemindList) {
            reminderExceptions.add(reminderException);
        }

        return reminderExceptions;
    }

    @TestVisible
    private ReminderContact getContactsToRemind(Set<Id> assignedToAccountContactIds, Set<Id> assignedToContactIds) {
        ReminderExceptions reminderExceptions = getReminderExceptions();
        Set<Id> activePortalContacts = portalSelector.getActivePortalContactIds(PortalConstants.HERO_PORTAL_SITE_NAME);

        Set<Id> accountContactIdsToRemind = new Set<Id>();
        Set<Id> contactIdsToRemind = new Set<Id>();

        for (Id accountContactId : assignedToAccountContactIds) {
            if (!reminderExceptions.getAccountsToExclude().contains(accountContactId)) {
                accountContactIdsToRemind.add(accountContactId);
            }
        }

        for (Id contactId : assignedToContactIds) {
            if (!reminderExceptions.getContactsToExclude().contains(contactId)
            && activePortalContacts.contains(contactId)) {
                contactIdsToRemind.add(contactId);
            }
        }

        return new ReminderContact(accountContactIdsToRemind, contactIdsToRemind);
    }
}