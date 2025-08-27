public interface ContentDocumentSelector {
    List<ContentDocumentLink> getContentDocumentLinksByLinkedEntityId(List<Id> linkedEntityIds);
    List<ContentVersion> getLatestContentVersionsByContentDocumentIds(List<Id> contentDocumentIds);
    List<ContentVersion> getLatestContentVersionsWithDataByContentDocumentIds(List<Id> contentDocumentIds);
    ContentVersion getContentVersionById(Id contentVersionId);
    void insertContentVersion(ContentVersion contentVersion);
    void insertContentDocumentLink(ContentDocumentLink contentDocumentLink);
    void insertContentDocumentLinks(List<ContentDocumentLink> contentDocumentLinks);
    void deleteContentDocumentsByIds(List<Id> contentDocumentIds);
    void updateContentVersion(ContentVersion contentVersion);
}