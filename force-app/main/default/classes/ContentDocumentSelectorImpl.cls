public with sharing class ContentDocumentSelectorImpl implements ContentDocumentSelector {
	public List<ContentVersion> getLatestContentVersionsByContentDocumentIds(List<Id> contentDocumentIds) {
		List<ContentVersion> versions = [
			SELECT Id, Title, FileType, ContentSize, ContentDocumentId
			FROM ContentVersion
			WHERE ContentDocumentId IN :contentDocumentIds
			AND IsLatest = true
		];

		return versions;
	}

	public List<ContentVersion> getLatestContentVersionsWithDataByContentDocumentIds(List<Id> contentDocumentIds) {
		List<ContentVersion> versions = [
			SELECT Id, Title, FileType, FileExtension,
			ContentSize, VersionData, ContentDocumentId
			FROM ContentVersion
			WHERE ContentDocumentId IN :contentDocumentIds
			AND IsLatest = true
		];

		return versions;
	}

	public List<ContentDocumentLink> getContentDocumentLinksByLinkedEntityId(List<Id> linkedEntityIds) {
		List<ContentDocumentLink> links = [
			SELECT ContentDocumentId, LinkedEntityId,
			ShareType, Visibility,
			ContentDocument.LatestPublishedVersion.Title,
			ContentDocument.CreatedById, 
			ContentDocument.Title
			FROM ContentDocumentLink 
			WHERE LinkedEntityId IN :linkedEntityIds
			WITH SECURITY_ENFORCED
		];

		return links;
	}

	public void deleteContentDocumentsByIds(List<Id> contentDocumentIds) {
		Database.delete(contentDocumentIds);
	}

	public ContentVersion getContentVersionById(Id contentVersionId) {
		return [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId];
	}

	public void insertContentVersion(ContentVersion contentVersion) {
		insert contentVersion;
	}
	
	public void insertContentDocumentLink(ContentDocumentLink contentDocumentLink) {
		insert contentDocumentLink;
	}

	public void insertContentDocumentLinks(List<ContentDocumentLink> contentDocumentLinks) {
		insert contentDocumentLinks;
	}

	public void updateContentVersion(ContentVersion contentVersion) {
		update contentVersion;
	}
}