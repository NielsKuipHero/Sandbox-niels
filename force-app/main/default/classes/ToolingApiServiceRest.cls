public with sharing class ToolingApiServiceRest {
    class ToolingApiServiceRestException extends Exception {}
    private static String version = 'v60.0/';
    private static String orgUrl = URL.getOrgDomainURL().toExternalForm() + '/';
    private static Endpoints endpoints = new Endpoints();

    private static String getCaseSafeId(String objectName) {
        Map<String, String> res = getObjectDurableCaseSafeIdByObjectQualifiedName(new Set<String>{objectName});
        return res.get(objectName);
    }

    private static Map<String, String> getObjectDurableCaseSafeIdByObjectQualifiedName(Set<String> objectNames) {
        if (objectNames == null || objectNames.size() == 0) {
            return null;
        }

        String query = 'SELECT DurableId, QualifiedApiName FROM EntityDefinition WHERE QualifiedApiName IN (\'' + String.join(objectNames, '\',\'') + '\')';

        String res = getRequest(endpoints.getToolingQuery(query));

        DataWeave.Script script = new DataWeaveScriptResource.ToolingApiDurableIdQualifiedApiName();
        DataWeave.Result result = script.execute(new Map<String, Object>{'payload' => res});

        List<Object> objRes = (List<Object>)JSON.deserializeUntyped(result.getValueAsString());
        Map<String, String> idByQualifiedName = new Map<String, String>();

        for (Object obj: objRes) {
            Map<String, Object> tmp = (Map<String, Object>)obj;

            String tmpId = (String)tmp.get('Id');
            String tmpName = (String)tmp.get('Name');

            if (tmpId != tmpName) {
                tmpId = Id.valueOf(tmpId);
            }
            idByQualifiedName.put(tmpName, tmpId);
        }

        return idByQualifiedName;
    }

    public class Endpoints {
        public String baseUrl = 'services/data/' + version + 'tooling/'; //orgUrl + 
        public String toolingSobject { get {
            return baseUrl + 'sobjects/';
        } private set; }

        public String getToolingQuery(String query) {
            return baseUrl + 'query/?q=' + query.replace(' ', '+');
        }
    }

    private static String getRequest(String endpoint) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:InternalApis/' + endpoint);
        req.setMethod('GET');
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() != 200) {
            throw new ToolingApiServiceRestException('Error ' + res.getStatusCode() + ': ' + res.getBody());
        } else {
            return res.getBody();
        }
    }

    public static String postRequest(String endpoint, ApiUtils.ContentType contentType, String body) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setEndpoint(endPoint);
        req.setEndpoint('callout:InternalApis/' + endpoint);
        req.setMethod('POST');
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() != 201) {
            throw new ToolingApiServiceRestException('Error ' + res.getStatusCode() + ': ' + res.getBody());
        } else {
            return res.getBody();
        }
    }

    public static String patchRequest(String endpoint, ApiUtils.ContentType contentType, String body) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setEndpoint(endPoint);
        req.setEndpoint('callout:InternalApis/' + endpoint);
        System.debug(req.getEndpoint());

        req.setMethod('PATCH');
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
            throw new ToolingApiServiceRestException('Error ' + res.getStatusCode() + ': ' + res.getBody());
        } else {
            return res.getBody();
        }
    } 

    public static String getLayoutMetadata(String layoutName, String objectNameOrId) {
        ToolingLayout toolingLayout = new ToolingLayout(layoutName, objectNameOrId);
        return toolingLayout.getRecord();
    }

    @AuraEnabled(cacheable=true)
    public static String getFlexipageMetadata(String layoutName) {
        System.debug('layoutName: ' + layoutName);
        ToolingFlexiPage toolingFlexiPage = new ToolingFlexiPage(layoutName);
        return toolingFlexiPage.getRecord();
    }

    
    public interface Get {
        String getRecord();
    }

    public interface Post {
        String postRecord();
    }

    public interface Patch {
        String patchRecord();
    }

    public interface ToJson {
        String toJson();
    }

    public class ToolingResult {
        public String records;
    }

    public class ArchiveFile {
        public String pathInArchive;
        public String fileName;
        public String fileExtension;
        public Blob fileBody;
    }

    public class Archive {
        public String archiveName;
        public Blob archiveBody;
        public Id resourceId;
    }

    public class ToolingStaticResource implements Post, Patch, Get {
        private String staticResourceName = null;
        private StaticResource resource = null;
        private String endpointSpecification = '';

        public ToolingStaticResource(String staticResourceName) {
            this.staticResourceName = staticResourceName;
        }

        public ToolingStaticResource(String staticResourceName, StaticResource resource) {
            this.staticResourceName = staticResourceName;
            this.resource = resource;
        }

        public String upsertToArchive(Archive archive, List<ArchiveFile> archiveFiles) {
            Zippex zippex = new Zippex(archive.archiveBody);
            for (ArchiveFile archiveFile: archiveFiles) {
                String filePath = archiveFile.pathInArchive + '/' + archiveFile.fileName + '.' + archiveFile.fileExtension;
                if (zippex.containsFile(filePath)) {
                    zippex.removeFile(filePath);
                    zippex.addFile(filePath, archiveFile.fileBody, null);
                } else {
                    zippex.addFile(filePath, archiveFile.fileBody, null);
                }
            }

            Blob zippexBlob = zippex.getZipArchive();
            this.resource = new StaticResource();
            this.resource.Body = zippexBlob;
            this.resource.Name = archive.archiveName;
            this.resource.ContentType = 'application/zip';
            this.resource.cacheControl = 'public';
            this.endpointSpecification = 'StaticResource/' + archive.resourceId;

            return patchRecord();
        }

        public String postRecord() {
            return postRequest(endpoints.toolingSobject + 'StaticResource', ApiUtils.ContentType.JSON, this.toJson());
        }

        public String patchRecord() {
            return patchRequest(endpoints.toolingSobject + this.endpointSpecification, ApiUtils.ContentType.JSON, this.toJson());
        }

        public String getRecord() {
            String staticResourceId = [SELECT Id FROM StaticResource WHERE Name = :this.staticResourceName].Id;
            // /services/data/v60.0/tooling/sobjects/StaticResource/081bd0000002ZsvAAE
            return getRequest(endpoints.toolingSobject + 'StaticResource/' + staticResourceId);
        }

        public String toJson() {
            JSONGenerator gen = JSON.createGenerator(true);

            gen.writeStartObject();
            gen.writeStringField('Body', EncodingUtil.base64Encode(this.resource.Body));
            gen.writeStringField('Name', this.resource.Name);
            gen.writeStringField('ContentType', this.resource.contentType);
            gen.writeStringField('CacheControl', this.resource.cacheControl);
            gen.writeEndObject();

            return gen.getAsString();
        }
    }

    public class ToolingLayout implements Get {
        String layoutName;
        String objectNameOrId;

        public ToolingLayout(String layoutName, String objectName) {
            this.layoutName = layoutName;
            this.objectNameOrId = getCaseSafeId(objectName);
        }

        public String getRecord() {
            String query = 'SELECT Metadata FROM Layout WHERE name = \'' + this.layoutName + '\' AND TableEnumOrId = \'' + this.objectNameOrId + '\'';
            String res = getRequest(endpoints.getToolingQuery(query));
            return res;
        }
    
        private Map<String, Set<String>> getLayoutInfoByObjectName(Set<String> objectNames) {
            Map<String, String> objectIdByName = getObjectDurableCaseSafeIdByObjectQualifiedName(objectNames);
    
            String query = 'SELECT Name, TableEnumOrId FROM Layout WHERE TableEnumOrId IN (\'' + String.join(objectIdByName.values(), '\',\'') + '\')';
    
            String res = getRequest(endpoints.getToolingQuery(query));
            Map<String, Set<String>> layoutNamesByObjectName = new Map<String, Set<String>>();
            return layoutNamesByObjectName;
        }
    }

    public class ToolingValidatonRule implements Get {
        String objectName;
        String objectNameOrId;

        public ToolingValidatonRule(String objectName) {
            this.objectName = objectName;
            this.objectNameOrId = getCaseSafeId(objectName);

            Pattern MyPattern = Pattern.compile('\\d');
            
            // Then instantiate a new Matcher object "MyMatcher"
            Matcher MyMatcher = MyPattern.matcher(this.objectNameOrId);
            if (MyMatcher.find()) {
                this.objectNameOrId = this.objectNameOrId.substring(0, 15);
            }
        }

        public String getRecord() {
            return getValidationRules();
        }

        private String getValidationRules() {
            String query = 'SELECT ValidationName, Id, EntityDefinitionId, ErrorMessage, ErrorDisplayField FROM ValidationRule WHERE EntityDefinitionId = \'' + this.objectNameOrId + '\' AND Active = true';

            String res = getRequest(endpoints.getToolingQuery(query));
            Set<String> validationRuleIds = getValidationRuleIds(res);

            Map<String, Object> validationRuleMetadataByValidationRuleId = new Map<String, Object>();

            for (String validationRuleId : validationRuleIds) {
                String metadataQuery = 'SELECT Metadata FROM ValidationRule WHERE Id = \'' + validationRuleId + '\'';
                String metadataResponse = getRequest(endpoints.getToolingQuery(metadataQuery));
                
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(metadataResponse);
                List<Object> records = (List<Object>)responseMap.get('records');
                if (records != null && !records.isEmpty()) {
                    Map<String, Object> record = (Map<String, Object>)records[0];
                    Map<String, Object> metadata = (Map<String, Object>)record.get('Metadata');
                    validationRuleMetadataByValidationRuleId.put(validationRuleId, metadata);
                }
            }
            
            Map<String, Object> result = new Map<String, Object>{
                'validationRules' => JSON.deserializeUntyped(res),
                'validationRulesMetadata' => validationRuleMetadataByValidationRuleId,
                'objectName' => this.objectName
            };

            DataWeave.Script script = new DataWeaveScriptResource.ValidationRules();
            DataWeave.Result parsedResult = script.execute(new Map<String, Object>{'payload' => JSON.serialize(result)});

            return parsedResult.getValueAsString();
        }

        private Set<String> getValidationRuleIds(String jsonResponse) {
            Set<String> validationRuleIds = new Set<String>();
            
            if (String.isNotBlank(jsonResponse)) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
                List<Object> records = (List<Object>) result.get('records');
                if (records != null && !records.isEmpty()) {
                    for (Object record : records) {
                        Map<String, Object> validationRule = (Map<String, Object>) record;
                        String id = (String) validationRule.get('Id');
                        
                        if (String.isNotBlank(Id)) {
                            validationRuleIds.add(id);
                        }
                    }
                }
            }
            
            return validationRuleIds;
        }
    }

    public class ToolingFlexiPage implements Get {
        String layoutName;

        public ToolingFlexiPage(String layoutName) {
            System.debug('layoutName: ' + layoutName);
            this.layoutName = layoutName;
        }

        public String getRecord() {
            String query = 'SELECT Metadata FROM FlexiPage WHERE DeveloperName = \'' + this.layoutName + '\'';
            System.debug('query: ' + query);
            String res = getRequest(endpoints.getToolingQuery(query));
            System.debug('res: ' + res);
            return handleFlexiPageResponse(res);
        }

        private String handleFlexiPageResponse(String responseBody) {
            if (String.isBlank(responseBody)) {
                AuraHandledException a = new AuraHandledException('No records found for the specified FlexiPage');
                a.setMessage('No records found for the specified FlexiPage');
                throw a;
            }
    
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
            List<Object> records = (List<Object>) result.get('records');
            if (records != null && !records.isEmpty()) {
                Map<String, Object> firstRecord = (Map<String, Object>) records[0];
                Map<String, Object> metadata = (Map<String, Object>) firstRecord.get('Metadata');
                return JSON.serialize(metadata);
            } else {
                AuraHandledException a = new AuraHandledException('No records found for the specified FlexiPage');
                a.setMessage('No records found for the specified FlexiPage');
                throw a;
            }
        }
    }
}