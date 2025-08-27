@istest
public class ApplicationPickerControllerTest {
	@istest
	static void getRelevantApplicationsTest() {
		cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
		insert candi;

		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		insert job;

		cxsrec__cxsJob_application__c appl = TestDataFactory.getApplication(candi);
		appl.cxsrec__Position__c = job.Id;
		insert appl;

		Test.startTest();
		List<cxsrec__cxsJob_application__c> applications = ApplicationPickerController.getRelevantApplications(job.Id);
		Test.stopTest();

		Assert.isTrue(!applications.isEmpty());
	}

	@istest
	static void sendApplicationsTest() {
		cxsrec__cxsCandidate__c candi = TestDataFactory.getCandidate();
		insert candi;

		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		insert job;

		cxsrec__cxsJob_application__c appl = TestDataFactory.getApplication(candi);
		appl.cxsrec__Position__c = job.Id;
		insert appl;

		List<Id> applicationIds = new List<Id>();
		applicationIds.add(appl.Id);

		Test.startTest();
		List<Id> successIds = ApplicationPickerController.sendApplications(job.Id, applicationIds);
		// TODO platform event publish method aanpassen sr result returned wordt
		// TODO ook in placementtriggerhandler
		Test.stopTest();

		Assert.isTrue(!successIds.isEmpty());

		cxsrec__cxsPosition__c updatedJob = [SELECT Platform_Event_Last_Publish_DateTime__c FROM cxsrec__cxsPosition__c WHERE Id = :job.Id];
		Assert.isTrue(updatedJob.Platform_Event_Last_Publish_DateTime__c != null);
	}
}