public class FlexiPageStaticResourceQueueable implements Queueable, Database.AllowsCallouts {
    private FlexiPageConfigurationController.Configuration config;
    private String layoutName;

    public static String archiveName = 'Flexipage_layouts';
    public static String pathInArchive = 'Layouts';
    
    public FlexiPageStaticResourceQueueable(FlexiPageConfigurationController.Configuration config, String layoutName) {
        this.config = config;
        this.layoutName = layoutName;
    }
    
    public void execute(QueueableContext context) {
        try {
            ToolingApiServiceRest.ArchiveFile archiveFile = new ToolingApiServiceRest.ArchiveFile();
            archiveFile.pathInArchive = pathInArchive;
            archiveFile.fileName = layoutName;
            archiveFile.fileExtension = 'json';
            archiveFile.fileBody = Blob.valueOf(JSON.serialize(config));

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