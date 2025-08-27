public with sharing class UserSelectorImplMock implements UserSelector, SelectorMock {
    List<User> users;

    public UserSelectorImplMock(List<User> users) {
        this.users = users;
    }

    public List<User> getUsersByContactIds(Set<Id> contactIds) {
        List<User> result = new List<User>();
        for (User user : this.users) {
            if (contactIds.contains(user.ContactId)) {
                result.add(user);
            }
        }

        return result;
    }

    public void clearState() {
        this.users = new List<User>();
    }
}