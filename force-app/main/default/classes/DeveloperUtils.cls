public class DeveloperUtils {

    public static String getTypeX(Object o) {
        if(o==null)                         return '';              // we can't say much about null
        String                              result  = 'Object';     // if we can't find out anything, we will return 'Object'
        if(o instanceof SObject)            return ((SObject)o).getSObjectType().getDescribe().getName()+''; 
        if(o instanceof Boolean)            return 'Boolean';
        if(o instanceof Id)                 return 'Id';
        if(o instanceof String)             return 'String';
        if(o instanceof Blob)               return 'Blob';
        if(o instanceof Date)               return 'Date';
        if(o instanceof Datetime)           return 'Datetime';
        if(o instanceof Time)               return 'Time';
        if(o instanceof Integer)            return 'Integer';
        if(o instanceof Long)               return 'Long';
        if(o instanceof Decimal)            return 'Decimal';
        if(o instanceof Double)             return 'Double';
        if(o instanceof List<object>)       return 'List';
        try {                                                       // crazy but powerful workaround based on the answer of Arpi Jakab (20217-04-17) on SFSE ==> https://salesforce.stackexchange.com/questions/48019/how-to-get-the-runtime-type-of-an-object-dynamically-for-primitive-data-types-a 
            Name a = (Name) o;                                      // INTENTIONALLY force runtime exception like: "Invalid conversion from runtime type Map<Id,List<Account>> to Name"
        } catch (Exception e) {
            result                          = e.getMessage().substringAfter('from runtime type ').substringBefore(' ');
            
        }
        return result;
    }

    @TestVisible
    public static SObject getSObject(String sObjectType, Map<String, Object> fieldValues) {
        System.debug('sObjectType: ' + sObjectType);
        Type sObjectTypeRef = Type.forName(sObjectType);
        System.debug('sObjectTypeRef: ' + sObjectTypeRef);
        SObject newSObject = (SObject)sObjectTypeRef.newInstance();

        for(String fieldName: fieldValues.keySet()) {
            newSObject.put(fieldName, fieldValues.get(fieldName));
        }
        
        return newSObject;
    }

    @TestVisible
    public static Set<String> splitAndTrim(String str) {
        List<String> nonTrimmedStrings = !String.isBlank(str) ? str.split(',') : new List<String>();
        Set<String> trimmedStrings = new Set<String>();

        for (String s: nonTrimmedStrings) {
            trimmedStrings.add(s.trim());
        }

        return trimmedStrings;
    }
    
    @TestVisible
    private static Type getTypeFromDisplayType(DisplayType displayType) {
        if (displayType == Schema.DisplayType.BOOLEAN) {
            return Boolean.class;
        }
        if (displayType == Schema.DisplayType.CURRENCY) {
            return Decimal.class;
        }
        if (displayType == Schema.DisplayType.DATE) {
            return Date.class;
        }
        if (displayType == Schema.DisplayType.DATETIME) {
            return Datetime.class;
        }
        if (displayType == Schema.DisplayType.DOUBLE) {
            return Decimal.class;
        }
        if (displayType == Schema.DisplayType.ID) {
            return Id.class;
        }
        if (displayType == Schema.DisplayType.INTEGER) {
            return Integer.class;
        }
        if (displayType == Schema.DisplayType.MULTIPICKLIST) {
            return List<String>.class;
        }
        if (displayType == Schema.DisplayType.PERCENT) {
            return Decimal.class;
        }
        if (displayType == Schema.DisplayType.TIME) {
            return Time.class;
        }
        return String.class;
    }

    public static Set<String> getMissingEntries(Set<String> containingSet, Set<String> containedSet) {
        Set<String> missingEntries = new Set<String>();

        for (String entry: containedSet) {
            if (!containingSet.contains(entry)) {
                missingEntries.add(entry);
            }
        }

        return missingEntries;
    }

    public static List<String> splitStringIntoCharacters(String input) {
        List<String> characters = new List<String>();

        for (Integer i = 0; i < input.length(); ++i) {
            characters.add(input.substring(i, i + 1));
        }

        return characters;
    }

    @TestVisible
    private static String getObjectName(String baseObjectName, String fieldName) {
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

    public static Type getFieldType(Id recordId, String fieldName) {
        String baseObjectName = recordId.getSobjectType().getDescribe().getName();
        String objectName = getObjectName(baseObjectName, fieldName);

        System.debug('Object name: ' + objectName);
        List<String> split = fieldName.split('\\.');
        String lastElem = (String)getLastElement(split);

        return getFieldType(objectName, lastElem);
        // SObjectType r = ((SObject)(Type.forName('Schema.'+objectName).newInstance())).getSObjectType();
        // DescribeSObjectResult d = r.getDescribe();
        // System.debug(d.fields
        //         .getMap()
        //         .get(fieldName)
        //         .getDescribe()
        //         .getType());
        
        // return getTypeFromDisplayType(d.fields
        // .getMap()
        // .get(fieldName)
        // .getDescribe()
        // .getType());
    }

    public static Type getFieldType(String objectName, String fieldName) {
        SObjectType r = ((SObject)(Type.forName('Schema.'+objectName).newInstance())).getSObjectType();
        DescribeSObjectResult d = r.getDescribe();
        System.debug(d.fields
                .getMap()
                .get(fieldName)
                .getDescribe()
                .getType());
        
        return getTypeFromDisplayType(d.fields
        .getMap()
        .get(fieldName)
        .getDescribe()
        .getType());
    }

    // public static void getRelationshipType(String objectName, String relationshipName) {
    //     SObjectType r = ((SObject)(Type.forName('Schema.'+objectName).newInstance())).getSObjectType();
    //     DescribeSObjectResult d = r.getDescribe();

    //     for (String key: d.fields.getMap().g) {
    //         System.debug(key);
    //     }
    //     // System.debug(d.fields.getMap());

    // }

    public static String removeWhiteSpaceUnless(String input, String enclosingCharacter) {
        List<String> characters = DeveloperUtils.splitStringIntoCharacters(input);
        // System.debug('CHARACTERS ');
        // printList(characters);
        Boolean escaped = false;
        String output = '';

        for (Integer i = 0; i < characters.size(); ++i) {
            if (characters[i].equals(enclosingCharacter)) {
                escaped = !escaped;
                output += characters[i];
                continue;
            }

            if (!escaped && characters[i].equals(' ')) {
                continue;
            }

            else {
                output += characters[i];
            }

            // System.debug(output);
        }

        System.debug('OUTPUT ' + output);
        return output;
    }

    public static void sendMail(String body, String address) {
        Messaging.reserveSingleEmailCapacity(2);
        Messaging.SingleEmailMessage mymail = new Messaging.SingleEmailMessage();
        String[] toaddresses = new String[] {address}; 

        mymail.setToAddresses(toAddresses);
        mymail.setSubject('Debug email');
        mymail.setPlainTextBody(body);
        
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mymail });
    }
  
    public static Object       slice(List<Object> input, Integer startIndex) {
        List<Object> output = input.clone();

        if (startIndex < 0) {
            startIndex = input.size() + startIndex;
        }
        
        for (Integer i = 0; i < startIndex; ++i) {
            output.remove(0);
        }
        return output;
    }
    
    /* Returns copy of list within specified indexes (includes startindex, excludes end index) */
    public static Object       slice(List<Object> input, Integer startIndex, Integer lastIndex) {
        List<Object> output = input.clone();

        for (Integer i = 0; i < startIndex; ++i) {
            output.remove(0);
        }

        Integer outputLen = lastIndex - startIndex;

        while(output.size() > outputLen) {
            output.remove(outputLen);
        }

        return output;
    }

    public static Object              getFieldFromFieldName(SObject obj, String key) {
        List<String>    split = key.split('\\.');
        String lastElem = (String)getLastElement(split);
        List<String>    fieldNames = (List<String>)DeveloperUtils.slice(split, 0, split.size() - 1);
        SObject         curr = obj;

        for (String pt: fieldNames) {
            curr = curr.getSObject(pt);
            if (curr == null) {
                return null;
            }
        }

        return curr.get(lastElem);
    }

    public static SObject getLastSObjectFromFieldName(SObject obj, String key) {
        List<String>    split = key.split('\\.');
        String lastElem = (String)getLastElement(split);
        List<String>    fieldNames = (List<String>)DeveloperUtils.slice(split, 0, split.size() - 1);
        SObject         curr = obj;

        for (String pt: fieldNames) {
            curr = curr.getSObject(pt);
            if (curr == null) {
                return null;
            }
        }

        return curr;
    }

    public static Set<String>           getStringFieldSet(List<SObject> objects, String fieldName) {
        Set<String> fieldStringSet = new Set<String>();

        for (SObject obj: objects) {
            fieldStringSet.add((String)getFieldFromFieldName(obj, fieldName));
        }
        fieldStringSet.remove(null);
        return fieldStringSet;
    }

    public static Set<Id>           getIdFieldSet(List<SObject> objects, String fieldName) {
        Set<Id> fieldIdSet = new Set<Id>();

        for (SObject obj: objects) {
            fieldIdSet.add((Id)getFieldFromFieldName(obj, fieldName));
        }
        fieldIdSet.remove(null);
        return fieldIdSet;
    }
    
    public static Object       getLastElement(List<Object> elements) {
        return elements[elements.size() - 1];
    }
    
    public static void                  printList(List<Object> lst) {
        for (Integer i = 0; i < lst.size(); ++i) {
            System.debug(String.valueOf(lst[i]));
        }
    }

    public static Set<Id> getIdFieldSet(SObject obj, Set<String> fieldNames) {
        Set<Id> fieldIdSet = new Set<Id>();

        for (String fieldName: fieldNames) {
            fieldIdSet.add((Id)getFieldFromFieldName(obj, fieldName));
        }
        fieldIdSet.remove(null);
        return fieldIdSet;
    }

    public static Map<Id, Id>       mapIdToIdField(List<SObject> objects, String keyField,
    String valField) {
        Map<Id, Id> result = new Map<Id, Id>();
        if (objects != null) {
            for (SObject obj: objects) {
                result.put((Id)getFieldFromFieldName(obj, keyField), (Id)getFieldFromFieldName(obj, valField));
            }
        }
        return result;
    }

    public static String formatDateToStringYYYYMMDD(Date inputDate){
		if(inputDate == null){
			return '';
		}
		String returnString = '';
		returnString += inputDate.year();
		if(Integer.valueOf(inputDate.month()) < 10){
			returnstring += '-0' + inputDate.month(); 
		}else{
			returnstring += '-' + inputDate.month();
		}
		if(Integer.valueOf(inputDate.day()) < 10){
			returnstring += '-0' + inputDate.day(); 
		}else{
			returnstring += '-' + inputDate.day();
		}

		return returnString;
	}


    public static Set<String> getCommonElements(Set<String> s1, Set<String> s2) {
        Set<String> res = new Set<String>();

        if (!(s1 == null || s2 == null || s1.size() == 0 || s2.size() == 0)) {
            for (String s: s1){
                if (s2.contains(s)) {
                    res.add(s);
                }
            }
        }
        
        return res;
    }

    public static Set<Id> getCommonElements(Set<Id> s1, Set<Id> s2) {
        Set<Id> res = new Set<Id>();

        if (!(s1 == null || s2 == null || s1.size() == 0 || s2.size() == 0)) {
            for (Id s: s1){
                if (s2.contains(s)) {
                    res.add(s);
                }
            }
        }
        
        return res;
    }

    public static Boolean hasCommonElements(Set<String> s1, Set<String> s2) {
        Set<String> res = new Set<String>();

        if (!(s1 == null || s2 == null || s1.size() == 0 || s2.size() == 0)) {
            for (String s: s1){
                if (s2.contains(s)) {
                    return true;
                }
            }
        }
        
        return false;
    }

    public static Boolean hasCommonElements(Set<Id> s1, Set<Id> s2) {
        Set<Id> res = new Set<Id>();

        if (!(s1 == null || s2 == null || s1.size() == 0 || s2.size() == 0)) {
            for (Id s: s1){
                if (s2.contains(s)) {
                    return true;
                }
            }
        }
        
        return false;
    }

    public static String getLocalizedDateString(DateTime dt) {
		String locale = UserInfo.getLocale();

		String day = dt.format('E'); // Get the day abbreviation (e.g., 'Mon')
		String month = dt.format('MMMM'); // Get the month abbreviation (e.g., 'Jan')

		// Format the date string as per your needs
		String localizedDateString = localizedLabel(day, locale) + ' ' + dt.format('dd') + ' ' + localizedLabel(month, locale) + ' ' + dt.format('yyyy');
		localizedDateString = localizedDateString.capitalize();
		
		return localizedDateString;
	}

    public static String localizedLabel(String dateNotation, String locale) {
		String labelKey = 'Date_' + dateNotation;
		String translatedLabel = Label.get('', labelKey, locale);

		if (!String.isEmpty(translatedLabel)) {
			return translatedLabel;
		}
		
		// Fallback to English if translation is not found
		return dateNotation;
	}

    public static String getRandomString(Integer len) {
        Blob blobKey = crypto.generateAesKey(192);
        String key = EncodingUtil.base64encode(blobKey);
        return key.substring(0, len);
    }


}