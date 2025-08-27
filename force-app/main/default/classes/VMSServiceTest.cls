/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
public with sharing class VMSServiceTest {
    private class Mock implements HttpCalloutMock {
        Id dossierTaskId;
        Mock() {}
        Mock(Id dossierId) {
            dossierTaskId = dossierId;
        }
        public HTTPResponse respond(HTTPRequest req) {            
            /* For updating dossierObjectTask when new file is uploaded to sharepoint */
            if (req.getEndpoint().contains('Contracts_Id__c') && req.getMethod() == 'PATCH') {
                HTTPResponse res = new HTTPResponse();
                res.setBody('{}');
                res.setStatusCode(200);
                return res;
            }
            else if (req.getEndpoint().contains('Dossier_task__c') && req.getMethod() == 'POST') {
                HTTPResponse res = new HTTPResponse();
                res.setBody('[{"id": "a3EAW000000BWcT2AW", "referenceId": "'+ dossierTaskId+ '"}]');
                res.setStatusCode(201);
                return res;
            } 
            else {
                System.assert(false, 'unexpected endpoint ' + req.getEndpoint());
                return null;
            }
        }
    }

    @isTest
    public static void testUpdatePlacement() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        cxsrec__Placement__c p = TestDataFactory.getPlacement();

        insert p;

        Conga_contract__c contract = new Conga_contract__c();
        contract.Plaatsing__c = p.Id;
        contract.Type__c = 'Inkoop';
        contract.Verwerkingsstatus__c = 'Gereed';

        insert contract;

        Test.startTest();

        VMSService.updatePlacement(contract.Id);
        Test.stopTest();
    }

    // @isTest 
    // public static void createDossierTask() {

    //     cxsrec__Placement__c pl = TestDataFactory.getPlacement();
    //     pl.VMS_Placement_Id__c = '54987971';

    //     insert pl;

    //     cxsrec__cxsCandidate__c cand = TestDataFactory.getCandidate();
    //     cand.VMS_id__c = '89178971';

    //     insert cand;

    //     Dossier_object_taak__c dot = new Dossier_object_taak__c();
    //     dot.Placement__c = pl.Id;
    //     dot.Status__c = 'Open';
    //     dot.Deadline_datum__c = Date.today();
    //     dot.Name = 'DossierObjectTaak';
    //     dot.Dossier_object_naam__c = 'DossierObjectTaak';
    //     dot.Dossier_taak_nummer__c = '123';
    //     dot.Candidate__c = cand.Id;

    //     insert dot;

    //     Test.setMock(HttpCalloutMock.class, new Mock(dot.Id));

    //     Test.startTest();
    //     VMSService.createDossierTask(new Set<Id>{dot.Id});
    //     Test.stopTest();

    //     Dossier_object_taak__c res = [SELECT VMS_id__c FROM Dossier_object_taak__c WHERE Id = :dot.Id LIMIT 1];

    //     System.debug('RES' + res);
    //     System.assert(res.VMS_id__c == 'a3EAW000000BWcT2AW');
    // }
}