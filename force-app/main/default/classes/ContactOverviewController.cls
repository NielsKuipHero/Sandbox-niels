global class ContactOverviewController {

    @AuraEnabled(cacheable=true)
    public static ReturnWrapper getTimeLineItemsAccount(String accountId){
        Map<Id, Contact> contactsById = new Map<Id, Contact>([SELECT id FROM Contact WHERE AccountId = :accountId]);
        List<String> contactIds = new List<String>();
        for(Id contactId : contactsById.keySet()){
            contactIds.add(contactId);
        }
        System.debug(contactIds);
        return getTimeLineItems(contactIds);
    }

    @AuraEnabled(cacheable=true)
    public static ReturnWrapper getTimeLineItemsContact(String contactId){
        return getTimeLineItems(new List<String>{contactId});
    }
    
    public static ReturnWrapper getTimeLineItems(List<String> contactIds){
        System.debug(contactIds);
        ReturnWrapper wrapper = new ReturnWrapper();
        Integer counter = 0;
        List<ActivityTimeLineItem> atlItems = new List<ActivityTimeLineItem>();

        List<Gespreksverslag__c> gespreksverslagen = [SELECT id, Notitie__c, Gerelateerd_aan_inschrijving__c, Gerelateerd_aan_vacature__c, Datum_gesprek__c,
        Type__c, Vakantie__c, CreatedBy.Firstname, CreatedBy.LastName, Beschikbaar_vanaf__c, Tarief__c FROM Gespreksverslag__c WHERE Contact_1__c IN :contactIds OR Contact_2__c IN :contactIds  OR Contact_3__c IN :contactIds ORDER BY CreatedDate DESC LIMIT 20];
        System.debug(gespreksverslagen);
        List<Task> tasks = [SELECT Id, Type, Description, ActivityDate, Subject, CreatedDate FROM Task WHERE Taak_voor_Sales_Support__c = false AND WhoId IN :contactIds];
        System.debug(tasks);

        for(Gespreksverslag__c gv : gespreksverslagen){
            ActivityTimeLineItem gvItem = createATL(counter, 
                gv.Type__c + ' met ' + gv.CreatedBy.Firstname + ' ' + gv.CreatedBy.LastName,
                '', 
                'Gesprek ' + gv.Type__c ,
                gv.Id, 
                gv.Notitie__c,
                true,
                gv.Datum_gesprek__c);
            atlItems.add(gvItem);
            counter ++;
        }
        
        for(Task t : tasks){
            DateTime DateTimetoUse = t.ActivityDate != null ? t.ActivityDate : t.CreatedDate;
            ActivityTimeLineItem gvItem = createATL(counter, 
                t.Subject,
                '', 
                'Gesprek ' + t.Type,
                t.Id, 
                t.Description,
                true,
                DateTimetoUse);
            atlItems.add(gvItem);
            counter ++;
        }

        System.debug(atlItems);
        atlItems.sort();
        wrapper.items = atlItems;
        return wrapper;
    }



    public static ActivityTimeLineItem createATL(Integer id, String name, String subtext, String type, String objectId, String description, Boolean hasTime, Datetime itemDateTime){
        ActivityTimeLineItem item = new ActivityTimeLineItem();
        item.id = String.valueOf(id);
        item.articleId = 'A' + String.valueOf(id);
        item.name = name;
        item.subtext = subtext.replace('null', 'Onbekend');
        switch on type {
            when 'Gesprek Telefoongesprek'{
                item.isGesprekTelefoon = true;
            }
            when 'Gesprek Lunch'{
                item.isGesprekLunch = true;
            }
            when 'Gesprek Gesprek op locatie'{
                item.isGesprekLocatie = true;
            }
            when 'Gesprek Chat'{
                item.isGesprekChat = true;
            }
            when 'Gesprek Mail'{
                item.isGesprekMail = true;
            }
            when else {
                item.isDefault = true;
            }
        }
        item.linkToItem = '/' + objectId;
        item.description = description != null ? description.stripHtmlTags() : 'Onbekend';
        item.itemDateTime = itemDateTime;
        item.hasTime = hasTime;
        if(hasTime){
            item.itemDateTimeFormatted = item.itemDateTime != null ? item.itemDateTime.format('dd MMM YYYY') : null;
            item.itemDateTimeDescriptionFormatted = item.itemDateTime != null ? item.itemDateTime.format('HH:mm | dd MMM YYYY') : null;
        }else{
            
            item.itemDateTimeFormatted = item.itemDateTime != null ? item.itemDateTime.format('dd MMM YYYY') : null;
            item.itemDateTimeDescriptionFormatted = item.itemDateTime != null ? item.itemDateTime.format('dd MMM YYYY') : null;
        }
        return item;
    }
    
    global class returnWrapper{
        @AuraEnabled public List<ActivityTimeLineItem> items;
    }

    global class ActivityTimeLineItem implements Comparable{
        @AuraEnabled public String id;
        @AuraEnabled public String articleId;
        @AuraEnabled public String name;
        @AuraEnabled public String subtext;
        @AuraEnabled public Boolean isGesprekTelefoon = false;
        @AuraEnabled public Boolean isGesprekLunch = false;
        @AuraEnabled public Boolean isGesprekLocatie = false;
        @AuraEnabled public Boolean isGesprekChat = false;
        @AuraEnabled public Boolean isGesprekMail = false;
        @AuraEnabled public Boolean isDefault = false;
        @AuraEnabled public String linkToItem;
        @AuraEnabled public String description; 
        @AuraEnabled public Boolean hasTime;
        @AuraEnabled public DateTime itemDateTime;
        @AuraEnabled public String itemDateTimeFormatted;
        @AuraEnabled public String itemDateTimeDescriptionFormatted;

        global Integer compareTo(Object compareTo) {
            ActivityTimeLineItem itemCompareTo = (ActivityTimeLineItem) compareTo;
            DateTime compareDateTimeOfCurrentItem;
            DateTime compareDateTimeOfCompareToItem;

            if(itemDateTime > itemCompareTo.itemDateTime){
                return -1;
            }else if(itemDateTime < itemCompareTo.itemDateTime){
                return 1;
            }else{
                return -1;
            }
        }
    }
}