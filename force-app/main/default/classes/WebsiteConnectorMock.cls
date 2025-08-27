@istest
global class WebsiteConnectorMock implements HttpCalloutMock {
	global HTTPResponse respond(HTTPRequest req) {
		HttpResponse res = new HttpResponse();
		res.setBody('');

		String str = req.getEndpoint();
		
		switch on req.getMethod() {
			when 'POST' {
				res.setBody('{"success":true,"data":[{"action":"update","site":"https://staging.interimprofessionals.hero.eu","url":"https://staging.interimprofessionals.hero.eu/aanvraag/google-cloud-engineer"}]}');
			}
		}

		res.setStatusCode(200);
		res.setStatus('Success');
		return res;
	}
}