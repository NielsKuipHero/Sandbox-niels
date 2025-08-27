public with sharing class DossierItemDefinitionTriggerHandler {
    private System.TriggerOperation triggerOperation;
    private List<Dossier_item_definition__c> newList;
    private List<Dossier_item_definition__c> oldList;
    private Map<Id, Dossier_item_definition__c> newMap;
    private Map<Id, Dossier_item_definition__c> oldMap;

    public DossierItemDefinitionTriggerHandler(System.TriggerOperation triggerOperation, List<Dossier_item_definition__c> newList, List<Dossier_item_definition__c> oldList, Map<Id, Dossier_item_definition__c> newMap, Map<Id, Dossier_item_definition__c> oldMap) {
        this.triggerOperation = triggerOperation;
        this.newList = newList;
        this.newMap = newMap;
        this.oldMap = oldMap;
        this.oldList = oldList;
    }
    
    public void execute() {
        switch on this.triggerOperation {
            when BEFORE_INSERT{
                setName();
            }
            when AFTER_INSERT {
            }
            when BEFORE_UPDATE{
            }
            when AFTER_UPDATE {
            }
            when BEFORE_DELETE {
            }
            when AFTER_DELETE{
            }
        }
    }

    private void setName() {
        for (Dossier_item_definition__c def: this.newList) {
            if (String.isBlank(def.Name)) {
            	def.Name = def.Unique_name__c;
            }
        }
    }
}