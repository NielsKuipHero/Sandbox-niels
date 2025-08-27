public interface ContactSelector {
    Contact getContactByUserId(Id userId);
    List<Contact> getContactsWithRelatedUser(Set<Id> contactIds);
    Contact getContactById(Id contactId);
    void updateContact(Contact contact);
    void updateContacts(List<Contact> contacts);
}