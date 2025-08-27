public with sharing class UserSelectorImpl implements UserSelector {
    public List<User> getUsersByContactIds(Set<Id> contactIds) {
        return [
            SELECT Id, ContactId
            FROM User
            WHERE ContactId IN :contactIds
            AND IsActive = true
        ];
    }
}