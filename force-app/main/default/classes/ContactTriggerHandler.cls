public with sharing class ContactTriggerHandler {
    private System.TriggerOperation triggerOperation;
	private List<Contact> newList;
	private List<Contact> oldList;
	private Map<Id, Contact> newMap;
	private Map<Id, Contact> oldMap;

    private DossierCreationService dossierCreationServiceInstance;
    private ContactSelector contactSelectorInstance;
    
    public ContactTriggerHandler(System.TriggerOperation triggerOperation, List<Contact> newList, List<Contact> oldList, Map<Id, Contact> newMap, Map<Id, Contact> oldMap) {
        this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;

        this.dossierCreationServiceInstance = DossierServiceManager.getInstance().getDossierCreationService();
        this.contactSelectorInstance = SelectorManager.getInstance().getContactSelector();
    }

    public void execute() {
		switch on this.triggerOperation {
			when BEFORE_INSERT {
                setContractName(newList);
			}
			when AFTER_INSERT {
                handleAfterInsert();
                // updateRelatedCandidates(newList);
			}
			when BEFORE_UPDATE{
			}
			when AFTER_UPDATE {
                handleAfterUpdate();
                // updateRelatedCandidates(newList);
                // updatePlacementWelcomeMailAddress(oldMap, newMap);
			}
            when BEFORE_DELETE {
                handleBeforeDelete();
            }
			when AFTER_DELETE {
			}
		}
    }

    private void handleAfterInsert() {
        dossierCreationServiceInstance.createDossiersAndUpdateDossierFields(newMap, DossierConstants.LookupType.CONTACT);
    
        ContactDomain contactDomain = new ContactDomain(this.newList);
        ContactDomain.ProcessingResult result = contactDomain.handleAfterInsert();
    }

    private void handleAfterUpdate() {
        ContactDomain contactDomain = new ContactDomain(oldMap, newMap);
        ContactDomain.ProcessingResult result = contactDomain.handleAfterUpdate();
        
        if (!result.contactIdsToSync.isEmpty()) {
            AsyncUtil.runAsyncScript(result.contactIdsToSync, 'BCUpsertResource');
        }
    }

    private void handleBeforeDelete() {
        Set<Id> contactIds = DeveloperUtils.getIdFieldSet(this.oldList, 'Id');
        List<Dossier__c> dossiersToDelete = SelectorManager.getInstance().getDossierSelector().getDossiersByRelatedEntityIds(contactIds);
        SelectorManager.getInstance().getDossierSelector().deleteDossiers(dossiersToDelete);
    }

    public static void setContractName(List<Contact> contacts){
        for(Contact c : contacts){
            String contractsnaam = '';
            if(c.Salutation == 'Meneer' || c.Salutation == 'Sir'){
                contractsnaam += 'De heer ';
            }else if(c.Salutation == 'Mevrouw' || c.Salutation == 'Madam'){
                contractsnaam += 'Mevrouw ';
            }

            contractsNaam += c.Hero_Initialen__c != null ? c.Hero_Initialen__c + ' ' : '';
            contractsNaam += c.LastName + ' ';
            c.Contractnaam__c = contractsnaam;
        }
    }
}