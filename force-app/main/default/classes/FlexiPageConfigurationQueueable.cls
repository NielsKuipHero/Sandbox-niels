public class FlexiPageConfigurationQueueable implements Queueable, Database.AllowsCallouts {
    private String layoutName;
    
    public FlexiPageConfigurationQueueable(String layoutName) {
        this.layoutName = layoutName;
    }
    
    public void execute(QueueableContext context) {
        try {
            if (String.isBlank(layoutName)) {
                System.debug(LoggingLevel.ERROR, 'Invalid parameters: objectName and layoutName must not be blank');
                return;
            }

            FlexiPageConfigurationController.Configuration config = 
                FlexiPageConfigurationController.getConfiguration(layoutName);
            
            if (config == null) {
                System.debug(LoggingLevel.ERROR, 'Failed to retrieve configuration for ' + layoutName);
                return;
            }

            // Chain to the next queueable for static resource update
            System.enqueueJob(new FlexiPageStaticResourceQueueable(config, layoutName));
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in FlexiPageConfigurationQueueable: ' + e.getMessage() + '\n' + e.getStackTraceString());
            throw e;
        }
    }
}