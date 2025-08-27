public with sharing class AccountSelectorImplMock implements AccountSelector, SelectorMock {
    private Account account;
    private List<Account> accounts;
    private Map<Id, Account> accountsById;
    public SelectorUtils.DMLTracker dmlTracker;
    public Map<String, Integer> calledMethods;

    public AccountSelectorImplMock() {
        this.dmlTracker = new SelectorUtils.DMLTracker();
        calledMethods= new Map<String, Integer>();
    }

    public AccountSelectorImplMock(Account account) {
        this();
        this.account = account;
    }

    public AccountSelectorImplMock(Map<Id, Account> accountsById) {
        this();
        this.accountsById = accountsById;
    }

    public AccountSelectorImplMock(List<Account> accounts) {
        this();
        this.accounts = accounts;
        this.accountsById = new Map<Id, Account>();

        for (Account account : accounts) {
            accountsById.put(account.Id, account);
        }
    }

    public Account getAccountById(Id accountId){
        return account;
    }

    public Account getVendorById(Id accountId){
        return account;
    }

    public Map<Id, Account> getAccountsByIds(Set<Id> accountIds, Set<String> fields){
        return accountsById;
    }

    public void updateAccounts(List<Account> accounts){
        this.dmlTracker.recordsUpdated += accounts.size();
        if(!calledMethods.containsKey('updateAccounts')){
            calledMethods.put('updateAccounts', 0);
        }
        calledMethods.put('updateAccounts', calledMethods.get('updateAccounts') + 1);
    }

    public void updateAccount(Account account){
        this.dmlTracker.recordsUpdated += 1;
        if(!calledMethods.containsKey('updateAccount')){
            calledMethods.put('updateAccount', 0);
        }
        calledMethods.put('updateAccount', calledMethods.get('updateAccount') + 1);
    }

    public void clearState() {
        this.account = null;
        this.accounts = null;
        this.accountsById = null;
        this.dmlTracker = new SelectorUtils.DMLTracker();
    }
}