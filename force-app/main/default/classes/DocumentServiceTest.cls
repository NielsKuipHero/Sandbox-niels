@isTest
public class DocumentServiceTest {

    @isTest
    static void testSendDocument() {
        // Setup a mock HTTP response for sendDocument
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Operation-Location', 'testLocation');
        mockResponse.setStatusCode(202);
        mockResponse.setBody('{"message": "success"}');

        HttpRequest mockRequest = new HttpRequest();
        MockHttpResponseGenerator mock = new MockHttpResponseGenerator(mockRequest, mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);

        // Create a ContentVersion for testing
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'Test.pdf',
            VersionData = Blob.valueOf('Test data')
        );
        insert contentVersion;

        // Query the inserted ContentVersion to get the ContentDocumentId
        contentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];

        // Run the method
        Test.startTest();
        String result = DocumentService.sendDocument(contentVersion.ContentDocumentId, 'RVODocument');
        Test.stopTest();

        System.assertEquals('testLocation', result);
    }

    @isTest
    static void testRetrieveAndExtractOutput() {
        // Setup a mock HTTP response for retrieveOutput
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"status": "succeeded"}');

        HttpRequest mockRequest = new HttpRequest();
        MockHttpResponseGenerator mock = new MockHttpResponseGenerator(mockRequest, mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);

        String endpoint = 'https://test.endpoint';

        // Run the method
        Test.startTest();
        String result = DocumentService.retrieveAndExtractOutput(endpoint, 'RVODocument');
        Test.stopTest();

        System.assertEquals('{"status": "succeeded"}', result);
    }

    @isTest
    static void testGetBase64FromContentDocument() {
        // Create a ContentVersion for testing
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'Test.pdf',
            VersionData = Blob.valueOf('Test data')
        );
        insert contentVersion;

        // Query the inserted ContentVersion to get the ContentDocumentId
        contentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];

        // Run the method
        Test.startTest();
        String base64String = DocumentService.getBase64FromContentDocument(contentVersion.ContentDocumentId);
        Test.stopTest();

        System.assertNotEquals(null, base64String);
    }
}