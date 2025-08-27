public with sharing class ContactSelectorImplMock implements ContactSelector, SelectorMock {
    private List<Contact> contacts;
    private Contact contact;
    public SelectorUtils.DMLTracker dmlTracker = new SelectorUtils.DMLTracker();
    public Map<String, Integer> calledMethods;

    @TestVisible
    public ContactSelectorImplMock() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
        calledMethods= new Map<String, Integer>();
    }

    public ContactSelectorImplMock(Contact contact) {
        this();
        this.contact = contact;
    }

    public ContactSelectorImplMock(List<Contact> contacts) {
        this();
        this.contacts = contacts;
    }

    public Contact getContactByUserId(Id userId) {
        return contacts[0];
    }

    public List<Contact> getContactsWithRelatedUser(Set<Id> contactIds) {
        List<Contact> contactsWithRelatedUser = new List<Contact>();
        for (Contact contact : contacts) {
            if (contact.Related_user__c != null && contactIds.contains(contact.Id)) {
                contactsWithRelatedUser.add(contact);
            }
        }
        return contactsWithRelatedUser;
    }

    public Contact getContactById(Id contactId){
        return contact;
    }

    public void updateContact(Contact contact) {
        if(!calledMethods.containsKey('updateContact')){
            calledMethods.put('updateContact', 0);
        }
        calledMethods.put('updateContact', calledMethods.get('updateContact') + 1);
        dmlTracker.recordsUpdated += 1;
    }

    public void updateContacts(List<Contact> contacts) {
        if(!calledMethods.containsKey('updateContacts')){
            calledMethods.put('updateContacts', 0);
        }
        calledMethods.put('updateContacts', calledMethods.get('updateContacts') + 1);
        dmlTracker.recordsUpdated += contacts.size();
    }

    public void clearState() {
        dmlTracker = new SelectorUtils.DMLTracker();
    }
}