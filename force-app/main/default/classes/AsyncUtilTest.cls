@istest
public class AsyncUtilTest {
	@istest
	static void runAsyncScriptTest() {
		Set<Id> idsToCheck = new Set<Id>();

		Account a = TestDataFactory.getAccount();
		insert a;

		idsToCheck.add(a.Id);

		Test.startTest();
		AsyncUtil.runAsyncScript(idsToCheck, 'testType');
		Test.stopTest();
		
		Async_Request__c async = [SELECT Record_Id__c FROM Async_Request__c WHERE Record_Id__c = :a.Id];
		
		Assert.isTrue(async.Record_Id__c == a.Id);
	}

	@istest
	static void insertAsyncSingleTest() {
		Account a = TestDataFactory.getAccount();
		insert a;

		Test.startTest();
		Async_Request__c async = AsyncUtil.insertAsyncSingle(a.Id, 'testType');
		Test.stopTest();
		
		Assert.isTrue(async.Record_Id__c == a.Id && async.Status__c == 'Todo');
	}

	@istest
	static void updateAsyncSingleTest() {
		Account a = TestDataFactory.getAccount();
		insert a;

		Async_Request__c async = AsyncUtil.insertAsyncSingle(a.Id, 'testType');
		insert async;

		Test.startTest();
		AsyncUtil.updateAsyncSingle(async);
		Test.stopTest();
		
		Assert.isTrue(async.Attempts__c == 1);
	}

	@istest
	static void lockAsyncSingleTest() {
		Account a = TestDataFactory.getAccount();
		insert a;

		Async_Request__c async = AsyncUtil.insertAsyncSingle(a.Id, 'testType');
		async.Attempts__c = 3;
		insert async;

		Test.startTest();
		AsyncUtil.updateAsyncSingle(async);
		Test.stopTest();
		
		Assert.isTrue(async.Status__c == 'Locked');
	}

	@istest
	static void runBusinessCentralSyncCreatesAsyncTest() {
		Account vendorAccount = TestDataFactory.getAccount();
		vendorAccount.Vendor_business_central_number__c = 'V123';
		insert vendorAccount;

		Account customerAccount = TestDataFactory.getAccount();
		customerAccount.Customer_business_central_number__c = 'C123';
		insert customerAccount;

		Set<Id> vendorIds = new Set<Id>{vendorAccount.Id};
		Set<Id> customerIds = new Set<Id>{customerAccount.Id};

		Test.startTest();
		AsyncUtil.runBusinessCentralSync(vendorIds, customerIds);
		Test.stopTest();
		
		List<Async_Request__c> vendorAsyncs = [SELECT Type__c FROM Async_Request__c WHERE Record_Id__c = :vendorAccount.Id AND Type__c = 'BCUpsertVendor'];
		List<Async_Request__c> customerAsyncs = [SELECT Type__c FROM Async_Request__c WHERE Record_Id__c = :customerAccount.Id AND Type__c = 'BCUpsertCustomer'];
		
		Assert.areEqual(1, vendorAsyncs.size(), 'Should create BCUpsertVendor async request');
		Assert.areEqual(1, customerAsyncs.size(), 'Should create BCUpsertCustomer async request');
	}

	@istest
	static void runBusinessCentralSyncEmptyCollectionsTest() {
		Set<Id> emptyVendorIds = new Set<Id>();
		Set<Id> emptyCustomerIds = new Set<Id>();

		Test.startTest();
		AsyncUtil.runBusinessCentralSync(emptyVendorIds, emptyCustomerIds);
		Test.stopTest();
		
		List<Async_Request__c> allAsyncs = [SELECT Id FROM Async_Request__c WHERE Type__c IN ('BCUpsertVendor', 'BCUpsertCustomer')];
		
		Assert.areEqual(0, allAsyncs.size(), 'Should not create any async requests when collections are empty');
	}
}