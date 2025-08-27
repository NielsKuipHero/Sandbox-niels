public class InsuranceRequirementsBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    private Integer totalProcessed = 0;
    private Integer totalErrors = 0;
    private List<String> errorMessages = new List<String>();
    private InsuranceRequirementsService insuranceRequirementsService;
    private DossierSelector dossierSelector;
    private PlacementSelector placementSelector;
    
    public InsuranceRequirementsBatch() {
        this.dossierSelector = new DossierSelectorImpl();
        this.placementSelector = new PlacementSelectorImpl();
        this.insuranceRequirementsService = new InsuranceRequirementsService(dossierSelector, placementSelector);
    }
    
    @TestVisible
    private InsuranceRequirementsBatch(DossierSelector dossierSelector, PlacementSelector placementSelector, InsuranceRequirementsService insuranceRequirementsService) {
        this.dossierSelector = dossierSelector;
        this.placementSelector = placementSelector;
        this.insuranceRequirementsService = insuranceRequirementsService;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Account__c, 
            Prof_liability_insurance_required__c, 
            Business_liability_insurance_required__c, 
            Business_liability_min_incident_coverage__c, 
            Business_liability_min_yearly_coverage__c, 
            Prof_liability_min_incident_coverage__c, 
            Prof_liability_min_yearly_coverage__c
            FROM Dossier__c
            WHERE Account__c != null
        ]);
    }
    
    public void execute(Database.BatchableContext BC, List<Dossier__c> scope) {
        try {
            // Extract vendor IDs from the batch
            Set<Id> vendorIds = new Set<Id>();
            for (Dossier__c dossier : scope) {
                if (dossier.Account__c != null) {
                    vendorIds.add(dossier.Account__c);
                }
            }
            
            if (vendorIds.isEmpty()) {
                System.debug('No valid vendor IDs found in batch');
                return;
            }
            
            // Create map of dossiers by vendor ID
            Map<Id, Dossier__c> dossiersByVendorId = new Map<Id, Dossier__c>();
            for (Dossier__c dossier : scope) {
                if (dossier.Account__c != null) {
                    dossiersByVendorId.put(dossier.Account__c, dossier);
                }
            }

            System.debug('dossiersByVendorId: ' + dossiersByVendorId.keySet());
            
            // Get max insurance requirements for all vendors in this batch
            Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorId = 
                placementSelector.getMaxInsuranceRequirementsByVendorIds(dossiersByVendorId.keySet());

            System.debug('maxInsuranceRequirementsByVendorId: ' + maxInsuranceRequirementsByVendorId);
            
            // Calculate requirements for all vendors in this batch
            List<Dossier__c> dossiersToUpdate = calculateRequirementsForBatch(
                dossiersByVendorId, 
                maxInsuranceRequirementsByVendorId
            );
            
            // Update all dossiers in this batch
            if (!dossiersToUpdate.isEmpty()) {
                dossierSelector.updateDossiers(dossiersToUpdate);
                totalProcessed += dossiersToUpdate.size();
                System.debug('Successfully updated insurance requirements for ' + dossiersToUpdate.size() + ' vendor dossiers in batch');
            }
            
        } catch (Exception e) {
            totalErrors += scope.size();
            String errorMsg = 'Error processing batch: ' + e.getMessage();
            errorMessages.add(errorMsg);
            System.debug(errorMsg);
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        System.debug('Insurance Requirements Batch Processing Completed:');
        System.debug('Total dossiers processed: ' + totalProcessed);
        System.debug('Total errors: ' + totalErrors);
        
        if (!errorMessages.isEmpty()) {
            System.debug('Error messages:');
            for (String errorMsg : errorMessages) {
                System.debug(errorMsg);
            }
        }
        
        // Send completion email if needed
        sendCompletionEmail(BC);
    }
    
    /**
     * Calculate requirements for vendors in this batch
     */
    private List<Dossier__c> calculateRequirementsForBatch(
        Map<Id, Dossier__c> dossiersByVendorId, 
        Map<Id, Map<String, Object>> maxInsuranceRequirementsByVendorId
    ) {
        List<Dossier__c> dossiersToUpdate = new List<Dossier__c>();
        
        for (Id vendorId : dossiersByVendorId.keySet()) {
            Dossier__c dossier = dossiersByVendorId.get(vendorId);
            Map<String, Object> placementAggregation = maxInsuranceRequirementsByVendorId.get(vendorId);
            
            // Calculate requirements using the existing service logic
            InsuranceRequirementsService.InsuranceRequirementsResult maxPlacementRequirements = 
                insuranceRequirementsService.fromMaxPlacementRequirements(vendorId, placementAggregation);
            
            // Create update record
            Dossier__c dossierUpdate = insuranceRequirementsService.createDossierUpdate(dossier.Id, maxPlacementRequirements);
            dossiersToUpdate.add(dossierUpdate);
        }
        
        return dossiersToUpdate;
    }
    
    /**
     * Send completion email with results
     */
    private void sendCompletionEmail(Database.BatchableContext BC) {
        try {
            AsyncApexJob job = [
                SELECT Id, Status, NumberOfErrors, JobItemsProcessed, 
                       TotalJobItems, CreatedBy.Email
                FROM AsyncApexJob 
                WHERE Id = :BC.getJobId()
            ];
            
            String emailBody = 'Insurance Requirements Batch Processing Completed\n\n';
            emailBody += 'Job ID: ' + job.Id + '\n';
            emailBody += 'Status: ' + job.Status + '\n';
            emailBody += 'Total Job Items: ' + job.TotalJobItems + '\n';
            emailBody += 'Items Processed: ' + job.JobItemsProcessed + '\n';
            emailBody += 'Number of Errors: ' + job.NumberOfErrors + '\n';
            emailBody += 'Dossiers Processed: ' + totalProcessed + '\n';
            emailBody += 'Dossiers with Errors: ' + totalErrors + '\n';
            
            if (!errorMessages.isEmpty()) {
                emailBody += '\nError Messages:\n';
                for (String errorMsg : errorMessages) {
                    emailBody += '- ' + errorMsg + '\n';
                }
            }
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { job.CreatedBy.Email });
            mail.setSubject('Insurance Requirements Batch Processing Complete');
            mail.setPlainTextBody(emailBody);
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            
        } catch (Exception e) {
            System.debug('Error sending completion email: ' + e.getMessage());
        }
    }
    
    /**
     * Static method to execute the batch
     * @param batchSize Size of each batch (default 200)
     */
    public static void executeBatch(Integer batchSize) {
        if (batchSize == null || batchSize <= 0) {
            batchSize = 200;
        }
        
        InsuranceRequirementsBatch batch = new InsuranceRequirementsBatch();
        Database.executeBatch(batch, batchSize);
    }
    
    /**
     * Static method to execute the batch with default batch size
     */
    public static void executeBatch() {
        executeBatch(200);
    }
}