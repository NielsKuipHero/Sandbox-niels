public with sharing class TriggerContext {
    public TriggerOperation triggerOperation;
    public List<SObject> newList;
    public List<SObject> oldList;
    public Map<Id, SObject> newMap;
    public Map<Id, SObject> oldMap;

    public TriggerContext(TriggerOperation triggerOperation, List<SObject> newList, List<SObject> oldList, Map<Id, SObject> newMap, Map<Id, SObject> oldMap) {
        this.triggerOperation = triggerOperation;
        this.newList = newList;
        this.oldList = oldList;
        this.newMap = newMap;
        this.oldMap = oldMap;
    }  
}