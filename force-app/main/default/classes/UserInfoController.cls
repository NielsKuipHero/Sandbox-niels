public with sharing class UserInfoController {
    @AuraEnabled(cacheable=true)
    public static User getCurrentUser() {
        try {
            User currentUser = [SELECT Id, FirstName, Name, ContactId, Contact.FirstName 
                              FROM User 
                              WHERE Id = :UserInfo.getUserId()];
            String contactName = (currentUser.Contact != null) ? currentUser.Contact.FirstName : 'No Contact';
            System.debug('Current User Contact FirstName: ' + contactName);
            return currentUser;
        } catch (Exception e) {
            System.debug('Error getting user: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
}
}