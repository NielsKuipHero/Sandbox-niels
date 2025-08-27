public class AsyncRequestTriggerHandler {

        private System.TriggerOperation triggerOperation;
        private List<Async_Request__c> newList;
        private List<Async_Request__c> oldList;
        private Map<Id, Async_Request__c> newMap;
        private Map<Id, Async_Request__c> oldMap;

        public AsyncRequestTriggerHandler(System.TriggerOperation triggerOperation, List<Async_Request__c> newList, List<Async_Request__c> oldList, Map<Id, Async_Request__c> newMap, Map<Id, Async_Request__c> oldMap) {
            this.triggerOperation = triggerOperation;
            this.newList = newList;
            this.newMap = newMap;
            this.oldMap = oldMap;
            this.oldList = oldList;
        }
        
        public void execute() {
            switch on this.triggerOperation {
                when BEFORE_INSERT{
                }
                when AFTER_INSERT {
                    checkNotification(newMap, null);
                }
                when BEFORE_UPDATE{
                }
                when AFTER_UPDATE {
                    checkNotification(newMap, oldMap);
                    checkNotificationSuccess(newMap, oldMap);
                }
                when AFTER_DELETE{
                }
            }
        }

        public static void checkNotificationSuccess(Map<Id, Async_Request__c> newMap, Map<Id, Async_Request__c> oldMap){
            Set<String> priceRelatedFields = new Set<String>{
                'HERO_End_date_placement__c',
                'HERO_Start_date_placement__c', 
                'HERO_Hired_rate_per_hour_placement__c',
                'HERO_Billed_rate_per_hour_placement__c',
                'HERO_Hours_per_week_placement__c',
                'Nieuw_tarief_verkoop__c',
                'Datum_start_nieuw_verkooptarief__c',
                'Nieuw_tarief_inkoop__c',
                'Datum_start_nieuw_inkooptarief__c',
                'Werkelijke_einddatum__c',
                'Hero_premium_fee__c',
                'Hero_Premium_items__c',
                'SOW__c',
                'Reiskosten__c',
                'Reiskosten_bedrag__c',
                'Overige_vergoedingen__c',
                'Facturatievereisten__c',
                'Grootboekrekening__c',
                'Kostenplaats__c'
            };

            Map<String, Async_Request__c> mapOfRequests = new Map<String, Async_Request__c>();
            Set<Id> placementIds = new Set<Id>();
            for(Id key : newMap.keySet()){
                if((newMap.get(key).Type__c == 'BCUpsertProject' || newMap.get(key).Type__c == 'BCNewProjectRequest') && newMap.get(key).Status__c == 'Executed' && oldMap.get(key).Status__c != 'Executed' && newMap.get(key).Extra_Info__c != null){
                    if(containsPriceRelatedField(newMap.get(key).Extra_Info__c, priceRelatedFields)){
                        placementIds.add(newMap.get(key).Record_Id__c);
                        mapOfRequests.put(newMap.get(key).Record_Id__c, newMap.get(key));
                    }
                }
            }

            if((placementIds.size() > 0 && BCSuccessIsEnabled()) || Test.isRunningTest()){
                List<cxsrec__Placement__c> placements = [SELECT Id, Candidate_Search_Name__c, Business_Central_Nummer__c FROM cxsrec__Placement__c WHERE Id IN :placementIds];            

                List<Messaging.SingleEmailMessage> sendList = createEmails(placements, mapOfRequests);

                List<Messaging.SendEmailResult> mrs = Messaging.sendEmail(sendList, false);
            }
        }

        public static Boolean containsPriceRelatedField(String extraInfo, Set<String> priceRelatedFields){
            for(String field : priceRelatedFields){
                if(extraInfo.contains(field)){
                    return true;
                }
            }
            return false;
        }

        public static List<Messaging.SingleEmailMessage> createEmails(List<cxsrec__Placement__c> placements, Map<String, Async_Request__c> mapOfRequests){	
            OrgWideEmailAddress owea = [
                SELECT Id 
                FROM OrgWideEmailAddress 
                WHERE Address = 'ict@hero.eu'
            ];

            List<Messaging.SingleEmailMessage> sendList = 
                new List<Messaging.SingleEmailMessage>();
    
            for(cxsrec__Placement__c placement : placements) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                
                if(owea != null) {
                    mail.setOrgWideEmailAddressId(owea.Id);
                }

                mail.setSubject('Project ' + placement.Business_Central_Nummer__c + ' is aangemaakt/geupdate in Business Central');
                mail.setToAddresses(new List<String>{'niels.kuip@hero.eu', 'finance@hero.eu'});            

                String htmlBody = 'Beste finance,'
                + '<br><br>Project ' + placement.Business_Central_Nummer__c + ': ' + placement.Candidate_Search_Name__c + ' is aangemaakt/geupdate in Business Central.'
                + '<br>Het volgende is aangepast: <br><br>' + mapOfRequests.get(placement.Id).Extra_Info__c
                + '<br><br>Met vriendelijke groet, <br>ICT';
                mail.setHtmlBody(htmlBody);

                sendList.add(mail);
            }

            return sendList;
        }

        public static Boolean BCSuccessIsEnabled(){
            Apex_Switch__mdt apexSwitch = Apex_Switch__mdt.getInstance('BCUpdateFinanceMail');
            return apexSwitch.Enabled__c;
        }


        public static void checkNotification(Map<Id, Async_Request__c> newMap, Map<Id, Async_Request__c> oldMap){
            Set<Id> idsToNotify = new Set<Id>();
            for(Id key : newMap.keySet()){
                if(newMap.get(key).Notification_sent__c == false && newMap.get(key).Error__c == true){
                    idsToNotify.add(key);
                }
            }

        
            List<Apex_Switch__mdt> notificationApexSwitches = [SELECT Id, Enabled__c, DeveloperName FROM Apex_Switch__mdt WHERE DeveloperName LIKE 'Notification%'];
            Map<String, Apex_Switch__mdt> notificationApexSwitchesByName = (Map<String, Apex_Switch__mdt>)Utility.createMapWithStringFieldAsKey('DeveloperName', notificationApexSwitches);

            List<Async_Request__c> sendNotificationsTo = new List<Async_Request__c>();
            for(Id key : idsToNotify){
                if(notificationApexSwitchesByName.containsKey('Notification_' + newMap.get(key).Type__c)){
                    if(notificationApexSwitchesByName.get('Notification_' + newMap.get(key).Type__c).Enabled__c == true || Test.isRunningTest()){
                        sendNotificationsTo.add(newMap.get(key));
                    }
                }
            }

            if(sendNotificationsTo.size() > 0){
                sendNotifications(sendNotificationsTo);
            }
        }

        public static void sendNotifications(List<Async_Request__c> requests){
            List<Async_Request__c> requestsToUpdate = new List<Async_Request__c>();

            List<Mail_Template_Part__mdt> mailTemplateParts = [SELECT Id, EqualsText__c, ObjectName__c, Fieldname__c, Text_To_Place__c, DeveloperName FROM Mail_Template_Part__mdt WHERE ObjectName__c = 'Async Request' ORDER BY DeveloperName ASC];
            Map<String, Map<String, Mail_Template_Part__mdt>> mtpByFieldNameAndEqualsByObject = MailController.makeFieldnameMap(mailTemplateParts);
    
            List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
            try{
                for(Async_Request__c request : requests){

                    Mail_Template__mdt template = MailController.fetchMailTemplate(request.Type__c, null, null, null, null);
                    Map<String, Object> populatedFieldsAsMap = request.getPopulatedFieldsAsMap();
                    
                    if(mtpByFieldNameAndEqualsByObject != null){
                        String body = MailController.transformBody(template.Template__c, mtpByFieldNameAndEqualsByObject.get('Async Request'), populatedFieldsAsMap);
                    }
                    
                    
                    emailsToSend.addAll(MailController.createEmailWithoutSending(request.Id, template.Template__c, template.Standard_ToAdresses__c.split(','), null, null, LABEL.OrgWideEmailICT, false, 'Error logged for ' + request.Type__c + ' with Id: ' + request.Id, null, null));            
                
                    Async_Request__c requestToUpdate = new Async_Request__c();
                    requestToUpdate.Id = request.Id;
                    requestToUpdate.Notification_sent__c = true;
                    requestsToUpdate.add(requestToUpdate);
                }

                if(emailsToSend.size() > 0 && !Test.isRunningTest()){
                    Messaging.sendEmail(emailsToSend);
                }
                
                if(requestsToUpdate.size() > 0){
                    update requestsToUpdate;
                }
            }catch(Exception e){

            }       
        }
    }