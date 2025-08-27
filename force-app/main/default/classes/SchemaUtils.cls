public with sharing class SchemaUtils {
    class SchemaUtilsException extends Exception {}

    private static Map<String, Schema.SObjectType> globalDescribe;

    public static Set<String> getValuesFromPicklistEntries(List<Schema.PicklistEntry> picklistEntries) {
        Set<String> values = new Set<String>();
        for (Schema.PicklistEntry entry : picklistEntries) {
            values.add(entry.getValue());
        }
        return values;
    }
    
    public static List<String> getFieldsFromFieldSet(String objectName, String fieldSetName) {
		List<String> fieldNames = new List<String>();
		
		Schema.FieldSet fieldSet = getGlobalDescribe().get(objectName).getDescribe().fieldSets.getMap().get(fieldSetName);
		
		if (fieldSet != null) {
			for (Schema.FieldSetMember fsm : fieldSet.getFields()) {
				fieldNames.add(fsm.getFieldPath());
			}
		}
		
		return fieldNames;
	}
    
    public static SObject getSObjectFromObjectName(String objectName) {
        return ((SObject)(Type.forName('Schema.'+objectName).newInstance()));
    }
    /* Caching the global describe to avoid multiple calls to Schema.getGlobalDescribe() */
    public static Map<String, Schema.SObjectType> getGlobalDescribe() {
        if (globalDescribe == null) {
            globalDescribe = Schema.getGlobalDescribe();
        }
        return globalDescribe;
    }

    public static Schema.SObjectField getSObjectField(String objectName, String fieldName) {
        return getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName);
    }
    
    /* Ex: if a fieldname is 'Account.Account_Directie__r.Name', returns the object name 'Account_Directie__r' 
    refers to (in this case user) */
    public static String getNameOfObjectFieldDirectlyOn(String baseObjectName, String fieldName) {
        String objectName = baseObjectName;
        List<String> pathComponents = fieldName.split('\\.');
        DescribeSObjectResult description = Schema.describeSObjects(new String[] { objectName })[0];
        for (Integer i = 0; i < pathComponents.size() - 1; ++i) {
            List<Schema.SObjectField> fieldResults = description.fields.getMap().values();

            Schema.DescribeFieldResult fieldDescription = SchemaUtils.getFieldDescriptionFromRelationshipName(fieldResults, pathComponents[i]);
            objectName = fieldDescription.getReferenceTo()[0].getDescribe().getName();
            description = Schema.describeSObjects(new String[] { objectName })[0];
        }

        return objectName;
    }

    public static Set<Id> getUsersUserIsDelegateFor(Id userId) {
        Map<Id, User> users = new Map<Id, User>([SELECT Id FROM User WHERE DelegatedApproverId = :userId]);

        return users.keySet();
    }



    public static Id getUserFromContactId(Id cId) {
        List<User> users = [SELECT Id FROM User WHERE ContactId = :cId];

        if (users == null || users.size() == 0) {
            throw new SchemaUtilsException('No user associated with contact ' + cId);
        }
        if (users.size() > 1) {
            throw new SchemaUtilsException('Multiple users associated with contact ' + cId);
        }
        return users[0].Id;
    }

    public static Set<Id> getValidActorIds(Id userId) {
        Set<Id> validActorIds = getGroupsUserIsPartOf(userId);
        validActorIds.addAll(getUsersUserIsDelegateFor(userId));
        validActorIds.add(userId);

        return validActorIds;
    }

    private static List<GroupMember> getGroupMembers(Set<Id> lastFoundMemberIds) {
        return [
            SELECT GroupId, Group.Name, Group.Type
            FROM GroupMember 
            WHERE UserOrGroupId 
            IN :lastFoundMemberIds 
            AND (Group.Type = 'Regular' OR Group.Type = 'Queue')];
    }

    /* Fetches the "regular" groups a user is part of, so only queue and regular and role. */
    public static Set<Id> getGroupsUserIsPartOf(Id userId) {
        Set<Id> roleGroupIds = new Set<Id>();

        // Get user role id
        User u = [SELECT UserRoleId FROM User WHERE Id = :userId LIMIT 1];

        if (!String.isBlank(u.UserRoleId)) {
            // Get group(s) that correspond with role (group type='Role')
            List<group> roleGroups = [SELECT Id FROM Group WHERE RelatedId = :u.UserRoleId];
            roleGroupIds.addAll(DeveloperUtils.getIdFieldSet(roleGroups, 'Id'));
        }

        Set<Id> allGroupIds = new Set<Id>();

        Set<Id> lastFoundMemberIds = new Set<Id>();
        lastFoundMemberIds.addAll(roleGroupIds);
        lastFoundMemberIds.add(userId);

        while (lastFoundMemberIds.size() != 0) {
            List<GroupMember> members = getGroupMembers(lastFoundMemberIds);

            allGroupIds.addAll(lastFoundMemberIds);
            lastFoundMemberIds.clear();

            if (members != null && members.size() != 0) {
                Set<Id> newGroupIds = DeveloperUtils.getIdFieldSet(members, 'GroupId');
                lastFoundMemberIds.addAll(newGroupIds);
                lastFoundMemberIds.removeAll(allGroupIds);
            }
        }

        allGroupIds.remove(userId);
        return allGroupIds;
    }

    public static String getObjectNameFromRecordId(Id recordId) {
        return recordId.getSobjectType().getDescribe().getName();
    }

    // Ex: getPicklistValues(Dossier__c.Type__c)
    public static List<Schema.PicklistEntry> getPicklistEntries(Schema.sObjectField field) {
        List<Schema.PicklistEntry> entries = field.getDescribe().getPickListValues();
        List<Schema.PicklistEntry> activeEntries = new List<Schema.PicklistEntry>();
        for (Schema.PicklistEntry entry: entries) {
            if (entry.isActive()) {
                activeEntries.add(entry);
            }
        }
        return activeEntries;
    }

    public static Set<String> getPicklistApiNames(Schema.sObjectField field) {
        List<Schema.PicklistEntry> entries = getPicklistEntries(field);
        Set<String> apiNames = new Set<String>();

        for (Schema.PicklistEntry entry: entries) {
            if (entry.isActive()) {
                apiNames.add(entry.getValue());
            }
        }

        return apiNames;
    }

    public static List<Schema.PicklistEntry> getPicklistEntries(Schema.DescribeFieldResult field) {
        return getPicklistEntries(field.getSObjectField());
    }

    public static Schema.DescribeFieldResult getFieldDescriptionFromRelationshipName(List<Schema.SObjectField> fields, String relationshipName) {
        for (Schema.SObjectField field: fields) {
            Schema.DescribeFieldResult descr = field.getDescribe();
            if (descr.getRelationshipName() == relationshipName) {
                return descr;
            }
        }

        throw new SchemaUtilsException('getFieldDescriptionFormRelationshipName: Relationship name not found in fields: ' + relationshipName);
    }

    @AuraEnabled
	public static String getIconName(String sobjectApiName) {
		String iconName;
		List<Schema.DescribeTabSetResult> tabSetDesc = Schema.DescribeTabs();
		List<Schema.DescribeTabResult> tabDesc = new List<Schema.DescribeTabResult>();
		List<Schema.DescribeIconResult> iconDesc = new List<Schema.DescribeIconResult>();

		for(Schema.DescribeTabSetResult tsr : tabSetDesc) { 
			tabDesc.addAll(tsr.getTabs()); 
		}

		for(Schema.DescribeTabResult tr : tabDesc) {
			if( sobjectApiName == tr.getSobjectName() ) {
				if( tr.isCustom() ) {
					iconDesc.addAll(tr.getIcons());
				} else {
					iconName = 'standard:' + sobjectApiName.toLowerCase();
				}
			}
		}

		for (Schema.DescribeIconResult ir : iconDesc) {
			if (ir.getContentType() == 'image/svg+xml') {
				iconName = 'custom:' + ir.getUrl().substringBetween('custom/','.svg').substringBefore('_');
				break;
			}
		}
		
		return iconName;
	}

    public static Schema.DisplayType getFieldDisplayType(String baseObjectName, String path) {
        String fieldName = path.split('\\.').get(path.split('\\.').size() - 1);
        String objectName = getNameOfObjectFieldDirectlyOn(baseObjectName, path);
        
        Schema.DescribeSObjectResult objectDescribe = getGlobalDescribe().get(objectName).getDescribe();
        if (objectDescribe == null) {
            throw new SchemaUtilsException('getFieldDisplayType: Object not found: ' + objectName);
        }
        Schema.SObjectField field = objectDescribe.fields.getMap().get(fieldName);
        if (field == null) {
            throw new SchemaUtilsException('getFieldDisplayType: Field not found: ' + fieldName);
        }
        Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
        return fieldDescribe.getType();
    }

    public static Map<String, String> getAccessibleFromObjectThroughRelationship(String baseObjectName, String fieldName) {
        Map<String, String> relationshipMap = new Map<String, String>();
        List<String> pathComponents = fieldName.split('\\.');
        DescribeSObjectResult objectDescribe = Schema.describeSObjects(new String[] { baseObjectName })[0];
        List<Schema.SObjectField> fieldResults = null;
        Schema.DescribeFieldResult fieldDescription = null;
        String objectName = baseObjectName;
        // String currentObjectName = getNameOfObjectFieldDirectlyOn(baseObjectName, fieldName);
        // String currentPath = pathComponents[pathComponents.size() - 1];
        

        for (Integer i = 0; i < pathComponents.size() - 1; ++i) {
            objectDescribe = Schema.describeSObjects(new String[] { objectName })[0];
            fieldResults = objectDescribe.fields.getMap().values();
            fieldDescription = SchemaUtils.getFieldDescriptionFromRelationshipName(fieldResults, pathComponents[i]);
            System.debug('objectName: ' + objectName);
            System.debug('pathComponents[i]: ' + pathComponents[i]);

            relationshipMap.put(objectName, String.join((List<String>)DeveloperUtils.slice(pathComponents, i, pathComponents.size()), '.'));
            System.debug('relationshipMap: ' + relationshipMap);

            objectName = fieldDescription.getReferenceTo()[0].getDescribe().getName();
            fieldResults = objectDescribe.fields.getMap().values();
        }

        relationshipMap.put(objectName, pathComponents[pathComponents.size() - 1]);
        System.debug('relationshipMap: ' + relationshipMap);

        return relationshipMap;
    }

    public static String getFieldLabel(String objectName, String fieldName) {
        return getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe().getLabel();
    }

    @AuraEnabled
    public static Id getRecordTypeId(String objectName, String typeName) {
        Schema.DescribeSObjectResult descr = getObjectDescription(objectName);
        Schema.RecordTypeInfo recordTypeInfo = descr.getRecordTypeInfosByName().get(typeName);

        if (recordTypeInfo == null) {
            throw new SchemaUtilsException('Record type ' + typeName + ' on ' + objectName + ' not found!');
        }
        
        return recordTypeInfo.getRecordTypeId();
    }

    public static String getRecordTypeName(String objectName, Id typeId) {
        Schema.DescribeSObjectResult descr = getObjectDescription(objectName);
        Schema.RecordTypeInfo recordTypeInfo = descr.getRecordTypeInfosById().get(typeId);

        if (recordTypeInfo == null) {
            throw new SchemaUtilsException('Record type id ' + typeId + ' on ' + objectName + ' not found!');
        }
        
        return recordTypeInfo.getName();
    }

    /* Dynamically query for object description */
    public static Schema.DescribeSObjectResult    getObjectDescription(String objectName) {
        try  {
            Schema.DescribeSObjectResult[] objectDescriptions = Schema.describeSObjects(new List<String>{objectName});
            return objectDescriptions[0];
        }
        catch (System.InvalidParameterValueException e) {
            throw new SchemaUtilsException('Could not find object ' + objectName);
        }
    }
}