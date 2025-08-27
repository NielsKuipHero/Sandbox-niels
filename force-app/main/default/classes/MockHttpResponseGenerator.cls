@isTest
global class MockHttpResponseGenerator implements HttpCalloutMock {
    private HttpRequest request;
    private HttpResponse response;

    global MockHttpResponseGenerator(HttpRequest req, HttpResponse res) {
        this.request = req;
        this.response = res;
    }

    global HttpResponse respond(HttpRequest req) {
        return response;
    }
}