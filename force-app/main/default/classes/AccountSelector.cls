public interface AccountSelector {
    Account getAccountById(Id accountId);
    Account getVendorById(Id accountId);
    Map<Id, Account> getAccountsByIds(Set<Id> accountIds, Set<String> fields);
    void updateAccount(Account account);
    void updateAccounts(List<Account> accounts);
}