public interface UserSelector {
    List<User> getUsersByContactIds(Set<Id> contactIds);
}