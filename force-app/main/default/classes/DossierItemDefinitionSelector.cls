public interface DossierItemDefinitionSelector {
    Map<Id, Dossier_item_definition__c> getDossierItemDefinitionsById(Set<Id> dossierItemDefinitionIds);
    List<Dossier_item_definition__c> getDossierItemDefinitions();
}