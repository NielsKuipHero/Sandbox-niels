public with sharing class DossierItemDefinitionSelectorImpl implements DossierItemDefinitionSelector {
    public DossierItemDefinitionSelectorImpl() {

    }

    
	public Map<Id, Dossier_item_definition__c> getDossierItemDefinitionsById(Set<Id> dossierItemDefinitionIds) {
		return new Map<Id, Dossier_item_definition__c>([
			SELECT Id, Name, Prerequisite_for__c, Required_for_every__c, 
            Automatic_expiration_date__c, Days_after_issue_date_expiration__c
			FROM Dossier_item_definition__c
			WHERE Id IN :dossierItemDefinitionIds
		]);
	}

	public List<Dossier_item_definition__c> getDossierItemDefinitions() {
		return [
			SELECT Id, Name, Prerequisite_for__c, Required_for_every__c, 
			Automatic_expiration_date__c, Days_after_issue_date_expiration__c
			FROM Dossier_item_definition__c
		];
	}
}