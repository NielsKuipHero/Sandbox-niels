public with sharing class NExtensionReminderEmailBatch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
  
    public Map<Id, String> dataErrorsByPlacementId = new Map<Id, String>();

    public Database.QueryLocator start(Database.BatchableContext context) {
        String query = 'SELECT Id, Name, Email, ' + 
            'Profit_Id__c, Account.Name,' + 
            'Account.Extension_reminder_text__c, ' +
            'Account.Extension_reminder_CC__c, ' + 
            'Account.Always_send_extension_reminder_to__c, ' + 
            'AccountId ' +
            'FROM Contact ' +
            'WHERE Id IN ' +
                '(' +
                    'SELECT Hiring_manager__c FROM Placement__c ' + 
                    'WHERE End_date__c = null AND Status__c != \'Cancelled\'' +
                ')';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext context, List<Contact> scope) {
        System.debug('Scope size: ' + scope.size());
        Map<Id, Contact> managersByContactId = new Map<Id, Contact>(scope);
        
        List<Emailtemplate> templates = [
            SELECT Id, HtmlValue, Subject, DeveloperName
            FROM Emailtemplate 
            WHERE DeveloperName = 'Extension_Reminder_1734513092222' OR 
                DeveloperName = 'Extension_Reminder_Customer_specific_1740149584657'
        ];

        Map<String, Emailtemplate> templateByDeveloperName = new Map<String, Emailtemplate>();
        for(Emailtemplate template : templates) {
            templateByDeveloperName.put(template.DeveloperName, template);
        }

        Map<Id, String> contentByContactId = setContentPerContact(managersByContactId, templateByDeveloperName);
        
        List<Messaging.SingleEmailMessage> sendList = createEmails(contentByContactId, managersByContactId, templateByDeveloperName);

        if(!Test.isRunningTest()) {
            List<Messaging.SendEmailResult> mrs = Messaging.sendEmail(sendList, false);
            for(Messaging.SendEmailResult mr : mrs) {
                if(!mr.isSuccess()) {
                    throw new ExtensionReminderEmailBatchException(
                        'Mail not sent. Error: ' + mr.errors + 
                        'mailtemplate: ' + 
                        Mailtemplate_mapping__mdt.getInstance('Extension_reminder_email').Mailtemplate_Id__c
                    );
                }
            }
        }
    }

    @TestVisible
    private Map<Id, String> setContentPerContact(Map<Id, Contact> managersByContactId, Map<String, Emailtemplate> templateByDeveloperName) {
        List<Placement__c> allPlacements = getPlacements(managersByContactId);
        Map<Id, String> emailContentByContactId = new Map<Id, String>();
        
        for(Placement__c pl : allPlacements) {
            if(!hasErrors(pl)) {
                //hiring manager
                //Divide by 7 because "Start met herinneringen" is a value in weeks
                if(Date.today().daysBetween(pl.Expected_end_date__c)/7 < 
                    pl.Customer__r.Start_extension_reminders__c) {        
                    emailContentByContactId = addContent(
                        emailContentByContactId,
                        pl.Hiring_manager__c,
                        false,
                        pl
                    );
                }
               
                //Escalation internal
                if(Date.today().daysBetween(pl.Expected_end_date__c)/7 < 
                    pl.Customer__r.Start_extension_reminders_internal__c) {
                    emailContentByContactId = addContent(
                        emailContentByContactId,
                        pl.Customer__r.Extension_reminder_internal__c,
                        true,
                        pl
                    );
                }
            }
        }

        for(Id contactId : emailContentByContactId.keySet()) {
            Emailtemplate template = getCorrectTemplate(managersByContactId.get(contactId)?.Account?.Extension_reminder_text__c, templateByDeveloperName);
            if(template == null && !Test.isRunningTest()) {
                throw new ExtensionReminderEmailBatchException('Template not found for contact ' + contactId);
            }
            String content = emailContentByContactId.get(contactId);
            content += '</tbody></table>';
            content += addCustomerSpecificText(content,managersByContactId.get(contactId));
            emailContentByContactId.put(contactId, template?.HtmlValue?.replace('{{content}}', content));
        }

        return emailContentByContactId;
    }

    @TestVisible
    private Boolean hasErrors(Placement__c pl) {
        if(pl.Hiring_manager__c == null) {
            dataErrorsByPlacementId.put(pl.Id, 'Inhurend manager niet gevonden op de plaatsing');
            return true;
        } 
        if(pl.Hiring_manager__r.AccountId == null) {
            dataErrorsByPlacementId.put(pl.Id, 'De inhurende manager is niet gekoppeld aan een account ');
            return true;
        } 
        if(pl.Hiring_manager__r.Email == null && pl.Customer__r.Always_send_extension_reminder_to__c == null) {
            dataErrorsByPlacementId.put(pl.Id, 'Inhurende manager heeft geen emailadres ingevuld');
            return true;
        } 
        if(pl.Customer__r.Extension_reminder_internal__c == null) {
            dataErrorsByPlacementId.put(pl.Id, 'Intern contact voor escalatie niet ingevuld op account');
            return true;
        } 
        if(pl.Customer__r.Start_extension_reminders__c == null) {
            dataErrorsByPlacementId.put(pl.Id, 'Er is geen startwaarde ingevuld voor de herinneringsmails');
            return true;
        }
        return false;
    }

    @TestVisible
    private List<Placement__c> getPlacements(Map<Id, Contact> managersByContactId) {
        return [
            SELECT Id, Hiring_manager__c, Candidate_search_name__c,
                Hiring_manager__r.Name, Expected_end_date__c, 
                Customer__r.Start_extension_reminders__c,
                Customer__r.Name, 
                Customer__r.Start_extension_reminders_internal__c,
                Customer__r.Extension_reminder_internal__c,
                Hiring_manager__r.Email,
                Hiring_manager__r.AccountId,
                Name, Customer__r.Always_send_extension_reminder_to__c
            FROM Placement__c 
            WHERE End_date__c = null
            AND Status__c != 'Cancelled'
            AND Hiring_manager__c IN :managersByContactId.keySet() 
            AND Expected_end_date__c > :Date.today()
        ];
    }

    @TestVisible
    private Map<Id, String> addContent(Map<Id, String> emailContentByContactId, Id contactId, Boolean isInternalEscalation, Placement__c pl) {
        String content = '';
        if(isInternalEscalation) {
            content += !emailContentByContactId.containsKey(contactId) ? 
                '<table cellpadding="6" border="1" style="border-collapse: collapse;">' +
                '<thead><tr><td>Placement</td><td>Account</td>' +
                '<td>Naam professional</td><td>Verwachte einddatum</td><td>Naam inhurende manager</td></tr></thead>' +
                '<tbody>' : '';

            content += '<tr><td><a href="' + 
                URL.getOrgDomainURL().toExternalForm() + '/' + pl.Id + '">' + 
                pl.Name + '</a></td>'; 
            content += '<td>' + pl.Customer__r.Name + '</td>';
            content += '<td>' + pl.Candidate_search_name__c + '</td>';
            content += '<td>' + pl.Expected_end_date__c.format() + '</td>';
            content += '<td>' + pl.Hiring_manager__r.Name + '</td></tr>';
        } else {
            content += !emailContentByContactId.containsKey(contactId) ? 
                '<table cellpadding="6" border="1" style="border-collapse: collapse;">' +
                '<thead><tr><td>Naam professional</td><td>Verwachte einddatum</td><td>Naam inhurende manager</td>' +
                '</tr></thead><tbody>' : '';

            content += '<td>' + pl.Candidate_search_name__c + '</td>';
            content += '<td>' + pl.Expected_end_date__c.format() + '</td>';
            content += '<td>' + pl.Hiring_manager__r.Name + '</td></tr>';
        }

        if(emailContentByContactId.containsKey(contactId)) {
            emailContentByContactId.put(contactId, emailContentByContactId.get(contactId) + content);
        } else {
            emailContentByContactId.put(contactId, content);
        }

        return emailContentByContactId;
    }

    @TestVisible
    private String addCustomerSpecificText(String text, Contact c) {
        if(c != null && c.AccountId != null && c.Account.Extension_reminder_text__c != null) {
            return '<br/>' + c.Account.Extension_reminder_text__c.remove('<p>').remove('</p>');
        }
        return '';
    }
   
    @TestVisible
    private List<Messaging.SingleEmailMessage> createEmails(Map<Id, String> contentByContactId, Map<Id, Contact> managersByContactId, Map<String, Emailtemplate> templateByDeveloperName) {
        OrgWideEmailAddress owea = [
            SELECT Id 
            FROM OrgWideEmailAddress 
            WHERE Address = 'contracts@hero.eu'
        ];

        List<Messaging.SingleEmailMessage> sendList = new List<Messaging.SingleEmailMessage>();
 
        Id nielsId = [
            SELECT Id 
            FROM User
            WHERE Email = 'niels.kuip@hero.eu' 
            LIMIT 1
        ].Id;

        for(Id contactId : contentByContactId.keySet()) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            if(owea != null) {
                mail.setOrgWideEmailAddressId(owea.Id);
            }

            Apex_Switch__mdt apexSwitch = Apex_Switch__mdt.getInstance('ExtensionReminderEmail');
            if(!apexSwitch.Enabled__c && !Test.isRunningTest()) {
                mail.setToAddresses(new List<String>{'niels.kuip@hero.eu'});
                mail.setCcAddresses(new List<String>{'salesforcebeuker@hero.eu'});
                mail.setTargetObjectId(nielsId);
                mail.setSaveAsActivity(false);
            } else {
                Contact contact = managersByContactId.get(contactId);
                if(contact != null && contact.Account.Extension_reminder_CC__c != null) {
                    mail.setCcAddresses(contact.Account.Extension_reminder_CC__c.split(','));
                }

                if(contact != null && contact.Account.Always_send_extension_reminder_to__c != null) {
                    mail.setToAddresses(new List<String>{contact.Account.Always_send_extension_reminder_to__c});
                } else {
                    mail.setToAddresses(new List<String>{contactId});
                }

                mail.setTargetObjectId(contactId);
            }

            Emailtemplate template = getCorrectTemplate(managersByContactId.get(contactId)?.Account?.Extension_reminder_text__c, templateByDeveloperName);
            if(template == null && !Test.isRunningTest()) {
                throw new ExtensionReminderEmailBatchException('Template not found for contact ' + contactId);
            }

            mail.setHtmlBody(contentByContactId.get(contactId));
            mail.setSubject(template?.Subject);  
            mail.setTreatBodiesAsTemplate(true);
            mail.setTreatTargetObjectAsRecipient(true);

            sendList.add(mail);
        }

        return sendList;
    }

    @TestVisible
    private Emailtemplate getCorrectTemplate(String extensionReminderText, Map<String, Emailtemplate> templateByDeveloperName) {
        Emailtemplate template = templateByDeveloperName.get('Extension_Reminder_1734513092222');
        if(extensionReminderText != null) {
            template = templateByDeveloperName.get('Extension_Reminder_Customer_specific_1740149584657');
        }
        return template;
    }

    // Schedulable interface implementation
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new NExtensionReminderEmailBatch(), 200);
    }

    public void finish(Database.BatchableContext context) {
        if(dataErrorsByPlacementId.size() > 0) {
            Emailtemplate template = [
                SELECT Id, HtmlValue, Subject
                FROM Emailtemplate 
                WHERE Id = :Mailtemplate_mapping__mdt.getInstance('Extension_reminder_error_email').Mailtemplate_Id__c
            ];

            Map<Id, Placement__c> placementsById = 
                new Map<Id, Placement__c>([
                    SELECT Id, Name, Candidate_search_name__c, Contract_manager__r.Name
                    FROM Placement__c 
                    WHERE Id IN :dataErrorsByPlacementId.keySet()
                ]);
    
            String contentBody = createFinishDataErrorContentBody(placementsById);
            String htmlBody = template.HtmlValue.replace('{{content}}', contentBody);
    
            List<Messaging.SingleEmailMessage> sendList = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
    
            mail.setHtmlBody(htmlBody);
            mail.setToAddresses(new List<String>{'niels.kuip@hero.eu'});
            mail.setSubject(template.Subject);
            sendList.add(mail);
    
            if(!Test.isRunningTest()){
                List<Messaging.SendEmailResult> mrs = Messaging.sendEmail(sendList, false);
                for(Messaging.SendEmailResult mr : mrs) {
                    if(!mr.isSuccess()) {
                        throw new ExtensionReminderEmailBatchException(
                            'Mail not sent. Error: ' + mr.errors + 
                            'mailtemplate: ' + 
                            Mailtemplate_mapping__mdt.getInstance('Extension_reminder_error_email').Mailtemplate_Id__c
                        );
                    }
                }
            }
        }
    }

    @TestVisible
    private String createFinishDataErrorContentBody(Map<Id, Placement__c> placementsById) {
        String content = '<table border="1"><thead><tr><td>Placement</td><td>Contract manager</td><td>Error</td></tr></thead><tbody>';
        for(Id placementId : dataErrorsByPlacementId.keySet()) {
            content += '<tr><td><a href="' + URL.getOrgDomainURL().toExternalForm() + '/' + placementId + '">'; 
            content += placementsById.get(placementId).Name + '</a></td><td>' + placementsById.get(placementId).Contract_manager__r.Name + '</td><td>' + dataErrorsByPlacementId.get(placementId) + '</td></tr>';
        }

        content += '</tbody></table>';
        return content;
    }

    public class ExtensionReminderEmailBatchException extends Exception {}
}