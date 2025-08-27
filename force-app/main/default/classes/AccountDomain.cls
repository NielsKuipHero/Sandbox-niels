public with sharing class AccountDomain {

	private AccountSelector accountSelector;
	private List<Account> accounts;
	private Map<Id, Account> accountsById;
	private List<Account> oldAccounts;
	private Map<Id, Account> oldAccountsById;
	private List<Account> newAccounts;
	private Map<Id, Account> newAccountsById;
	private Set<Id> accountIds;

	public class AccountDomainException extends Exception {}

	private AccountDomain(AccountSelector accountSelector) {
		this.accountSelector = accountSelector;
	}

	public AccountDomain(Set<Id> accountIds, AccountSelector accountSelector) {
		this(accountSelector);
		this.accountIds = accountIds;
	}

	public AccountDomain(List<Account> accounts, AccountSelector accountSelector) {
		this(accountSelector);
		this.accounts = accounts;
		this.accountsById = new Map<Id, Account>(accounts);
	}

	public AccountDomain(List<Account> oldList, Map<Id, Account> oldMap, List<Account> newList, Map<Id, Account> newMap, AccountSelector accountSelector) {
		this(accountSelector);
		this.oldAccounts = oldList;
		this.newAccounts = newList;
		this.oldAccountsById = oldMap;
		this.newAccountsById = newMap;
	}

	public Map<Id, Account> getAccountsWithInheritance(Set<String> fields) {
		if (this.accountIds.isEmpty() || this.accountIds == null) {
			return new Map<Id, Account>();
		}

		Map<Id, Account> result = accountSelector.getAccountsByIds(this.accountIds, fields);

		Set<String> commonFields = DeveloperUtils.getCommonElements(fields, new Set<String>(AccountConstants.accountSpecificFieldNames));

        if (commonFields.size() > 0) {
			Map<Id, Account> allQueriedAccounts = getAllAccountsInHierarchies();
            Map<Id, Account> inheritedFields = accumulateFieldsFromHierarchies(allQueriedAccounts);
            result = combineAccountValues(result, inheritedFields, commonFields);
        }

		return result;
	}

    private Map<Id, Account> combineAccountValues(Map<Id, Account> accounts, Map<Id, Account> inheritedFields, Set<String> commonFields) {
        Map<Id, Account> combinedAccounts = new Map<Id, Account>();

        for (Id accountId : accounts.keySet()) {
            Account account = accounts.get(accountId);
            Account inheritedAccount = inheritedFields.get(accountId);

            if (inheritedAccount != null) {
                for (String field : commonFields) {
                    account.put(field, inheritedAccount.get(field));
                }
            }

            combinedAccounts.put(accountId, account);
        }

        return combinedAccounts;
    }

	public Map<Id, Account> getAccountsFromHierarchy() {
		Map<Id, Account> allQueriedAccounts = getAllAccountsInHierarchies();
		return accumulateFieldsFromHierarchies(allQueriedAccounts);
	}

	/* ------------- BATCH PROCESSING CLASSES ------------- */
	public class ProcessingResult {
		public List<Account> vendorAccounts = new List<Account>();
		public List<Account> portalActivatedAccounts = new List<Account>();
		public Map<Id, Id> assignToPointOfContactByAccountId = new Map<Id, Id>();
		public Set<Id> vendorIdsToSync = new Set<Id>();
		public Set<Id> customerIdsToSync = new Set<Id>();
		
	}

	public ProcessingResult processAccountsAfterInsert() {
		ProcessingResult result = new ProcessingResult();

		for (Account account : this.newAccounts) {
			if (account.Is_a_vendor__c) {
				result.vendorAccounts.add(account);
			}
		}

		return result;
	}

	public ProcessingResult processAccountsAfterUpdate() {
		ProcessingResult result = new ProcessingResult();

		for (Id accountId : this.newAccountsById.keySet()) {
			Account newAccount = this.newAccountsById.get(accountId);
			Account oldAccount = this.oldAccountsById.get(accountId);

			if (newAccount.Active_in_portal__c && !oldAccount.Active_in_portal__c) {
				Boolean pointOfContactSet = validateAccountPointOfContactContractingSet(newAccount);
				if (pointOfContactSet) {
					result.portalActivatedAccounts.add(newAccount);
				}
			}

			if (newAccount.Point_of_contact_contracting__c != oldAccount.Point_of_contact_contracting__c) {
				result.assignToPointOfContactByAccountId.put(newAccount.Id, newAccount.Point_of_contact_contracting__c);
			}

			// Business Central synchronization logic
			Boolean vendorFieldsChanged = hasVendorFieldsChanged(newAccount, oldAccount);
			Boolean customerFieldsChanged = hasCustomerFieldsChanged(newAccount, oldAccount);
			
			if (vendorFieldsChanged && String.isNotBlank(newAccount.Vendor_business_central_number__c)) {
				result.vendorIdsToSync.add(newAccount.Id);
			} else if (customerFieldsChanged && String.isNotBlank(newAccount.Customer_business_central_number__c)) {
				result.customerIdsToSync.add(newAccount.Id);
			}
		}

		return result;
	}

	/* ------------- VALIDATION METHODS ------------- */

	@TestVisible
	private Boolean validateAccountPointOfContactContractingSet(Account account) {
		if (account.Point_of_contact_contracting__c == null) {
			account.addError('Account point of contact contracting is required');
			return false;
		}
		return true;
	}

	/* ------------- HELPER METHODS ------------- */

	@TestVisible
	private Map<Id, Account> getAllAccountsInHierarchies() {
		Map<Id, Account> allQueriedAccounts = new Map<Id, Account>();
		Set<Id> accountsToProcess = new Set<Id>(this.accountIds);
		
		while (!accountsToProcess.isEmpty()) {
			Set<String> fieldsToQuery = new Set<String>(AccountConstants.accountSpecificFieldNames);
			fieldsToQuery.add('ParentId');
			Map<Id, Account> currentAccounts = accountSelector.getAccountsByIds(accountsToProcess, fieldsToQuery);
			allQueriedAccounts.putAll(currentAccounts);
			
			accountsToProcess = new Set<Id>();
			for (Account acc : currentAccounts.values()) {
				if (acc.ParentId != null && !allQueriedAccounts.containsKey(acc.ParentId)) {
					accountsToProcess.add(acc.ParentId);
				}
			}
		}
		
		return allQueriedAccounts;
	}

	/**
	 * Checks if any vendor-related Business Central fields have changed
	 */
	@TestVisible
	private Boolean hasVendorFieldsChanged(Account newAccount, Account oldAccount) {
		Set<String> vendorFields = new Set<String>{
			'Name', 'BillingCity', 'BillingCountry', 'BillingPostalCode', 'BillingStreet',
			'Vendor_business_central_number__c', 'Vendor_type__c', 'NEN_code__c',
			'G_account_percentage__c', 'E_mail_selfbilling__c', 'Bank_account_number__c',
			'G_account__c', 'CoC_number__c', 'VAT_registration_number__c'
		};
		
		return hasFieldsChanged(newAccount, oldAccount, vendorFields);
	}

	/**
	 * Checks if any customer-related Business Central fields have changed
	 */
	@TestVisible
	private Boolean hasCustomerFieldsChanged(Account newAccount, Account oldAccount) {
		Set<String> customerFields = new Set<String>{
			'Name', 'BillingCity', 'BillingCountry', 'BillingPostalCode', 'BillingStreet',
			'Customer_business_central_number__c', 'CoC_number__c', 'VAT_registration_number__c'
		};
		
		return hasFieldsChanged(newAccount, oldAccount, customerFields);
	}

	/**
	 * Helper method to check if any of the specified fields have changed between old and new records
	 */
	@TestVisible
	private Boolean hasFieldsChanged(Account newRecord, Account oldRecord, Set<String> fieldsToCheck) {
		for (String fieldName : fieldsToCheck) {
			if (newRecord.get(fieldName) != oldRecord.get(fieldName)) {
				return true;
			}
		}
		return false;
	}

	@TestVisible
	private Map<Id, Account> accumulateFieldsFromHierarchies(Map<Id, Account> allQueriedAccounts) {
		Map<Id, Account> resultById = new Map<Id, Account>();
		
		for (Id accountId : this.accountIds) {
			Account resultAccount = new Account(Id = accountId);
			Set<Id> processedAccounts = new Set<Id>();
			Set<String> populatedFields = new Set<String>();
			
			Id currentId = accountId;
			while (currentId != null) {
				if (processedAccounts.contains(currentId)) {
					throw new AccountDomainException('Circular account hierarchy detected');
				}

				Account currentAcc = allQueriedAccounts.get(currentId);
				if (currentAcc == null) {
					throw new AccountDomainException('Account not found in hierarchy: ' + currentId);
				}
				
				processedAccounts.add(currentId);
				
				for (String fieldName : AccountConstants.accountSpecificFieldNames) {
					Object fieldValue = currentAcc.get(fieldName);
					// Only populate fields we haven't already set from a lower-level account
					if (fieldValue != null && !populatedFields.contains(fieldName)) {
						resultAccount.put(fieldName, fieldValue);
						populatedFields.add(fieldName);
					}
				}
				
				currentId = currentAcc.ParentId;
			}
			
			resultById.put(accountId, resultAccount);
		}
		
		return resultById;
	}
}