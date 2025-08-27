@isTest
public with sharing class SimpleHttpCalloutMock implements HttpCalloutMock {
        private List<HttpResponse> responses;
    
        public SimpleHttpCalloutMock(List<HttpResponse> responses) {
            this.responses = responses;
        }
    
        public HttpResponse respond(HttpRequest request) {
            Assert.isTrue(responses.Size() > 0, 'Mock called, but no more responses available, endpoint: ' + request.getEndpoint());
            return responses.remove(0);
        }
    }