/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class DocumentViewerControllerTest {

    @isTest
    static void testSupportedFileType() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create test content document
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test PDF Document';
        cv.PathOnClient = 'test.pdf';
        cv.VersionData = Blob.valueOf('Test PDF Content');
        cv.IsMajorVersion = true;
        insert cv;

        // Get Content Document ID
        Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        // Create ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = conDocId;
        cdl.LinkedEntityId = testAccount.Id;
        cdl.ShareType = 'V';
        insert cdl;

        Test.startTest();

        // Test single document retrieval
        DocumentViewerController.FileView result = DocumentViewerController.getContentVersionAsString(conDocId);
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals('Test PDF Document', result.title, 'Document title should match');
        System.assertEquals('Test PDF Document', result.label, 'Document label should match');
        System.assertEquals('application/pdf', result.fileType, 'File type should be PDF');
        System.assertEquals(true, result.previewable, 'PDF should be previewable');
        System.assertNotEquals(null, result.fileString, 'File string should not be null');

        // Test multiple documents retrieval
        List<DocumentViewerController.FileView> results = DocumentViewerController.getContentVersionsAsString(testAccount.Id);
        System.assertEquals(1, results.size(), 'Should return one document');
        System.assertEquals(result.title, results[0].title, 'Document titles should match');

        // Test null inputs
        DocumentViewerController.FileView nullResult = DocumentViewerController.getContentVersionAsString(null);
        System.assertEquals(null, nullResult, 'Null input should return null');

        List<DocumentViewerController.FileView> nullResults = DocumentViewerController.getContentVersionsAsString(null);
        System.assertEquals(null, nullResults, 'Null input should return null');

        Test.stopTest();
    }

    @isTest
    static void testUnsupportedFileType() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create test content document with unsupported file type
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'test.docx'; // Unsupported file extension
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        insert cv;

        // Get Content Document ID
        Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        // Create ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = conDocId;
        cdl.LinkedEntityId = testAccount.Id;
        cdl.ShareType = 'V';
        insert cdl;

        Test.startTest();

        // Test single document retrieval
        DocumentViewerController.FileView result = DocumentViewerController.getContentVersionAsString(conDocId);
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals('Test Document', result.title, 'Document title should match');
        System.assertEquals('Test Document', result.label, 'Document label should match');
        System.assertEquals('WORD_X', result.fileType, 'File type should be XYZ');
        System.assertEquals(false, result.previewable, 'Unknown file type should not be previewable');
        System.assertNotEquals(null, result.fileString, 'File string should not be null');

        // Test multiple documents retrieval
        List<DocumentViewerController.FileView> results = DocumentViewerController.getContentVersionsAsString(testAccount.Id);
        System.assertEquals(1, results.size(), 'Should return one document');
        System.assertEquals(result.title, results[0].title, 'Document titles should match');
        System.assertEquals(false, results[0].previewable, 'Unknown file type should not be previewable');

        Test.stopTest();
    }
}