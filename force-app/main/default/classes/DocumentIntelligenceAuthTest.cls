@isTest
public class DocumentIntelligenceAuthTest {

    @isTest
    static void testSendDocument() {
        // Mock HTTP response for sendDocument
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Operation-Location', 'testLocation');
        mockResponse.setStatusCode(202);
        mockResponse.setBody('{"message": "success"}');

        HttpRequest mockRequest = new HttpRequest();
        HttpCalloutMock mock = new MockHttpResponseGenerator(mockRequest, mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);

        DocumentIntelligenceAuth auth = new DocumentIntelligenceAuth('RVODocument');
        String base64value = 'dGVzdCBkYXRh';
        HttpResponse response = auth.sendDocument(base64value);

        System.assertEquals(202, response.getStatusCode());
    }

    @isTest
    static void testRetrieveOutput() {
        // Mock HTTP response for retrieveOutput
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"status": "succeeded"}');

        HttpRequest mockRequest = new HttpRequest();
        HttpCalloutMock mock = new MockHttpResponseGenerator(mockRequest, mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);

        DocumentIntelligenceAuth auth = new DocumentIntelligenceAuth('RVODocument');
        String endpoint = 'https://test.endpoint';
        HttpResponse response = auth.retrieveOutput(endpoint);

        System.assertEquals(200, response.getStatusCode());
    }

}