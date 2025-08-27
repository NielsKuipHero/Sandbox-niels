public with sharing class DocumentService {

    @AuraEnabled
    public static String sendDocument(String contentDocId, String modelType) {
        DocumentIntelligenceAuth auth = new DocumentIntelligenceAuth(modelType);
        String base64 = getBase64FromContentDocument(contentDocId);
        HttpResponse res = auth.sendDocument(base64);

        if (res.getStatusCode() == 202) {
            return res.getHeader('Operation-Location');
        } else {
            return 'bad response';
        }
    }

    @AuraEnabled
    public static String retrieveAndExtractOutput(String endpoint, String modelType) {
        DocumentIntelligenceAuth auth = new DocumentIntelligenceAuth(modelType);
        HttpResponse res = auth.retrieveOutput(endpoint);

        if (res.getStatusCode() == 200) {
            String output = res.getBody();
            Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(output);

            String status = (String) jsonResponse.get('status');

            if (status == 'succeeded') {
                return output;
            } else {
                return 'retry';
            }
        } else {
            return 'bad response';
        }
    }


    public static String getBase64FromContentDocument(String contentDocumentId) {
        ContentVersion contentVersion = [
            SELECT VersionData 
            FROM ContentVersion 
            WHERE ContentDocumentId = :contentDocumentId 
            ORDER BY VersionNumber DESC 
            LIMIT 1
        ];
    
        Blob pdfBlob = contentVersion.VersionData;
    
        // Convert to Base64 string
        String base64String = EncodingUtil.base64Encode(pdfBlob);
        return base64String;
    }

}