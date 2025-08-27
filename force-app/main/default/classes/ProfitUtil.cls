public class ProfitUtil {
	private static Id BROKER_PLAATSING_RECORDTYPEID = Schema.SObjectType.cxsrec__Placement__c.getRecordTypeInfosByName().get('Broker plaatsing').getRecordTypeId();
	public String nieuweInkooprelatie;
	public List<SObject> objectsToUpdate; 

	public ProfitUtil(){}

	public List<cxsrec__Placement__c> getPlacements(List<Id> placementIds){
		return [SELECT Id, cxsrec__Candidate__r.cxsrec__Nice_name__c, RecordTypeId, Profit_Id__c, Calculated_hired_rate__c,
		HERO_Start_date_placement__c, HERO_End_date_placement__c, HERO_Team__c, Vestiging__c, Name,Tariefsbijzonderheden__c,
		HERO_Billed_rate_per_hour_placement__c,HERO_Hired_rate_per_hour_placement__c, Functie_Deskundige__c, Administratie__r.Profit_Waarde__c,
		HERO_Hours_per_week_placement__c, Verkooprelatie__r.Profit_Id__c, HERO_Place_location_of_the_job_placement__c,
		Verkooprelatie__r.Account__r.Profit_Id__c, cxsrec__Candidate__r.Profit_Id__c,Werkzaamheden_deskundige__c,
		Inkooprelatie__r.Profit_Id__c, Verkooprelatie__r.Adres__CountryCode__s, Grootboekrekening__c, Kostenplaats__c,
		Verkooprelatie__r.Adres__Street__s,Verkooprelatie__r.Adres__PostalCode__s,Verkooprelatie__r.Maximale_aansprakelijkheid__c,
		Verkooprelatie__r.Adres__City__s, Verkooprelatie__r.Name, Inkooprelatie__r.Adres__CountryCode__s, Inkooprelatie__r.NEN_Code__c,
		Inkooprelatie__r.Adres__Street__s, Inkooprelatie__r.Adres__PostalCode__s, Inkooprelatie__r.Adres__City__s,
		Inkooprelatie__r.Name, Opdrachtgever__r.Profit_Id__c, Opdrachtgever__r.Name, cxsrec__Candidate__r.cxsrec__First_name__c,
		cxsrec__Candidate__r.cxsrec__Last_name__c, Inkooprelatie__r.Profit_Organisation_Id__c, Opdrachtgever__r.Profit_Organisation_Id__c,
		Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c, Verkooprelatie__r.Hoogte_Bedrijfsaansprakelijkheidsverz__c,
		Inkooprelatie__r.G_rekening__c, Inkooprelatie__r.G_rekening_percentage__c, Inhurende_Manager__c, Inhurende_manager__r.FirstName, 
		Inhurende_manager__r.Lastname, Inhurende_manager__r.Tel__c, Inhurende_manager__r.Email, Verkooprelatie__r.Profit_Organisation_Id__c,
		cxsrec__Candidate__r.cxsrec__mobilePhone__c, cxsrec__Candidate__r.cxsrec__E_mail_address__c, Verkooprelatie__r.Afhandeling_contract__c,
		Goedkeurder_contract_opdrachtgever__c, Goedkeurder_contract_opdrachtgever__r.FirstName, Goedkeurder_contract_opdrachtgever__r.Lastname, 
		Goedkeurder_contract_opdrachtgever__r.Tel__c, Goedkeurder_contract_opdrachtgever__r.Email,Goedkeurder_contract_inhuur__r.FirstName, 
		Goedkeurder_contract_inhuur__r.LastName, Goedkeurder_contract_inhuur__r.Tel__c, Goedkeurder_contract_inhuur__r.Email,
		Tekenbevoegde_opdrachtgever__c, Goedkeurder_contract_inhuur__c, Tekenbevoegde_opdrachtgever__r.FirstName, Tekenbevoegde_opdrachtgever__r.Lastname, 
		Tekenbevoegde_opdrachtgever__r.Tel__c, Tekenbevoegde_opdrachtgever__r.Email, Tekenbevoegde_inhuur__c, Tekenbevoegde_inhuur__r.FirstName, 
		Tekenbevoegde_inhuur__r.Lastname, Tekenbevoegde_inhuur__r.Tel__c, Tekenbevoegde_inhuur__r.Email, Inhurende_Manager__r.Profit_Id__c, Inkooprelatie__r.Betaalvoorwaarde__c,
		Goedkeurder_contract_opdrachtgever__r.Profit_Id__c, Tekenbevoegde_opdrachtgever__r.Profit_Id__c, Goedkeurder_contract_inhuur__r.Profit_Id__c,
		Tekenbevoegde_inhuur__r.Profit_Id__c, Verkooprelatie__r.KVK_Nummer__c, Inkooprelatie__r.KVK_Nummer__c, Verwachte_Einddatum__c, Inkooprelatie__r.BTW_nummer__c,
		Verkooprelatie__r.Standaard_betaaltermijn_interim__c, cxsrec__Candidate__r.cxsrec__Last_name_prefix__c
		FROM cxsrec__Placement__c WHERE Id IN :placementIds AND Profit_Id__c = null];
	}
/*
	public ProfitService.ProfitInsertProjectMain createReminderAanInProfit(cxsrec__Placement__c placement, ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertDeskundigeMain persoonRequest = createProfitInsertPersonRequest(placement.Inhurende_Manager__r.FirstName, placement.Inhurende_Manager__r.LastName, placement.Inhurende_Manager__r.Tel__c, placement.Inhurende_Manager__r.Email);
		Httpresponse response = service.insertInProfit(persoonRequest, 'SalesforcePerson');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Reminder aan  ' + JSON.serialize(persoonRequest));
		}

		String bcCoOrg = placement.Verkooprelatie__r.Profit_Organisation_Id__c;

		ProfitService.ProfitInsertDeskundigeResponseMain responseSerialized = (ProfitService.ProfitInsertDeskundigeResponseMain) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertDeskundigeResponseMain.class);
		ProfitService.ProfitInsertOpdrachtgeverMain contactInOrganisatieRequest = createProfitInsertContactInOrganisatieRequest(placement.Verkooprelatie__r.Name, bcCoOrg, responseSerialized.results.KnPerson.BcId, placement.Inhurende_Manager__r.FirstName, placement.Inhurende_Manager__r.LastName);

		Httpresponse responseOrg = service.insertInProfit(contactInOrganisatieRequest, 'SalesforceOpdrachtgever');

		if(responseOrg.getStatusCode() != 200 && responseOrg.getStatusCode() != 201){
			throw new profitErrorException(responseOrg.getStatusCode() + ': ' + String.valueOf(responseOrg.getBody()) + '  ReminderAanOrg  ' + JSON.serialize(contactInOrganisatieRequest));
		}

		ProfitService.ProfitInsertOpdrachtgeverResponseMain responseSerializedOrg =  (ProfitService.ProfitInsertOpdrachtgeverResponseMain) JSON.deserialize(String.valueOf(responseOrg.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponseMain.class);
		request.PtProject.Element.Fields.UD481534F4DCDD4B0996054A11A080861 = responseSerializedOrg.results.KnOrganisation.BcId;

		if(placement.Inhurende_Manager__c == placement.Goedkeurder_contract_opdrachtgever__c){
			request.PtProject.Element.Fields.U17BE6FEF4FFF79A5209129A21094730C = responseSerializedOrg.results.KnOrganisation.BcId;
		}
		if(placement.Inhurende_Manager__c == placement.Tekenbevoegde_opdrachtgever__c){
			request.PtProject.Element.Fields.U960CA17C4D0274DD4FC90880F347BD93 = responseSerializedOrg.results.KnOrganisation.BcId;
		}

		Contact contactToUpdate = new Contact();
		contactToUpdate.Id = placement.Inhurende_Manager__c;
		contactToUpdate.Profit_Id__c = responseSerializedOrg.results.KnOrganisation.BcId;
		objectsToUpdate.add(contactToUpdate);
	return request;
	}*/
/*
	public ProfitService.ProfitInsertProjectMain createContractAanVerkoopInProfit(cxsrec__Placement__c placement, ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertDeskundigeMain persoonRequest = createProfitInsertPersonRequest(placement.Goedkeurder_contract_opdrachtgever__r.FirstName, placement.Goedkeurder_contract_opdrachtgever__r.LastName, placement.Goedkeurder_contract_opdrachtgever__r.Tel__c, placement.Goedkeurder_contract_opdrachtgever__r.Email);
		Httpresponse response = service.insertInProfit(persoonRequest, 'SalesforcePerson');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Contract aan  ' + JSON.serialize(persoonRequest));
		}

		String bcCoOrg = placement.Verkooprelatie__r.Profit_Organisation_Id__c;

		ProfitService.ProfitInsertDeskundigeResponseMain responseSerialized = (ProfitService.ProfitInsertDeskundigeResponseMain) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertDeskundigeResponseMain.class);
		ProfitService.ProfitInsertOpdrachtgeverMain contactInOrganisatieRequest = createProfitInsertContactInOrganisatieRequest(placement.Verkooprelatie__r.Name, bcCoOrg, responseSerialized.results.KnPerson.BcId, placement.Goedkeurder_contract_opdrachtgever__r.FirstName, placement.Goedkeurder_contract_opdrachtgever__r.LastName);

		Httpresponse responseOrg = service.insertInProfit(contactInOrganisatieRequest, 'SalesforceOpdrachtgever');

		if(responseOrg.getStatusCode() != 200 && responseOrg.getStatusCode() != 201){
			throw new profitErrorException(responseOrg.getStatusCode() + ': ' + String.valueOf(responseOrg.getBody()) + '  ContractAanOrg  ' + JSON.serialize(contactInOrganisatieRequest));
		}

		ProfitService.ProfitInsertOpdrachtgeverResponseMain responseSerializedOrg =  (ProfitService.ProfitInsertOpdrachtgeverResponseMain) JSON.deserialize(String.valueOf(responseOrg.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponseMain.class);
		request.PtProject.Element.Fields.U17BE6FEF4FFF79A5209129A21094730C = responseSerializedOrg.results.KnOrganisation.BcId;

		if(placement.Inhurende_Manager__c == placement.Tekenbevoegde_opdrachtgever__c){
			request.PtProject.Element.Fields.U960CA17C4D0274DD4FC90880F347BD93 = responseSerializedOrg.results.KnOrganisation.BcId;
		}

		Contact contactToUpdate = new Contact();
		contactToUpdate.Id = placement.Goedkeurder_contract_opdrachtgever__c;
		contactToUpdate.Profit_Id__c = responseSerializedOrg.results.KnOrganisation.BcId;
		objectsToUpdate.add(contactToUpdate);
		return request;
	}

	public ProfitService.ProfitInsertProjectMain createTekenbevoegdeVerkoopInProfit(cxsrec__Placement__c placement, ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertDeskundigeMain persoonRequest = createProfitInsertPersonRequest(placement.Tekenbevoegde_opdrachtgever__r.FirstName, placement.Tekenbevoegde_opdrachtgever__r.LastName, placement.Tekenbevoegde_opdrachtgever__r.Tel__c, placement.Tekenbevoegde_opdrachtgever__r.Email);
		Httpresponse response = service.insertInProfit(persoonRequest, 'SalesforcePerson');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  tekenbevoegde verkoop  ' + JSON.serialize(persoonRequest));
		}

		String bcCoOrg = placement.Verkooprelatie__r.Profit_Organisation_Id__c;

		ProfitService.ProfitInsertDeskundigeResponseMain responseSerialized = (ProfitService.ProfitInsertDeskundigeResponseMain) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertDeskundigeResponseMain.class);
		ProfitService.ProfitInsertOpdrachtgeverMain contactInOrganisatieRequest = createProfitInsertContactInOrganisatieRequest(placement.Verkooprelatie__r.Name, bcCoOrg, responseSerialized.results.KnPerson.BcId, placement.Tekenbevoegde_opdrachtgever__r.FirstName, placement.Tekenbevoegde_opdrachtgever__r.LastName);

		Httpresponse responseOrg = service.insertInProfit(contactInOrganisatieRequest, 'SalesforceOpdrachtgever');

		if(responseOrg.getStatusCode() != 200 && responseOrg.getStatusCode() != 201){
			throw new profitErrorException(responseOrg.getStatusCode() + ': ' + String.valueOf(responseOrg.getBody()) + '  tekenbevoegde verkoop org  ' + JSON.serialize(contactInOrganisatieRequest));
		}

		ProfitService.ProfitInsertOpdrachtgeverResponseMain responseSerializedOrg =  (ProfitService.ProfitInsertOpdrachtgeverResponseMain) JSON.deserialize(String.valueOf(responseOrg.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponseMain.class);
		request.PtProject.Element.Fields.U960CA17C4D0274DD4FC90880F347BD93 = responseSerializedOrg.results.KnOrganisation.BcId;

		Contact contactToUpdate = new Contact();
		contactToUpdate.Id = placement.Tekenbevoegde_opdrachtgever__c;
		contactToUpdate.Profit_Id__c = responseSerializedOrg.results.KnOrganisation.BcId;
		objectsToUpdate.add(contactToUpdate);
		return request;
	}

	public ProfitService.ProfitInsertProjectMain createContractAanInkoopInProfit(cxsrec__Placement__c placement, ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertDeskundigeMain persoonRequest = createProfitInsertPersonRequest(placement.Goedkeurder_contract_inhuur__r.FirstName, placement.Goedkeurder_contract_inhuur__r.LastName, placement.Goedkeurder_contract_inhuur__r.Tel__c, placement.Goedkeurder_contract_inhuur__r.Email);
		Httpresponse response = service.insertInProfit(persoonRequest, 'SalesforcePerson');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Contract aan inkoop  ' + JSON.serialize(persoonRequest));
		}

		String bcCoOrg = placement.Inkooprelatie__r.Profit_Organisation_Id__c;

		ProfitService.ProfitInsertDeskundigeResponseMain responseSerialized = (ProfitService.ProfitInsertDeskundigeResponseMain) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertDeskundigeResponseMain.class);
		ProfitService.ProfitInsertOpdrachtgeverMain contactInOrganisatieRequest = createProfitInsertContactInOrganisatieRequest(placement.Inkooprelatie__r.Name, bcCoOrg, responseSerialized.results.KnPerson.BcId, placement.Goedkeurder_contract_inhuur__r.FirstName, placement.Goedkeurder_contract_inhuur__r.LastName);

		Httpresponse responseOrg = service.insertInProfit(contactInOrganisatieRequest, 'SalesforceOpdrachtgever');

		if(responseOrg.getStatusCode() != 200 && responseOrg.getStatusCode() != 201){
			throw new profitErrorException(responseOrg.getStatusCode() + ': ' + String.valueOf(responseOrg.getBody()) + '  Contract aan inkoop  ' + JSON.serialize(contactInOrganisatieRequest));
		}

		ProfitService.ProfitInsertOpdrachtgeverResponseMain responseSerializedOrg =  (ProfitService.ProfitInsertOpdrachtgeverResponseMain) JSON.deserialize(String.valueOf(responseOrg.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponseMain.class);
		request.PtProject.Element.Fields.UC15081184DCE69C5BDEE12AC94906238 = responseSerializedOrg.results.KnOrganisation.BcId;

		if(placement.Goedkeurder_contract_inhuur__c == placement.Tekenbevoegde_inhuur__c){
			request.PtProject.Element.Fields.U2B06A7FD401B52FC421C94A05DEAC7CF = responseSerializedOrg.results.KnOrganisation.BcId;
		}

		Contact contactToUpdate = new Contact();
		contactToUpdate.Id = placement.Goedkeurder_contract_inhuur__c;
		contactToUpdate.Profit_Id__c = responseSerializedOrg.results.KnOrganisation.BcId;
		objectsToUpdate.add(contactToUpdate);
		return request;
	}

	public ProfitService.ProfitInsertProjectMain createTekenbevoegdeInkoopInProfit(cxsrec__Placement__c placement, ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertDeskundigeMain persoonRequest = createProfitInsertPersonRequest(placement.Tekenbevoegde_inhuur__r.FirstName, placement.Tekenbevoegde_inhuur__r.LastName, placement.Tekenbevoegde_inhuur__r.Tel__c, placement.Tekenbevoegde_inhuur__r.Email);
		Httpresponse response = service.insertInProfit(persoonRequest, 'SalesforcePerson');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  tekenbevoegde inkoop  ' + JSON.serialize(persoonRequest));
		}

		String bcCoOrg = placement.Inkooprelatie__r.Profit_Organisation_Id__c;

		ProfitService.ProfitInsertDeskundigeResponseMain responseSerialized = (ProfitService.ProfitInsertDeskundigeResponseMain) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertDeskundigeResponseMain.class);
		ProfitService.ProfitInsertOpdrachtgeverMain contactInOrganisatieRequest = createProfitInsertContactInOrganisatieRequest(placement.Inkooprelatie__r.Name, bcCoOrg, responseSerialized.results.KnPerson.BcId, placement.Tekenbevoegde_inhuur__r.FirstName, placement.Tekenbevoegde_inhuur__r.LastName);

		Httpresponse responseOrg = service.insertInProfit(contactInOrganisatieRequest, 'SalesforceOpdrachtgever');

		if(responseOrg.getStatusCode() != 200 && responseOrg.getStatusCode() != 201){
			throw new profitErrorException(responseOrg.getStatusCode() + ': ' + String.valueOf(responseOrg.getBody()) + '  tekenbevoegde inkoop  ' + JSON.serialize(contactInOrganisatieRequest));
		}

		ProfitService.ProfitInsertOpdrachtgeverResponseMain responseSerializedOrg =  (ProfitService.ProfitInsertOpdrachtgeverResponseMain) JSON.deserialize(String.valueOf(responseOrg.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponseMain.class);
		request.PtProject.Element.Fields.U2B06A7FD401B52FC421C94A05DEAC7CF = responseSerializedOrg.results.KnOrganisation.BcId;

		Contact contactToUpdate = new Contact();
		contactToUpdate.Id = placement.Tekenbevoegde_inhuur__c;
		contactToUpdate.Profit_Id__c = responseSerializedOrg.results.KnOrganisation.BcId;
		objectsToUpdate.add(contactToUpdate);
		return request;
	}
	*/

	public ProfitService.ProfitInsertOpdrachtgeverMain createProfitInsertContactInOrganisatieRequest(String orgName, String bcCoOrg,
	 String bcCoPerson, String firstName, String lastName){
		ProfitService.ProfitInsertOpdrachtgeverMain request = new ProfitService.ProfitInsertOpdrachtgeverMain();
		request.KnOrganisation = new ProfitService.ProfitInsertOpdrachtgeverKnOrganisation();
		request.KnOrganisation.Element = new ProfitService.ProfitInsertOpdrachtgeverElement();
		request.KnOrganisation.Element.Fields = new ProfitService.ProfitInsertOpdrachtgeverFields();
		request.KnOrganisation.Element.Fields.MatchOga = '0';
		request.KnOrganisation.Element.Fields.BcCo = bcCoOrg;
		request.KnOrganisation.Element.Fields.Nm = orgName;

		ProfitService.ProfitInsertDeskundigeInOrgObject KnContactObject = new ProfitService.ProfitInsertDeskundigeInOrgObject();
		KnContactObject.KnContact = new ProfitService.ProfitInsertDeskundigeInOrgKnContact();
		KnContactObject.KnContact.Element = new ProfitService.ProfitInsertDeskundigeInOrgKnContactElement();

		ProfitService.ProfitInsertDeskundigeInOrgKnContactObject KnPersonObject = new ProfitService.ProfitInsertDeskundigeInOrgKnContactObject();
		KnPersonObject.KnPerson = new ProfitService.ProfitInsertDeskundigeInOrgKnPerson();
		KnPersonObject.KnPerson.Element = new ProfitService.ProfitInsertDeskundigeInOrgKnPersonElement();
		KnPersonObject.KnPerson.Element.Fields = new ProfitService.ProfitInsertDeskundigeInOrgKnPersonFields();
		KnPersonObject.KnPerson.Element.Fields.AutoNum = true;
		KnPersonObject.KnPerson.Element.Fields.MatchPer = '0';
		KnPersonObject.KnPerson.Element.Fields.BcCo = bcCoPerson;
		KnPersonObject.KnPerson.Element.Fields.CaNm = firstName;
		KnPersonObject.KnPerson.Element.Fields.FiNm = firstName;
		KnPersonObject.KnPerson.Element.Fields.LaNm = lastName;
		//emailadres
		KnPersonObject.KnPerson.Element.Fields.ViGe = 'O';

		KnContactObject.KnContact.Element.Objects = new List<ProfitService.ProfitInsertDeskundigeInOrgKnContactObject>{KnPersonObject};
		request.KnOrganisation.Element.Objects = new List<ProfitService.ProfitInsertDeskundigeInOrgObject>{KnContactObject};

		return request;
	}

	public ProfitService.ProfitInsertProjectMain createVerkooprelatieInProfit(cxsrec__Placement__c placement,  ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertVerkooprelatieMain verkoopRelatieRequest = createProfitVerkooprelatieRequest(placement.Verkooprelatie__r, false);
		String verkoopRelatieRequestString = JSON.serialize(verkoopRelatieRequest, true);
		verkoopRelatieRequestString = verkoopRelatieRequestString.remove('"BcCo":null,').remove(',"DbId":null');
		
		Httpresponse response = service.insertInProfit(verkoopRelatieRequestString, 'SalesforceVerkooprelatie');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Verkooprelatie  ' + verkoopRelatieRequestString);
		}

		ProfitService.ProfitInsertVerkooprelatieResponse responseSerialized = (ProfitService.ProfitInsertVerkooprelatieResponse) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertVerkooprelatieResponse.class);
		request.PtProject.Element.Fields.DbId = responseSerialized.results.KnSalesRelationOrg.DbId;

		if(placement.Opdrachtgever__c == placement.Verkooprelatie__c){
			request.PtProject.Element.Fields.U537926F144ED3BD376781983588763DC = responseSerialized.results.KnSalesRelationOrg.BcCo;
		}

		Verkooprelatie__c verkoopRelatieToUpdate = new Verkooprelatie__c();
		verkoopRelatieToUpdate.Id = placement.Verkooprelatie__c;
		verkoopRelatieToUpdate.Profit_Id__c = responseSerialized.results.KnSalesRelationOrg.DbId;
		verkoopRelatieToUpdate.Profit_Organisation_Id__c = responseSerialized.results.KnSalesRelationOrg.BcCo;
		objectsToUpdate.add(verkoopRelatieToUpdate);
		return request;
	}

	public ProfitService.ProfitInsertProjectMain createOpdrachtgeverInProfit(cxsrec__Placement__c placement,  ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertOpdrachtgeverMain opdrachtgeverRequest = createProfitInsertOpdrachtgeverRequest(placement);
		Httpresponse response = service.insertInProfit(opdrachtgeverRequest, 'SalesforceOpdrachtgever');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Opdrachtgever  ' + JSON.serialize(opdrachtgeverRequest, true));
		}

		ProfitService.ProfitInsertOpdrachtgeverResponse responseSerialized = (ProfitService.ProfitInsertOpdrachtgeverResponse) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponse.class);
		request.PtProject.Element.Fields.U537926F144ED3BD376781983588763DC = responseSerialized.KnOrganisation.BcCo;

		Verkooprelatie__c verkoopRelatieToUpdate = new Verkooprelatie__c();
		verkoopRelatieToUpdate.Id = placement.Opdrachtgever__c;
		verkoopRelatieToUpdate.Profit_Id__c = responseSerialized.KnOrganisation.BcCo;
		verkoopRelatieToUpdate.Profit_Organisation_Id__c = responseSerialized.KnOrganisation.BcCo;
		objectsToUpdate.add(verkoopRelatieToUpdate);
		return request;
	}

	public ProfitService.ProfitInsertProjectMain createInkooprelatieInProfit(cxsrec__Placement__c placement,  ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertInkooprelatieMain InkooprelatieRequest = createProfitInkooprelatieRequest(placement.Inkooprelatie__r, false);

		String inkooprelatieRequestString = JSON.serialize(InkooprelatieRequest, true);
		inkooprelatieRequestString = inkooprelatieRequestString.remove('"BcCo":null,').remove(',"CrId":null');

		Httpresponse response = service.insertInProfit(inkooprelatieRequestString, 'SalesforceInkooprelatie');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Inkooprelatie  ' + inkooprelatieRequestString);
		}
		
		ProfitService.ProfitInsertInkooprelatieResponse responseSerialized = (ProfitService.ProfitInsertInkooprelatieResponse) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertInkooprelatieResponse.class);
		request.PtProject.Element.Fields.UC19C6EB64ACB5476301813BF8DBB0C18 = responseSerialized.results.KnPurchaseRelationOrg.CrId;
		
		nieuweInkooprelatie = responseSerialized.results.KnPurchaseRelationOrg.BcCo;

		Inkooprelatie__c inkoopRelatieToUpdate = new Inkooprelatie__c();
		inkoopRelatieToUpdate.Id = placement.Inkooprelatie__c;
		inkoopRelatieToUpdate.Profit_Id__c = responseSerialized.results.KnPurchaseRelationOrg.CrId;
		inkoopRelatieToUpdate.Profit_Organisation_Id__c = responseSerialized.results.KnPurchaseRelationOrg.BcCo;
		objectsToUpdate.add(inkoopRelatieToUpdate);
		return request;
	}
	
	public ProfitService.ProfitInsertProjectMain createDeskundigeInProfit(cxsrec__Placement__c placement,  ProfitService.ProfitInsertProjectMain request, ProfitService service){
		ProfitService.ProfitInsertDeskundigeMain deskundigeRequest = createProfitInsertDeskundigeRequest(placement);
		Httpresponse response = service.insertInProfit(deskundigeRequest, 'SalesforcePerson');

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			throw new profitErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()) + '  Deskundige  ' + JSON.serialize(deskundigeRequest, true));
		}

		String bcCoOrg = nieuweInkooprelatie != null ? nieuweInkooprelatie : placement.Inkooprelatie__r.Profit_Organisation_Id__c;

		ProfitService.ProfitInsertDeskundigeResponseMain responseSerialized = (ProfitService.ProfitInsertDeskundigeResponseMain) JSON.deserialize(String.valueOf(response.getBody()), ProfitService.ProfitInsertDeskundigeResponseMain.class);
		ProfitService.ProfitInsertOpdrachtgeverMain deskundigeInOrganisatieRequest = createProfitInsertDeskundigeInOrganisatieRequest(placement, bcCoOrg, responseSerialized.results.KnPerson.BcId);

		Httpresponse responseOrg = service.insertInProfit(deskundigeInOrganisatieRequest, 'SalesforceOpdrachtgever');

		

		if(responseOrg.getStatusCode() != 200 && responseOrg.getStatusCode() != 201){
			throw new profitErrorException(responseOrg.getStatusCode() + ': ' + String.valueOf(responseOrg.getBody()) + '  DeskundigeOrg  ' + JSON.serialize(deskundigeInOrganisatieRequest, true));
		}
		
		ProfitService.ProfitInsertOpdrachtgeverResponseMain responseSerializedOrg =  (ProfitService.ProfitInsertOpdrachtgeverResponseMain) JSON.deserialize(String.valueOf(responseOrg.getBody()), ProfitService.ProfitInsertOpdrachtgeverResponseMain.class);
		request.PtProject.Element.Fields.U336AF3BF446BDE285274CBBE96AAB800 = String.valueOf(Integer.valueOf(responseSerialized.results.KnPerson.BcId) + 2);

		cxsrec__cxsCandidate__c candidateToUpdate = new cxsrec__cxsCandidate__c();
		candidateToUpdate.Id = placement.cxsrec__Candidate__c;
		candidateToUpdate.Profit_Id__c =  String.valueOf(Integer.valueOf(responseSerialized.results.KnPerson.BcId) + 2);
		objectsToUpdate.add(candidateToUpdate);
		return request;
	}

	public ProfitService.ProfitInsertProjectMain getContactpersoonInternalNumber(cxsrec__Placement__c placement,  ProfitService.ProfitInsertProjectMain request, ProfitService service){
		//?filterfieldids=OrganizationId&filtervalues=1001060&operatortypes=1
		Httpresponse response = service.getFromProfit('?filterfieldids=Nummer&filtervalues=' + placement.Verkooprelatie__r.Profit_Organisation_Id__c + '&operatortypes=1', 'SalesforceGetIntOrgNumber');

		String bodyToDeserialize = String.valueOf(response.getBody()).remove('_');
		ProfitService.ProfitGetInternalNumberResponseMain responseDeserialized = (ProfitService.ProfitGetInternalNumberResponseMain) JSON.deserialize(bodyToDeserialize, ProfitService.ProfitGetInternalNumberResponseMain.class);

		if(responseDeserialized.rows != null && responseDeserialized.rows.size() > 0){
			request.PtProject.Element.Fields.CpId = responseDeserialized.rows[0].Organisatiepersoonintern;
		}

		return request;
	}

	//Fill the classes methods
	public ProfitService.ProfitInsertOpdrachtgeverMain createProfitInsertDeskundigeInOrganisatieRequest(cxsrec__Placement__c placement, String bcCoOrg, String bcCoPerson){
		ProfitService.ProfitInsertOpdrachtgeverMain request = new ProfitService.ProfitInsertOpdrachtgeverMain();
		request.KnOrganisation = new ProfitService.ProfitInsertOpdrachtgeverKnOrganisation();
		request.KnOrganisation.Element = new ProfitService.ProfitInsertOpdrachtgeverElement();
		request.KnOrganisation.Element.Fields = new ProfitService.ProfitInsertOpdrachtgeverFields();
		request.KnOrganisation.Element.Fields.MatchOga = '0';
		request.KnOrganisation.Element.Fields.BcCo = bcCoOrg;
		request.KnOrganisation.Element.Fields.Nm = placement.Inkooprelatie__r.Name;

		ProfitService.ProfitInsertDeskundigeInOrgObject KnContactObject = new ProfitService.ProfitInsertDeskundigeInOrgObject();
		KnContactObject.KnContact = new ProfitService.ProfitInsertDeskundigeInOrgKnContact();
		KnContactObject.KnContact.Element = new ProfitService.ProfitInsertDeskundigeInOrgKnContactElement();
		KnContactObject.KnContact.Element.Fields = new ProfitService.ProfitInsertDeskundigeInOrgKnContactElementFields();
		KnContactObject.KnContact.Element.Fields.EmAd = placement.cxsrec__Candidate__r.cxsrec__E_mail_address__c;
		KnContactObject.KnContact.Element.Fields.TeNr = placement.cxsrec__Candidate__r.cxsrec__mobilePhone__c;

		ProfitService.ProfitInsertDeskundigeInOrgKnContactObject KnPersonObject = new ProfitService.ProfitInsertDeskundigeInOrgKnContactObject();
		KnPersonObject.KnPerson = new ProfitService.ProfitInsertDeskundigeInOrgKnPerson();
		KnPersonObject.KnPerson.Element = new ProfitService.ProfitInsertDeskundigeInOrgKnPersonElement();
		KnPersonObject.KnPerson.Element.Fields = new ProfitService.ProfitInsertDeskundigeInOrgKnPersonFields();
		KnPersonObject.KnPerson.Element.Fields.AutoNum = true;
		KnPersonObject.KnPerson.Element.Fields.MatchPer = '0';
		KnPersonObject.KnPerson.Element.Fields.BcCo = bcCoPerson;
		KnPersonObject.KnPerson.Element.Fields.CaNm = placement.cxsrec__Candidate__r.cxsrec__First_name__c.capitalize();
		KnPersonObject.KnPerson.Element.Fields.FiNm = placement.cxsrec__Candidate__r.cxsrec__First_name__c;
		KnPersonObject.KnPerson.Element.Fields.LaNm = placement.cxsrec__Candidate__r.cxsrec__Last_name__c;
		KnPersonObject.KnPerson.Element.Fields.ViGe = 'O';
		KnPersonObject.KnPerson.Element.Fields.Is = placement.cxsrec__Candidate__r.cxsrec__Last_name_prefix__c;
		KnPersonObject.KnPerson.Element.Fields.EmAd = placement.cxsrec__Candidate__r.cxsrec__E_mail_address__c;

		KnContactObject.KnContact.Element.Objects = new List<ProfitService.ProfitInsertDeskundigeInOrgKnContactObject>{KnPersonObject};
		request.KnOrganisation.Element.Objects = new List<ProfitService.ProfitInsertDeskundigeInOrgObject>{KnContactObject};

		return request;
	}

	public ProfitService.ProfitInsertProjectMain createProfitInsertRequest(cxsrec__Placement__c placement, Boolean isUpdate){
		ProfitService.ProfitInsertProjectMain request = new ProfitService.ProfitInsertProjectMain();
		request.PtProject = new ProfitService.ProfitInsertProjectPtProject();
		request.PtProject.Element = new ProfitService.ProfitInsertProjectElement();
		request.PtProject.Element.Fields = new ProfitService.ProfitInsertProjectFields();
		request.PtProject.Element.Fields.PrGp = placement.RecordTypeId == BROKER_PLAATSING_RECORDTYPEID ? 'HeroBrok' : 'HeroDeta';
		request.PtProject.Element.Fields.Ds = isUpdate ? null : placement.cxsrec__Candidate__r.cxsrec__Nice_name__c;
		request.PtProject.Element.Fields.DaSt = isUpdate ? null : transformDate(placement.HERO_Start_date_placement__c);
		request.PtProject.Element.Fields.DtGp = isUpdate ? null : transformDate(placement.HERO_End_date_placement__c);
		request.PtProject.Element.Fields.DbId = placement.Verkooprelatie__r.Profit_Id__c;
		request.PtProject.Element.Fields.BcCo = isUpdate ? null : placement.Verkooprelatie__r.Profit_Organisation_Id__c;
		request.PtProject.Element.Fields.VbCo = translateVestiging(placement.Vestiging__c);
		request.PtProject.Element.Fields.Prof = selectProjectProfiel(placement);
		request.PtProject.Element.Fields.UnFi = placement.Administratie__r.Profit_Waarde__c;
		request.PtProject.Element.Fields.U537926F144ED3BD376781983588763DC = placement.Opdrachtgever__r.Profit_Organisation_Id__c; //Opdrachtgever
		request.PtProject.Element.Fields.U80295CC044D163749204C995E69979E0 = getCurrency(placement.Calculated_hired_rate__c.format()); //inkooptarief
		request.PtProject.Element.Fields.U3EDA69CD44AA828B3D79178AAB8A6A49 = getCurrency(placement.HERO_Billed_rate_per_hour_placement__c.format()); //verkooptarief
		request.PtProject.Element.Fields.U1DA8629F4010F10540DB78D06C8D8D3C = placement.HERO_Hours_per_week_placement__c != null ? placement.HERO_Hours_per_week_placement__c.format() : '0'; //uren per week
		request.PtProject.Element.Fields.UC19C6EB64ACB5476301813BF8DBB0C18 = placement.Inkooprelatie__r.Profit_Id__c; //inkooprelatie
		request.PtProject.Element.Fields.U6EE7D99F4BAA48F6962F3293B8CEB79D = transformDate(placement.Verwachte_Einddatum__c); //business date
		request.PtProject.Element.Fields.U336AF3BF446BDE285274CBBE96AAB800 = placement.cxsrec__Candidate__r.Profit_Id__c; //deskundige
		request.PtProject.Element.Fields.U6B358FCC4C189C842E7BEAB75D2C1D5F = placement.Name; //plaatsingsnummer
		request.PtProject.Element.Fields.UA4442D4E44E919A42A532BA8220A7D12 = placement.Functie_Deskundige__c;
		request.PtProject.Element.Fields.U3D8D01314B31EA97176E3E9523843E70 = placement.HERO_Place_location_of_the_job_placement__c != null ? placement.HERO_Place_location_of_the_job_placement__c.stripHTMLtags() : null; //plaats van werkzaamheden
		request.PtProject.Element.Fields.U22EBF68F4D08FCF727E03C9132BBE866 = placement.HERO_Hours_per_week_placement__c != 0 ? String.valueOf(placement.HERO_Hours_per_week_placement__c) + ' uur per week' : 'Op afroep'; //Inzet uren per week in text;
		request.PtProject.Element.Fields.UB3A640A04C439B79DF60DC9ACEEA8D61 = 'O'; //verlenging contract
		request.PtProject.Element.Fields.U4D21FD584632B061E5A81885CF0B4373 = placement.Werkzaamheden_deskundige__c != null ? placement.Werkzaamheden_deskundige__c.stripHTMLtags() : null;
		if(!isUpdate){
			request.PtProject.Element.Fields.SeIn = true; // Apart factureren standaard aan
			request.PtProject.Element.Fields.U139D8E4942BDE846BD19A89DC6C327DD = getMinDekkingVerzekering(placement) != null ? getMinDekkingVerzekering(placement).remove('.').remove(',') : null; //Min. dekking verzekering
			request.PtProject.Element.Fields.U78221E6C471223F22C31EB8942A72F8A = placement.Verkooprelatie__r.Maximale_aansprakelijkheid__c != null ? placement.Verkooprelatie__r.Maximale_aansprakelijkheid__c.format().remove('.').remove(',') : null; //Maximale aansprak.
			if(placement.Tariefsbijzonderheden__c == 'Zorg BTW-vrij'){
				request.PtProject.Element.Fields.U1A0BD3F049573AE6128368E0EE502051 = true;
			}
			request.PtProject.Element.Fields.UFCA16590456DDA776A634280A1ADDE81 = translateTeam(placement.HERO_Team__c);
			request.PtProject.Element.Fields.U51FFA90C47908B966B8634B13FC9719F = placement.RecordTypeId == BROKER_PLAATSING_RECORDTYPEID ? '0' : '5000'; //boete 1
			request.PtProject.Element.Fields.UB905C8504BD1488E586990BE2428C48D = placement.RecordTypeId == BROKER_PLAATSING_RECORDTYPEID ? '0' : '500';  //boete 2
			if(placement.Inkooprelatie__r.G_rekening__c != null){
				request.PtProject.Element.Fields.U15B2038E415F9B4CB939E6A116E904D5 = 'G-Rekening: ' + placement.Inkooprelatie__r.G_rekening__c + '(' + placement.Inkooprelatie__r.G_rekening_percentage__c + ')';
			}
	
			if(placement.Opdrachtgever__r.Name == 'Noordwest ziekenhuisgroep'){
				request.PtProject.Element.Fields.U3ACA06A7496207841A077685996BC884 = 'Kostenplaats: ' + placement.Kostenplaats__c + ' Grootboekrekening: ' + placement.Grootboekrekening__c;
			}
			//request.PtProject.Element.Fields.UC9C6EEF044370A00CCF8EE9F7AEEE14E = getVerkooptraject(placement); //verkooptraject
		}
		

		//Contacten
		// request.PtProject.Element.Fields.UD481534F4DCDD4B0996054A11A080861 = placement.Inhurende_Manager__r.Profit_Id__c; //reminder aan
		// request.PtProject.Element.Fields.U17BE6FEF4FFF79A5209129A21094730C = placement.Goedkeurder_contract_opdrachtgever__r.Profit_Id__c; //contract aan verkoop
		// request.PtProject.Element.Fields.U960CA17C4D0274DD4FC90880F347BD93 = placement.Tekenbevoegde_opdrachtgever__r.Profit_Id__c; //tekenbevoegde verkoop
		// request.PtProject.Element.Fields.UC15081184DCE69C5BDEE12AC94906238 = placement.Goedkeurder_contract_inhuur__r.Profit_Id__c; //contract aan inkoop
		// request.PtProject.Element.Fields.U2B06A7FD401B52FC421C94A05DEAC7CF = placement.Tekenbevoegde_inhuur__r.Profit_Id__c; //tekenbevoegde inkoop

		return request;
	}

	public ProfitService.ProfitInsertDeskundigeMain createProfitInsertPersonRequest(String firstName, String lastName, String phoneNumber, String email){
		ProfitService.ProfitInsertDeskundigeMain request = new ProfitService.ProfitInsertDeskundigeMain();
		request.KnPerson = new ProfitService.ProfitInsertDeskundigeKnPerson();
		request.KnPerson.Element = new ProfitService.ProfitInsertDeskundigeElement();
		request.KnPerson.Element.Fields = new ProfitService.ProfitInsertDeskundigeFields();
		request.KnPerson.Element.Fields.AutoNum = true;
		request.KnPerson.Element.Fields.MatchPer = '7';
		request.KnPerson.Element.Fields.CaNm = firstName.capitalize();
		request.KnPerson.Element.Fields.FiNm = firstName;
		request.KnPerson.Element.Fields.LaNm = lastName;
		request.KnPerson.Element.Fields.ViGe = 'O';
		request.KnPerson.Element.Fields.MbN2 = phoneNumber;
		request.KnPerson.Element.Fields.EmA2 = email;
		return request;
	}


	public ProfitService.ProfitInsertDeskundigeMain createProfitInsertDeskundigeRequest(cxsrec__Placement__c placement){
		ProfitService.ProfitInsertDeskundigeMain request = new ProfitService.ProfitInsertDeskundigeMain();
		request.KnPerson = new ProfitService.ProfitInsertDeskundigeKnPerson();
		request.KnPerson.Element = new ProfitService.ProfitInsertDeskundigeElement();
		request.KnPerson.Element.Fields = new ProfitService.ProfitInsertDeskundigeFields();
		request.KnPerson.Element.Fields.AutoNum = true;
		request.KnPerson.Element.Fields.MatchPer = '7';
		request.KnPerson.Element.Fields.CaNm = placement.cxsrec__Candidate__r.cxsrec__First_name__c;
		request.KnPerson.Element.Fields.FiNm = placement.cxsrec__Candidate__r.cxsrec__First_name__c;
		request.KnPerson.Element.Fields.LaNm = placement.cxsrec__Candidate__r.cxsrec__Last_name__c;
		request.KnPerson.Element.Fields.Is = placement.cxsrec__Candidate__r.cxsrec__Last_name_prefix__c;
		request.KnPerson.Element.Fields.EmAd = placement.cxsrec__Candidate__r.cxsrec__E_mail_address__c;
		request.KnPerson.Element.Fields.ViGe = 'O';
		return request;
	}

	public ProfitService.ProfitInsertOpdrachtgeverMain createProfitInsertOpdrachtgeverRequest(cxsrec__Placement__c placement){
		ProfitService.ProfitInsertOpdrachtgeverMain request = new ProfitService.ProfitInsertOpdrachtgeverMain();
		request.KnOrganisation = new ProfitService.ProfitInsertOpdrachtgeverKnOrganisation();
		request.KnOrganisation.Element = new ProfitService.ProfitInsertOpdrachtgeverElement();
		request.KnOrganisation.Element.Fields = new ProfitService.ProfitInsertOpdrachtgeverFields();
		request.KnOrganisation.Element.Fields.AutoNum = true;
		request.KnOrganisation.Element.Fields.MatchOga = '3';
		request.KnOrganisation.Element.Fields.Nm = placement.Opdrachtgever__r.Name;
		return request;
	}

	public ProfitService.ProfitInsertInkooprelatieMain createProfitInkooprelatieRequest(Inkooprelatie__c inkRel, Boolean isUpdate){
		ProfitService.ProfitInsertInkooprelatieMain mainObj = new ProfitService.ProfitInsertInkooprelatieMain();

		// Fill KnSalesRelationOrg
		ProfitService.ProfitInsertInkooprelatieKnSalesRelationOrg salesRelationOrg = new ProfitService.ProfitInsertInkooprelatieKnSalesRelationOrg();
		ProfitService.ProfitInsertInkooprelatieElement element = new ProfitService.ProfitInsertInkooprelatieElement();
		ProfitService.ProfitInsertInkooprelatieFields fields = new ProfitService.ProfitInsertInkooprelatieFields();
		if(isUpdate){
			element.CrId = inkRel.Profit_Id__c;
		}
		fields.IsCr = true;
		fields.PaCd = selectBetaalvoorwaarde(inkRel.Betaalvoorwaarde__c);
		fields.CuId = 'EUR';
		fields.ToAc = '2700';
		fields.ColA = '1600';
		fields.VaId = inkRel.BTW_nummer__c;
		fields.MatchOga = isUpdate ? '' : '3';
		fields.U310AEBA54C653CD4FE66C2889301AD55 = translateNenCode(inkRel.NEN_Code__c);
		element.Fields = fields;
		salesRelationOrg.Element = element;

		// Fill KnOrganisation
		ProfitService.ProfitInsertInkooprelatieKnOrganisation knOrganisation = new ProfitService.ProfitInsertInkooprelatieKnOrganisation();
		ProfitService.ProfitInsertInkooprelatieKnOrganisationElement orgElement = new ProfitService.ProfitInsertInkooprelatieKnOrganisationElement();
		ProfitService.ProfitInsertInkooprelatieKnOrganisationFields orgFields = new ProfitService.ProfitInsertInkooprelatieKnOrganisationFields();
		orgFields.AutoNum = true;
		orgFields.MatchOga = isUpdate ? '0' : '6';
		orgFields.Nm = inkRel.Name;
		orgFields.CcNr = inkRel.KVK_Nummer__c;
		orgElement.Fields = orgFields;
		knOrganisation.Element = orgElement;

		// Fill KnBasicAddressAdr
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdr basicAddressAdr = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdr();
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdrInside basicAddressAdrInside = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdrInside();
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdrElement adrElement = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdrElement();
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdrFields adrFields = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressAdrFields();
		adrFields.CoId = translateCountryCode(inkRel.Adres__CountryCode__s);
		adrFields.PbAd = false;
		adrFields.Ad = getStreet(inkRel.Adres__Street__s); 
		adrFields.HmNr = getHouseNumber(inkRel.Adres__Street__s);
		adrFields.HmAd = getHouseNumberAddition(inkRel.Adres__Street__s);
		adrFields.ZpCd = inkRel.Adres__PostalCode__s;
		adrFields.Rs = inkRel.Adres__City__s;
		adrElement.Fields = adrFields;
		basicAddressAdr.KnBasicAddressAdr = basicAddressAdrInside;
		basicAddressAdrInside.Element = adrElement;

		// Fill KnBasicAddressPad
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressPad basicAddressPad = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressPad();
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressPadInside basicAddressPadInside = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressPadInside();
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressPadElement padElement = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressPadElement();
		ProfitService.ProfitInsertInkooprelatieKnBasicAddressPadFields padFields = new ProfitService.ProfitInsertInkooprelatieKnBasicAddressPadFields();
		if(isUpdate){
			orgFields.BcCo = inkRel.Profit_Organisation_Id__c;
		}
		padFields.CoId = translateCountryCode(inkRel.Adres__CountryCode__s);
		padFields.PbAd = false;
		padFields.Ad = getStreet(inkRel.Adres__Street__s);
		padFields.HmNr = getHouseNumber(inkRel.Adres__Street__s);
		adrFields.HmAd = getHouseNumberAddition(inkRel.Adres__Street__s);
		padFields.ZpCd = inkRel.Adres__PostalCode__s;
		padFields.Rs = inkRel.Adres__City__s;
		adrElement.Fields = adrFields;
		padElement.Fields = padFields;
		basicAddressPad.KnBasicAddressPad = basicAddressPadInside;
		basicAddressPadInside.Element = padElement;

		// Assign objects to the main object
		List<ProfitService.ProfitInsertInkooprelatieObjects> objects = new List<ProfitService.ProfitInsertInkooprelatieObjects>();
		ProfitService.ProfitInsertInkooprelatieObjects orgObject = new ProfitService.ProfitInsertInkooprelatieObjects();
		orgObject.KnOrganisation = knOrganisation;
		objects.add(orgObject);
		salesRelationOrg.Element.Objects = objects;

		List<ProfitService.ProfitInsertInkooprelatieKnOrganisationObject> addressObjects = new List<ProfitService.ProfitInsertInkooprelatieKnOrganisationObject>();
		ProfitService.ProfitInsertInkooprelatieKnOrganisationObject orgObject1 = (ProfitService.ProfitInsertInkooprelatieKnOrganisationObject) basicAddressAdr;
		ProfitService.ProfitInsertInkooprelatieKnOrganisationObject orgObject2 = (ProfitService.ProfitInsertInkooprelatieKnOrganisationObject) basicAddressPad;
		addressObjects.add(orgObject1);
		addressObjects.add(orgObject2);
		knOrganisation.Element.Objects = addressObjects;

		mainObj.KnPurchaseRelationOrg = salesRelationOrg;
		return mainObj;
	}

	public ProfitService.ProfitInsertVerkooprelatieMain createProfitVerkooprelatieRequest( Verkooprelatie__c vrkRel, Boolean isUpdate){
		ProfitService.ProfitInsertVerkooprelatieMain mainObj = new ProfitService.ProfitInsertVerkooprelatieMain();

		// Fill KnSalesRelationOrg
		ProfitService.ProfitInsertVerkooprelatieKnSalesRelationOrg salesRelationOrg = new ProfitService.ProfitInsertVerkooprelatieKnSalesRelationOrg();
		ProfitService.ProfitInsertVerkooprelatieElement element = new ProfitService.ProfitInsertVerkooprelatieElement();
		ProfitService.ProfitInsertVerkooprelatieFields fields = new ProfitService.ProfitInsertVerkooprelatieFields();
		if(isUpdate){
			element.DbId = vrkRel.Profit_Id__c;
		}
		fields.IsDb = true;
		fields.PaCd = selectBetaalvoorwaarde(vrkRel.Standaard_betaaltermijn_interim__c);
		fields.CuId = 'EUR';
		fields.ColA = '1300';
		fields.DeCo = '2';
		fields.InPv = 'A';
		fields.MatchOga = isUpdate ? '' : '3';
		element.Fields = fields;
		salesRelationOrg.Element = element;

		// Fill KnOrganisation
		ProfitService.ProfitInsertVerkooprelatieKnOrganisation knOrganisation = new ProfitService.ProfitInsertVerkooprelatieKnOrganisation();
		ProfitService.ProfitInsertVerkooprelatieKnOrganisationElement orgElement = new ProfitService.ProfitInsertVerkooprelatieKnOrganisationElement();
		ProfitService.ProfitInsertVerkooprelatieKnOrganisationFields orgFields = new ProfitService.ProfitInsertVerkooprelatieKnOrganisationFields();
		if(isUpdate){
			orgFields.BcCo = vrkRel.Profit_Organisation_Id__c;
		}
		orgFields.AutoNum = true;
		orgFields.MatchOga = isUpdate ? '0' : '3';
		orgFields.Nm = vrkRel.Name;
		orgFields.CcNr = vrkRel.KVK_Nummer__c;
		orgElement.Fields = orgFields;
		knOrganisation.Element = orgElement;

		// Fill KnBasicAddressAdr
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdr basicAddressAdr = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdr();
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdrInside basicAddressAdrInside = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdrInside();
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdrElement adrElement = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdrElement();
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdrFields adrFields = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressAdrFields();
		adrFields.CoId = translateCountryCode(vrkRel.Adres__CountryCode__s);
		adrFields.PbAd = false;
		adrFields.Ad = getStreet(vrkRel.Adres__Street__s); 
		adrFields.HmNr = getHouseNumber(vrkRel.Adres__Street__s);
		adrFields.HmAd = getHouseNumberAddition(vrkRel.Adres__Street__s);
		adrFields.ZpCd = vrkRel.Adres__PostalCode__s;
		adrFields.Rs = vrkRel.Adres__City__s;
		adrElement.Fields = adrFields;
		basicAddressAdr.KnBasicAddressAdr = basicAddressAdrInside;
		basicAddressAdrInside.Element = adrElement;

		// Fill KnBasicAddressPad
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPad basicAddressPad = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPad();
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPadInside basicAddressPadInside = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPadInside();
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPadElement padElement = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPadElement();
		ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPadFields padFields = new ProfitService.ProfitInsertVerkooprelatieKnBasicAddressPadFields();
		padFields.CoId = translateCountryCode(vrkRel.Adres__CountryCode__s);
		padFields.PbAd = false;
		padFields.Ad = getStreet(vrkRel.Adres__Street__s);
		padFields.HmNr = getHouseNumber(vrkRel.Adres__Street__s);
		adrFields.HmAd = getHouseNumberAddition(vrkRel.Adres__Street__s);
		padFields.ZpCd = vrkRel.Adres__PostalCode__s;
		padFields.Rs = vrkRel.Adres__City__s;
		adrElement.Fields = adrFields;
		padElement.Fields = padFields;
		basicAddressPad.KnBasicAddressPad = basicAddressPadInside;
		basicAddressPadInside.Element = padElement;

		// Assign objects to the main object
		List<ProfitService.ProfitInsertVerkooprelatieObjects> objects = new List<ProfitService.ProfitInsertVerkooprelatieObjects>();
		ProfitService.ProfitInsertVerkooprelatieObjects orgObject = new ProfitService.ProfitInsertVerkooprelatieObjects();
		orgObject.KnOrganisation = knOrganisation;
		objects.add(orgObject);
		salesRelationOrg.Element.Objects = objects;

		List<ProfitService.ProfitInsertVerkooprelatieKnOrganisationObject> addressObjects = new List<ProfitService.ProfitInsertVerkooprelatieKnOrganisationObject>();
		ProfitService.ProfitInsertVerkooprelatieKnOrganisationObject orgObject1 = (ProfitService.ProfitInsertVerkooprelatieKnOrganisationObject) basicAddressAdr;
		ProfitService.ProfitInsertVerkooprelatieKnOrganisationObject orgObject2 = (ProfitService.ProfitInsertVerkooprelatieKnOrganisationObject) basicAddressPad;
		addressObjects.add(orgObject1);
		addressObjects.add(orgObject2);
		knOrganisation.Element.Objects = addressObjects;

		mainObj.KnSalesRelationOrg = salesRelationOrg;
		return mainObj;
	}

	

	public List<cxsrec__Placement__c> getPlacementsforUpdate(List<Id> placementIds){
		return [SELECT Id, cxsrec__Candidate__r.cxsrec__Nice_name__c, RecordTypeId, Profit_Id__c, Calculated_hired_rate__c,
		HERO_Start_date_placement__c, HERO_End_date_placement__c, HERO_Team__c, Vestiging__c, Name,Tariefsbijzonderheden__c,
		HERO_Billed_rate_per_hour_placement__c,HERO_Hired_rate_per_hour_placement__c, Functie_Deskundige__c, Administratie__r.Profit_Waarde__c,
		HERO_Hours_per_week_placement__c, Verkooprelatie__r.Profit_Id__c, HERO_Place_location_of_the_job_placement__c,
		Verkooprelatie__r.Account__r.Profit_Id__c, cxsrec__Candidate__r.Profit_Id__c,Werkzaamheden_deskundige__c,
		Inkooprelatie__r.Profit_Id__c, Verkooprelatie__r.Adres__CountryCode__s, Grootboekrekening__c, Kostenplaats__c,
		Verkooprelatie__r.Adres__Street__s,Verkooprelatie__r.Adres__PostalCode__s,Verkooprelatie__r.Maximale_aansprakelijkheid__c,
		Verkooprelatie__r.Adres__City__s, Verkooprelatie__r.Name, Inkooprelatie__r.Adres__CountryCode__s, Inkooprelatie__r.NEN_Code__c,
		Inkooprelatie__r.Adres__Street__s, Inkooprelatie__r.Adres__PostalCode__s, Inkooprelatie__r.Adres__City__s,
		Inkooprelatie__r.Name, Opdrachtgever__r.Profit_Id__c, Opdrachtgever__r.Name, cxsrec__Candidate__r.cxsrec__First_name__c,
		cxsrec__Candidate__r.cxsrec__Last_name__c, Inkooprelatie__r.Profit_Organisation_Id__c, Opdrachtgever__r.Profit_Organisation_Id__c,
		Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c, Verkooprelatie__r.Hoogte_Bedrijfsaansprakelijkheidsverz__c,
		Inkooprelatie__r.G_rekening__c, Inkooprelatie__r.G_rekening_percentage__c, Inhurende_Manager__c, Inhurende_manager__r.FirstName, 
		Inhurende_manager__r.Lastname, Inhurende_manager__r.Tel__c, Inhurende_manager__r.Email, Verkooprelatie__r.Profit_Organisation_Id__c,
		cxsrec__Candidate__r.cxsrec__mobilePhone__c, cxsrec__Candidate__r.cxsrec__E_mail_address__c, Verkooprelatie__r.Afhandeling_contract__c,
		Goedkeurder_contract_opdrachtgever__c, Goedkeurder_contract_opdrachtgever__r.FirstName, Goedkeurder_contract_opdrachtgever__r.Lastname, 
		Goedkeurder_contract_opdrachtgever__r.Tel__c, Goedkeurder_contract_opdrachtgever__r.Email,Goedkeurder_contract_inhuur__r.FirstName, 
		Goedkeurder_contract_inhuur__r.LastName, Goedkeurder_contract_inhuur__r.Tel__c, Goedkeurder_contract_inhuur__r.Email,
		Tekenbevoegde_opdrachtgever__c, Goedkeurder_contract_inhuur__c, Tekenbevoegde_opdrachtgever__r.FirstName, Tekenbevoegde_opdrachtgever__r.Lastname, 
		Tekenbevoegde_opdrachtgever__r.Tel__c, Tekenbevoegde_opdrachtgever__r.Email, Tekenbevoegde_inhuur__c, Tekenbevoegde_inhuur__r.FirstName, 
		Tekenbevoegde_inhuur__r.Lastname, Tekenbevoegde_inhuur__r.Tel__c, Tekenbevoegde_inhuur__r.Email, Inhurende_Manager__r.Profit_Id__c, Inkooprelatie__r.Betaalvoorwaarde__c,
		Goedkeurder_contract_opdrachtgever__r.Profit_Id__c, Tekenbevoegde_opdrachtgever__r.Profit_Id__c, Goedkeurder_contract_inhuur__r.Profit_Id__c,
		Tekenbevoegde_inhuur__r.Profit_Id__c, Verkooprelatie__r.KVK_Nummer__c, Inkooprelatie__r.KVK_Nummer__c, Verwachte_Einddatum__c, Inkooprelatie__r.BTW_nummer__c,
		Verkooprelatie__r.Standaard_betaaltermijn_interim__c, cxsrec__Candidate__r.cxsrec__Last_name_prefix__c
		FROM cxsrec__Placement__c WHERE Id IN :placementIds AND Profit_Id__c != null];
	}

	public List<Verkooprelatie__c> getVerkooprelatiesForUpdate(List<Id> verkooprelatieIds){
		return [SELECT Id, Profit_Id__c, Adres__CountryCode__s, Adres__Street__s, Adres__PostalCode__s,
		Adres__City__s, Name, Profit_Organisation_Id__c, KVK_Nummer__c, Standaard_betaaltermijn_interim__c
		FROM Verkooprelatie__c WHERE Id IN :verkooprelatieIds AND Profit_Id__c != null];
	}

	public List<Inkooprelatie__C> getInkooprelatiesForUpdate(List<Id> InkooprelatieIds){
		return [SELECT Id, Profit_Id__c, Adres__CountryCode__s, Adres__Street__s, Adres__PostalCode__s,
		Adres__City__s, Name, Profit_Organisation_Id__c, KVK_Nummer__c, NEN_Code__c, Inkooprelatie__c.Betaalvoorwaarde__c, BTW_Nummer__c
		FROM Inkooprelatie__C WHERE Id IN :InkooprelatieIds AND Profit_Id__c != null];
	}

	public static String getCurrency(String dblString){
		if(dblString.contains(',')){
			String beforeDot = dblString.SubstringBefore(',');
			String afterDot = dblString.SubstringAfter(',');
			String returnString = beforeDot + '.' + afterDot;
			return returnString;
		}else if(dblString.contains('.')){
			String returnString = dblString.remove('.');
			return returnString;
		}else{
			return dblString;
		}
	}
	
	public static String translateCountryCode(String countryCode){
		switch on countryCode{
			when 'NL'{
				return 'NL';
			}
			when 'BE'{
				return 'B';
			}
			when 'DE'{
				return 'D';
			}
			when 'FR'{
				return 'F';
			}
		}
		return countryCode;
	}

	public static String translateNenCode(String nenCodeText){
		if(nenCodeText == null){
			return 'A';
		}
		String formattedNenCode = nenCodeText.remove('-');
		switch on formattedNenCode{
			when 'ZZPer'{
				return 'Z';
			}
			when 'Onderneming zonder NEN certificering'{
				return 'O';
			}
			when 'Onderneming met NEN certificering'{
				return 'N';
			}
			when 'In loondienst bij Hero'{
				return 'L';
			}
			when 'Uitzender'{
				return 'U';
			}
			when else{
				return 'A';
			}
		}
	}

	public String getStreet(String address){
		if(address == null){
			return null;
		}
		String returnString = address.substringBeforeLast(' ');
		if(returnString.length() > 0){
			return returnString;
		}else{
			return address;
		}
	}

	public string getHouseNumber(String address){
		if(address == null){
			return null;
		}
		String returnString = address.substringAfterLast(' ');
		if(returnString.length() > 0 && returnString.isNumeric()){
			return returnString;
		}else{
			List<String> ls = returnString.splitByCharacterTypeCamelCase();
			for(String s : ls){
				if(s.isNumeric())
				{
					return s;
				}
			}

			return '1';
		}
	}

	public string getHouseNumberAddition(String address){
		if(address == null){
			return null;
		}
		String returnString = address.substringAfterLast(' ');
		if(returnString != null){
			List<String> ls = returnString.splitByCharacterTypeCamelCase();
			if(ls != null && ls.size() > 0){
				String s = ls[ls.size() - 1];
				if(!s.isNumeric()){
					return s;
				}
			}
		}
		return null;
	}

	public string translateVestiging(String vestiging){
		switch on vestiging{
			when 'Hoorn'{
				return '3';
			}
			when 'Alkmaar'{
				return '2';
			}
			when 'Wognum'{
				return '1';
			}
		}
		return null;
	}

	public string transformDate(Date inputDate){
		if(inputDate == null){
			return '';
		}
		String returnString = '';
		returnString += inputDate.year();
		if(Integer.valueOf(inputDate.month()) < 10){
			returnstring += '-0' + inputDate.month(); 
		}else{
			returnstring += '-' + inputDate.month();
		}

		if(Integer.valueOf(inputDate.day()) < 10){
			returnstring += '-0' + inputDate.day(); 
		}else{
			returnstring += '-' + inputDate.day();
		}

		return returnString;
	}

	public String getMinDekkingVerzekering(cxsrec__Placement__c p){
		if(p.Verkooprelatie__r.Hoogte_Bedrijfsaansprakelijkheidsverz__c >= p.Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c){
			return p.Verkooprelatie__r.Hoogte_Bedrijfsaansprakelijkheidsverz__c.format();
		}else{
			if(p.Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c != null){
				return p.Verkooprelatie__r.Hoogte_Beroepsaansprakelijkheidsverz__c.format();
			}else{
				return null;
			}
		}
	}

	public String getVerkooptraject(cxsrec__Placement__c p){
		if(p.Verkooprelatie__r.Afhandeling_contract__c == null || p.Verkooprelatie__r.Afhandeling_contract__c == 'Hero verhuurovereenkomst'){
			return 'true';
		}else{
			return 'false';
		}
	}

	public string translateTeam(String team){
		if(team == 'Team V-IP'){
			return 'VIP';
		}else if(team == 'Team Z-IP'){
			return 'ZIP';
		}else if(team == 'Team G-IP'){
			return 'GIP';
		}else if(team == 'Team L-IP'){
			return 'LIP';
		}else{
			return null;
		}
	}


	public Integer selectProjectProfiel(cxsrec__Placement__c placement){
		if(placement.Opdrachtgever__r.Name == 'Heineken'){
			return 7;
		}else if(placement.Opdrachtgever__r.Name == 'Action'){
			return 6;
		}else if(placement.Opdrachtgever__r.Name == 'Noordwest ziekenhuisgroep'){
			return 10;
		}else if(placement.Opdrachtgever__r.Name == 'RFH'){
			return 11;
		}else if(placement.Opdrachtgever__r.Name == 'Terberg'){
			return 13;
		}else if(placement.Opdrachtgever__r.Name == 'Croonwolter&dros'){
			return 30;
		}else if(placement.RecordTypeId == BROKER_PLAATSING_RECORDTYPEID){
			return 12;
		}else{
			return 5;
		}
	}

    public String selectBetaalvoorwaarde(String betaaltermijnTekst){
        Map<String, String> descriptionToCodeMap = new Map<String, String>{
            '0 dagen' => '0dag',
            '10 dagen' => '10dag',
            '14 dagen' => '14dag',
            '15 dagen' => '15dag',
            '1 dag' => '1dag',
            '20 dagen' => '20dag',
            '21 dagen' => '21dag',
            '25 dagen' => '25dag',
            '28 dagen' => '28',
            '29 dagen' => '29',
            '30 dagen' => '30dag',
            '32 dagen' => '32dag',
            '34 dagen' => '34dag',
            '35 dagen' => '35dag',
            '37 dagen' => '37dag',
            '3 dagen na betaling' => '3WDAG',
            '3 werkdagen na ontvangst betaling door opdrachtgever' => '3WDAG',
            'Drie werkdagen na ontvangst betaling door opdrachtgever' => '3WDAG',
            '40 dagen' => '40dag',
            '44 dagen' => '44',
            '45 dagen' => '45',
            '52 dagen' => '52dag',
            '55 dagen' => '55dag',
            '5 dagen' => '5dag',
            'Vijf werkdagen na ontvangst betaling door opdrachtgever' => '5WDAG',
            '60 dagen' => '60dag',
            '65 dagen' => '65dag',
            '6 dagen' => '6dag',
            '7 dagen' => '7dag',
            '8 dagen' => '8dag',
            '90 dagen' => '90',
            'per direct' => 'Direc',
            'Eén werkdag na ontvangst betaling door opdrachtgever' => 'EWDAG',
            'Automatische incasso' => 'Incas',
			'De betaling voor de gewerkte maand zal uiterlijk plaatsvinden op de 29e dag van de volgende maand.' => '29EOM' 
        };
        
        // Example usage:
        String code = descriptionToCodeMap.get(betaaltermijnTekst);
        
        if (code != null) {
            return code;
        } else {
            return null;
        }
        

    }

	public class ProfitErrorException extends Exception {}

}