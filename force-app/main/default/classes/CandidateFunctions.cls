public without sharing class CandidateFunctions {
    public class ContactCreationResult {
        @AuraEnabled
        public Boolean isSuccess { get; set; }
        @AuraEnabled
        public String errorMessage { get; set; }
        @AuraEnabled
        public Boolean hasDuplicates { get; set; }
        @AuraEnabled
        public List<Contact> duplicateContacts { get; set; }

        public ContactCreationResult() {
            this.isSuccess = false;
            this.errorMessage = '';
        }
    }

    @AuraEnabled
    public static ContactCreationResult createProfessionalPortalUserFromCandidate(Id candidateId) {
        cxsrec__cxsCandidate__c candidate = getCandidate(candidateId);
        Contact contact = createContactFromCandidate(candidate);
        List<Contact> duplicateContacts = getDuplicateContacts(contact);

        ContactCreationResult result = new ContactCreationResult();
        result.hasDuplicates = duplicateContacts.size() > 0;
        result.duplicateContacts = duplicateContacts;

        if (duplicateContacts.size() == 0) {
            Database.SaveResult saveResult = Database.insert(contact, false);
            if (!saveResult.isSuccess()) {
                result.errorMessage = 'Failed to create contact: ' + saveResult.getErrors()[0].getMessage();
            }
            else {
                result.isSuccess = true;
                updateCandidate(candidateId, contact.Id);
                createUser(contact);
            }
        }

        return result;
    }

    private static cxsrec__cxsCandidate__c getCandidate(Id candidateId) {
        return [
            SELECT Id, cxsrec__First_name__c, cxsrec__Last_name__c, cxsrec__Last_name_prefix__c, 
            cxsrec__Account__c, cxsrec__E_mail_address__c
            FROM cxsrec__cxsCandidate__c 
            WHERE Id = :candidateId
        ];
    }

    private static Contact getContact(Id contactId) {
        return [SELECT Id, AccountId, FirstName, LastName, Email FROM Contact WHERE Id = :contactId];
    }

    private static Contact createContactFromCandidate(cxsrec__cxsCandidate__c candidate) {
        Account acc = getZZPPortalAccount();
        
        if (acc == null) {
            throw new AuraHandledException('Cannot create user, no account found.');
        }
        Contact contact = new Contact();
        contact.AccountId = acc.Id;
        contact.FirstName = candidate.cxsrec__First_name__c;
        contact.LastName = String.isNotBlank(candidate.cxsrec__Last_name_prefix__c) ? candidate.cxsrec__Last_name_prefix__c + ' ' + candidate.cxsrec__Last_name__c : candidate.cxsrec__Last_name__c;
        contact.Email = candidate.cxsrec__E_mail_address__c;
        contact.cxsrec__Candidate__c = candidate.Id;

        return contact;
    }

    @TestVisible
    private static List<Contact> getDuplicateContacts(Contact contact) {
        List<Contact> duplicateContacts = new List<Contact>();
        Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(new List<Contact>{contact});
        
        for (Datacloud.FindDuplicatesResult findDupeResult : results) {
            for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) {
                for (Datacloud.MatchResult matchResult : dupeResult.getMatchResults()) {
                    for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
                        duplicateContacts.add((Contact)matchRecord.getRecord());
                    }
                }
            }
        }
        return duplicateContacts;
    }

    private static void updateCandidate(Id candidateId, Id contactId) {
        cxsrec__cxsCandidate__c candidateToUpdate = new cxsrec__cxsCandidate__c();
        candidateToUpdate.Id = candidateId;
        candidateToUpdate.cxsrec__Contact__c = contactId;
        update candidateToUpdate;
    }

    private static void createUser(Contact contact) {
        List<User> users = UserFunctions.createProfessionalUserFromContact(new List<Contact>{contact});

        System.enqueueJob(new CreateUserQueueable(users));
    }

    private static Account getZZPPortalAccount() {
        return [SELECT Id FROM Account WHERE Name = 'ZZP Portaal gebruikers account'];
    }
}