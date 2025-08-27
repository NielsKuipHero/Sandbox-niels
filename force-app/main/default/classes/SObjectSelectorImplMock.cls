public with sharing class SObjectSelectorImplMock implements SObjectSelector, SelectorMock {
    public SelectorUtils.dmlTracker dmlTracker;
    private List<SObject> records;

    public SObjectSelectorImplMock() {
        dmlTracker = new SelectorUtils.dmlTracker();
    }

    public SObjectSelectorImplMock(List<SObject> records) {
        this();
        this.records = records;
    }

    public List<SObject> selectById(String objectName, Set<String> fieldNames, Set<Id> recordIds) {
        List<SObject> result = new List<SObject>();
        for (SObject record : records) {
            if (recordIds.contains(record.Id)) {
                result.add(record);
            }
        }

        return result;
    }

    public List<SObject> executeDynamicQuery(String query) {
        return records;
    }

    public void updateRecords(List<SObject> records) {
        dmlTracker.recordsUpdated += records.size();
    }

    public void insertRecords(List<SObject> records) {
        dmlTracker.recordsInserted += records.size();
    }

    public void deleteRecords(List<SObject> records) {
        dmlTracker.recordsDeleted += records.size();
    }

    public void clearState() {
        dmlTracker = new SelectorUtils.dmlTracker();
        this.records = new List<SObject>();
    }
}