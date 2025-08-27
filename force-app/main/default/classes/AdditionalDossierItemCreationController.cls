public with sharing class AdditionalDossierItemCreationController {    
	@AuraEnabled
	public static void createDossierItem(Id placementId, Id definitionId){
		DossierItemCreationService dossierItemCreationService = DossierItemServiceManager.getInstance().getDossierItemCreationService();
		dossierItemCreationService.createNonApplicableDossierItems(new Map<Id, Set<Id>>{placementId => new Set<Id>{definitionId}});
	}

    @AuraEnabled
    public static List<Dossier_item_definition__c> getDossierItemDefinitions(){
        return SelectorManager.getInstance().getDossierItemDefinitionSelector().getDossierItemDefinitions();
    }
}