public with sharing class PlacementRelatedDocumentationController {
	@TestVisible
	class DocumentationWrapper {
		@AuraEnabled
		public String category;
		@AuraEnabled
		public String label;
		@AuraEnabled
		public String name;
		@AuraEnabled
		public String type;
		@AuraEnabled
		public String content;
	}

	class DocumentationsWithContentDocumentIds {
		List<DocumentationWrapper> documentations;
	}

    @AuraEnabled(cacheable=true)
    public static List<DocumentationWrapper> getDocumentationsForPlacement(Id placementId) {
        Map<Id, Documentation__c> documentations = getDocumentations(placementId);
        Map<Id, Id> contentDocumentByDocumentationId = getContentDocumentIdByDocumentationId(documentations);

		List<DocumentationWrapper> documentationWrappers = new List<DocumentationWrapper>();
		for(Id documentationId : documentations.keySet()) {
			Documentation__c documentation = documentations.get(documentationId);
			DocumentationWrapper documentationWrapper = new DocumentationWrapper();
			try {
				documentationWrapper.category = (String) documentation.get('categoryLabel');
				documentationWrapper.label = (String) documentation.get('itemLabel');
			}
			catch (Exception e) {
				documentationWrapper.category = documentation.Category__c;
				documentationWrapper.label = documentation.Item__c;
			}
			documentationWrapper.name = documentation.Id;
			documentationWrapper.type = documentation.Type__c;
			documentationWrapper.content = getContent(documentation, contentDocumentByDocumentationId);
			documentationWrappers.add(documentationWrapper);
		}

        return documentationWrappers;
    }

	private static Map<Id, Documentation__c> getDocumentations(Id placementId) {
		return new Map<Id, Documentation__c>(SelectorManager.getInstance().getDocumentationSelector().getDocumentationsForPlacement(placementId));
	}

	private static Map<Id, Id> getContentDocumentIdByDocumentationId(Map<Id, Documentation__c> documentations) {
		Map<Id, Id> contentDocumentByDocumentationId = new Map<Id, Id>();

		if (!documentations.isEmpty()) {
            Map<Id, Map<Id, ContentDocumentService.FileInfo>> fileInfo = ContentDocumentService.getBasicFileInfoForRecords(new List<Id>(documentations.keySet()));

            for(Id documentationId : fileInfo.keySet()) {
                Map<Id, ContentDocumentService.FileInfo> files = fileInfo.get(documentationId);
                if (!files.isEmpty()) {
                    Id firstFileId = files.keySet().iterator().next();
                    contentDocumentByDocumentationId.put(documentationId, files.get(firstFileId).contentDocumentId);
                }
            }
        }

		return contentDocumentByDocumentationId;
	}

	private static String getContent(Documentation__c documentation, Map<Id, Id> contentDocumentByDocumentationId) {
		if (documentation.Type__c == 'Content document') {
			return contentDocumentByDocumentationId.get(documentation.Id);
		}
		else if (documentation.Type__c == 'URL') {
			return documentation.Url__c;
		}
		else if (documentation.Type__c == 'Richtext') {
			return documentation.Content__c;
		}
		return null;
	}
}