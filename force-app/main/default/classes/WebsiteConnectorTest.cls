@istest
public class WebsiteConnectorTest
{
	@istest
	public static void executeWebsiteJobRequestInterim(){
		User u = TestDataFactory.getSimpleUser();
		u.MobilePhone = '0612345678';
		insert u;
		
		Account a = TestDataFactory.getSimpleAccount();
		insert a;

		Contact c = TestDataFactory.getSimpleContact(a.Id);
		c.Related_to_user__c = u.Id;
		insert c;

		cxsrec__cxsPosition__c j = TestDataFactory.getPosition();
		j.Publish_to_website__c = true;
		j.cxsrec__HR_advisor__c = c.Id;
		j.cxsrec__Recruiter__c = c.Id;
		j.RecordTypeId = '0120X000000NJoYQAW';

		Test.setMock(HttpCalloutMock.class, new WebsiteConnectorMock());

		Test.startTest();
		insert j;
		Test.stopTest();
	}
	
	@istest
	public static void executeWebsiteJobRequestInternal(){
		User u = TestDataFactory.getSimpleUser();
		u.MobilePhone = '0612345678';
		insert u;
		
		Account a = TestDataFactory.getSimpleAccount();
		insert a;

		Contact c = TestDataFactory.getSimpleContact(a.Id);
		c.Related_to_user__c = u.Id;
		insert c;

		cxsrec__cxsPosition__c j = TestDataFactory.getPosition();
		j.Publish_to_website__c = true;
		j.cxsrec__HR_advisor__c = c.Id;
		j.cxsrec__Recruiter__c = c.Id;
		j.RecordTypeId = '0120X000000OgusQAC';

		Test.setMock(HttpCalloutMock.class, new WebsiteConnectorMock());

		Test.startTest();
		insert j;
		Test.stopTest();
	}
	
	@istest
	public static void executeWebsiteJobRequestWS(){
		User u = TestDataFactory.getSimpleUser();
		u.MobilePhone = '0612345678';
		insert u;
		
		Account a = TestDataFactory.getSimpleAccount();
		insert a;

		Contact c = TestDataFactory.getSimpleContact(a.Id);
		c.Related_to_user__c = u.Id;
		insert c;

		cxsrec__cxsPosition__c j = TestDataFactory.getPosition();
		j.Publish_to_website__c = true;
		j.cxsrec__HR_advisor__c = c.Id;
		j.cxsrec__Recruiter__c = c.Id;
		j.RecordTypeId = '0120X000000OguxQAC';

		Test.setMock(HttpCalloutMock.class, new WebsiteConnectorMock());

		Test.startTest();
		insert j;
		Test.stopTest();
	}
}