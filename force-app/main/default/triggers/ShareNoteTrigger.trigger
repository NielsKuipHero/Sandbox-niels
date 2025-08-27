trigger ShareNoteTrigger on ContentDocumentLink (before insert) {
    
    List<Id> cdList = new List<Id>();
    Map<Id, ContentDocumentLink> cdlMap = new Map<Id, ContentDocumentLink>();
    for(ContentDocumentLink cdl : Trigger.new){
        cdList.add(cdl.ContentDocumentId);
        cdlMap.put(cdl.ContentDocumentId, cdl);
    }
    
    for(ContentDocument cd : [SELECT id, fileType FROM ContentDocument WHERE id IN :cdList]){
        if(cd.FileType == 'SNOTE') cdlMap.get(cd.Id).ShareType = 'I';
    }
}