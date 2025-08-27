public class MailController {

    public static void resendErroredEmail(Async_Request__c request){
        List<ContentVersion> versions = [SELECT Id FROM ContentVersion WHERE Id IN :request.ContentVersions__c.split(',')];
        List<String> ccAddresses = request.ccAddresses__c != null ? request.ccAddresses__c.split(',') : null;
        List<String> bccAddresses = request.bccAddresses__c != null ? request.bccAddresses__c.split(',') : null;
        sendEmail(request.Record_Ids__c, request.Email_Body__c, request.toAdresses__c.split(','), ccAddresses, bccAddresses, request.OrgWideEmail__c, request.bodyChanged__c, request.Subject__c, null, versions);
    }

    public static Wrapper getWrapperWelkomstAndSpecificatieMails(String type, Mail_Template__mdt template, List<Mail_Template_Part__mdt> mailTemplateParts, cxsrec__Placement__c placement, User u){
        MailController.Wrapper wrapper = new MailController.Wrapper();
        wrapper = areRequiredFieldsInserted(placement, wrapper, type);

        if (wrapper.isError == true) {
            System.debug('ERROR' + wrapper.isError);
            return wrapper;
        } 
        
        else if(template != null){
            List<Id> attachmentsIdsTemplate;
            List<Id> attachmentsIdsVerkooprelatie;
            List<Id> attachmentsIdsAdministratie;
            if(template.AttachmentIds__c != null){
                attachmentsIdsTemplate = template.AttachmentIds__c.split(',');
            }
            if(type == 'Specificatie' && placement != null && placement.Verkooprelatie__c != null && placement.Verkooprelatie__r.Specificatiemail_bijlagen__c != null)
            {
                attachmentsIdsVerkooprelatie = placement.Verkooprelatie__r.Specificatiemail_bijlagen__c.split(',');
            }
            if(type == 'Specificatie' && placement != null && placement.Administratie__c != null && placement.Administratie__r.Specificatiemail_bijlagen__c != null)
            {
                attachmentsIdsAdministratie = placement.Administratie__r.Specificatiemail_bijlagen__c.split(',');
            }

            List<Id> attachmentsIds = new List<Id>();
            if(attachmentsIdsTemplate != null){
                attachmentsIds.addAll(attachmentsIdsTemplate);
            }
            if(type == 'Specificatie'){
                if(attachmentsIdsVerkooprelatie != null){
                    attachmentsIds.addAll(attachmentsIdsVerkooprelatie);
                }
                if(attachmentsIdsAdministratie != null){
                    attachmentsIds.addAll(attachmentsIdsAdministratie);
                }
            } 
            if(attachmentsIds != null && attachmentsIds.size() > 0){
                List<ContentVersion> documents = [SELECT Id, Title, FileExtension FROM ContentVersion WHERE id IN :attachmentsIds ORDER BY Title ASC];
                wrapper.attachments = documents;
            }

            String body = template.Template__c;
            Map<String, Map<String, Mail_Template_Part__mdt>> mtpByFieldNameAndEqualsByObject = MailController.makeFieldnameMap(mailTemplateParts);
            
            Map<String, Object> placementFieldsToValue = placement.getPopulatedFieldsAsMap();
            body = MailController.transformBody(body, mtpByFieldNameAndEqualsByObject.get('Placement'), placementFieldsToValue);
            
            if(placementFieldsToValue.containsKey('Verkooprelatie__r')){
                Verkooprelatie__c verkooprelatie = (Verkooprelatie__c)placementFieldsToValue.get('Verkooprelatie__r');
                Map<String, Object> verkooprelatieFieldsToValue = verkooprelatie.getPopulatedFieldsAsMap();
                body = MailController.transformBody(body, mtpByFieldNameAndEqualsByObject.get('Verkooprelatie'), verkooprelatieFieldsToValue);
            }
            
            if(placementFieldsToValue.containsKey('Contract_Manager__r')){
                User contractmanager = (User)placementFieldsToValue.get('Contract_Manager__r');
                Map<String, Object> userFieldsToValue = contractmanager.getPopulatedFieldsAsMap();
                body = MailController.transformBody(body, mtpByFieldNameAndEqualsByObject.get('User'), userFieldsToValue);
            }

            if(placementFieldsToValue.containsKey('cxsrec__Candidate__r')){
                cxsrec__cxsCandidate__c candidate = (cxsrec__cxsCandidate__c)placementFieldsToValue.get('cxsrec__Candidate__r');
                Map<String, Object> candidateFieldsToValue = candidate.getPopulatedFieldsAsMap();
                body = MailController.transformBody(body, mtpByFieldNameAndEqualsByObject.get('Candidate'), candidateFieldsToValue);
            }

            if(placementFieldsToValue.containsKey('HERO_Supplier_contact_placement__r')){
                Contact contact = (Contact)placementFieldsToValue.get('HERO_Supplier_contact_placement__r');
                Map<String, Object> contactFieldsToValue = contact.getPopulatedFieldsAsMap();
                body = MailController.transformBody(body, mtpByFieldNameAndEqualsByObject.get('Contact'), contactFieldsToValue);
            }

            wrapper.u = u;
            wrapper.email = placement.Contact_Welkomstmail_Email__c;
            wrapper.body = body.replace('<ul>', '<ul style="margin:0; padding:0;">').replace('<li>', '<li style="margin:0 0 0em; mso-special-format:bullet;">');
            wrapper.otherRelevantDetails = placement.HERO_Other_relevant_details_placement__c; 
            wrapper.ccToAddresses = template.Standard_CcAdresses__c;
            wrapper.bccToAddresses = template.Standard_BccAdresses__c;
            wrapper.subject = template.Subject__c;
        }
        
        return wrapper;
    }

    public static String transformBody(String body, Map<String, Mail_Template_Part__mdt> mtpByFieldNameAndEquals, Map<String, Object> populatedFieldsAsMap){
        if(mtpByFieldNameAndEquals != null && mtpByFieldNameAndEquals.size() > 0){
            Map<String, Mail_Template_Part__mdt> standardMTPByFieldNameAndEquals = new Map<String, Mail_Template_Part__mdt>();
            for(String fieldNameAndEquals : mtpByFieldNameAndEquals.keySet()){
                String equals = fieldNameAndEquals.substringAfter('>');
                if(equals == 'Standard'){
                    standardMTPByFieldNameAndEquals.put(fieldNameAndEquals, mtpByFieldNameAndEquals.get(fieldNameAndEquals));
                    continue;
                }

                String stringToReplace = '{{' + fieldNameAndEquals.substringBefore('>') + '}}';
                String fieldName = fieldNameAndEquals.contains('.') ? fieldNameAndEquals.remove('-').substringBefore('>').substringAfterLast('.') : fieldNameAndEquals.remove('-').substringBefore('>');
                Mail_Template_Part__mdt part = mtpByFieldNameAndEquals.get(fieldNameAndEquals);
    
                if(populatedFieldsAsMap.containsKey(fieldName)){
                    if(part.EqualsText__c == null || equals == populatedFieldsAsMap.get(fieldName)){
                        body = body.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldNameAndEquals).Text_To_Place__c);
                        body = returnStringValueOf(body, populatedFieldsAsMap.get(fieldName));
                        if(standardMTPByFieldNameAndEquals.containsKey(fieldNameAndEquals)){
							standardMTPByFieldNameAndEquals.remove(fieldNameAndEquals);
                        }
                    }
                }
            }
            for(String fieldNameAndEquals : standardMTPByFieldNameAndEquals.keySet()){
                String equals = fieldNameAndEquals.substringAfter('>');
                String stringToReplace = '{{' + fieldNameAndEquals.substringBefore('>') + '}}';
                String fieldName = fieldNameAndEquals.contains('.') ? fieldNameAndEquals.remove('-').substringBefore('>').substringAfterLast('.') : fieldNameAndEquals.remove('-').substringBefore('>');

                Mail_Template_Part__mdt part = standardMTPByFieldNameAndEquals.get(fieldNameAndEquals);
                if(populatedFieldsAsMap.containsKey(fieldName) || !part.Text_To_Place__c.contains('value')){
					body = body.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldNameAndEquals).Text_To_Place__c);
					body = returnStringValueOf(body, populatedFieldsAsMap.get(fieldName));
                }else{
					body = body.remove(stringToReplace);
                }
            }
            return body;
        }else{
            return body;
        }
    }

    public static Wrapper areRequiredFieldsInserted(cxsrec__Placement__c placement, Wrapper wrap, String type) {
        wrap.isError= false;
        List<String> errorMessages = new List<String>();
        String errorMessage = '';

        if(type == 'WelkomstKlant'){
            if(placement.Verkooprelatie__c == null){
                wrap.isError = true;
                errorMessages.add (' de verkooprelatie');
            }
            if(placement.Verkooprelatie__r.Status__c == 'Actief' || placement.Verkooprelatie__r.Status__c == null){
                wrap.isError = true;
                errorMessages.add (' incorrecte verkooprelatie status');
            }
            if(placement.Contract_Manager__c == null){
                wrap.isError = true;
                errorMessages.add (' de contractmanager');
            }
            if(placement.Contract_manager__r.Phone == null){
                wrap.isError = true;
                errorMessages.add(' het telefoonnummer van de contractmanager');
            }
            if(placement.cxsrec__Candidate__c == null){
                wrap.isError = true;
                errorMessages.add (' de kandidaat');
            }
            if(placement.Contact_Welkomstmail_Email__c == null){
                wrap.isError = true;
                errorMessages.add (' het welkomst e-mailadres van het contact');
            }
        }

        if(type == 'Specificatie'){
            if(placement.Inkooprelatie__c == null){
                wrap.isError = true;
                errorMessages.add (' de inkooprelatie');
            }
            if(placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming') {
                if(placement.HERO_Supplier_contact_placement__c == null){
                    wrap.isError = true;
                    errorMessages.add (' de contactpersoon leverancier');
                }
            }
            if(placement.Verkooprelatie__r.Welkomstmail_Tekst__c == null) {
                wrap.isError = true;
                errorMessages.add (' de specificatiemail tekst op de verkooprelatie');
            }
            if(placement.Verkooprelatie__c == null){
                wrap.isError = true;
                errorMessages.add (' de verkooprelatie');
            }
            if(placement.Inkooprelatie__r.Leverancierstype__c == null){
                wrap.isError = true;
                errorMessages.add (' het leverancierstype op de inkooprelatie');
            }
            if(placement.Inkooprelatie__r.Status__c == null){
                wrap.isError = true;
                errorMessages.add (' status van inkooprelatie');
            }
            if(placement.Contact_Welkomstmail_Email__c == null){
                wrap.isError = true;
                errorMessages.add (' het welkomst e-mailadres van het contact');
            }
            if(placement.Contract_Manager__c == null){
                wrap.isError = true;
                errorMessages.add (' de contractmanager');
            }
            if(placement.cxsrec__Candidate__c == null){
                wrap.isError = true;
                errorMessages.add (' de kandidaat');
            }
            if(placement.Welkomstmail_verzonden_op__c == null){
                wrap.isError = true;
                errorMessages.add (' de welkomstmail verstuurdatum');
            }
            if(placement.Contract_manager__r.Phone == null){
                wrap.isError = true;
                errorMessages.add(' het telefoonnummer van de contractmanager');
            }
            if(placement.Verkooprelatie__r.Standaard_opzegtermijn_opdrachtgever__c== null){
                wrap.isError = true;
                errorMessages.add (' de standaard opzegtermijn van de opdrachtgever');
            }
            if(placement.Verkooprelatie__r.Standaard_opzegtermijn_opdrachtnemer__c== null){
                wrap.isError = true;
                errorMessages.add (' de standaard opzegtermijn van de opdrachtnemer');
            }
            if(placement.Verkooprelatie__r.Standaard_betaaltermijn_brokering__c== null){
                wrap.isError = true;
                errorMessages.add (' de standaard betaaltermijn voor brokering');
            }
            if(placement.Verkooprelatie__r.Standaard_betaaltermijn_interim__c== null){
                wrap.isError = true;
                errorMessages.add (' de standaard betaaltermijn voor interim');
            }
            if(placement.Verkooprelatie__r.Urenregistratie_via__c== null){
                wrap.isError = true;
                errorMessages.add (' de urenregistratie methode op de verkooprelatie');
            }
            if(placement.Verkooprelatie__r.Specificatiemail_slottekst__c== null){
                wrap.isError = true;
                errorMessages.add (' de specificatiemail slottekst op de verkooprelatie');
            }
            if(placement.Verkooprelatie__r.Vereist_Type_Aansprakelijkheidsverz__c == null){
                wrap.isError = true;
                errorMessages.add (' het vereiste type aansprakelijkheidsverzekering');
            }
            if(placement.Verkooprelatie__r.Hoogte_Bedrijfsaansprakelijkheidsverz__c <= 0){
                wrap.isError = true;
                errorMessages.add (' het minimaal verzekerde bedrag van de bedrijfsaansprakelijkheidsverzekering');
            }
            if(placement.Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c <= 0){
                wrap.isError = true;
                errorMessages.add (' het minimaal verzekerde bedrag van de beroepsaansprakelijkheidsverzekering');
            }
        }

        if(type == 'Welkomst'){
            if(placement.Inkooprelatie__c == null){
                wrap.isError = true;
                errorMessages.add (' de inkooprelatie');
            }
            if(placement.Verkooprelatie__c == null){
                wrap.isError = true;
                errorMessages.add (' de verkooprelatie');
            }
            if(placement.Contract_manager__r.Phone == null){
                wrap.isError = true;
                errorMessages.add(' het telefoonnummer van de contractmanager');
            }
            if(placement.HERO_Start_date_placement__c == null){
                wrap.isError = true;
                errorMessages.add (' de startdatum van de opdracht');
            }
            if(placement.HERO_End_date_placement__c == null){
                wrap.isError = true;
                errorMessages.add (' de einddatum van de opdracht');
            }
            if(placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming') {
                if(placement.HERO_Supplier_contact_placement__c == null){
                    wrap.isError = true;
                    errorMessages.add (' de contactpersoon leverancier');
                }
            }
            if(placement.Verkooprelatie__r.Klant_naam__c == null){
                wrap.isError = true;
                errorMessages.add (' de klant op de verkooprelatie');
           }
            if(placement.Inkooprelatie__r.Leverancierstype__c == null){
                wrap.isError = true;
                errorMessages.add (' het leverancierstype op de inkooprelatie');
            }
            if(placement.Inkooprelatie__r.Status__c== null){
                wrap.isError = true;
                errorMessages.add (' de status van de inkooprelatie');
            }
            if(placement.Contact_Welkomstmail_Email__c == null){
                wrap.isError = true;
                errorMessages.add (' de welkomstmail van het contact');
            }
            if(placement.HERO_Hired_rate_per_hour_placement__c == null){
                wrap.isError = true;
                errorMessages.add (' het inhuurtarief');
            }
            if(placement.Reiskosten__c == null) {
                wrap.isError = true;
                errorMessages.add (' de aanwezigheid van een reiskosten vergoeding');
            }
            if(placement.HERO_Hours_per_week_placement__c == null){
                wrap.isError = true;
                errorMessages.add ( ' het aantal uren per week');
            }
            if(placement.Contract_Manager__c == null){
                wrap.isError = true;
                errorMessages.add (' de contractmanager');
            }
            if(placement.cxsrec__Candidate__c == null){
                wrap.isError = true;
                errorMessages.add (' de kandidaat');
            }
    }
    
    String message = String.join(errorMessages, ', ' ) + '.';
    String messageCapitalized = message.trim().capitalize();
    wrap.errorMessage = messageCapitalized;
    return wrap;
}

    public static String sendEmail(String relatedToId, String body, List<String> toAddresses, List<String> ccAddresses, List<String> bccAddresses, String orgWideEmailId, Boolean bodyChanged, String subject, List<String> extraDocumentIds, List<ContentVersion> standardDocuments){
        List<String> contentVersions = new List<String>(getContentVersionIds(standardDocuments, extraDocumentIds));

        try{
           /* if(true){
                throw new ProfitConnector.profitErrorException('test');
            }*/
            Messaging.SingleEmailMessage[] messagesToSend =   new List<Messaging.SingleEmailMessage>();

            Messaging.SingleEmailMessage messageToSend = new Messaging.SingleEmailMessage();
            messageToSend.toAddresses = toAddresses;
            messageToSend.ccAddresses = ccAddresses;
            messageToSend.bccAddresses = bccAddresses;
            messageToSend.setOrgWideEmailAddressId(orgWideEmailId);
            messageToSend.subject = subject;
            if(bodyChanged){   
                messageToSend.htmlbody = body.remove('<span class="ql-cursor">﻿</span>').replace('</p><p><br></p><p>', '<br><br>').replace('<p><br></p><p>', '<br>').replace('</p><p>', '<br>').remove('</p>').remove('<p>').replace('<ul>', '<ul style="margin:0; padding:0;">').replace('<li>', '<li style="margin:0 0 0em; mso-special-format:bullet;">');
            }else{
                messageToSend.htmlbody = body.remove('<span class="ql-cursor">﻿</span>').remove('</p>').remove('<p>').replace('<ul>', '<ul style="margin:0; padding:0;">').replace('<li>', '<li style="margin:0 0 0em; mso-special-format:bullet;">');
            }
            messageToSend.setWhatId(RelatedToId);
            messageToSend.setEntityAttachments(contentVersions);
            messagesToSend.add(messageToSend);

            Messaging.SendEmailResult[] results = Messaging.sendEmail(messagesToSend);

            return messageToSend.htmlbody;
        }catch(Exception e){
            Async_Request__c newRequest = new Async_Request__c();
            newRequest.Type__c = 'MailControllerError';
            newRequest.Record_Ids__c = relatedToId;
            newRequest.Error_Message__c = e.getMessage();
            newRequest.Error__c = true;
            newRequest.Email_Body__c = body;
            newRequest.toAdresses__c = String.join(toAddresses, ',');
            newRequest.bccAddresses__c = ccAddresses != null ? String.join(ccAddresses, ',') : null;
            newRequest.ccAddresses__c = bccAddresses != null ? String.join(bccAddresses, ',') : null;
            newRequest.Subject__c = subject;
            newRequest.ContentVersions__c = String.join(contentVersions, ',');
            newRequest.bodyChanged__c = bodyChanged;
            newRequest.OrgWideEmail__c = orgWideEmailId;
            insert newRequest;
            
            return 'Error caught by ID: ' + newRequest.Id;
        }
    }

    public static Messaging.SingleEmailMessage[] createEmailWithoutSending(String relatedToId, String body, List<String> toAddresses, List<String> ccAddresses, List<String> bccAddresses, String orgWideEmailId, Boolean bodyChanged, String subject, List<String> extraDocumentIds, List<ContentVersion> standardDocuments){
        List<String> contentVersions = new List<String>();
        if(standardDocuments != null || extraDocumentIds != null){
            contentVersions = new List<String>(getContentVersionIds(standardDocuments, extraDocumentIds));
        }

        Messaging.SingleEmailMessage[] messagesToSend =   new List<Messaging.SingleEmailMessage>();

        Messaging.SingleEmailMessage messageToSend = new Messaging.SingleEmailMessage();
        messageToSend.toAddresses = toAddresses;
        messageToSend.ccAddresses = ccAddresses;
        messageToSend.bccAddresses = bccAddresses;
        messageToSend.setOrgWideEmailAddressId(orgWideEmailId);
        messageToSend.subject = subject;
        if(bodyChanged){   
            messageToSend.htmlbody = body.remove('<span class="ql-cursor">﻿</span>').replace('</p><p><br></p><p>', '<br><br>').replace('<p><br></p><p>', '<br>').replace('</p><p>', '<br>').remove('</p>').remove('<p>').replace('<ul>', '<ul style="margin:0; padding:0;">').replace('<li>', '<li style="margin:0 0 0em; mso-special-format:bullet;">');
        }else{
            messageToSend.htmlbody = body.remove('<span class="ql-cursor">﻿</span>').remove('</p>').remove('<p>').replace('<ul>', '<ul style="margin:0; padding:0;">').replace('<li>', '<li style="margin:0 0 0em; mso-special-format:bullet;">');
        }
        if(relatedToId != null && !relatedToId.contains(',')){
            messageToSend.setWhatId(relatedToId);
        }
        messageToSend.setEntityAttachments(contentVersions);
        messagesToSend.add(messageToSend);

        return messagesToSend;
    }

    
    private static Set<String> getContentVersionIds(List<ContentVersion> contentVersions, List<String> documentsToAddIds){
        Set<String> contentVersionIds = new Set<String>();
        if(contentVersions != null){
            for(ContentVersion version : contentVersions){
                contentVersionIds.add(version.Id);
            }
        }
        if(documentsToAddIds != null){
            for(ContentDocument thisCd : [SELECT LatestPublishedVersionId FROM ContentDocument WHERE Id IN :documentsToAddIds]) {
                contentVersionIds.add(thisCd.LatestPublishedVersionId);
            }
        }
        return contentVersionIds;
    }

    public static Map<String, Map<String, Mail_Template_Part__mdt>> makeFieldNameMap(List<Mail_Template_Part__mdt> mailTemplateParts){
        Map<String, Map<String, Mail_Template_Part__mdt>> partsByFieldnameByObjectName = new Map<String, Map<String, Mail_Template_Part__mdt>>();
        for(Mail_Template_Part__mdt part : mailTemplateParts){
            String key = part.ObjectName__c;
			String innerKey = part.Fieldname__c + '>' + part.EqualsText__c;
			
			if (!partsByFieldnameByObjectName.containsKey(key)) {
				partsByFieldnameByObjectName.put(key, new Map<String, Mail_Template_Part__mdt>());
			}
			
			partsByFieldnameByObjectName.get(key).put(innerKey, part);
        }
        return partsByFieldnameByObjectName;
    }	

    public static Mail_Template__mdt fetchMailTemplate(String fetchBy1, String fetchBy2, String fetchBy3, String fetchBy4, String fetchBy5){
        String query = 'SELECT Id, Template__c, Standard_BccAdresses__c, Standard_CcAdresses__c, Standard_ToAdresses__c, Subject__c, AttachmentIds__c FROM Mail_Template__mdt WHERE ';
        if(fetchBy1 != null){
            if(query.contains('Fetch')){
                query += ' AND FetchBy1__c = \'' + fetchBy1  + '\'';
            }else{
                query += 'FetchBy1__c = \'' + fetchBy1  + '\'';
            }
        }

        if(fetchBy2 != null){
            if(query.contains('Fetch')){
                query += ' AND FetchBy2__c = \'' + fetchBy2  + '\'';
            }else{
                query += 'FetchBy2__c = \'' + fetchBy2  + '\'';
            }
        }

        if(fetchBy3 != null){
            if(query.contains('Fetch')){
                query += ' AND FetchBy3__c =\'' + fetchBy3 + '\'';
            }else{
                query += 'FetchBy3__c = \'' + fetchBy3  + '\'';
            }
        }

        if(fetchBy4 != null){
            if(query.contains('Fetch')){
                query += ' AND FetchBy4__c = \'' + fetchBy4  + '\'';
            }else{
                query += 'FetchBy4__c = \'' + fetchBy4  + '\'';
            }
        }

        if(fetchBy5 != null){
            if(query.contains('Fetch')){
                query += ' AND FetchBy5__c = \'' + fetchBy5  + '\'';
            }else{
                query += 'FetchBy5__c = \'' + fetchBy5  + '\'';
            }
        }

        query += ' LIMIT 1';
        try{
            return Database.query(query);
        }catch(Exception e){
            Mail_Template__mdt templateFake = new Mail_Template__mdt();
            templateFake.Template__c = 'Could not find template, please contact your administrator';
            return templateFake;
        }
    }

    public static Map<String, Mail_Template__mdt> fetchMailTemplatesByFetchByString(String fetchBy1, String fetchBy2, String fetchBy3, String fetchBy4, String fetchBy5){
        List<Mail_Template__mdt> mailTemplates = new list<Mail_Template__mdt>();
        if(fetchBy1 != null){
            mailTemplates.addAll([SELECT Id, Standard_BccAdresses__c, Standard_CcAdresses__c, Standard_ToAdresses__c, Template__c, Subject__c, AttachmentIds__c, FetchBy1__c, FetchBy2__c, FetchBy3__c, FetchBy4__c, FetchBy5__c FROM Mail_Template__mdt WHERE FetchBy1__c = :fetchBy1]);
        }

        if(fetchBy2 != null){
            mailTemplates.addAll([SELECT Id, Standard_BccAdresses__c, Standard_CcAdresses__c, Standard_ToAdresses__c, Template__c, Subject__c, AttachmentIds__c, FetchBy1__c, FetchBy2__c, FetchBy3__c, FetchBy4__c, FetchBy5__c FROM Mail_Template__mdt WHERE FetchBy2__c = :fetchBy2]);
        }

        if(fetchBy3 != null){
            mailTemplates.addAll([SELECT Id, Standard_BccAdresses__c, Standard_CcAdresses__c, Standard_ToAdresses__c, Template__c, Subject__c, AttachmentIds__c, FetchBy1__c, FetchBy2__c, FetchBy3__c, FetchBy4__c, FetchBy5__c FROM Mail_Template__mdt WHERE FetchBy3__c = :fetchBy3]);
        }

        if(fetchBy4 != null){
            mailTemplates.addAll([SELECT Id, Standard_BccAdresses__c, Standard_CcAdresses__c, Standard_ToAdresses__c, Template__c, Subject__c, AttachmentIds__c, FetchBy1__c, FetchBy2__c, FetchBy3__c, FetchBy4__c, FetchBy5__c FROM Mail_Template__mdt WHERE FetchBy4__c = :fetchBy4]);
        }

        if(fetchBy5 != null){
            mailTemplates.addAll([SELECT Id, Standard_BccAdresses__c, Standard_CcAdresses__c, Standard_ToAdresses__c, Template__c, Subject__c, AttachmentIds__c, FetchBy1__c, FetchBy2__c, FetchBy3__c, FetchBy4__c, FetchBy5__c FROM Mail_Template__mdt WHERE FetchBy5__c = :fetchBy5]);
        }

        Map<String, Mail_Template__mdt> mailTemplatesByUniqueString = (Map<String, Mail_Template__mdt>)Utility.createMapWithMultipleStringFieldsAsKey('FetchBy1__c>FetchBy2__c>FetchBy3__c>FetchBy4__c>FetchBy5__c>', mailTemplates);
        return mailTemplatesByUniqueString;
    }

    public static String returnStringValueOf(String returnBody, Object field){
        if(field != null){
            if(field instanceof Boolean)                returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof String)            returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof Long)              returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof Date)              returnbody = returnBody.replace('{{value}}', Utility.formatDateToStringDDMMMYYYY(Date.valueOf(field)));
            else if(field instanceof DateTime)          returnbody = returnBody.replace('{{value}}', Datetime.valueOf(field).format());
            else if(field instanceof Integer)           returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof Decimal)           
            {
                if(String.valueOf(field).contains('.')){
                    if(String.valueOf(field).endsWith('.00')){
                        returnbody = returnBody.replace('{{value}}', String.valueOf(Decimal.valueOf(String.valueof(field)).format()+ ',00'));
                    }else{
                        returnbody = returnBody.replace('{{value}}', String.valueOf(Decimal.valueOf(String.valueof(field)).setScale(2)).replace('.', ','));
                    }
                }else{
                    returnbody = returnBody.replace('{{value}}', String.valueof(field));
                }
            }else{
                returnBody = returnBody.remove('{{value}}');
            } 
        }        
        return returnBody;
    }

    public class Wrapper{
        @AuraEnabled public Boolean isError;
        @AuraEnabled public String errorMessage;
        @AuraEnabled public String email;
        @AuraEnabled public String otherRelevantDetails;
        @AuraEnabled public String body;
        @AuraEnabled public String ccToAddresses;
        @AuraEnabled public String bccToAddresses;
        @AuraEnabled public String subject;
        @AuraEnabled public User u;
        @AuraEnabled public List<ContentVersion> attachments;
    }
}
/*
    public static String getTemplateToGet(String type, String recordType, cxsrec__Placement__c placement){
        if(type == 'welkomst'){
            if(recordType == 'Staffing_placement'){
                if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'WelkomstMail_Interim_Leverancier_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'WelkomstMail_Interim_Leverancier_Actief';
                }else if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'Welkomstmail_Interim_ZZP_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'Welkomstmail_Interim_ZZP_Actief';
                }
            }else if(recordType == 'Broker_Plaatsing'){
                if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'WelkomstMail_Broker_Leverancier_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'WelkomstMail_Broker_Leverancier_Actief';
                }else if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'Welkomstmail_Broker_ZZP_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'Welkomstmail_Broker_ZZP_Actief';
                }
            }
        }else if(type == 'specificatie'){
            if(recordType == 'Staffing_placement'){
                if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'SpecificatieMail_Int_Leverancier_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'SpecificatieMail_Int_Leverancier_Actief';
                }else if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'SpecificatieMail_Int_ZZP_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'SpecificatieMail_Int_ZZP_Actief';
                }
            }else if(recordType == 'Broker_Plaatsing'){
                if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'SpecificatieMail_Brok_Leverancier_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'Onderneming'){
                    return 'SpecificatieMail_Brok_Leverancier_Actief';
                }else if(placement.Inkooprelatie__r.Status__c == 'Nieuw' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'SpecificatieMail_Brok_ZZP_Nieuw';
                }else if(placement.Inkooprelatie__r.Status__c == 'Actief' && placement.Inkooprelatie__r.Leverancierstype__c == 'ZZP-er'){
                    return 'SpecificatieMail_Brok_ZZP_Actief';
                }
            }
        }
        return null;
    }*/
/*
    @AuraEnabled
    public static void sendEmail(String body, Boolean bodyChanged, String placementId, String subject, String type, List<String> extraDocumentIds, List<ContentVersion> standardDocuments){
        cxsrec__Placement__c placement = [SELECT id, Contact_Welkomstmail_Email__c FROM cxsrec__Placement__c WHERE id = :placementId];
        if(type == 'welkomst'){
            placement.Welkomstmail_verzonden_op__c = DateTime.now();
            placement.Verwerkingsstatus__c = 'In behandeling';
        }else if(type == 'specificatie'){
            placement.Specificatiemail_verzonden_op__c = DateTime.now();
            placement.Verwerkingsstatus__c = 'Wacht op reactie';
        }

        String bodySent = MailController.sendEmail(body, new List<String>{placement.Contact_Welkomstmail_Email__c}, LABEL.OrgWideEmailContracts, bodyChanged, placementId, subject, type, extraDocumentIds, standardDocuments);
        
        if(type == 'welkomst'){
            placement.Tekst_verzonden_welkomstmail__c = bodySent;
        }else if(type == 'specificatie'){
            placement.Tekst_verzonden_specificatiemail__c = bodySent;
        }

        if(!Test.isRunningTest()){
            update placement;
        }
    }

    
    public static String transformBody(String body, Map<String, Mail_Template_Part__mdt> mtpByFieldNameAndEquals, Map<String, Object> placementFieldsToValue){
        String returnBody = body;
        for(String fieldName : mtpByFieldNameAndEquals.keySet()){
            String equals = fieldName.substringAfter('>');
            String stringToReplace = '{{' + fieldname.substringBefore('>') + '}}';
            if(fieldName.contains('Verkooprelatie__r.') && placementFieldsToValue.get('Verkooprelatie__r') != null){
                Verkooprelatie__c verkooprelatie = (Verkooprelatie__c)placementFieldsToValue.get('Verkooprelatie__r');
                Map<String, Object> verkooprelatieFieldsToValue = verkooprelatie.getPopulatedFieldsAsMAp();
                String newFieldName = fieldName.remove('-').substringBefore('>');

                if(verkooprelatieFieldsToValue.containsKey(newFieldName)){
                    if(mtpByFieldNameAndEquals.get(fieldName).EqualsText__c == null || equals == verkooprelatieFieldsToValue.get(newFieldName)){
                        returnbody = returnBody.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldName).Text_To_Place__c);
                        returnbody = returnStringValueOf(returnBody, verkooprelatieFieldsToValue.get(newFieldName));
                    }
                }else{
                    returnBody = returnBody.remove(stringToReplace);
                }
            }else if(fieldName.contains('Contract_manager__r.')){
                User contractmanager = (User)placementFieldsToValue.get('Contract_Manager__r');
                Map<String, Object> userFieldsToValue = contractmanager.getPopulatedFieldsAsMAp();
                String newFieldName = fieldName.remove('Contract_manager__r.').substringBefore('>');

                if(userFieldsToValue.containsKey(newFieldName)){
                    if(mtpByFieldNameAndEquals.get(fieldName).EqualsText__c == null || equals == userFieldsToValue.get(newFieldName)){
                        returnbody = returnBody.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldName).Text_To_Place__c);
                        returnbody = returnStringValueOf(returnBody, userFieldsToValue.get(newFieldName));
                    }
                }else{
                    returnBody = returnBody.remove(stringToReplace);
                }
            }else if(fieldName.contains('cxsrec__Candidate__r.') && placementFieldsToValue.get('cxsrec__Candidate__r') != null){
                cxsrec__cxsCandidate__c candidate = (cxsrec__cxsCandidate__c)placementFieldsToValue.get('cxsrec__Candidate__r');
                Map<String, Object> candidateFieldsToValue = candidate.getPopulatedFieldsAsMAp();
                String newFieldName = fieldName.remove('cxsrec__Candidate__r.').substringBefore('>');

                if(candidateFieldsToValue.containsKey(newFieldName)){
                    if(mtpByFieldNameAndEquals.get(fieldName).EqualsText__c == null || equals == candidateFieldsToValue.get(newFieldName)){
                        returnbody = returnBody.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldName).Text_To_Place__c);
                        returnbody = returnStringValueOf(returnBody, candidateFieldsToValue.get(newFieldName));
                    }
                }else{
                    returnBody = returnBody.remove(stringToReplace);
                }
            }else if(fieldName.contains('HERO_Supplier_contact_placement__r.') && placementFieldsToValue.get('HERO_Supplier_contact_placement__r') != null){
                Contact contact = (Contact)placementFieldsToValue.get('HERO_Supplier_contact_placement__r');
                Map<String, Object> contactFieldsToValue = contact.getPopulatedFieldsAsMAp();
                String newFieldName = fieldName.remove('HERO_Supplier_contact_placement__r.').substringBefore('>');

                if(contactFieldsToValue.containsKey(newFieldName)){
                    if(mtpByFieldNameAndEquals.get(fieldName).EqualsText__c == null || equals == contactFieldsToValue.get(newFieldName)){
                        returnbody = returnBody.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldName).Text_To_Place__c);
                        returnbody = returnStringValueOf(returnBody, contactFieldsToValue.get(newFieldName));
                    }
                }else{
                    returnBody = returnBody.remove(stringToReplace);
                }
            }else{
                String newFieldName = fieldName.substringBefore('>');
                if(placementFieldsToValue.containsKey(newFieldName)){
                    if(mtpByFieldNameAndEquals.get(fieldName).EqualsText__c == null || equals == placementFieldsToValue.get(newFieldName)){
                        returnbody = returnBody.replace(stringToReplace, mtpByFieldNameAndEquals.get(fieldName).Text_To_Place__c);
                        returnbody = returnStringValueOf(returnBody, placementFieldsToValue.get(newFieldName));
                    }
                }else{
                    returnBody = returnBody.remove(stringToReplace);
                }
            }
        }

        return returnBody;
    }

    public static String returnStringValueOf(String returnBody, Object field){
        if(field != null){
            if(field instanceof Boolean)                returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof String)            returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof Long)              returnbody = returnBody.replace('{{value}}', String.valueOf(field));
            else if(field instanceof Date)              returnbody = returnBody.replace('{{value}}', Utility.formatDateToStringDDMMMYYYY(Date.valueOf(field)));
            else if(field instanceof DateTime)          returnbody = returnBody.replace('{{value}}', Datetime.valueOf(field).format());
            else if(field instanceof Integer)           {System.debug('Integer'); returnbody = returnBody.replace('{{value}}', String.valueOf(field));}
            else if(field instanceof Decimal)           
            {
                if(String.valueOf(field).contains('.')){
                    if(String.valueOf(field).endsWith('.00')){
                        returnbody = returnBody.replace('{{value}}', String.valueOf(Decimal.valueOf(String.valueof(field)).format()+ ',00'));
                    }else{
                        returnbody = returnBody.replace('{{value}}', String.valueOf(Decimal.valueOf(String.valueof(field)).setScale(2)).replace('.', ','));
                    }
                }else{
                    returnbody = returnBody.replace('{{value}}', String.valueof(field));
                }
        }else{
            returnBody = returnBody.remove('{{value}}');
        } 
    }        
        return returnBody;
    }

*/