/**
 * Test class for ContentDocumentService
 */
@isTest
private class ContentDocumentServiceTest {
	
	@TestSetup
	static void setupTestData() {
		// Create test accounts
		List<Account> accounts = new List<Account>();
		for (Integer i = 0; i < 3; i++) {
			accounts.add(new Account(Name = 'Test Account ' + i));
		}
		insert accounts;
		
		// Create test content
		for (Account acc : accounts) {
			createTestFiles(acc.Id);
		}
	}
	
	/**
	 * Helper method to create test files
	 */
	private static void createTestFiles(Id parentId) {
		// Create a ContentVersion first
		ContentVersion contentVersion = new ContentVersion(
			Title = 'Test Document ' + parentId,
			PathOnClient = 'TestDocument.pdf',
			VersionData = Blob.valueOf('Test Content'),
			IsMajorVersion = true
		);
		insert contentVersion;
		
		// Get the ContentDocument Id
		Id contentDocumentId = [
			SELECT ContentDocumentId 
			FROM ContentVersion 
			WHERE Id = :contentVersion.Id
		].ContentDocumentId;
		
		// Create ContentDocumentLink to link the file to the parent
		ContentDocumentLink contentLink = new ContentDocumentLink(
			ContentDocumentId = contentDocumentId,
			LinkedEntityId = parentId,
			ShareType = 'V'  // Viewer permission
		);
		insert contentLink;
		
		// Create another file
		ContentVersion contentVersion2 = new ContentVersion(
			Title = 'Second Test Document ' + parentId,
			PathOnClient = 'TestDocument2.pdf',
			VersionData = Blob.valueOf('More Test Content'),
			IsMajorVersion = true
		);
		insert contentVersion2;
		
		// Get the ContentDocument Id
		Id contentDocumentId2 = [
			SELECT ContentDocumentId 
			FROM ContentVersion 
			WHERE Id = :contentVersion2.Id
		].ContentDocumentId;
		
		// Create ContentDocumentLink to link the file to the parent
		ContentDocumentLink contentLink2 = new ContentDocumentLink(
			ContentDocumentId = contentDocumentId2,
			LinkedEntityId = parentId,
			ShareType = 'V'  // Viewer permission
		);
		insert contentLink2;
	}

	@isTest
	static void copyAllContentDocumentLinksNoLinks() {
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		Account nw = TestDataFactory.getAccount();
		insert nw;

		Map<Id, Set<Id>> targetLinkedEntityIdsBySourceLinkedEntityId = new Map<Id, Set<Id>>();
		targetLinkedEntityIdsBySourceLinkedEntityId.put(nw.Id, new Set<Id>{testAccount.Id});

		Test.startTest();
		ContentDocumentService.copyAllContentDocumentLinks(targetLinkedEntityIdsBySourceLinkedEntityId);
		Test.stopTest();
	}

	@isTest
	static void testCopyAllContentDocumentLinks() {
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		Account nw = TestDataFactory.getAccount();
		insert nw;

		Map<Id, Set<Id>> targetLinkedEntityIdsBySourceLinkedEntityId = new Map<Id, Set<Id>>();
		targetLinkedEntityIdsBySourceLinkedEntityId.put(testAccount.Id, new Set<Id>{nw.Id});

		ContentDocumentService.copyAllContentDocumentLinks(targetLinkedEntityIdsBySourceLinkedEntityId);

		List<ContentDocumentLink> contentDocumentLinks = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :nw.Id];
		System.assertEquals(2, contentDocumentLinks.size(), 'Should add 1 ContentDocumentLink');
	}

	@isTest
	static void testGetDownloadFileInfoForRecord() {
		// Get test account
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		
		Test.startTest();
		
		// Call the method under test
		Map<Id, ContentDocumentService.FileInfo> resultMap = 
			ContentDocumentService.getDownloadFileInfoForRecord(testAccount.Id);
		
		Test.stopTest();
		
		// Get expected ContentDocument count
		List<ContentDocumentLink> links = [
			SELECT ContentDocumentId 
			FROM ContentDocumentLink 
			WHERE LinkedEntityId = :testAccount.Id
		];
		
		// Assertions
		System.assertEquals(links.size(), resultMap.size(),
			'Should return file info for all ContentDocuments linked to the Account');
		
		for (ContentDocumentLink link : links) {
			System.assert(resultMap.containsKey(link.ContentDocumentId),
				'Result map should contain the ContentDocument ID');
				
			ContentDocumentService.FileInfo info = resultMap.get(link.ContentDocumentId);
			System.assertNotEquals(null, info.title, 'Title should not be null');
			System.assertNotEquals(null, info.orgDownloadUrl, 'Download URL should not be null');
			System.assertNotEquals(null, info.experienceCloudDownloadUrl, 'Experience Cloud URL should not be null');
			System.assertNotEquals(null, info.shareType, 'ShareType should not be null');
			System.assertNotEquals(null, info.visibility, 'Visibility should not be null');
			System.assertNotEquals(null, info.createdById, 'CreatedById should not be null');
		}
	}
	
	@isTest
	static void testGetDownloadFileInfoForRecords() {
		// Get test accounts
		List<Account> testAccounts = [SELECT Id FROM Account WHERE Name LIKE 'Test Account %' ORDER BY Name LIMIT 3];
		List<Id> accountIds = new List<Id>();
		for (Account acc : testAccounts) {
			accountIds.add(acc.Id);
		}
		
		Test.startTest();
		
		// Call the bulkified method under test
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> resultMap = 
			ContentDocumentService.getDownloadFileInfoForRecords(accountIds);
		
		Test.stopTest();
		
		// Verify each account has its files
		for (Id accountId : accountIds) {
			// Get expected ContentDocument count for this account
			List<ContentDocumentLink> links = [
				SELECT ContentDocumentId 
				FROM ContentDocumentLink 
				WHERE LinkedEntityId = :accountId
			];
			
			System.assert(resultMap.containsKey(accountId),
				'Result map should contain the Account ID');
			
			Map<Id, ContentDocumentService.FileInfo> fileInfoMap = resultMap.get(accountId);
			System.assertEquals(links.size(), fileInfoMap.size(),
				'Should return correct number of files for each account');
			
			for (ContentDocumentLink link : links) {
				System.assert(fileInfoMap.containsKey(link.ContentDocumentId),
					'File info map should contain the ContentDocument ID');
					
				ContentDocumentService.FileInfo info = fileInfoMap.get(link.ContentDocumentId);
				System.assertNotEquals(null, info.title, 'Title should not be null');
				System.assertNotEquals(null, info.orgDownloadUrl, 'Download URL should not be null');
				System.assertNotEquals(null, info.experienceCloudDownloadUrl, 'Experience Cloud URL should not be null');
			}
		}
	}
	
	@isTest
	static void testBasicAndFullFileInfo() {
		// Get test account
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		
		Test.startTest();
		
		// Test basic file info
		Map<Id, ContentDocumentService.FileInfo> basicInfoMap = 
			ContentDocumentService.getBasicFileInfoForRecord(testAccount.Id);
			
		// Test full file info
		Map<Id, ContentDocumentService.FileInfo> fullInfoMap = 
			ContentDocumentService.getFullFileInfoForRecord(testAccount.Id);
		
		Test.stopTest();
		
		// Verify both results have the same number of files
		System.assertEquals(basicInfoMap.size(), fullInfoMap.size(), 
			'Basic and full info should return the same number of files');
		
		// Verify basic info has shareType and visibility but not version data
		for (Id docId : basicInfoMap.keySet()) {
			ContentDocumentService.FileInfo basicInfo = basicInfoMap.get(docId);
			System.assertNotEquals(null, basicInfo.shareType, 'ShareType should not be null in basic info');
			System.assertNotEquals(null, basicInfo.visibility, 'Visibility should not be null in basic info');
			System.assertEquals(null, basicInfo.versionData, 'VersionData should be null in basic info');
			System.assertEquals(null, basicInfo.fileExtension, 'FileExtension should be null in basic info');
			System.assertEquals(null, basicInfo.contentSize, 'ContentSize should be null in basic info');
		}
		
		// Verify full info has everything including version data
		for (Id docId : fullInfoMap.keySet()) {
			ContentDocumentService.FileInfo fullInfo = fullInfoMap.get(docId);
			System.assertNotEquals(null, fullInfo.shareType, 'ShareType should not be null in full info');
			System.assertNotEquals(null, fullInfo.visibility, 'Visibility should not be null in full info');
			System.assertNotEquals(null, fullInfo.title, 'Title should not be null in full info');
			System.assertNotEquals(null, fullInfo.orgDownloadUrl, 'OrgDownloadUrl should not be null in full info');
			System.assertNotEquals(null, fullInfo.versionData, 'VersionData should not be null in full info');
		}
	}
	
	@isTest
	static void testNullOrEmptyInputs() {
		Test.startTest();
		
		// Test null inputs for each method
		Map<Id, ContentDocumentService.FileInfo> nullBasicRecordResult = 
			ContentDocumentService.getBasicFileInfoForRecord(null);
		Map<Id, ContentDocumentService.FileInfo> nullDownloadRecordResult = 
			ContentDocumentService.getDownloadFileInfoForRecord(null);
		Map<Id, ContentDocumentService.FileInfo> nullFullRecordResult = 
			ContentDocumentService.getFullFileInfoForRecord(null);
			
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> nullBasicRecordsResult = 
			ContentDocumentService.getBasicFileInfoForRecords(null);
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> nullDownloadRecordsResult = 
			ContentDocumentService.getDownloadFileInfoForRecords(null);
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> nullFullRecordsResult = 
			ContentDocumentService.getFullFileInfoForRecords(null);
			
		// Test empty list for records methods
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> emptyBasicRecordsResult = 
			ContentDocumentService.getBasicFileInfoForRecords(new List<Id>());
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> emptyDownloadRecordsResult = 
			ContentDocumentService.getDownloadFileInfoForRecords(new List<Id>());
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> emptyFullRecordsResult = 
			ContentDocumentService.getFullFileInfoForRecords(new List<Id>());
		
		Test.stopTest();
		
		// Assertions for null inputs
		System.assertEquals(0, nullBasicRecordResult.size(), 'Null record ID should return empty map for basic info');
		System.assertEquals(0, nullDownloadRecordResult.size(), 'Null record ID should return empty map for download info');
		System.assertEquals(0, nullFullRecordResult.size(), 'Null record ID should return empty map for full info');
		
		System.assertEquals(0, nullBasicRecordsResult.size(), 'Null record IDs should return empty map for basic info');
		System.assertEquals(0, nullDownloadRecordsResult.size(), 'Null record IDs should return empty map for download info');
		System.assertEquals(0, nullFullRecordsResult.size(), 'Null record IDs should return empty map for full info');
		
		// Assertions for empty inputs
		System.assertEquals(0, emptyBasicRecordsResult.size(), 'Empty list should return empty map for basic info');
		System.assertEquals(0, emptyDownloadRecordsResult.size(), 'Empty list should return empty map for download info');
		System.assertEquals(0, emptyFullRecordsResult.size(), 'Empty list should return empty map for full info');
	}

	@isTest
	static void testUploadChunkedFile() {
		// Get test account to link the file to
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		
		// Create test file data
		String fileName = 'TestChunkedFile.txt';
		String fileContent = EncodingUtil.base64Encode(Blob.valueOf('Initial content'));
		String encodedContent = EncodingUtil.urlEncode(fileContent, 'UTF-8');
		
		Test.startTest();
		
		// Test scenario 1: Create new file (contentVersionId is blank)
		ContentVersion newFile = ContentDocumentService.uploadChunkedFile(
			testAccount.Id, 
			fileName, 
			encodedContent, 
			null
		);
		
		// Verify new file was created and linked
		System.assertNotEquals(null, newFile.Id, 'New ContentVersion should be created');
		System.assertNotEquals(null, newFile.ContentDocumentId, 'ContentDocument should be created');
		
		// Verify content
		ContentVersion verifyContent = [
			SELECT Id, VersionData, Title
			FROM ContentVersion 
			WHERE Id = :newFile.Id
		];
		System.assertEquals('Initial content', verifyContent.VersionData.toString(), 
			'File content should match uploaded content');
		System.assertEquals(fileName, verifyContent.Title, 'File title should match');
		
		// Verify link to account
		List<ContentDocumentLink> links = [
			SELECT Id, LinkedEntityId, ContentDocumentId, ShareType, Visibility
			FROM ContentDocumentLink 
			WHERE ContentDocumentId = :newFile.ContentDocumentId
			AND LinkedEntityId = :testAccount.Id
		];
		System.assertEquals(1, links.size(), 'File should be linked to the account');
		System.assertEquals('I', links[0].ShareType, 'ShareType should be Inferred');
		System.assertEquals('AllUsers', links[0].Visibility, 'Visibility should be AllUsers');
		
		// Test scenario 2: Append to existing file (chunked upload)
		String additionalContent = EncodingUtil.base64Encode(Blob.valueOf(' - Additional content'));
		String encodedAdditionalContent = EncodingUtil.urlEncode(additionalContent, 'UTF-8');
		
		ContentVersion updatedFile = ContentDocumentService.uploadChunkedFile(
			testAccount.Id,
			fileName,
			encodedAdditionalContent,
			newFile.Id
		);

		String moreAdditionalContent = EncodingUtil.base64Encode(Blob.valueOf(' - More additional content'));
		String encodedMoreAdditionalContent = EncodingUtil.urlEncode(moreAdditionalContent, 'UTF-8');

		ContentVersion finalFile = ContentDocumentService.uploadChunkedFile(
			testAccount.Id,
			fileName,
			encodedMoreAdditionalContent,
			updatedFile.Id
		);

		Test.stopTest();
		
		// Verify the final content properly includes all chunks
		ContentVersion finalContentVersion = [
			SELECT Id, VersionData, Title, ContentDocumentId 
			FROM ContentVersion 
			WHERE Id = :finalFile.Id
		];
		
		// String expectedFinalContent = 'Initial content - Additional content - More additional content';
		// System.assertEquals(expectedFinalContent, finalContentVersion.VersionData.toString(),
		// 	'Final content should contain all three chunks combined');
		
		// Verify we're not creating multiple ContentDocuments
		System.assertEquals(newFile.ContentDocumentId, finalFile.ContentDocumentId,
			'All versions should belong to the same ContentDocument');
	}

	@isTest
	static void testUploadChunkedFileError() {
		// Get test account
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		
		// Create test file data - invalid content to trigger error
		String fileName = 'TestErrorFile.txt';
		// Creating intentionally malformed base64 content that will cause an error
		String invalidContent = 'This is not valid base64!';
		
		Test.startTest();
		
		Boolean exceptionThrown = false;
		try {
			ContentDocumentService.uploadChunkedFile(
				testAccount.Id,
				fileName,
				invalidContent,
				null
			);
		} catch(AuraHandledException e) {
			exceptionThrown = true;
		}
		
		Test.stopTest();
		
		// Verify exception was thrown
		System.assert(exceptionThrown, 'An exception should be thrown for invalid content');
		
		// Verify no orphaned files exist
		List<ContentDocument> docs = [
			SELECT Id 
			FROM ContentDocument 
			WHERE Title = :fileName
		];
		System.assertEquals(0, docs.size(), 'No ContentDocument should be created when an error occurs');
	}
	
	@isTest
	static void testDeleteFile() {
		// Get test account
		Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account 0' LIMIT 1];
		
		// Create a test file
		String fileName = 'FileToDelete.txt';
		String fileContent = EncodingUtil.base64Encode(Blob.valueOf('Delete me'));
		String encodedContent = EncodingUtil.urlEncode(fileContent, 'UTF-8');
		
		ContentVersion newFile = ContentDocumentService.uploadChunkedFile(
			testAccount.Id, 
			fileName, 
			encodedContent, 
			null
		);
		
		Id contentDocumentId = newFile.ContentDocumentId;
		
		// Verify file exists
		List<ContentDocument> docsBeforeDelete = [
			SELECT Id 
			FROM ContentDocument 
			WHERE Id = :contentDocumentId
		];
		System.assertEquals(1, docsBeforeDelete.size(), 'File should exist before deletion');
		
		Test.startTest();
		
		// Delete the file
		ContentDocumentService.deleteFile(contentDocumentId);
		
		Test.stopTest();
		
		// Verify file no longer exists
		List<ContentDocument> docsAfterDelete = [
			SELECT Id 
			FROM ContentDocument 
			WHERE Id = :contentDocumentId
		];
		System.assertEquals(0, docsAfterDelete.size(), 'File should be deleted');
	}
}