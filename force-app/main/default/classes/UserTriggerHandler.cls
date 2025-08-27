public class UserTriggerHandler {
    private TriggerOperation operation;
    private List<User> newUsers;
    private List<User> oldUsers;
    private Map<Id, User> newUserMap;
    private Map<Id, User> oldUserMap;

    public UserTriggerHandler(TriggerOperation operation, List<User> newUsers, List<User> oldUsers, Map<Id, User> newUserMap, Map<Id, User> oldUserMap) {
        this.operation = operation;
        this.newUsers = newUsers;
        this.oldUsers = oldUsers;
        this.newUserMap = newUserMap;
        this.oldUserMap = oldUserMap;
    }

    public void execute() {
        switch on operation {
            when AFTER_INSERT {
                this.handleAfterInsert();
            }
        }
    }

    private void handleAfterInsert() {
        List<Id> contactIds = new List<Id>();
        List<Id> userIds = new List<Id>();

        for (User u : this.newUsers) {
            if (!String.isBlank(u.ContactId)) {
                contactIds.add(u.ContactId);
                userIds.add(u.Id);
            }
        }

        if (!contactIds.isEmpty()) {
            updateContactWithUserId(contactIds, userIds);
        }
    }
    
    @Future 
    private static void updateContactWithUserId(List<Id> contactIds, List<Id> userIds) {
        List<Contact> contactsToUpdate = new List<Contact>();

        for (Integer i = 0; i < contactIds.size(); i++) {
            Contact updatedContact = ContactDomain.setRelatedUser(contactIds[i], userIds[i]);
            contactsToUpdate.add(updatedContact);
        }

        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }

    // private void assignPermissionsAndGroups() {
    //     System.enqueueJob(new AssignPermissionsAndGroupsQueueable(this.newUsers));
    // }

    // private void updateRelatedCandidates() {
    //     Set<Id> contactIds = new Set<Id>();
    //     List<User> users = [SELECT Id, ContactId, Profile.Name FROM User WHERE Id IN :this.newUsers];

    //     for (User u : users) {
    //         if (!String.isBlank(u.ContactId) && u.Profile.Name.toLowerCase().contains('professional')) {
    //             contactIds.add(u.ContactId);
    //         }
    //     }

    //     List<cxsrec__cxsCandidate__c> candidates = [SELECT Id, cxsrec__Contact__c FROM cxsrec__cxsCandidate__c WHERE cxsrec__Contact__c IN :contactIds];
    //     for (cxsrec__cxsCandidate__c c : candidates) {
    //         c.Has_access_to_portal__c = true;
    //     }

    //     update candidates;
    // }
}