public with sharing class DocumentationDomain {
    List<Documentation__c> newList;
    List<Documentation__c> oldList;
    Map<Id, Documentation__c> newMap;
    Map<Id, Documentation__c> oldMap;

    public DocumentationDomain(List<Documentation__c> newList, List<Documentation__c> oldList, Map<Id, Documentation__c> newMap, Map<Id, Documentation__c> oldMap) {
        this.newList = newList;
        this.oldList = oldList;
        this.newMap = newMap;
        this.oldMap = oldMap;
    }

    /* ------------- BATCH PROCESSING CLASSES ------------- */
    public class ProcessingResult {
        public Map<Id, Set<Id>> documentIdByTemplateIdForContentDocumentLink = new Map<Id, Set<Id>>();
    }

    public ProcessingResult handleAfterInsert() {
        ProcessingResult result = new ProcessingResult();
        result.documentIdByTemplateIdForContentDocumentLink = new Map<Id, Set<Id>>();

        for (Documentation__c doc : newList) {
            if (doc.Type__c == 'Content document') {
                if (doc.Documentation_Template__c != null) {
                    if (!result.documentIdByTemplateIdForContentDocumentLink.containsKey(doc.Documentation_Template__c)) {
                        result.documentIdByTemplateIdForContentDocumentLink.put(doc.Documentation_Template__c, new Set<Id>());
                    }
                    result.documentIdByTemplateIdForContentDocumentLink.get(doc.Documentation_Template__c).add(doc.Id);
                }
            }
        }

        return result;
    }
}