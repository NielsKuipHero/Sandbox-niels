public class ProfitConnector {

    public static void executeProfitUpdateProjectRequest(List<Id> placementIds){
        if(!checkProfitConnectorEnabled() && !Test.isRunningTest()){
            throw new profitErrorException('ProfitConnector is disabled, check the "Apex Switch" Custom Metadata Type');
        }
        ProfitService service = new ProfitService();
        ProfitUtil util = new ProfitUtil();

        List<cxsrec__Placement__c> placements = util.getPlacementsforUpdate(placementIds);
        for(cxsrec__Placement__c placement : placements){
            
            ProfitService.ProfitInsertProjectMain request = util.createProfitInsertRequest(placement, true);
            request.PtProject.Element.Fields.PrId = placement.Profit_Id__c; 
            String requestString = JSON.serialize(request, true);
            Httpresponse response = service.updateInProfit(requestString, 'SalesforceProject');
            if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
                throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '   Update Project  ' + requestString);
            }
        }
    }

    public static void executeProfitUpdateVerkooprelatieRequest(List<Id> verkooprelatieIds){
        if(!checkProfitConnectorEnabled() && !Test.isRunningTest()){
            throw new profitErrorException('ProfitConnector is disabled, check the "Apex Switch" Custom Metadata Type');
        }
        ProfitService service = new ProfitService();
        ProfitUtil util = new ProfitUtil();

        List<Verkooprelatie__c> verkooprelaties = util.getVerkooprelatiesForUpdate(verkooprelatieIds);
    
        for(Verkooprelatie__c vrkRel : verkooprelaties){

            ProfitService.ProfitInsertVerkooprelatieMain verkoopRelatieRequest = util.createProfitVerkooprelatieRequest(vrkRel, true);
            String verkoopRelatieRequestString = JSON.serialize(verkoopRelatieRequest, true);
            verkoopRelatieRequestString = verkoopRelatieRequestString.replace('DbId', '@DbId');

            Httpresponse response = service.updateInProfit(verkoopRelatieRequestString, 'SalesforceVerkooprelatie');
            if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
                throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '   Update Verkooprelate  ' + JSON.serialize(verkoopRelatieRequest, true));
            }
        }
    }

    public static void executeProfitUpdateInkooprelatieRequest(List<Id> inkooprelatieIds){
        if(!checkProfitConnectorEnabled() && !Test.isRunningTest()){
            throw new profitErrorException('ProfitConnector is disabled, check the "Apex Switch" Custom Metadata Type');
        }
        ProfitService service = new ProfitService();
        ProfitUtil util = new ProfitUtil();

        List<Inkooprelatie__C> inkooprelaties = util.getInkooprelatiesForUpdate(inkooprelatieIds);
    
        for(Inkooprelatie__C inkRel : inkooprelaties){

            ProfitService.ProfitInsertInkooprelatieMain inkoopRelatieRequest = util.createProfitInkooprelatieRequest(inkRel, true);
            String inkoopRelatieRequestString = JSON.serialize(inkoopRelatieRequest, true);
            inkoopRelatieRequestString = inkoopRelatieRequestString.replace('CrId', '@CrId');

            Httpresponse response = service.updateInProfit(inkoopRelatieRequestString, 'SalesforceInkooprelatie');
            if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
                throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '   Update Inkooprelatie  ' + JSON.serialize(inkoopRelatieRequest, true));
            }
        }
    }

    public static void executeProfitNewProjectRequest(List<Id> placementIds){    
        if(!checkProfitConnectorEnabled() && !Test.isRunningTest()){
            throw new profitErrorException('ProfitConnector is disabled, check the "Apex Switch" Custom Metadata Type');
        }

        ProfitService service = new ProfitService();
        ProfitUtil util = new ProfitUtil();

        List<cxsrec__Placement__c> placements = util.getPlacements(placementIds);

        util.objectsToUpdate = new List<SObject>();

        for(cxsrec__Placement__c placement : placements){
            ProfitService.ProfitInsertProjectMain request = util.createProfitInsertRequest(placement, false);

            //Verkooprelatie
            if(request.PtProject.Element.Fields.DbId == null && placement.Verkooprelatie__c != null){
                request = util.createVerkooprelatieInProfit(placement, request, service);
            }

            //GetInternalContactpersoonnummer
            request = util.getContactpersoonInternalNumber(placement, request, service);

            //Opdrachtgever
            if(request.PtProject.Element.Fields.U537926F144ED3BD376781983588763DC == null && placement.Opdrachtgever__c != null){
                request = util.createOpdrachtgeverInProfit(placement, request, service);
            }

            //Inkooprelatie
            if(request.PtProject.Element.Fields.UC19C6EB64ACB5476301813BF8DBB0C18 == null  && placement.Inkooprelatie__c != null){
                request = util.createInkooprelatieInProfit(placement, request, service);
            }

            //Deskundige
            if(request.PtProject.Element.Fields.U336AF3BF446BDE285274CBBE96AAB800 == null && placement.cxsrec__Candidate__c != null){
                request = util.createDeskundigeInProfit(placement, request, service);
            }
            
            //Reminder aan contact - Hiring manager - Inhurende manager
            // if(request.PtProject.Element.Fields.UD481534F4DCDD4B0996054A11A080861 == null && placement.Inhurende_Manager__c != null){
            //     request = util.createReminderAanInProfit(placement, request, service);
            // }

            //Let op: volgorde van de contacten is belangrijk!
            //stuurinfo verkoop 
            //goedkeurder contract 
            /*
            if(request.PtProject.Element.Fields.U17BE6FEF4FFF79A5209129A21094730C == null && placement.Goedkeurder_contract_opdrachtgever__c != null){
                request = util.createContractAanVerkoopInProfit(placement, request, service);
            }

            //tekenbevoegde 
            if(request.PtProject.Element.Fields.U960CA17C4D0274DD4FC90880F347BD93 == null && placement.Tekenbevoegde_opdrachtgever__c != null){
                request = util.createTekenbevoegdeVerkoopInProfit(placement, request, service);
            }

            //stuurinfo inkoop
            //Contract aan inkoop
            if(request.PtProject.Element.Fields.UC15081184DCE69C5BDEE12AC94906238 == null && placement.Goedkeurder_contract_inhuur__c != null){
                request = util.createContractAanInkoopInProfit(placement, request, service);
            }
            //tekenbevoegde inkoop 
            if(request.PtProject.Element.Fields.U2B06A7FD401B52FC421C94A05DEAC7CF == null && placement.Tekenbevoegde_inhuur__c != null){
                request = util.createTekenbevoegdeInkoopInProfit(placement, request, service);
            }
*/
            //Project
            //request.PtProject.Element.Fields.U336AF3BF446BDE285274CBBE96AAB800 = null;
            Httpresponse response = service.insertInProfit(request, 'SalesforceProject');
            if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
                update util.objectsToUpdate;
                throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '   Project  ' + JSON.serialize(request, true));
            }

            ProfitService.ProfitInsertProjectResponse responseSerialized = (ProfitService.ProfitInsertProjectResponse) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertProjectResponse.class);
            placement.Profit_Id__c = responseSerialized.results.PtProject.PrId;
            placement.Id = placement.Id;
            util.objectsToUpdate.add(placement);

            util.nieuweInkooprelatie = null;
        }
        update util.objectsToUpdate;
    }

    private static Boolean checkProfitConnectorEnabled(){
        List<Apex_Switch__mdt> profitConnectorSwitch = [SELECT DeveloperName, Enabled__c FROM Apex_Switch__mdt WHERE DeveloperName = 'ProfitConnector'];

        return profitConnectorSwitch[0].Enabled__c;
    }

    public class ProfitErrorException extends Exception {}
}