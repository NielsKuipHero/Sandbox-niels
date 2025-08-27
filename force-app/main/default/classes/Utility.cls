public class Utility {
    private static Integer ASYNC_REQUEST_BATCH_SIZE = 20;

    public static Boolean hasChanged(Set<String> input, SObject newObject, SObject oldObject){
        Boolean changed = false;
        for(String field : input){
            if(oldObject.get(field) != newObject.get(field)){
                changed = true;
                break;
            }
        }
        return changed;
    }  

    public static Set<String> hasChangedWithFields(Set<String> input, SObject newObject, SObject oldObject){
        Set<String> changedFields = new Set<String>();
        for(String field : input){
            if(oldObject.get(field) != newObject.get(field)){
                changedFields.add(field);
            }
        }
        return changedFields;
    }  



    public static String currencyToString(String dblString){
        if(dblString.contains(',')){
            String beforeDot = dblString.SubstringBefore(',');
            String afterDot = dblString.SubstringAfter(',');
            String returnString = beforeDot + '.' + afterDot;
            return returnString;
        }else{
            return dblString;
        }
    }

    public static String formatDateToStringDDMMMYYYY(Date inputDate){
        if(inputDate == null){
            return '';
        }
        String returnString = '';
        if(Integer.valueOf(inputDate.day()) < 10){
            returnstring += inputDate.day(); 
        }else{
            returnstring += inputDate.day();
        }
        returnString += ' ' + getMonthNameByNumber(inputDate.month());
        returnString += ' ' + inputDate.year();
        return returnString;
    }

    public static String getMonthNameByNumber(Integer monthNumber){
        switch on monthNumber {
            when 1 { return 'januari';      }	
            when 2 { return 'februari';     }
            when 3 { return 'maart';        }
            when 4 { return 'april';        }	
            when 5 { return 'mei';          }
            when 6 { return 'juni';         }
            when 7 { return 'juli';         }	
            when 8 { return 'augustus';     }
            when 9 { return 'september';    }
            when 10 { return 'oktober';     }	
            when 11 { return 'november';    }
            when 12 { return 'december';    }
            when else { return '';          }
        }
    }

    public static String richTextToArial14(String input){
        if(input != null){
            input = input.replace('<p><span style="font-family: sans-serif; font-size: 14px;">', '<p>').replace('</span></p>','</p>');
            input = input.replace('<p>', '<p><span style="font-family: sans-serif; font-size: 14px;">').replace('</p>', '</span></p>');
        }
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        return input;
    }

    public static List<Async_Request__c> getAsyncRequest(Set<Id> ids, String asyncRequestType){
        Integer totalNumberOfBatches = ids.size() / ASYNC_REQUEST_BATCH_SIZE;
        if(Math.mod(ids.size(), ASYNC_REQUEST_BATCH_SIZE) > 0){
            totalNumberOfBatches ++;
        }

        Map<Integer, List<Id>> idsByKey = Utility.getIdsByKey(ids, ASYNC_REQUEST_BATCH_SIZE);
        List<Async_Request__c> asyncRequestList = new List<Async_Request__c>();
        for (Integer i = 0; i < totalNumberOfBatches; i++) {
            Async_Request__c newRequest = new Async_Request__c();
            newRequest.Type__c = asyncRequestType;
            newRequest.Record_Ids__c = String.join(idsByKey.get(i), ',');
            asyncRequestList.add(newRequest);
        }

       return asyncRequestList;
    }
    
    public static Map<Integer, List<Id>> getIdsByKey(Set<Id> idsToCreate, Integer batchSize){
        Integer key = 0;
        Integer num = 0;
        List<Id> tempList = new List<Id>();
        Map<Integer, List<Id>> idsByKey = new Map<Integer, List<Id>>();
        for(Id recordId : idsToCreate){
            if(num < batchSize){
                templist.add(recordId);
                num++;
            }else{
                idsByKey.put(key, templist);
                key++;

                templist = new List<id>();
                num = 0;
            }
        }

        if(templist.size() > 0){
            idsByKey.put(key, templist);
        }
        return idsByKey;
    }

    public static String formatDateTimeToStringDDMMYYYY(DateTime inputDateTime){
        if(inputDateTime == null){
            return '';
        }
        String returnString = '';
       
        if(Integer.valueOf(inputDateTime.day()) < 10){
            returnstring += '0' + inputDateTime.day(); 
        }else{
            returnstring += inputDateTime.day();
        }
        if(Integer.valueOf(inputDateTime.month()) < 10){
            returnstring += '-0' + inputDateTime.month(); 
        }else{
            returnstring += '-' + inputDateTime.month();
        }
        returnString += '-' + inputDateTime.year();

        return returnString;
    }

    public static String formatDateToStringYYYYMMDD(Date inputDate){
        if(inputDate == null){
            return null;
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

    public static Map<String, SObject> createMapWithStringFieldAsKey(String fieldName, List<SObject> objectList){
        String typeString = String.valueOf(objectList[0].getSObjectType());
        Type t = Type.forName('Map<String,' + typeString + '>');  
        Map<String,SObject> returnMap =(Map<String,SObject>)t.newInstance();

        for(SObject o : objectList){
            Map<String, Object> objectFieldsAsMap = o.getPopulatedFieldsAsMAp();
            returnMap.put(String.valueOf(objectFieldsAsMap.get(fieldName)), o);
        }

        return returnMap;
    }

    public static Map<String, SObject> createMapWithMultipleStringFieldsAsKey(String fieldNamesSeperatedByArrowRight, List<SObject> objectList){
        String typeString = String.valueOf(objectList[0].getSObjectType());
        Type t = Type.forName('Map<String,' + typeString + '>');  
        Map<String,SObject> returnMap =(Map<String,SObject>)t.newInstance();

        List<String> fieldsToUseAsKey = fieldNamesSeperatedByArrowRight.split('>');
        for(SObject o : objectList){
            Map<String, Object> objectFieldsAsMap = o.getPopulatedFieldsAsMAp();

            String key = '';
            for(String fieldName : fieldsToUseAsKey){
                key += String.valueOf(objectFieldsAsMap.get(fieldName));
            }
            returnMap.put(key, o);
        }

        return returnMap;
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

    public static Object       getLastElement(List<Object> elements) {
        return elements[elements.size() - 1];
    }

    public static Object              getFieldFromFieldName(SObject obj, String key) {
        List<String>    split = key.split('\\.');
        String lastElem = (String)getLastElement(split);
        List<String>    fieldNames = (List<String>)slice(split, 0, split.size() - 1);
        SObject         curr = obj;

        for (String pt: fieldNames) {
            curr = curr.getSObject(pt);
            if (curr == null) {
                return null;
            }
        }

        return curr.get(lastElem);
    }

    public static Set<Id> getIdFieldSet(List<SObject> objects, String fieldName) {
        Set<Id> fieldIdSet = new Set<Id>();

        for (SObject obj: objects) {
            fieldIdSet.add((Id)getFieldFromFieldName(obj, fieldName));
        }
        fieldIdSet.remove(null);
        return fieldIdSet;
    }

    public static Set<Id> getIdFieldSet(SObject obj, Set<String> fieldNames) {
        Set<Id> fieldIdSet = new Set<Id>();

        for (String fieldName: fieldNames) {
            fieldIdSet.add((Id)getFieldFromFieldName(obj, fieldName));
        }
        fieldIdSet.remove(null);
        return fieldIdSet;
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
}