public with sharing class ContactDomain {
    List<Contact> newContacts;
    List<Contact> oldContacts;
    Map<Id, Contact> newContactsMap;
    Map<Id, Contact> oldContactsMap;

    public ContactDomain(List<Contact> newContacts) {
        this.newContacts = newContacts;
    }

    public ContactDomain(Map<Id, Contact> oldContactsMap, Map<Id, Contact> newContactsMap) {
        this.oldContactsMap = oldContactsMap;
        this.newContactsMap = newContactsMap;
    }

    public class ProcessingResult {
        public List<Contact> contactsWithUserSet;
        public Set<Id> contactIdsToSync;

        public ProcessingResult() {
            this.contactsWithUserSet = new List<Contact>();
            this.contactIdsToSync = new Set<Id>();
        }
    }

    public ProcessingResult handleAfterInsert() {
        ProcessingResult result = new ProcessingResult();

        for (Contact c : this.newContacts) {
            if (c.Related_user__c != null) {
                result.contactsWithUserSet.add(c);
            }
        }

        return result;
    }

    public ProcessingResult handleAfterUpdate() {
        ProcessingResult result = new ProcessingResult();
        
        for (Id contactId : this.newContactsMap.keySet()) {
            Contact oldContact = this.oldContactsMap.get(contactId);
            Contact newContact = this.newContactsMap.get(contactId);
            
            if (userWasSet(oldContact, newContact)) {
                result.contactsWithUserSet.add(newContact);
            }
            
            if (hasBusinessCentralFieldsChanged(newContact, oldContact)) {
                result.contactIdsToSync.add(newContact.Id);
            }
        }

        return result;
    }

    /* Helpers */
    private Boolean userWasSet(Contact oldContact, Contact newContact) {
        return oldContact.Related_user__c == null && newContact.Related_user__c != null;
    }

    private Boolean hasBusinessCentralFieldsChanged(Contact newContact, Contact oldContact) {
        return newContact.FirstName != oldContact.FirstName ||
               newContact.LastName != oldContact.LastName ||
               newContact.Email != oldContact.Email;
    }

    /* Setters */

    public static List<Contact> setTimesheetAccess(Set<Id> contactIds) {
        List<Contact> contactsToUpdate = new List<Contact>();
        for (Id contactId : contactIds) {
            contactsToUpdate.add(new Contact(Id = contactId, Timesheet_registration_access__c = true));
        }
        return contactsToUpdate;
    }

    public static Contact setRelatedUser(Id contactId, Id userId) {
        Contact c = new Contact(Id = contactId, Related_user__c = userId);
        return c;
    }
}