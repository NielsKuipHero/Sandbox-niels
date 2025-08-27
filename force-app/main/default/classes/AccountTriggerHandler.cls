public without sharing class AccountTriggerHandler {
	private System.TriggerOperation triggerOperation;
	private List<Account> newList;
	private List<Account> oldList;
	private Map<Id, Account> newMap;
	private Map<Id, Account> oldMap;

	private DossierCreationService dossierCreationServiceInstance;
	private DossierItemCreationService dossierItemCreationServiceInstance;
	private PortalEmailService portalEmailServiceInstance;

	private AccountSelector accountSelectorInstance;
	private SObjectSelector objectSelectorInstance;

	private AccountDomain accountDomainInstance;

	public AccountTriggerHandler(System.TriggerOperation triggerOperation, List<Account> newList, List<Account> oldList, Map<Id, Account> newMap, Map<Id, Account> oldMap) {
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;

		this.dossierCreationServiceInstance = DossierServiceManager.getInstance().getDossierCreationService();
		this.dossierItemCreationServiceInstance = DossierItemServiceManager.getInstance().getDossierItemCreationService();
		this.accountSelectorInstance = SelectorManager.getInstance().getAccountSelector();
		this.objectSelectorInstance = SelectorManager.getInstance().getSObjectSelector();
		this.portalEmailServiceInstance = AccountServiceManager.getInstance().getPortalEmailService();

		this.accountDomainInstance = new AccountDomain(oldList, oldMap, newList, newMap, accountSelectorInstance);
	}
	
	public void execute() {
		switch on this.triggerOperation {
			when AFTER_INSERT{
				handleAfterInsert();
			}

			when AFTER_UPDATE{
				handleAfterUpdate();
			}

			when BEFORE_DELETE {
				handleBeforeDelete();
			}
		}
	}

	private void handleAfterInsert() {
		dossierCreationServiceInstance.createDossiersAndUpdateDossierFields(newMap, DossierConstants.LookupType.ACCOUNT);

		AccountDomain.ProcessingResult result = accountDomainInstance.processAccountsAfterInsert();

		dossierItemCreationServiceInstance.createDossierItemsForVendorAccounts(result.vendorAccounts);
	}

	private void handleAfterUpdate() {
		AccountDomain.ProcessingResult result = accountDomainInstance.processAccountsAfterUpdate();

		portalEmailServiceInstance.sendVendorActivationEmail(result.portalActivatedAccounts);
		dossierItemCreationServiceInstance.reassignDossierItemsToPointOfContact(result.assignToPointOfContactByAccountId);
		
		AsyncUtil.runBusinessCentralSync(result.vendorIdsToSync, result.customerIdsToSync);
	}

	private void handleBeforeDelete() {
		Set<Id> accountIds = DeveloperUtils.getIdFieldSet(this.oldList, 'Id');
		List<Dossier__c> dossiersToDelete = SelectorManager.getInstance().getDossierSelector().getDossiersByRelatedEntityIds(accountIds);
		SelectorManager.getInstance().getDossierSelector().deleteDossiers(dossiersToDelete);
	}
}