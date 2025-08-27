/**
 * Service class for handling ContentDocument operations
 * Provides methods for retrieving information about Salesforce files
 */
public with sharing class ContentDocumentService {
    // Enum to define the level of file information to retrieve
    private enum FileInfoLevel {
        BASIC,      // Only ContentDocumentLink information
        DOWNLOAD,   // Title and download URLs
        FULL        // Complete information including file content
    }
    
    public class FileInfo {
        // Basic info (always available)
        @AuraEnabled public Id contentDocumentId;
        @AuraEnabled public String shareType;
        @AuraEnabled public String visibility;
		@AuraEnabled public String createdById;
        
        // Download URL info (available in download and full info)
        @AuraEnabled public String title;
        @AuraEnabled public String orgDownloadUrl;
        @AuraEnabled public String experienceCloudDownloadUrl;
        
        // Full file info (only available in full info)
        @AuraEnabled public Blob versionData;
        @AuraEnabled public String fileExtension;
        @AuraEnabled public Integer contentSize;
        
        // Constructor for basic info
        public FileInfo(Id contentDocumentId, String shareType, String visibility, String createdById, String title) {
            this.contentDocumentId = contentDocumentId;
            this.shareType = shareType;
            this.visibility = visibility;
			this.createdById = createdById;
			this.title = title;
        }
        
        // Adds download URL info
        public void addDownloadInfo(String orgDownloadUrl, String experienceCloudDownloadUrl) {
            this.orgDownloadUrl = orgDownloadUrl;
            this.experienceCloudDownloadUrl = experienceCloudDownloadUrl;
        }
        
        // Adds full file info
        public void addFullInfo(Blob versionData, String fileExtension, Integer contentSize) {
            this.versionData = versionData;
            this.fileExtension = fileExtension;
            this.contentSize = contentSize;
        }
    }

    private static final ContentDocumentSelector contentDocumentSelector = new ContentDocumentSelectorImpl();
    
    // Helper method to get download URLs
    private static Map<String, String> getDownloadUrls(Id contentDocumentId) {
        Map<String, String> urls = new Map<String, String>();
        
        // Get the base URL for the organization
        String baseUrl = System.Url.getOrgDomainUrl().toExternalForm();
        
        // Get the community URL if we're in a community context
        String communityUrl = Site.getSiteId() != null ? Site.getBaseUrl() : baseUrl;
        
        // Standard internal Salesforce URL
        urls.put('org', baseUrl + '/sfc/servlet.shepherd/document/download/' + contentDocumentId);
        
        // Experience Cloud URL
        urls.put('community', communityUrl + '/sfc/servlet.shepherd/document/download/' + contentDocumentId + '?operationContext=S1');
        
        return urls;
    }
    
    /**
     * Core method to retrieve file information at different levels
     * @param recordIds List of record IDs to retrieve related files for
     * @param infoLevel The level of file information to retrieve
     * @return Map of Record ID to Map of ContentDocument ID to FileInfo object
     */
    private static Map<Id, Map<Id, FileInfo>> getFileInfoForRecords(List<Id> recordIds, FileInfoLevel infoLevel) {
        Map<Id, Map<Id, FileInfo>> fileInfosByRecordId = new Map<Id, Map<Id, FileInfo>>();
        
        if (recordIds == null || recordIds.isEmpty()) {
            return fileInfosByRecordId;
        }
        
        // Initialize result map
        for (Id recordId : recordIds) {
            fileInfosByRecordId.put(recordId, new Map<Id, FileInfo>());
        }
        
        // Query ContentDocumentLinks for all records
        List<ContentDocumentLink> links = contentDocumentSelector.getContentDocumentLinksByLinkedEntityId(recordIds);
        
        if (links.isEmpty()) {
            return fileInfosByRecordId;
        }
        
        // For BASIC level, we can return immediately with just ContentDocumentLink info
        if (infoLevel == FileInfoLevel.BASIC) {
            for (ContentDocumentLink link : links) {
                Id linkedEntityId = link.LinkedEntityId;
                Id contentDocumentId = link.ContentDocumentId;
                
                // Create FileInfo with only basic info
                FileInfo fileInfo = new FileInfo(
                    contentDocumentId,
                    link.ShareType,
                    link.Visibility,
					link.ContentDocument.CreatedById,
					link.ContentDocument.Title
                );
				
                // Add to the record's map
                if (fileInfosByRecordId.containsKey(linkedEntityId)) {
                    fileInfosByRecordId.get(linkedEntityId).put(contentDocumentId, fileInfo);
                }
            }
            
            return fileInfosByRecordId;
        }
        
        // For DOWNLOAD and FULL levels, we need to query ContentVersions
        
        // Group ContentDocument IDs by LinkedEntityId
        Map<Id, Set<Id>> recordToDocumentIdsMap = new Map<Id, Set<Id>>();
        Set<Id> allContentDocumentIds = new Set<Id>();
        Map<String, ContentDocumentLink> linksByCompositeKey = new Map<String, ContentDocumentLink>();
        
        for (ContentDocumentLink link : links) {
            Id linkedEntityId = link.LinkedEntityId;
            Id contentDocumentId = link.ContentDocumentId;
            
            // Add to all ContentDocument IDs set
            allContentDocumentIds.add(contentDocumentId);
            
            // Group by record ID
            if (!recordToDocumentIdsMap.containsKey(linkedEntityId)) {
                recordToDocumentIdsMap.put(linkedEntityId, new Set<Id>());
            }
            recordToDocumentIdsMap.get(linkedEntityId).add(contentDocumentId);
            
            // Store link for later reference
            String compositeKey = linkedEntityId + '_' + contentDocumentId;
            linksByCompositeKey.put(compositeKey, link);
        }
        
        // Query ContentVersions based on info level
        List<ContentVersion> versions;
        if (infoLevel == FileInfoLevel.DOWNLOAD) {
            versions = contentDocumentSelector.getLatestContentVersionsByContentDocumentIds(
                new List<Id>(allContentDocumentIds)
            );
        } else { // FULL level
            versions = contentDocumentSelector.getLatestContentVersionsWithDataByContentDocumentIds(
                new List<Id>(allContentDocumentIds)
            );
        }
        
        // Map ContentDocumentId to ContentVersion
        Map<Id, ContentVersion> documentToVersionMap = new Map<Id, ContentVersion>();
        for (ContentVersion version : versions) {
            documentToVersionMap.put(version.ContentDocumentId, version);
        }
        
        // Create file info for each record
        for (Id recordId : recordToDocumentIdsMap.keySet()) {
            Map<Id, FileInfo> recordFileInfoMap = new Map<Id, FileInfo>();
            
            for (Id docId : recordToDocumentIdsMap.get(recordId)) {
                ContentVersion version = documentToVersionMap.get(docId);
                if (version != null) {
                    // Get ContentDocumentLink for this record-document pair
                    String compositeKey = recordId + '_' + docId;
                    ContentDocumentLink link = linksByCompositeKey.get(compositeKey);
                    
                    // Create basic FileInfo
                    FileInfo fileInfo = new FileInfo(
                        docId,
                        link?.ShareType,
                        link?.Visibility,
						link?.ContentDocument?.CreatedById,
                        version.Title
                    );
                    
                    // Add download URLs
                    Map<String, String> urls = getDownloadUrls(docId);
                    fileInfo.addDownloadInfo(
                        urls.get('org'),
                        urls.get('community')
                    );
                    
                    // For FULL level, add file content data
                    if (infoLevel == FileInfoLevel.FULL) {
                        fileInfo.addFullInfo(
                            version.VersionData,
                            version.FileExtension,
                            version.ContentSize
                        );
                    }
                    
                    recordFileInfoMap.put(docId, fileInfo);
                }
            }
            
            fileInfosByRecordId.put(recordId, recordFileInfoMap);
        }
        
        return fileInfosByRecordId;
    }
    
    /**
     * Gets basic file information for all ContentDocuments related to multiple records
     * @param recordIds List of record IDs to retrieve related files for
     * @return Map of Record ID to Map of ContentDocument ID to FileInfo object with basic info
     */
    public static Map<Id, Map<Id, FileInfo>> getBasicFileInfoForRecords(List<Id> recordIds) {
        return getFileInfoForRecords(recordIds, FileInfoLevel.BASIC);
    }
    
    /**
     * Gets file information with download URLs for all ContentDocuments related to multiple records
     * @param recordIds List of record IDs to retrieve related files for
     * @return Map of Record ID to Map of ContentDocument ID to FileInfo object with download URLs
     */
    public static Map<Id, Map<Id, FileInfo>> getDownloadFileInfoForRecords(List<Id> recordIds) {
        return getFileInfoForRecords(recordIds, FileInfoLevel.DOWNLOAD);
    }
    
    /**
     * Gets full file information including version data for all ContentDocuments related to multiple records
     * @param recordIds List of record IDs to retrieve related files for
     * @return Map of Record ID to Map of ContentDocument ID to FileInfo object with full file data
     */
    public static Map<Id, Map<Id, FileInfo>> getFullFileInfoForRecords(List<Id> recordIds) {
        return getFileInfoForRecords(recordIds, FileInfoLevel.FULL);
    }
    
    /**
     * Gets basic file information for all ContentDocuments related to a specific record
     * @param recordId The ID of the record to retrieve related files for
     * @return Map of ContentDocument ID to FileInfo object with basic info
     */
    public static Map<Id, FileInfo> getBasicFileInfoForRecord(Id recordId) {
        if (recordId == null) {
            return new Map<Id, FileInfo>();
        }
        
        List<Id> recordIds = new List<Id>{recordId};
        Map<Id, Map<Id, FileInfo>> recordToFilesMap = getFileInfoForRecords(recordIds, FileInfoLevel.BASIC);
        
        return recordToFilesMap.containsKey(recordId) ? recordToFilesMap.get(recordId) : new Map<Id, FileInfo>();
    }
    
    /**
     * Gets file information with download URLs for all ContentDocuments related to a specific record
     * @param recordId The ID of the record to retrieve related files for
     * @return Map of ContentDocument ID to FileInfo object with download URLs
     */
    public static Map<Id, FileInfo> getDownloadFileInfoForRecord(Id recordId) {
        if (recordId == null) {
            return new Map<Id, FileInfo>();
        }
        
        List<Id> recordIds = new List<Id>{recordId};
        Map<Id, Map<Id, FileInfo>> recordToFilesMap = getFileInfoForRecords(recordIds, FileInfoLevel.DOWNLOAD);
        
        return recordToFilesMap.containsKey(recordId) ? recordToFilesMap.get(recordId) : new Map<Id, FileInfo>();
    }
    
    /**
     * Gets full file information including version data for all ContentDocuments related to a specific record
     * @param recordId The ID of the record to retrieve related files for
     * @return Map of ContentDocument ID to FileInfo object with full file data
     */
    public static Map<Id, FileInfo> getFullFileInfoForRecord(Id recordId) {
        if (recordId == null) {
            return new Map<Id, FileInfo>();
        }
        
        List<Id> recordIds = new List<Id>{recordId};
        Map<Id, Map<Id, FileInfo>> recordToFilesMap = getFileInfoForRecords(recordIds, FileInfoLevel.FULL);
        
        return recordToFilesMap.containsKey(recordId) ? recordToFilesMap.get(recordId) : new Map<Id, FileInfo>();
    }

    public static ContentVersion uploadChunkedFile(Id recordId, String fileName, String fileContent, String contentVersionId) {
        Id documentToDeleteOnError = null;
        Savepoint sp = Database.setSavepoint();

        try {
            fileContent = EncodingUtil.urlDecode(fileContent, 'UTF-8');
            ContentVersion contentVer = new ContentVersion();
    
            if(String.isBlank(contentVersionId)) {
                contentVer.Title = fileName; 
                contentVer.VersionData = EncodingUtil.base64Decode(fileContent);
                contentVer.PathOnClient = '/' + fileName;
                contentVer.IsMajorVersion = false;
    
                contentDocumentSelector.insertContentVersion(contentVer);
                
                contentVer = contentDocumentSelector.getContentVersionById(contentVer.Id);
                documentToDeleteOnError = contentVer.ContentDocumentId;
                
                ContentDocumentLink cl = new ContentDocumentLink();
                cl.ContentDocumentId = contentVer.ContentDocumentId;
                cl.LinkedEntityId = recordId; 
                cl.ShareType = 'I';
                cl.Visibility = 'AllUsers';
                contentDocumentSelector.insertContentDocumentLink(cl);
            } else {
                contentVer = contentDocumentSelector.getContentVersionById(contentVersionId);
                documentToDeleteOnError = contentVer.ContentDocumentId;

                String existingFileContent = EncodingUtil.base64Encode(contentVer.VersionData);

				contentVer.VersionData = EncodingUtil.base64Decode(existingFileContent + fileContent);

                contentDocumentSelector.updateContentVersion(contentVer);
            }
    
            return contentVer;
        } catch (Exception ex) {
            System.debug('ex: ' + ex.getMessage());
            // Roll back to the savepoint
            Database.rollback(sp);
            
            // As a safety net, also try to explicitly delete the file
            // Some ContentDocument operations might not roll back properly
            if(documentToDeleteOnError != null) {
                try {
                    deleteFile(documentToDeleteOnError);
                } catch(Exception deleteEx) {
                    // Swallow this exception as we're already handling the primary error
                    System.debug(LoggingLevel.ERROR, 'Failed to delete content document: ' + deleteEx.getMessage());
                }
            }
            
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    /**
    * Deletes a ContentDocument and all associated versions
    * @param contentDocumentId The ID of the ContentDocument to delete
    */
    public static void deleteFile(Id contentDocumentId) {
        contentDocumentSelector.deleteContentDocumentsByIds(new List<Id>{contentDocumentId});
    }

    public static void copyAllContentDocumentLinks(Map<Id, Set<Id>> targetLinkedEntityIdsBySourceLinkedEntityId) {
        Map<Id, List<ContentDocumentLink>> sourceContentDocumentLinksByLinkedEntityId = getContentDocumentLinksByLinkedEntityId(targetLinkedEntityIdsBySourceLinkedEntityId.keySet());
        List<ContentDocumentLink> result = new List<ContentDocumentLink>();

        for (Id sourceLinkedEntityId : targetLinkedEntityIdsBySourceLinkedEntityId.keySet()) {
            Set<Id> targetLinkedEntityIds = targetLinkedEntityIdsBySourceLinkedEntityId.get(sourceLinkedEntityId);
            List<ContentDocumentLink> sourceContentDocumentLinks = sourceContentDocumentLinksByLinkedEntityId.get(sourceLinkedEntityId);

            if (sourceContentDocumentLinks == null) {
                continue;
            }

            for (ContentDocumentLink sourceContentDocumentLink : sourceContentDocumentLinks) {
                for (Id targetLinkedEntityId : targetLinkedEntityIds) {
                    ContentDocumentLink targetContentDocumentLink = new ContentDocumentLink();
                    targetContentDocumentLink.ContentDocumentId = sourceContentDocumentLink.ContentDocumentId;
                    targetContentDocumentLink.LinkedEntityId = targetLinkedEntityId;
                    targetContentDocumentLink.ShareType = sourceContentDocumentLink.ShareType;
                    targetContentDocumentLink.Visibility = sourceContentDocumentLink.Visibility;
                    
                    result.add(targetContentDocumentLink);
                }
            }
        }

        for (ContentDocumentLink link : result) {
            System.debug('link: ' + link);
        }
        contentDocumentSelector.insertContentDocumentLinks(result);
    }

    private static Map<Id, List<ContentDocumentLink>> getContentDocumentLinksByLinkedEntityId(Set<Id> linkedEntityIds) {
        Map<Id, List<ContentDocumentLink>> result = new Map<Id, List<ContentDocumentLink>>();
        List<ContentDocumentLink> contentDocumentLinks = contentDocumentSelector.getContentDocumentLinksByLinkedEntityId(new List<Id>(linkedEntityIds));

        for (ContentDocumentLink link : contentDocumentLinks) {
            if (!result.containsKey(link.LinkedEntityId)) {
                result.put(link.LinkedEntityId, new List<ContentDocumentLink>());
            }
            result.get(link.LinkedEntityId).add(link);
        }

        return result;
    }
}