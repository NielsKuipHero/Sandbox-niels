public with sharing class AccountSelectorImpl implements AccountSelector{
    public AccountSelectorImpl() {
    }

    public Account getAccountById(Id accountId){
        return [SELECT Id, Name, BillingCity, BillingCountry, BillingPostalCode, BillingStreet, Customer_business_central_id__c, 
                    Customer_business_central_number__c, Vendor_business_central_id__c, Vendor_business_central_number__c, CoC_number__c, VAT_registration_number__c, 
                    Bank_account_number__c, E_mail_selfbilling__c, G_account__c, G_account_percentage__c, NEN_Code__c, Vendor_type__c FROM Account WHERE Id = :accountId];
    }

    public Account getVendorById(Id accountId){
        return [SELECT Id FROM Account WHERE Id = :accountId];
    }

    public Map<Id, Account> getAccountsByIds(Set<Id> accountIds, Set<String> fields){
        String query = 'SELECT ' + String.join(fields, ',') + ' FROM Account WHERE Id IN :accountIds';
        return new Map<Id, Account>((List<Account>)Database.query(query));
    }

    public void updateAccount(Account account){
        update account;
    }

    public void updateAccounts(List<Account> accounts){
        update accounts;
    }
}