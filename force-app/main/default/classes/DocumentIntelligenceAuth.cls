public with sharing class DocumentIntelligenceAuth {

    // Variables to hold metadata values
    private String baseUrl;
    private String analyseUrl;
    private String APIversion;
    private String modelType;

    // Instance variable to hold the CMDT record
    private Azure_Document_Intelligence__mdt metadataRecord;

    // Constructor
    public DocumentIntelligenceAuth(String modelName) {
        initMetadata(modelName);
        this.baseUrl = this.metadataRecord.Base_URL__c;
        this.analyseUrl = this.metadataRecord.Analyse_URL__c;
        this.APIversion = this.metadataRecord.API_Version__c;
        this.modelType = this.metadataRecord.Model_Type__c;
    }

    // Initialize metadata from CMDT
    private void initMetadata(String modelName) {
        metadataRecord = [
            SELECT Base_URL__c, Analyse_URL__c, API_Version__c, Model_Type__c
            FROM Azure_Document_Intelligence__mdt
            WHERE DeveloperName = :modelName
            LIMIT 1
        ];
    }

    // Methods
    public HTTPResponse sendDocument(String base64value) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:AzureNamedCredential' + this.analyseUrl + '/' + this.modelType + this.APIversion);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');

        String body = '{"base64Source": "' + base64value + '"}';
        req.setBody(body);

        Http http = new Http();
        HTTPResponse res = http.send(req);

        return res;
    }

    public HTTPResponse retrieveOutput(String endpoint) {
        String namedCredentials = 'callout:AzureNamedCredential';
        
        HttpRequest req = new HttpRequest();
        
        req.setEndpoint(namedCredentials + endpoint.replace(this.baseUrl, ''));
        req.setMethod('GET');
        
        Http http = new Http();
        HTTPResponse res = http.send(req);
        
        return res;
    }
}