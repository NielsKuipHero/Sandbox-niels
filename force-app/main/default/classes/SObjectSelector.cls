public interface SObjectSelector {
    void updateRecords(List<SObject> records);
    void insertRecords(List<SObject> records);
    void deleteRecords(List<SObject> records);
    
    List<SObject> executeDynamicQuery(String query);
    List<SObject> selectById(String objectName, Set<String> fieldNames, Set<Id> recordIds);
}