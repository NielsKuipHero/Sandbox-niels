public without sharing class SharingService {
    public class SharingException extends Exception {}
    private static SObjectSelector getSObjectSelector() {
        return SelectorManager.getInstance().getSObjectSelector();
    }

    public interface ShareConfigFields {
        // Interface methods to be implemented by specific configuration classes
        Map<String, Object> getFieldValues();
    }
    

    public class AccountShareConfig implements ShareConfigFields {
        public String caseAccessLevel = 'None';
        public String opportunityAccessLevel = 'None';
        
        public AccountShareConfig() {}
        
        public AccountShareConfig(String caseAccessLevel, String opportunityAccessLevel) {
            this.caseAccessLevel = caseAccessLevel;
            this.opportunityAccessLevel = opportunityAccessLevel;
        }
        
        public Map<String, Object> getFieldValues() {
            Map<String, Object> fields = new Map<String, Object>();
            fields.put('CaseAccessLevel', caseAccessLevel);
            fields.put('OpportunityAccessLevel', opportunityAccessLevel);
            return fields;
        }
    }
    
    public class ContactShareConfig implements ShareConfigFields {
        public String contactAccessLevel = 'None';
        
        public ContactShareConfig() {}
        
        public ContactShareConfig(String contactAccessLevel) {
            this.contactAccessLevel = contactAccessLevel;
        }
        
        public Map<String, Object> getFieldValues() {
            Map<String, Object> fields = new Map<String, Object>();
            fields.put('ContactAccessLevel', contactAccessLevel);
            return fields;
        }
    }
    
    public class SharingConfig {
        public Type shareType;
        public AccessLevel accessLevel;
        public String sharingReason;
        public Map<String, Object> additionalFields;
        private ShareConfigFields objectSpecificConfig;

        public SharingConfig(Type baseObjectType, AccessLevel accessLevel, String sharingReason, ShareConfigFields objectConfig) {
            this.shareType = getShareObjectType(baseObjectType);
            this.accessLevel = accessLevel;
            this.sharingReason = sharingReason;
            this.additionalFields = new Map<String, Object>();
            this.objectSpecificConfig = objectConfig;
            
            if (objectConfig != null) {
                Map<String, Object> configFields = objectConfig.getFieldValues();
                for (String fieldName : configFields.keySet()) {
                    this.additionalFields.put(fieldName, configFields.get(fieldName));
                }
            }
        }
        
        public SharingConfig(Type baseObjectType, AccessLevel accessLevel, String sharingReason) {
            if (baseObjectType == null) {
                throw new SharingException('Base object type is required');
            }
            this.shareType = getShareObjectType(baseObjectType);
            this.accessLevel = accessLevel;
            this.sharingReason = sharingReason;
            this.additionalFields = new Map<String, Object>();
        }
        
        public SharingConfig(Type baseObjectType, AccessLevel accessLevel, String sharingReason, Map<String, Object> additionalFields) {
            this.shareType = getShareObjectType(baseObjectType);
            this.accessLevel = accessLevel;
            this.sharingReason = sharingReason;
            this.additionalFields = additionalFields != null ? additionalFields : new Map<String, Object>();
        }

        public SharingConfig addField(String fieldName, Object value) {
            this.additionalFields.put(fieldName, value);
            return this;
        }
        
        public void validate() {
            if (shareType == null) {
                throw new SharingException('Share object type is required');
            }
            
            if (accessLevel == null) {
                throw new SharingException('Access level is required');
            }
            
            if (String.isBlank(sharingReason)) {
                throw new SharingException('Sharing reason is required');
            }
        }
    }

    public enum AccessLevel {
        READ,
        EDIT,
        ALL
    }

    private static Map<AccessLevel, String> accessLevelString = new Map<AccessLevel, String>{
        AccessLevel.READ => 'Read',
        AccessLevel.EDIT => 'Edit',
        AccessLevel.ALL => 'All'
    };

    private static Set<String> nonStandardAccessLevelObjects = new Set<String>{
        'AccountShare', 'CaseShare', 'OpportunityShare', 'ContactShare'
    };
    
    private static Map<String, Set<String>> requiredFieldsByObjectType = new Map<String, Set<String>>{
        'AccountShare' => new Set<String>{'CaseAccessLevel', 'OpportunityAccessLevel'},
        'ContactShare' => new Set<String>{'ContactAccessLevel'}
    };
    
    public static ShareConfigFields getConfigForObjectType(String objectType) {
        switch on objectType {
            when 'AccountShare' {
                return new AccountShareConfig();
            }
            when 'ContactShare' {
                return new ContactShareConfig();
            }
            when else {
                return null;
            }
        }
    }
    
    private static Type getShareObjectType(Type baseObjectType) {
        String baseObjectName = String.valueOf(baseObjectType);
        
        if (baseObjectName.endsWith('__c')) {
            Type shareObjectType = Type.forName(baseObjectName.replace('__c', '__Share'));
            System.debug('shareObjectType: ' + shareObjectType);
            return shareObjectType;
        }
        
        return Type.forName(baseObjectName + 'Share');
    }

    public static void shareRecords(Map<Id, Set<Id>> recipientIdsByRecordId, SharingConfig config) {
        if (recipientIdsByRecordId.isEmpty()) {
            return;
        }
        
        List<SObject> shares = getShares(recipientIdsByRecordId, config);

        System.debug('shares: ' + shares);
        if (!shares.isEmpty()) {
            try {
                Database.SaveResult[] results = Database.insert(shares, false);
                handleSaveResults(results);
            } catch (Exception e) {
                throw new SharingException('Error creating share records: ' + e.getMessage());
            }
        }
    }

    public static List<SObject> getShares(Map<Id, Set<Id>> recipientIdsByRecordId, SharingConfig config) {
        if (recipientIdsByRecordId.isEmpty()) {
            return new List<SObject>();
        }
        
        config.validate();

        String objectName = String.valueOf(config.shareType);
        Schema.SObjectType shareObjectType = SchemaUtils.getGlobalDescribe().get(objectName);

        if (shareObjectType == null) {
            throw new SharingException('Invalid share object type: ' + objectName);
        }

        String parentFieldName = getParentFieldName(objectName);
        String accessField = getAccessLevelFieldName(objectName);

        validateRequiredFields(objectName, config.additionalFields);

        List<SObject> shares = new List<SObject>();

        for (Id recordId : recipientIdsByRecordId.keySet()) {
            Set<Id> recipientIds = recipientIdsByRecordId.get(recordId);
            if (recipientIds == null || recipientIds.isEmpty()) {
                continue;
            }

            for (Id recipientId : recipientIds) {
                SObject share = shareObjectType.newSObject();

                try {
                    share.put(parentFieldName, recordId);
                } catch (Exception e) {
                    if (e.getMessage().contains('is not editable')) {
                        throw new SharingException('Sharing model does not allow manual sharing of ' + objectName);
                    }
                    else {
                        throw e;
                    }
                }
                share.put('UserOrGroupId', recipientId);
                share.put('RowCause', config.sharingReason);
                
                String accessLevelValue = accessLevelString.get(config.accessLevel);
                
                if (config.accessLevel == AccessLevel.ALL && 
                    (objectName == 'ContactShare' || objectName == 'LeadShare' || objectName == 'CaseShare')) {
                    throw new SharingException('ALL access level is not supported for ' + objectName);
                }
                
                share.put(accessField, accessLevelValue);
                
                for (String fieldName : config.additionalFields.keySet()) {
                    share.put(fieldName, config.additionalFields.get(fieldName));
                }
                
                shares.add(share);
            }
        }

        return shares;
    }

    public static void deleteShares(List<Id> recordIds, List<Id> recipientIds, SharingConfig config) {
        if (recordIds.isEmpty() || recipientIds.isEmpty()) {
            return;
        }

        String objectName = String.valueOf(config.shareType);
        
        String parentFieldName = getParentFieldName(objectName);
        String sharingReason = config.sharingReason;

        String query = 'SELECT Id FROM ' + objectName + 
                       ' WHERE ' + parentFieldName + ' IN :recordIds AND UserOrGroupId IN :recipientIds';
        
        if (String.isNotBlank(sharingReason)) {
            query += ' AND RowCause = :sharingReason';
        }
        
        List<SObject> sharesToDelete = getSObjectSelector().executeDynamicQuery(query);
        
        if (!sharesToDelete.isEmpty()) {
            try {
                getSObjectSelector().deleteRecords(sharesToDelete);
            } catch (Exception e) {
                throw new SharingException('Error deleting share records: ' + e.getMessage());
            }
        }
    }

    private static void handleSaveResults(Database.SaveResult[] results) {
        List<String> errors = new List<String>();
        
        for (Database.SaveResult result : results) {
            if (!result.isSuccess()) {
                for (Database.Error err : result.getErrors()) {
                    errors.add(err.getStatusCode() + ': ' + err.getMessage());
                }
            }
        }
        
        if (!errors.isEmpty()) {
            throw new SharingException('Error creating share records: ' + String.join(errors, ', '));
        }
    }

    private static String getParentFieldName(String objectName) {
        if (objectName.endsWith('__Share')) {
            return 'ParentId';
        }
        else if (objectName.endsWith('Share')) {
            String baseObjectName = objectName.substring(0, objectName.length() - 5);

            return baseObjectName + 'Id';
        }
        
        return 'ParentId';
    }

    private static String getAccessLevelFieldName(String objectName) {
        if (nonStandardAccessLevelObjects.contains(objectName)) {
            String baseObjectName = objectName.substring(0, objectName.length() - 5); // remove 'Share'
            return baseObjectName + 'AccessLevel';
        }
        
        return 'AccessLevel';
    }

    private static void validateRequiredFields(String objectName, Map<String, Object> additionalFields) {
        if (requiredFieldsByObjectType.containsKey(objectName)) {
            Set<String> missingFields = new Set<String>();
            Set<String> requiredFields = requiredFieldsByObjectType.get(objectName);
            
            for (String requiredField : requiredFields) {
                if (!additionalFields.containsKey(requiredField)) {
                    missingFields.add(requiredField);
                }
            }
            
            if (!missingFields.isEmpty()) {
                List<String> missingFieldsList = new List<String>(missingFields);
                throw new SharingException('Missing required fields for ' + objectName + ': ' + 
                                         String.join(missingFieldsList, ', '));
            }
        }
    }
}