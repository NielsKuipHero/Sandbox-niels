public with sharing class DossierItemAutomatedFieldService {
    private DossierItemDefinitionSelector dossierItemDefinitionSelector;
    private DossierItemSelector dossierItemSelector;
    public class DossierItemAutomatedFieldServiceException extends Exception {}

    public DossierItemAutomatedFieldService(DossierItemDefinitionSelector dossierItemDefinitionSelector, DossierItemSelector dossierItemSelector) {
        this.dossierItemDefinitionSelector = dossierItemDefinitionSelector;
        this.dossierItemSelector = dossierItemSelector;
    }

    @TestVisible
    private DossierItemAutomatedFieldService() {}

    public void setBasicFields(List<Dossier_item__c> dossierItems) {
        Map<Id, Dossier_item_definition__c> dossierItemDefinitionsById = this.dossierItemDefinitionSelector.getDossierItemDefinitionsById(DeveloperUtils.getIdFieldSet(dossierItems, 'Dossier_item_definition__c'));
        for (Dossier_item__c dossierItem : dossierItems) {
            String dossierItemDefinitionName = dossierItemDefinitionsById.get(dossierItem.Dossier_item_definition__c).Name;
            setUniqueId(dossierItem);
            setName(dossierItem, dossierItemDefinitionName);
            setStatus(dossierItem);
        }
    }

    public void setExpirationDate(List<Dossier_item__c> dossierItemsWithIssuedDate) {
        Set<Id> dossierItemDefinitionIds = DeveloperUtils.getIdFieldSet(dossierItemsWithIssuedDate, 'Dossier_item_definition__c');
        Map<Id, Dossier_item_definition__c> dossierItemDefinitions = this.dossierItemDefinitionSelector.getDossierItemDefinitionsById(dossierItemDefinitionIds);
        
        for (Dossier_item__c dossierItem : dossierItemsWithIssuedDate) {
            Dossier_item_definition__c dossierItemDefinition = dossierItemDefinitions.get(dossierItem.Dossier_item_definition__c);
            if (dossierItemDefinition.Automatic_expiration_date__c) {
                if (dossierItemDefinition.Days_after_issue_date_expiration__c == null) {
                    throw new DossierItemAutomatedFieldServiceException('Days after issue date expiration is not set for dossier item definition ' + dossierItemDefinition.Id);
                }
                dossierItem.Expiration_date__c = dossierItem.Issued_date__c.addDays(Integer.valueOf(dossierItemDefinition.Days_after_issue_date_expiration__c));
            }
        }
    }

    @TestVisible
    private void setUniqueId(Dossier_item__c dossierItem) {
        dossierItem.Unique_id__c = dossierItem.Dossier_item_definition__c + '-' + dossierItem.Dossier__c;
    }

    @TestVisible
    private void setName(Dossier_item__c dossierItem, String dossierItemDefinitionName) {
        dossierItem.Name = dossierItemDefinitionName;
    }

    @TestVisible
    private void setStatus(Dossier_item__c dossierItem) {
        if (dossierItem.Status__c == DossierConstants.OPEN_STATUS) {
            dossierItem.Status__c = dossierItem.Requires_specification__c ? DossierConstants.PENDING_SPECIFICATION_STATUS : DossierConstants.OPEN_STATUS;
        }
    }
}