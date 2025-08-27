public with sharing class VMSService {
    public static Boolean enabled {
        get {
            return [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'VMS' LIMIT 1].Enabled__c;
        }
        private set;
    }

    class VMSServiceException extends Exception {}

    public class Placement {
        public String Purchase_contract_status {get; set;}
        public String Sales_contract_status {get; set;}
    }

    public static HttpResponse updateObject(String objectName, String externalIdFieldName, String id, String body) {
        HttpRequest req = new HttpRequest();
        
        String endpoint = '/services/data/v59.0/sobjects/' + objectName + '/';
        endpoint += String.isBlank(externalIdFieldName) ? '' : externalIdFieldName + '/';
        endpoint += id;

        req.setEndpoint(endpoint);
        req.setEndpoint('callout:VMS' + endpoint);
        req.setHeader('Content-Type', 'application/json');
        req.setMethod('PATCH');
        req.setBody(body);

        Http http = new Http();
        return http.send(req);
    }

    public static void updatePlacement(Id contractId) {
        Conga_Contract__c contract = [SELECT Type__c, Verwerkingsstatus__c, Plaatsing__c FROM Conga_Contract__c WHERE Id = :contractId LIMIT 1];

        DataWeave.Script script = new DataWeaveScriptResource.VMS_placement_contract_status();
        DataWeave.Result result = script.execute(new Map<String, Object>{'contract' => JSON.serialize(contract)});
        
        HttpResponse res = updateObject('Placement__c', 'Contracts_Id__c', contract.Plaatsing__c, result.getValueAsString());

        if (res.getStatusCode() != 200) {
            throw new VMSServiceException('Could not update placement ' + contract.Plaatsing__c + ': ' + res.getBody());
        }
    }

    // public class DossierTaskCreateResult {
    //     String createdId;
    //     String referenceId;
    // }

    // public static void createDossierTask(Set<Id> taskIds) {
    //     List<Dossier_object_taak__c> tasks = [
    //         SELECT Placement__r.VMS_Placement_Id__c, Status__c, Id, Deadline_datum__c, Name, Dossier_object_naam__c,
    //         Dossier_taak_nummer__c, Candidate__r.VMS_id__c
    //         FROM Dossier_object_taak__c
    //         WHERE Id IN :taskIds
    //     ];

    //     DataWeave.Script script = new DataWeaveScriptResource.VMS_dossier_task_create();
    //     DataWeave.Result result = script.execute(new Map<String, Object>{'tasks' => JSON.serialize(tasks)});

    //     String body = result.getValueAsString();

    //     HttpRequest req = new HttpRequest();
        
    //     String endpoint = '/services/data/v61.0/composite/tree/Dossier_task__c/';

    //     // req.setEndpoint(endpoint);
    //     req.setEndpoint('callout:VMS' + endpoint);
    //     System.debug('End point ' + req.getEndpoint());

    //     req.setHeader('Content-Type', 'application/json');
    //     req.setMethod('POST');
    //     req.setBody(body);

    //     System.debug(body);

    //     Http http = new Http();
    //     HttpResponse res = http.send(req);

    //     if (res.getStatusCode() != 201) {
    //         throw new VMSServiceException('Could not create dossier tasks: ' + res.getBody());
    //     }
    //     else {
    //         // Response body looks like this: {"hasErrors":false,"results":[{"referenceId":"a3EAW000000BWcT2AW","id":"a0pVe000000kFGzIAM"}]}
    //         script = new DataWeaveScriptResource.VMS_dossier_task_response();
    //         result = script.execute(new Map<String, Object>{ 'res' => res.getBody()});

    //         List<DossierTaskCreateResult> createResults = (List<DossierTaskCreateResult>)JSON.deserialize(result.getValueAsString(), List<DossierTaskCreateResult>.class);
            
    //         List<Dossier_object_taak__c> tasksToUpdate = new List<Dossier_object_taak__c>();
    //         for (DossierTaskCreateResult cr : createResults) {
    //             Dossier_object_taak__c tmp = new Dossier_object_taak__c();
    //             tmp.Id = cr.referenceId;
    //             tmp.VMS_id__c = cr.createdId;
    //             tasksToUpdate.add(tmp);
    //         }

    //         update tasksToUpdate;
    //     }
    // }
}