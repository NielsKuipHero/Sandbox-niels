public class QueueableHandler implements Queueable, Database.AllowsCallouts {

	public static void enqueueRecords(Id currentJobId) {
		/**
		 *  On/off Queueable Apex switch
		 */
		if (isQueueableEnabled() || Test.isRunningTest()) {
			List<AsyncApexJob> jobs = getAsyncApexJobs(currentJobId);
			// Already have one queued that isn't this one.
			if (jobs.isEmpty()){
				System.enqueueJob(new QueueableHandler());
			}
		}
	}

	public void execute(QueueableContext context){
		PlacementSelector placementSelector = new PlacementSelectorImpl();
		ContactSelector contactSelector = new ContactSelectorImpl();
		AccountSelector accountSelector = new AccountSelectorImpl();
		BusinessCentralConnectorV2 connector = new BusinessCentralConnectorV2(placementSelector, contactSelector, accountSelector);
		List<Async_Request__c> requests = getRequests(false, null);
		if(requests.size() == 0){
			return;
		}

		Async_Request__c currentRequest = requests[0];

		currentRequest.Last_Runtime__c = System.now();
		currentRequest = AsyncUtil.updateAsyncSingle(currentRequest);
		
		//TODO: Remove if/else in switch after phase out of old objects
		try{
			switch on currentRequest.Type__c {
				when 'BCNewProjectRequest' {
					if(((Id)currentRequest.Record_Id__c).getSobjectType().toString() == 'Placement__c'){
						connector.insertProjectRelatedRecords(currentRequest.Record_Id__c);
					}else{
						//BusinessCentralConnector.insertProjectRelatedRecords(currentRequest.Record_Id__c);
					}
				}
				when 'BCUpsertProject' {
					if(((Id)currentRequest.Record_Id__c).getSobjectType().toString() == 'Placement__c'){
						connector.upsertProject(currentRequest.Record_Id__c, true);
					}else{
						//BusinessCentralConnector.upsertProject(currentRequest.Record_Id__c, true);
					}
				}
				when 'BCUpsertCustomer' {
					if(((Id)currentRequest.Record_Id__c).getSobjectType().toString() == 'Account'){
						connector.upsertCustomer(currentRequest.Record_Id__c, true, null);
					}else{
						//BusinessCentralConnector.upsertCustomer(currentRequest.Record_Id__c, true, null);
					}
				}
				when 'BCUpsertVendor' {
					if(((Id)currentRequest.Record_Id__c).getSobjectType().toString() == 'Account'){
						connector.upsertVendor(currentRequest.Record_Id__c, true, null);
					}else{
						//BusinessCentralConnector.upsertVendor(currentRequest.Record_Id__c, true);
					}
				}
				when 'BCUpsertResource' {
					if(((Id)currentRequest.Record_Id__c).getSobjectType().toString() == 'Contact'){
						connector.upsertResource(currentRequest.Record_Id__c, true);
					}else{
						//BusinessCentralConnector.upsertResource(currentRequest.Record_Id__c, true);
					}
				}
				when 'BCUpsertJobPrices' {
					if(((Id)currentRequest.Record_Id__c).getSobjectType().toString() == 'Placement__c'){
						connector.upsertJobPrices(currentRequest.Record_Id__c, false, false);
					}else{
						//BusinessCentralConnector.upsertJobPrices(currentRequest.Record_Id__c, false);
					}
				}
				when 'BCUpsertPremiumService' {
					connector.upsertPremiumServices(currentRequest.Record_Id__c);
				}
				when 'MailControllerError' {
					MailController.resendErroredEmail(currentRequest);
				}
				when 'WebsiteJobRequest' {
					WebsiteConnector.executeWebsiteJobRequest(new List<Id>{currentRequest.Record_Id__c});
				}
				when 'VMSUpdatePlacement' {
					VMSService.updatePlacement(currentRequest.Record_Id__c);
				}
				when 'YoobiProjectRequest' {
					YoobiCall.upsertProjectInYoobi(currentRequest.Record_Id__c);
				}
				when 'YoobiProjectRequestCandidate' {
					YoobiCall.upsertProjectInYoobiProfessional(currentRequest.Record_Id__c);
				}
				
				when else{
					throw new AsyncException('Unknown Async type: ' + currentRequest.Type__c);
				}
			}

			currentRequest.Status__c = 'Executed';
			currentRequest.Error__c = false;
			currentRequest.Error_Message__c = '';

		}catch(Exception e){
			currentRequest.Status__c = currentRequest.Status__c != 'Locked' ? 'Error' : 'Locked';
			currentRequest.Error__c = true;
			currentRequest.Error_Message__c = e.getMessage();
		}

		update currentRequest;

		List<Async_Request__c> moreRequests = getRequests(false, currentRequest.Id);


		if (moreRequests.size() == 0) {
			return;
		}

		try {
			if(!Test.isRunningTest()){
				enqueueRecords(context.getJobId());
			}
		} catch (Exception ex) {
			System.debug('An error occurred: ' + ex.getMessage());
		}
	}

	public static List<Async_Request__c> getRequests (Boolean state, Id recordId){
		DateTime minutesSince = System.now().addMinutes(-1);
		
		String queryString = 'SELECT '
				+ 'Id, Record_Id__c, Type__c, Status__c, Last_Runtime__c, Attempts__c, Error_Message__c, ContentVersions__c,'
				+ 'ccAddresses__c, bccAddresses__c, Email_Body__c, toAdresses__c, OrgWideEmail__c, bodyChanged__c, Subject__c'
			+ ' FROM '
				+ 'Async_Request__c'
			+ ' WHERE'
				+ ' Status__c = \'Todo\''
			+ ' OR'
				+ ' (Status__c = \'Error\' AND Last_Runtime__c <= :minutesSince)';

		if(state == true && recordId != null){
			queryString += ' AND Id <> :recordId';
		}

		queryString += ' LIMIT 1';

		List<Async_Request__c> asyncs;

		try {
			asyncs = Database.query(queryString);
		} catch (Exception e) {
			// Handle the exception
			System.debug('An error occurred: ' + e.getMessage());
		}

		return asyncs;
	}

	private static Boolean isQueueableEnabled(){
		List<Apex_Switch__mdt> queueableSwitch = [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'Queueable'];

		return queueableSwitch[0].Enabled__c;
	}

	private static List<AsyncApexJob> getAsyncApexJobs(Id currentJobId) {
		List<AsyncApexJob> jobs = [
				SELECT Id, Status, ExtendedStatus
				FROM AsyncApexJob
				WHERE JobType = 'Queueable'
				AND (Status = 'Queued' OR Status = 'Holding' OR Status = 'Processing')
				AND ApexClass.Name = 'QueueableHandler' AND Id != :currentJobId
				ORDER BY CreatedDate ASC
				LIMIT 1
		];

		return jobs;
	}
}