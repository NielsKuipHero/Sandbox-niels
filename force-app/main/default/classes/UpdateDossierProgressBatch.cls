/**
 * Batch class to update dossier progress for placements
 * This batch processes placements and updates their dossier progress fields
 * based on the status of related dossier items.
 */
public with sharing class UpdateDossierProgressBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    private static final Integer DEFAULT_BATCH_SIZE = 200;
    private Integer batchSize;
    private String queryFilter;
    
    // Statistics tracking
    private Integer totalProcessed = 0;
    private Integer totalUpdated = 0;
    private Integer totalErrors = 0;
    private List<String> errorMessages = new List<String>();
    
    /**
     * Constructor with default settings
     */
    public UpdateDossierProgressBatch() {
        this(DEFAULT_BATCH_SIZE, null);
    }
    
    /**
     * Constructor with custom batch size
     * @param batchSize The number of records to process in each batch
     */
    public UpdateDossierProgressBatch(Integer batchSize) {
        this(batchSize, null);
    }
    
    /**
     * Constructor with custom batch size and query filter
     * @param batchSize The number of records to process in each batch
     * @param queryFilter Additional WHERE clause filter (without 'WHERE' keyword)
     */
    public UpdateDossierProgressBatch(Integer batchSize, String queryFilter) {
        this.batchSize = batchSize != null ? batchSize : DEFAULT_BATCH_SIZE;
        this.queryFilter = queryFilter;
    }
    
    /**
     * Start method - defines the scope of records to process
     * @param context The batchable context
     * @return Database.QueryLocator for the placements to process
     */
    public Database.QueryLocator start(Database.BatchableContext context) {
        String baseQuery = 'SELECT Id, Name, Status__c, Vendor__c, Vendor__r.Vendor_type__c, Customer__c, Broker__c, Professional__c, ' +
                          'Margin_only_vendor__c, Margin_only_vendor_second__c ' +
                          'FROM Placement__c';
        
        String finalQuery = baseQuery;
        
        // Add custom filter if provided
        if (String.isNotBlank(queryFilter)) {
            finalQuery += ' WHERE ' + queryFilter;
        }
        
        finalQuery += ' ORDER BY Id';
        
        System.debug('UpdateDossierProgressBatch query: ' + finalQuery);
        return Database.getQueryLocator(finalQuery);
    }
    
    /**
     * Execute method - processes each batch of placements
     * @param context The batchable context
     * @param scope The list of placements to process in this batch
     */
    public void execute(Database.BatchableContext context, List<Placement__c> scope) {
        try {
            System.debug('UpdateDossierProgressBatch processing ' + scope.size() + ' placements');
            
            // Get the service manager and required services
            PlacementServiceManager serviceManager = PlacementServiceManager.getInstance();
            CombinedDossierProgressService dossierProgressService = serviceManager.getCombinedDossierProgressService();
            
            // Update dossier progress for the placements in this batch
            dossierProgressService.updateDossierProgress(scope);
            
            totalProcessed += scope.size();
            totalUpdated += scope.size();
            
            System.debug('UpdateDossierProgressBatch successfully processed ' + scope.size() + ' placements');
            
        } catch (Exception e) {
            totalErrors++;
            String errorMsg = 'Error processing batch: ' + e.getMessage() + ' Stack: ' + e.getStackTraceString();
            errorMessages.add(errorMsg);
            System.debug(LoggingLevel.ERROR, errorMsg);
            
            // Continue processing other batches even if this one fails
        }
    }
    
    /**
     * Finish method - called when all batches are complete
     * @param context The batchable context
     */
    public void finish(Database.BatchableContext context) {
        System.debug('UpdateDossierProgressBatch completed');
        System.debug('Total placements processed: ' + totalProcessed);
        System.debug('Total placements updated: ' + totalUpdated);
        System.debug('Total errors: ' + totalErrors);
        
        if (!errorMessages.isEmpty()) {
            System.debug('Error messages:');
            for (String errorMsg : errorMessages) {
                System.debug(LoggingLevel.ERROR, errorMsg);
            }
        }
        
        // Optionally send email notification with results
        sendCompletionNotification();
    }
    
    /**
     * Sends a completion notification email with batch results
     */
    private void sendCompletionNotification() {
        try {
            String subject = 'Dossier Progress Update Batch Completed';
            String body = 'The dossier progress update batch has completed.\n\n';
            body += 'Summary:\n';
            body += '- Total placements processed: ' + totalProcessed + '\n';
            body += '- Total placements updated: ' + totalUpdated + '\n';
            body += '- Total errors: ' + totalErrors + '\n';
            
            if (!errorMessages.isEmpty()) {
                body += '\nErrors encountered:\n';
                for (String errorMsg : errorMessages) {
                    body += '- ' + errorMsg + '\n';
                }
            }
            
            // Send email to current user or system administrator
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[]{UserInfo.getUserEmail()});
            mail.setSubject(subject);
            mail.setPlainTextBody(body);
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Failed to send completion notification: ' + e.getMessage());
        }
    }
    
    /**
     * Static method to execute the batch with default settings
     */
    public static void executeBatch() {
        executeBatch(DEFAULT_BATCH_SIZE, null);
    }
    
    /**
     * Static method to execute the batch with custom batch size
     * @param batchSize The number of records to process in each batch
     */
    public static void executeBatch(Integer batchSize) {
        executeBatch(batchSize, null);
    }
    
    /**
     * Static method to execute the batch with custom parameters
     * @param batchSize The number of records to process in each batch
     * @param queryFilter Additional WHERE clause filter (without 'WHERE' keyword)
     */
    public static void executeBatch(Integer batchSize, String queryFilter) {
        UpdateDossierProgressBatch batch = new UpdateDossierProgressBatch(batchSize, queryFilter);
        Database.executeBatch(batch, batchSize);
    }
    
    /**
     * Static method to execute the batch for specific placement IDs
     * @param placementIds Set of placement IDs to process
     */
    public static void executeBatchForPlacementIds(Set<Id> placementIds) {
        if (placementIds != null && !placementIds.isEmpty()) {
            String idList = '';
            for (Id placementId : placementIds) {
                if (String.isNotBlank(idList)) {
                    idList += ',';
                }
                idList += '\'' + placementId + '\'';
            }
            String queryFilter = 'Id IN (' + idList + ')';
            executeBatch(DEFAULT_BATCH_SIZE, queryFilter);
        }
    }
}