public with sharing class DocumentationTriggerHandler {
	TriggerOperation triggerOperation;
	List<Documentation__c> newList;
	List<Documentation__c> oldList;
	Map<Id, Documentation__c> newMap;
	Map<Id, Documentation__c> oldMap;

	private DocumentationDomain domainInstance;

	public DocumentationTriggerHandler(TriggerContext context) {
		triggerOperation = context.triggerOperation;
		newList = (List<Documentation__c>) context.newList;
		oldList = (List<Documentation__c>) context.oldList;
		newMap = (Map<Id, Documentation__c>) context.newMap;
		oldMap = (Map<Id, Documentation__c>) context.oldMap;

		domainInstance = new DocumentationDomain(newList, oldList, newMap, oldMap);
	}

	public void execute() {
		switch on this.triggerOperation {
			when AFTER_INSERT {
				handleAfterInsert();
			}
		}
	}

	private void handleAfterInsert() {
		DocumentationDomain.ProcessingResult result = domainInstance.handleAfterInsert();

		if (!result.documentIdByTemplateIdForContentDocumentLink.isEmpty()) {
			ContentDocumentService.copyAllContentDocumentLinks(result.documentIdByTemplateIdForContentDocumentLink);
		}
	}
}