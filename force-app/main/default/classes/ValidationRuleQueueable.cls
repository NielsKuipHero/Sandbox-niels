public with sharing class ValidationRuleQueueable implements Queueable, Database.AllowsCallouts {
    private String objectName;

    public ValidationRuleQueueable(String objectName) {
        this.objectName = objectName;
    }

    public void execute(QueueableContext context) {
        try {
            ToolingApiServiceRest.ToolingValidatonRule toolingValidationRule = new ToolingApiServiceRest.ToolingValidatonRule(objectName);
            String validationRulesJson = toolingValidationRule.getRecord();
            System.enqueueJob(new ValidationRuleStaticResourceQueueable(validationRulesJson, objectName));
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in ValidationRuleQueueable: ' + e.getMessage() + '\n' + e.getStackTraceString());
            throw e;
        }
    }
}