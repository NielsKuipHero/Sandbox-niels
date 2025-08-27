@istest
global class ProfitServiceMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        
        if (req.getMethod() == 'GET' && req.getEndpoint().contains('SF_users_toegang_tot_project_in_Portal')) {
            res.setBody('{ "skip": 0, "take": 100, "rows": [ { "ProjectId": "002255", "Omschrijving": "Margriet Oudhof", "Deskundige": 10042, "Functie_deskundige": "Gespecialiseerd oogheelkundig verpleegkundige", "Aantal_uur_per_week": 0, "PurchasePrice": 54.5, "Begindatum": "2021-06-01T00:00:00Z", "Business_datum": "2022-12-31T00:00:00Z", "Werkelijke_datum_gereed": null, "Afgemeld": false, "SF_users_toegang_tot_project_in_Portal": "test@test.com" } ] }');
        }else if (req.getMethod() == 'POST' && req.getEndpoint().contains('KnSalesRelationOrg')) {
            res.setBody('{ "results": { "KnSalesRelationOrg": { "DbId": "09709", "BcCo": "1010096", "BcId": "24119" } } }');
        }else if (req.getMethod() == 'POST' && req.getEndpoint().contains('KnPurchaseRelationOrg')) {
            res.setBody('{ "results": { "KnPurchaseRelationOrg": { "CrId": "52029", "BcCo": "1010076", "BcId": "24098" } } }');
        }else if (req.getMethod() == 'POST' && req.getEndpoint().contains('KnOrganisation') && !req.getBody().contains('CaNm')) {
            res.setBody('{ "KnOrganisation": { "CrId": "52029", "BcCo": "1010076", "BcId": "24098" } } }');
        }else if (req.getMethod() == 'POST' && req.getEndpoint().contains('KnOrganisation')) {
            res.setBody('{ "results": { "KnOrganisation": { "CrId": "52029", "BcCo": "1010076", "BcId": "24098" } } }');
        }else if (req.getMethod() == 'POST' && req.getEndpoint().contains('KnPerson')) {
            res.setBody('{ "results": { "KnPerson": { "CrId": "52029", "BcCo": "1010076", "BcId": "24098" } } }');
        }else if (req.getMethod() == 'POST' && req.getEndpoint().contains('PtProject')) {
            res.setBody('{ "results": { "PtProject": { "CrId": "52029", "BcCo": "1010076", "BcId": "24098" } } }');
        }else if (req.getMethod() == 'GET' && req.getEndpoint().contains('SalesforceGetIntOrgNumber')) {
            res.setBody('{ "skip": 0, "take": 100, "rows": [ { "OrganizationId": "1001060", "Organisatie_persoon__intern_": 1400 } ] }');
        }else{
            res.setBody('');
        }

        res.setStatusCode(200);
        res.setStatus('Success');
        return res;
    }
}