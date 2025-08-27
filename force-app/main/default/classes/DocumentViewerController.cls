public with sharing class DocumentViewerController {
    @testVisible
    private class FileView {
        @AuraEnabled
        public String fileString;
        @AuraEnabled
        public String fileType;
        @AuraEnabled
        public String title;
        @AuraEnabled
        public String label;
        @AuraEnabled
        public Boolean previewable;
        @AuraEnabled
        public Id contentDocumentId;
    }

    private static Map<String, String> mimeTypeByFileType = new Map<String, String>{
        'PDF' => 'application/pdf',
        'PNG' => 'image/png',
        'JPG' => 'image/jpeg',
        'JPEG' => 'image/jpeg'
    };

    @AuraEnabled(cacheable=true) 
    public static FileView getContentVersionAsString(Id contentDocumentId) {
        if (String.isBlank(contentDocumentId)) {
            return null;
        }

        List<ContentVersion> cvs = getLatestContentVersion(new Set<Id>{contentDocumentId});

        if (cvs.size() == 0) {
            return null;
        }

        return getFileView(cvs[0]);
    }

    @AuraEnabled(cacheable=true) 
    public static List<FileView> getContentVersionsAsString(Id recordId) {
        if (String.isBlank(recordId)) {
            return null;
        }

        // Pls keep order same sas in FileUploadController.getFilesForMultipleObjects()
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId 
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordId
        ];

        Set<Id> contentDocumentIds = DeveloperUtils.getIdFieldSet(links, 'ContentDocumentId');

        List<ContentVersion> cvs = getLatestContentVersion(contentDocumentIds);

        System.debug('cvs ' + cvs);

        List<FileView> files = new List<FileView>();

        for (ContentVersion cv: cvs) {
            files.add(getFileView(cv));
        }
        
        return files;
    }

    private static List<ContentVersion> getLatestContentVersion(Set<Id> contentDocumentIds) {
        return [
            SELECT Id, ContentDocumentId, ContentDocument.Title, VersionData, FileType
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocumentIds
            AND IsLatest = true
        ];
    }

    private static FileView getFileView(ContentVersion cv) {
        Blob fileBody = cv.VersionData;
        String fileString = EncodingUtil.base64Encode(fileBody);

        FileView fv = new FileView();
        fv.fileString = fileString;
        String fileType = mimeTypeByFileType.get(cv.FileType);

        if (String.isBlank(fileType)) {
            fv.previewable = false;
            fv.fileType = cv.FileType;
            fv.contentDocumentId = cv.ContentDocumentId;
        } else {
            fv.previewable = true;
            fv.fileType = fileType;
        }

        fv.title = cv.ContentDocument.Title;
        fv.label = cv.ContentDocument.Title.abbreviate(30);
        fv.contentDocumentId = cv.ContentDocumentId;
        System.debug('fv previewable ' + fv.previewable);
        System.debug('fv fileType ' + fv.fileType);
        System.debug('fv contentDocumentId ' + fv.contentDocumentId);
        System.debug('fv title ' + fv.title);
        System.debug('fv label ' + fv.label);

        return fv;
    }
}