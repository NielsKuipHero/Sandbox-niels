@istest
global class ToolingApiMock implements HttpCalloutMock {

    global HTTPResponse respond(HTTPRequest req) {
		HttpResponse res = new HttpResponse();
		res.setBody('');

		String endpoint = req.getEndpoint();
        System.debug('ToolingApiMock ' + endpoint);
        switch on req.getMethod() {
            when 'POST' {
                res.setStatusCode(201);
            }
            when 'PATCH' {
                res.setStatusCode(201);
            }
            when 'GET' {
                res.setStatusCode(200);

                if(endpoint.contains('services/data/v60.0/tooling/query/?q=SELECT+Metadata+FROM+FlexiPage+WHERE+DeveloperName+=')) {
                    res.setBody('{"size":1,"totalSize":1,"done":true,"queryLocator":null,"entityTypeName":"FlexiPage","records":[{"attributes":{"type":"FlexiPage","url":"/services/data/v60.0/tooling/sobjects/FlexiPage/0M0bg0000001WInCAM"},"Metadata":{"description":null,"events":[],"flexiPageRegions":[{"appendable":null,"itemInstances":[{"componentInstance":null,"fieldInstance":{"fieldInstanceProperties":[{"name":"uiBehavior","value":"none"}],"fieldItem":"Record.Status__c","identifier":"RecordStatus_cField","visibilityRule":null}},{"componentInstance":null,"fieldInstance":{"fieldInstanceProperties":[{"name":"uiBehavior","value":"none"}],"fieldItem":"Record.Expiration_date__c","identifier":"RecordExpiration_date_cField","visibilityRule":{"booleanFilter":null,"criteria":[{"leftValue":"{!Record.Status__c}","operator":"EQUAL","rightValue":"Submitted"}]}}}],"mode":null,"name":"Facet-0144e068-cbf9-4924-b497-09c00aad15e0","prependable":null,"replaceable":null,"type":"Facet"},{"appendable":null,"itemInstances":[{"componentInstance":null,"fieldInstance":{"fieldInstanceProperties":[{"name":"uiBehavior","value":"none"}],"fieldItem":"Record.Version__c","identifier":"RecordVersion_cField","visibilityRule":null}},{"componentInstance":null,"fieldInstance":{"fieldInstanceProperties":[],"fieldItem":"Record.Dossier_item_definition__r.Required_for_every__c","identifier":"RecordDossier_item_definition_rRequired_for_every_cField","visibilityRule":null}}],"mode":null,"name":"Facet-9286ae34-c8a6-49cf-b836-a684db3fc125","prependable":null,"replaceable":null,"type":"Facet"},{"appendable":null,"itemInstances":[{"componentInstance":{"componentInstanceProperties":[{"name":"body","type":null,"value":"Facet-0144e068-cbf9-4924-b497-09c00aad15e0","valueList":null}],"componentName":"flexipage:column","componentType":null,"flexipageDataSources":null,"identifier":"flexipage_column","visibilityRule":null},"fieldInstance":null},{"componentInstance":{"componentInstanceProperties":[{"name":"body","type":null,"value":"Facet-9286ae34-c8a6-49cf-b836-a684db3fc125","valueList":null}],"componentName":"flexipage:column","componentType":null,"flexipageDataSources":null,"identifier":"flexipage_column2","visibilityRule":null},"fieldInstance":null}],"mode":null,"name":"Facet-4e27f6fd-4748-4314-9e87-7353452fdf42","prependable":null,"replaceable":null,"type":"Facet"},{"appendable":null,"itemInstances":[{"componentInstance":{"componentInstanceProperties":[{"name":"columns","type":null,"value":"Facet-4e27f6fd-4748-4314-9e87-7353452fdf42","valueList":null},{"name":"horizontalAlignment","type":null,"value":"false","valueList":null},{"name":"label","type":null,"value":"TestFieldSection","valueList":null}],"componentName":"flexipage:fieldSection","componentType":null,"flexipageDataSources":null,"identifier":"flexipage_fieldSection","visibilityRule":null},"fieldInstance":null}],"mode":null,"name":"main","prependable":null,"replaceable":null,"type":"Region"}],"masterLabel":"Dossier item test","parentFlexiPage":null,"platformActionlist":null,"quickActionList":null,"sobjectType":"Dossier_item__c","template":{"componentType":null,"flexipageDataSources":null,"identifier":null,"name":"flexipage:recordHomeSingleColNoHeaderTemplateDesktop","properties":[{"name":"enablePageActionConfig","type":null,"value":"false","valueList":null}],"schemaProperties":[]},"type":"RecordPage","urls":null}}]}');
                
                }
                if(endpoint.contains('services/data/v60.0/tooling/query/?q=SELECT+DurableId,+QualifiedApiName+FROM+EntityDefinition+WHERE+QualifiedApiName+IN+(')) {
                    res.setBody('{"records": [{"QualifiedApiName": "Dossier_item__c", "DurableId": "0M0bg0000001WInCAM"}]}');
                }
                if (endpoint.contains('services/data/v60.0/tooling/query/?q=SELECT+Metadata+FROM+Layout+WHERE+name+=')) {
                    res.setBody('{"layoutSections":[]}');
                }
            }
        }
        
        res.setStatus('Success');
        
        return res;
    }
}