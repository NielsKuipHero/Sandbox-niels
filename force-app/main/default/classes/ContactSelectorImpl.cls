public with sharing class ContactSelectorImpl implements ContactSelector {
    public ContactSelectorImpl() {}

    public Contact getContactByUserId(Id userId) {
        List<Contact> contacts = [
            SELECT Id, Name 
            FROM Contact
            WHERE Id IN (
                SELECT ContactId 
                FROM User WHERE 
                Id = :userId
            )
        ];

        return contacts.isEmpty() ? null : contacts[0];
    }

    public List<Contact> getContactsWithRelatedUser(Set<Id> contactIds) {
        return [
            SELECT Id, Related_user__c 
            FROM Contact WHERE Id IN :contactIds
            AND Related_user__c != null
        ];
    }

    public Contact getContactById(Id contactId){
        return [SELECT Id, Name, Email, Business_Central_Number__c, Business_Central_Id__c FROM Contact WHERE Id = :contactId];
    }

    public void updateContact(Contact contact){
        update contact;
    }

    public void updateContacts(List<Contact> contacts) {
        update contacts;
    }
}