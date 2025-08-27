public class UserProvisioningFinalizer implements System.Finalizer {
    private String contactId;
    private String userType;

    public UserProvisioningFinalizer(String contactId, String userType) {
        this.contactId = contactId;
        this.userType = userType;
    }

    public void execute(System.FinalizerContext context) {
        Exception ex = context.getException();
        System.debug('ex: ' + ex);
        if (ex != null) {
            Log__c logEntry = new Log__c();
            logEntry.Subject__c = 'Provisioning Failure - ' + DateTime.now().format();
            logEntry.Operation__c = 'User Provisioning';
            logEntry.Record_Id__c = contactId;
            logEntry.Status__c = 'Failed';
            logEntry.Error_Code__c = ex.getTypeName();
            logEntry.Error_Message__c = ex.getMessage();
            logEntry.Stack_Trace__c = ex.getStackTraceString();
            insert logEntry;
        }
    }
}