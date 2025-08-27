@isTest
public class ShareNoteTriggerTest {
    
    @isTest
    public static void createNote(){
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        ContentNote nt = new ContentNote(Content = blob.valueOf('Hallo, Test'), Title = 'Test Note');
        insert nt;
        
        ContentDocumentLink cdl = new ContentDocumentLink(LinkedEntityId=acc.Id, ContentDocumentId=nt.id);
        insert cdl;
    }
}