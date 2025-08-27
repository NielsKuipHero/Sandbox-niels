@isTest
public with sharing class FileUploadControllerTest {
	// @isTest
	// public static void insertChunkedFileTest() {
	// 	Account a = TestDataFactory.getAccount();
	// 	insert a;

	// 	String fileName = 'Test file';
	// 	String contents = 'WWEgYm95IEpha2UgUGF1bA==';

	// 	Test.startTest();
	// 	Id contentVersionId = FileUploadController.uploadChunkedFile(a.Id, fileName, contents, '');
	// 	Test.stopTest();

	// 	ContentVersion cV = [SELECT Title, VersionData FROM ContentVersion WHERE Id = :contentVersionId];

	// 	Assert.areEqual(fileName, cV.Title);
	// 	Assert.areEqual(EncodingUtil.base64Decode(contents).toString(), cV.VersionData.toString());
	// }

	// @isTest
    // public static void deleteContentDocumentTest() {
    //     Account a = TestDataFactory.getAccount();
	// 	insert a;

	// 	ContentDocumentLink cDLInsert = TestDataFactory.getContentDocumentLink(a.Id);
	// 	insert cDLInsert;
		
	// 	ContentDocumentLink cDL = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE Id = :cDLInsert.Id];

	// 	Test.startTest();
	// 	FileUploadController.deleteFile(cDL.ContentDocumentId);
	// 	Test.stopTest();

	// 	List<ContentDocumentLink> cDLResultList = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :a.Id];
		
	// 	Assert.areEqual(0, cDLResultList.size());
    // }
	
	// @isTest
	// public static void deleteContentVersionTest() {
	// 	Account a = TestDataFactory.getAccount();
	// 	insert a;

	// 	ContentDocumentLink cDLInsert = TestDataFactory.getContentDocumentLink(a.Id);
	// 	insert cDLInsert;
		
	// 	ContentDocumentLink cDL = [SELECT ContentDocument.LatestPublishedVersionId FROM ContentDocumentLink WHERE Id = :cDLInsert.Id];

	// 	Test.startTest();
	// 	FileUploadController.deleteFile(cDL.ContentDocument.LatestPublishedVersionId);
	// 	Test.stopTest();

	// 	List<ContentDocumentLink> cDLResultList = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :a.Id];
		
	// 	Assert.areEqual(0, cDLResultList.size());
	// }
	
	// @isTest
	// public static void getFilesForObjectTest() {
	// 	Account a = TestDataFactory.getAccount();
	// 	insert a;

	// 	String fileName = 'Test file';
	// 	String contents = 'WWEgYm95IEpha2UgUGF1bA==';

	// 	FileUploadController.uploadChunkedFile(a.Id, fileName, contents, '');

	// 	Test.startTest();
	// 	List<Map<String, Object>> files = FileUploadController.getFilesForObject(a.Id);
	// 	Test.stopTest();

	// 	Assert.areEqual(1, files.size());
	// 	Assert.areEqual(fileName, files[0].get('Title'));
	// }
	
	// @isTest
	// public static void getFilesForMultipleObjectsTest() {
	// 	Account a = TestDataFactory.getAccount();
	// 	insert a;

	// 	User u = TestDataFactory.getSimpleUser();
	// 	insert u;

	// 	String fileName = 'Test file';
	// 	String contents = 'WWEgYm95IEpha2UgUGF1bA==';

	// 	FileUploadController.uploadChunkedFile(a.Id, fileName, contents, '');

	// 	String fileName2 = 'Test file2';
	// 	String contents2 = 'WWFhcyBxdWVlbiBzbGF5eQ==';

	// 	FileUploadController.uploadChunkedFile(u.Id, fileName2, contents2, '');

	// 	Test.startTest();
	// 	Map<Id, List<Map<String, Object>>> files = FileUploadController.getFilesForMultipleObjects(new List<Id>{a.Id, u.Id});
	// 	Test.stopTest();

	// 	Assert.areEqual(2, files.size());
	// 	Assert.areEqual(fileName, files.get(a.Id)[0].get('Title'));
	// 	Assert.areEqual(fileName2, files.get(u.Id)[0].get('Title'));
	// }
}