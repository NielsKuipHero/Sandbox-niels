@Istest
public class JobTriggerTest {

	@istest
	public static void testCheckBeschikbaarheid(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		job.Name = 'test testtesttest test';
		job.cxsrec__Position_name__c = 'test testtesttest test';
		job.cxsrec__Status__c = 'Beschikbaar';
		Test.startTest();
		insert job;
		Test.stopTest();
	}
	@istest
	public static void testurenPerWeekBerekeningMaximaalAantaluren(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		job.Maximaal_aantal_uur__c = null;
		job.Minimaal_aantal_uur__c = 30;

		Test.startTest();
		insert job;
		Test.stopTest();

		cxsrec__cxsPosition__c newJob = [SELECT Id, Uren_per_week__c FROM cxsrec__cxsPosition__c LIMIT 1];
		System.assert(newJob.Uren_per_week__c == 'Minimaal 30 uur per week'); 
	}
	@istest
	public static void testurenPerWeekBerekeningGelijkAantaluren(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		job.Maximaal_aantal_uur__c = 30;
		job.Minimaal_aantal_uur__c = 30;
		
		Test.startTest();
		insert job;
		Test.stopTest();

		cxsrec__cxsPosition__c newJob = [SELECT Id, Uren_per_week__c FROM cxsrec__cxsPosition__c LIMIT 1];
		System.assert(newJob.Uren_per_week__c == '30 uur per week'); 

	}

	@istest
	public static void testCheckBeschikbaarheidUpdate(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		job.Name = 'test testtesttest test';
		job.cxsrec__Position_name__c = 'test testtesttest test';
		job.cxsrec__Status__c = 'Beschikbaar om over te nemen';
		insert job;

		Test.startTest();
		AntiRecursionCheck.firstRunJob = true;
		job.cxsrec__Status__c = 'Open';
		update job;
		Test.stopTest();

		cxsrec__cxsPosition__c newJob = [SELECT Id, Opnieuw_opgepakt_op__c FROM cxsrec__cxsPosition__c LIMIT 1];
		System.assert(newJob.Opnieuw_opgepakt_op__c != null);
	}

	@istest
	public static void testLinkedinNameShort(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		job.Name = 'test testtesttest test';
		job.cxsrec__Position_name__c = 'test testtesttest test';
		Test.startTest();
		insert job;
		Test.stopTest();

		cxsrec__cxsPosition__c newjob = [SELECT Name_is_not_external_friendly__c FROM cxsrec__cxsPosition__c LIMIT 1];
		system.assert(newjob.Name_is_not_external_friendly__C == false);
	}

	@istest
	public static void testLinkedinNameLong(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		job.Name = 'test testtesttesttesttest test';
		job.cxsrec__Position_name__c = 'test testtesttesttesttest test';
		Test.startTest();
		insert job;
		Test.stopTest();

		cxsrec__cxsPosition__c newjob = [SELECT Name_is_not_external_friendly__c FROM cxsrec__cxsPosition__c LIMIT 1];
		system.assert(newjob.Name_is_not_external_friendly__C == true);
	}

	@istest
	public static void testTeamsMail(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		Account acc = TestDataFactory.getSimpleAccount();


		job.Name = 'Programmeur';
		job.LinkedIn_Job_Title__c = job.Name;
		job.cxsrec__Position_name__c = 'Programmeur';
		job.Vestiging__c = 'Alkmaar';
		job.HERO_Stage__c = 'Open';
		job.cxsrec__Status__c = 'Open';
		job.HERO_Notes__c = 'Hallo';
		job.HERO_Customer_Job_Name__c = 'Programmeur';
		job.cxsrec__Job_start_date__c = Date.today();
		job.cxsrec__Account__c = acc.Id;
		job.Team__c = 'Team G-IP';
		job.HERO_Hours_per_week__c = '32';
		job.HERO_Duration__c = '6 maanden';

		Test.startTest();
		insert job;
		Test.stopTest();
	}

	@istest
	public static void testNotifyWebsite(){
		cxsrec__cxsPosition__c job = TestDataFactory.getPosition();
		Account acc = TestDataFactory.getSimpleAccount();

		job.Name = 'Programmeur';
		job.LinkedIn_Job_Title__c = job.Name;
		job.cxsrec__Position_name__c = 'Programmeur';
		job.Vestiging__c = 'Alkmaar';
		job.HERO_Stage__c = 'Open';
		job.cxsrec__Status__c = 'Open';
		job.HERO_Notes__c = 'Hallo';
		job.HERO_Customer_Job_Name__c = 'Programmeur';
		job.cxsrec__Job_start_date__c = Date.today();
		job.cxsrec__Account__c = acc.Id;
		job.Team__c = 'Team G-IP';
		job.HERO_Hours_per_week__c = '32';
		job.HERO_Duration__c = '6 maanden';
		job.Publish_to_website__c = true;

		Test.setMock(HttpCalloutMock.class, new WebsiteConnectorMock());

		Test.startTest();
		insert job;
		Test.stopTest();

		// cxsrec__cxsPosition__c newjob = [SELECT Website_Id__c FROM cxsrec__cxsPosition__c WHERE Id = :job.Id LIMIT 1];

		// System.debug('job website id after insert');
		// System.debug(newjob.Website_Id__c);

		// System.assert(newjob.Website_Id__c != null); 
	}
}