public with sharing class SObjectSelectorImpl implements SObjectSelector {
    public SObjectSelectorImpl() {}

    public List<SObject> selectById(String objectName, Set<String> fieldNames, Set<Id> recordIds) {
        if (recordIds.isEmpty()) {
            return new List<SObject>();
        }

        String query = 'SELECT ' + String.join(new List<String>(fieldNames), ',') + 
                    ' FROM ' + objectName + ' WHERE Id IN :recordIds';
        
        return Database.query(query);
    }

    public List<SObject> executeDynamicQuery(String query) {
        return Database.query(query);
    }

    public void updateRecords(List<SObject> records) {
        update records;
    }

    public void insertRecords(List<SObject> records) {
        insert records;
    }

    public void deleteRecords(List<SObject> records) {
        delete records;
    }
}