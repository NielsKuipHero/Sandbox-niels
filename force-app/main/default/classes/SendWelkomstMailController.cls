public class SendWelkomstMailController {

    @AuraEnabled(cacheable=true)
    public static MailController.Wrapper returnString(Id placementId, Id userId, String type){
        List<Mail_Template_Part__mdt> mailTemplateParts = [SELECT Id, EqualsText__c, ObjectName__c, Fieldname__c, Text_To_Place__c, DeveloperName FROM Mail_Template_Part__mdt ORDER BY DeveloperName ASC];
        cxsrec__Placement__c placement = queryPlacement(mailTemplateParts, placementId);

        User u = [SELECT id FROM User WHERE id = :userId];

        String fetchBy1;
        String fetchBy2;
        String fetchBy3;
        String fetchBy4;

        fetchBy2 = type;
        if(type != 'WelkomstKlant'){
            fetchBy1 = placement.RecordType.DeveloperName == 'Broker_Plaatsing' ? 'Broker' : 'Interim';
            fetchBy3 = placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming' ? 'Leverancier' : 'ZZP';
            fetchBy4 = placement.Inkooprelatie__r.Status__c;
        }
       
        Mail_Template__mdt template = MailController.fetchMailTemplate(fetchBy1, fetchBy2, fetchBy3, fetchBy4, null);
        MailController.Wrapper wrapper = MailController.getWrapperWelkomstAndSpecificatieMails(type, template, mailTemplateParts, placement, u);
        System.debug(wrapper);
        System.debug(wrapper.body);
        return wrapper;
    }

    @AuraEnabled
    public static void sendEmail(String body, Boolean bodyChanged, String placementId, String subject, String type, List<String> extraDocumentIds, List<ContentVersion> standardDocuments, String ccAddresses, String bccAddresses){
        cxsrec__Placement__c placement = [SELECT id, Contact_Welkomstmail_Email__c FROM cxsrec__Placement__c WHERE id = :placementId];
        if(type == 'Welkomst'){
            placement.Welkomstmail_verzonden_op__c = DateTime.now();
            placement.Verwerkingsstatus__c = 'In behandeling';
        }else if(type == 'Specificatie'){
            placement.Specificatiemail_verzonden_op__c = DateTime.now();
        }else if(type == 'WelkomstKlant'){
            placement.Welkomstmail_klant_verzonden_op__c = DateTime.now();
        }

        List<String> ccAddressesToSend = ccAddresses != null ? ccAddresses.split(',') : null;
        List<String> bccAddressesToSend = bccAddresses != null ? bccAddresses.split(',') : null;

        String bodySent = MailController.sendEmail(placementId, body, new List<String>{placement.Contact_Welkomstmail_Email__c}, ccAddressesToSend, bccAddressesToSend, LABEL.OrgWideEmailContracts, bodyChanged, subject, extraDocumentIds, standardDocuments);
        
        if(type == 'Welkomst'){
            placement.Tekst_verzonden_welkomstmail__c = bodySent;
        }else if(type == 'Specificatie'){
            placement.Tekst_verzonden_specificatiemail__c = bodySent;
        }

        if(!Test.isRunningTest()){
            update placement;
        }
    }


    @AuraEnabled
    public static String deleteFile(String documentId){
        ContentDocument cd = [SELECT id FROM ContentDocument WHERE Id = :documentId];
        delete cd;
        return 'OK';
    }

    public static cxsrec__Placement__c queryPlacement(List<Mail_Template_Part__mdt> mailTemplateParts, Id placementId){
        String fieldsToQuery = '';
        for(Mail_Template_Part__mdt part : mailTemplateParts){
            if(fieldsToQuery.length() == 0){
                fieldsToQuery += part.Fieldname__c;
            }else{
                if(fieldsToQuery.contains(part.fieldName__c))
                {}else{
                    fieldsToQuery += ', ' + part.Fieldname__c;
                }
            }
        }
        fieldsToQuery += ', Verkooprelatie__r.Specificatiemail_bijlagen__c, Administratie__c, Administratie__r.Specificatiemail_bijlagen__c';
        fieldsToQuery += ', RecordType.DeveloperName, Verkooprelatie__c, Verkooprelatie__r.Status__c, Inkooprelatie__r.Status__c, Inkooprelatie__r.Leverancierstype__c, Contact_Welkomstmail_Email__c, Welkomstmail_verzonden_op__c, HERO_Supplier_contact_placement__c, HERO_Other_relevant_details_placement__c';
        String query = 'SELECT ' + fieldsToQuery + ' FROM cxsrec__Placement__c WHERE id = :placementId';
        cxsrec__Placement__c placement = Database.query(query);
        return placement;
    }    
}