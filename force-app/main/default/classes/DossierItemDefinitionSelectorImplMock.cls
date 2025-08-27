public with sharing class DossierItemDefinitionSelectorImplMock implements DossierItemDefinitionSelector {
    private Map<Id, Dossier_item_definition__c> dossierItemDefinitions;

    public DossierItemDefinitionSelectorImplMock(Map<Id, Dossier_item_definition__c> dossierItemDefinitions) {
        this.dossierItemDefinitions = dossierItemDefinitions;
    }

    public Map<Id, Dossier_item_definition__c> getDossierItemDefinitionsById(Set<Id> dossierItemDefinitionIds) {
        return this.dossierItemDefinitions;
    }

    public List<Dossier_item_definition__c> getDossierItemDefinitions() {
        return new List<Dossier_item_definition__c>(this.dossierItemDefinitions.values());
    }

    public void clearState() {
        this.dossierItemDefinitions = null;
    }
}