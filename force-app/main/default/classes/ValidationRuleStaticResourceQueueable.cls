public with sharing class ValidationRuleStaticResourceQueueable implements Queueable, Database.AllowsCallouts {
    private String objectName;
    private String validationRulesJson;
    private static String archiveName = 'Validation_rules';
    private static String pathInArchive = 'Rules';

    public ValidationRuleStaticResourceQueueable(String validationRulesJson, String objectName) {
        this.validationRulesJson = validationRulesJson;
        this.objectName = objectName;
    }

    public void execute(QueueableContext context) {
        try {
            ToolingApiServiceRest.ArchiveFile archiveFile = new ToolingApiServiceRest.ArchiveFile();
            archiveFile.fileName = objectName;
            archiveFile.pathInArchive = pathInArchive;
            archiveFile.fileExtension = 'json';
            archiveFile.fileBody = Blob.valueOf(validationRulesJson);

            StaticResource sr = [
                SELECT Id, Body 
                FROM StaticResource 
                WHERE Name = :archiveName
            ];

            ToolingApiServiceRest.Archive archive = new ToolingApiServiceRest.Archive();
            archive.archiveName = archiveName;
            archive.resourceId = sr.Id;
            archive.archiveBody = sr.Body;

            ToolingApiServiceRest.ToolingStaticResource staticResourceHandler = 
                new ToolingApiServiceRest.ToolingStaticResource(archiveName);
            
            staticResourceHandler.upsertToArchive(
                archive, 
                new List<ToolingApiServiceRest.ArchiveFile>{archiveFile}
            );
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in FlexiPageStaticResourceQueueable: ' + e.getMessage() + '\n' + e.getStackTraceString());
            throw e;
        }
    }
}