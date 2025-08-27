public class TaskTriggerHandler {

    private System.TriggerOperation triggerOperation;
    private List<Task> newList;
    private List<Task> oldList;
    private Map<Id, Task> newMap;
    private Map<Id, Task> oldMap;
    
    public TaskTriggerHandler(System.TriggerOperation triggerOperation, List<Task> newList, List<Task> oldList, Map<Id, Task> newMap, Map<Id, Task> oldMap) {
        this.triggerOperation = triggerOperation;
        this.newList = newList;
        this.newMap = newMap;
        this.oldMap = oldMap;
        this.oldList = oldList; 
    }
    
    public void execute() {
        
        switch on this.triggerOperation {
            when BEFORE_INSERT {
            }
            when AFTER_INSERT {
                setLastCallDatesContact(newList);
            }
            when BEFORE_UPDATE{
            }
            when AFTER_UPDATE {
                setLastCallDatesContact(newList);
            }
            when AFTER_DELETE{
                
            }
        }
    }

    public static void setLastCallDatesContact(List<Task> newList){
        Map<String, Contact_Last_Call_Date__mdt> daysToAddByName = Contact_Last_Call_Date__mdt.getAll();

        Set<Id> contactIds = new Set<Id>();
        //String taskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Task').getRecordTypeId();
        String taskRecordTypeId = '0120X000000NJniQAG';
        for(Task t : newList){
            if(t.WhoId != null && String.valueOf(t.WhoId).startsWith('003') && t.RecordTypeId == taskRecordTypeId){
                contactIds.add(t.WhoId);
            }
        }
        Map<Id, Contact> contactsById = new Map<Id, Contact>([SELECT Id, Last_Call_Date_AD__c, Last_Call_Date_AM__c, Last_call_date_New__c,
        Next_Call_Date_AD__c, Next_call_date_AM__c, Accountmanager_1__c, Accountmanager_2__c, Account_Directie__c,HERO_Type__c FROM Contact WHERE id IN :contactIds]);

        MAp<Id, Contact> contactsToUpdate = new Map<Id, Contact>();

        for(Task t : newList){
            if(t.Source__c != 'Log Call' && contactsById.containsKey(t.WhoId)){
                Contact c = contactsById.get(t.WhoId);
                if(c.HERO_Type__c != null){
                    c.Last_Call_Date_AD__c = t.ActivityDate > c.Last_Call_Date_AD__c ? t.ActivityDate : c.Last_Call_Date_AD__c;
                    c.Last_Call_Date_AM__c = t.ActivityDate > c.Last_Call_Date_AM__c ? t.ActivityDate : c.Last_Call_Date_AM__c;
                    c.Last_Call_Date_New__c = t.ActivityDate > c.Last_Call_Date_New__c ? t.ActivityDate : c.Last_Call_Date_New__c;
                    c.Next_Call_Date_AD__c = c.Last_Call_Date_AD__c != null ? c.Last_Call_Date_AD__c.addDays((Integer)daysToAddByName.get(c.HERO_Type__c).Number_of_days_to_add__c) : null;
                    c.Next_Call_Date_AM__c =  c.Last_Call_Date_AM__c != null ? c.Last_Call_Date_AM__c.addDays((Integer)daysToAddByName.get(c.HERO_Type__c).Number_of_days_to_add__c) : null;
                    c.Free_To_Contact_Date__c = c.Last_Call_Date_New__c != null ? c.Last_Call_Date_New__c.addDays((Integer)daysToAddByName.get('Cold').Number_of_days_to_add__c) : null;
                    contactsToUpdate.put(c.Id, c);
                }
            }
        }

        if(contactsToUpdate.size() > 0){
            update contactsToUpdate.values();
        }
    }
}