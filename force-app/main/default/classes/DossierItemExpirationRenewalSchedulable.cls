public class DossierItemExpirationRenewalSchedulable implements Schedulable {
	
	public void execute(SchedulableContext sc) {
		System.enqueueJob(new DossierItemExpirationRenewalQueueable());
	}
	
	private class DossierItemExpirationRenewalQueueable implements Queueable {
		
		public void execute(QueueableContext context) {
			DossierItemRenewalService renewalService = DossierItemServiceManager.getInstance().getDossierItemRenewalService();
			
			renewalService.renewDossierItemsExpiration();
		}
	}
}