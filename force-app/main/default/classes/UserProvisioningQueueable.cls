public class UserProvisioningQueueable implements Queueable, Database.AllowsCallouts {

    private String contactId;
    private String userType;

    public UserProvisioningQueueable(String contactId, String userType) {
        this.contactId = contactId;
        this.userType = userType;
    }

    public void execute(QueueableContext context) {
        if (!ApexSwitchesState.userProvisioningEnabled) {
            return;
        }

        // Attach finalizer 
        System.attachFinalizer(new UserProvisioningFinalizer(contactId, userType));

        // Execute provisioning logic
        UserProvisioningService.provisionUser(contactId, userType);
    }
}