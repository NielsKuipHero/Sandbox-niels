public class BusinessCentralConnector
{

	public static List<SObject> recordsToUpdate = new List<SObject>();
	public static Map<String, String> recordsNoMap = new Map<String, String>();


	// To be removed when Profit is no longer connected. We will then insert each record individually. '
	// That's why I put no effort into reducing the number of queries. Please forgive me.
	// Sincerely, Niels Kuip (SF-bludger)
	public static void insertProjectRelatedRecords(Id placementId){
		cxsrec__Placement__c placement = getPlacement(placementId);
		insertProjectRelatedRecords(placement);
	}

	public static void insertProjectRelatedRecords(cxsrec__Placement__c placement){
		try{
			if(placement.cxsrec__Candidate__r.Business_Central_Nummer__c == null){
				upsertResource(placement.cxsrec__Candidate__c, false);
			}

			if(placement.Opdrachtgever__r.Business_Central_Nummer__c == null){
				upsertCustomer(placement.Opdrachtgever__c, false, 'Opdrachtgever');
			}
			if(placement.Opdrachtgever__c != placement.Verkooprelatie__c && placement.Verkooprelatie__c != null && placement.Verkooprelatie__r.Business_Central_Nummer__c == null){
				upsertCustomer(placement.Verkooprelatie__c, false, 'Verkooprelatie');
			}

			if(placement.Inkooprelatie__c != null && placement.Inkooprelatie__r.Business_Central_Nummer__c == null){
				upsertVendor(placement.Inkooprelatie__c, false);
			}
			
			upsertProject(placement.Id, false);

			upsertJobPrices(placement, false);

			update recordsToUpdate;
		}catch(Exception e){
			System.debug('Error in insertProjectRelatedRecords: ' + e.getMessage() + '\n' + e.getStackTraceString());
			update recordsToUpdate;
			throw new BusinessCentralService.BusinessCentralErrorException('Error inserting project related records: ' + e.getMessage());
		}
	}

	//Remove till here
	public static void upsertProject(Id placementId, Boolean updateImmediately){
		cxsrec__Placement__c placement = getPlacement(placementId);
		upsertProject(placement, updateImmediately);
	}

	private static cxsrec__Placement__c getPlacement(Id placementId){
		return [SELECT Id, cxsrec__Candidate__c, Verkooprelatie__c, cxsrec__Candidate__r.cxsrec__Nice_name__c, cxsrec__Candidate__r.Business_Central_Id__c,
				cxsrec__Candidate__r.Business_Central_Nummer__c, SOW__c, Hero_premium_fee__c, Hero_Premium_items__c,
				Drempelwaarde_uren__c, Business_Central_Id__c, Business_Central_Nummer__c, HERO_Start_date_placement__c, HERO_End_date_placement__c, Werkelijke_einddatum__c,
				HERO_Hours_per_week_placement__c, HERO_Hired_rate_per_hour_placement__c, HERO_Billed_rate_per_hour_placement__c, Calculated_hired_rate__c,
				Opdrachtgever__c, Opdrachtgever__r.Business_Central_Nummer__c, Verkooprelatie__r.Business_Central_Nummer__c,
				Inkooprelatie__c, Inkooprelatie__r.Business_Central_Nummer__c, Facturatievereisten__c,
				Contract_manager__r.Business_Central_Name__c, Vestiging__c, Administratie__r.Business_Central_Name__c, Profit_Id__c,
				Urenregistratie_via__c, Inkoopmarge_fee__c, InkMarFeeLeverancier__r.Business_Central_Nummer__c, Fee_leverancier__c,
				InkMarFee2Leverancier__r.Business_Central_Nummer__c, Fee_tweede_leverancier__c, Geen_BTW_op_uren__c, Alleen_verkoopmarge_fee__c,
				HERO_Job_placement__r.Warme_stoel__c, Reiskosten__c, Reiskosten_bedrag__c, Overige_vergoedingen__c,
				Grootboekrekening__c, Kostenplaats__c, Datum_start_nieuw_inkooptarief__c, Nieuw_tarief_inkoop__c, Nieuw_tarief_verkoop__c,
				Interne_verrekening__c, Marge_interne_verrekening__c, Administratie_interne_verrekening__r.Business_Central_Name__c,
				Datum_start_nieuw_verkooptarief__c, Inkooprelatie__r.Bank_account_number__c, Verkooprelatie__r.Crediteurenadministratie__c, Verwachte_einddatum__c, Status__c,
				Datum_start_nieuwe_tarieven__c, RecordType.DeveloperName
				FROM cxsrec__Placement__c WHERE Id = :placementId];
	}

	public static void upsertProject(cxsrec__Placement__c placement, Boolean updateImmediately){
		BusinessCentralService service = new BusinessCentralService();

        DataWeave.Script script = new DataWeaveScriptResource.BCProject();

		System.debug('Records No Map');
		System.debug(recordsNoMap);

        DataWeave.Result result = script.execute(
			new Map<String, Object>{
				'placement' => JSON.serialize(placement), 
				'bcValues' => JSON.serialize(service.bcValues), 
				'insertedRecordsMap' => JSON.serialize(recordsNoMap)
			}
		);

		System.debug('Result');
		System.debug(result.getValueAsString());

		HttpResponse response = service.makeBusinessCentralCallout('upsertJob', result.getValueAsString().stripHtmlTags(), placement.Business_Central_Id__c);

		if(placement.Business_Central_Id__c == null){
			Map<String, String> getBCValuesFromResponse = getBCNummerFromResponse(response);
			placement.Business_Central_Nummer__c = getBCValuesFromResponse.get('No');
			placement.Business_Central_Id__c = getBCValuesFromResponse.get('Id');

			if(updateImmediately){
				update placement;
			}else{
				recordsToUpdate.add(placement);
				recordsNoMap.put('placement', placement.Business_Central_Nummer__c);
			}
		}else{
			if(response.getStatusCode() != 200){
				System.debug('Error in upsertProject: Status code ' + response.getStatusCode() + ' - ' + response.getBody());
				throw new BusinessCentralService.BusinessCentralErrorException('Error upserting project: ' + response.getBody());
			}
		}
	}	
	

	public static void upsertResource(Id candidateId, Boolean updateImmediately){
		cxsrec__cxsCandidate__c candidate = getCandidate(candidateId);
		upsertResource(candidate, updateImmediately);
	}

	private static cxsrec__cxsCandidate__c getCandidate(Id candidateId){
		return [SELECT Id, Business_Central_Id__c, cxsrec__Nice_name__c, cxsrec__E_mail_address__c, 
				Business_Central_Nummer__c, Profit_Id__c 
				FROM cxsrec__cxsCandidate__c WHERE Id = :candidateId];
	}

	public static void upsertResource(cxsrec__cxsCandidate__c candidate, Boolean updateImmediately){
		BusinessCentralService service = new BusinessCentralService();

        DataWeave.Script script = new DataWeaveScriptResource.BCResource();
        DataWeave.Result result = script.execute(new Map<String, Object>{'candidate' => JSON.serialize(candidate)});

		HttpResponse response = service.makeBusinessCentralCallout('upsertResource', result.getValueAsString(), candidate.Business_Central_Id__c);

		if(candidate.Business_Central_Id__c == null){
			Map<String, String> getBCValuesFromResponse = getBCNummerFromResponse(response);
			candidate.Business_Central_Nummer__c = getBCValuesFromResponse.get('No');
			candidate.Business_Central_Id__c = getBCValuesFromResponse.get('Id');

			if(updateImmediately){
				update candidate;
			}else{
				recordsToUpdate.add(candidate);
				recordsNoMap.put('candidate', candidate.Business_Central_Nummer__c);
			}
		}else{
			if(response.getStatusCode() != 200){
				System.debug('Error in upsertResource: Status code ' + response.getStatusCode() + ' - ' + response.getBody());
				throw new BusinessCentralService.BusinessCentralErrorException('Error upserting candidate: ' + response.getBody());
			}
		}
	}	

	
	public static void upsertCustomer(Id customerId, Boolean updateImmediately, String type){
		Verkooprelatie__c customer = getCustomer(customerId);
		upsertCustomer(customer, updateImmediately, type);
	}

	private static Verkooprelatie__c getCustomer(Id customerId){
		try{
			return [SELECT Id, Business_Central_Id__c, Name, Adres__City__s, Adres__CountryCode__s,
					Adres__PostalCode__s, Adres__Street__s, Business_Central_Nummer__c, Profit_Id__c,
					KVK_nummer__c, BTW_nummer__c
					FROM Verkooprelatie__c WHERE Id = :customerId];
		}catch(Exception e){
			System.debug('Error in getCustomer: ' + e.getMessage() + '\n' + e.getStackTraceString());
			throw new BusinessCentralService.BusinessCentralErrorException('No customer found with Id: ' + customerId);
		}
	}

	public static void upsertCustomer(Verkooprelatie__c customer, Boolean updateImmediately, String type){
		BusinessCentralService service = new BusinessCentralService();

        DataWeave.Script script = new DataWeaveScriptResource.BCCustomer();
        DataWeave.Result result = script.execute(new Map<String, Object>{'customer' => JSON.serialize(customer)});

		HttpResponse response = service.makeBusinessCentralCallout('upsertCustomer', result.getValueAsString(), customer.Business_Central_Id__c);

		if(customer.Business_Central_Id__c == null){
			Map<String, String> getBCValuesFromResponse = getBCNummerFromResponse(response);
			customer.Business_Central_Nummer__c = getBCValuesFromResponse.get('No');
			customer.Business_Central_Id__c = getBCValuesFromResponse.get('Id');

			if(updateImmediately){
				update customer;
			}else{
				recordsToUpdate.add(customer);
				recordsNoMap.put(type, customer.Business_Central_Nummer__c);
			}
		}else{
			if(response.getStatusCode() != 200){
				System.debug('Error in upsertCustomer: Status code ' + response.getStatusCode() + ' - ' + response.getBody());
				throw new BusinessCentralService.BusinessCentralErrorException('Error upserting customer: ' + response.getBody());
			}
		}
	}


	public static void upsertVendor(Id vendorId, Boolean updateImmediately){
		Inkooprelatie__c vendor = getVendor(vendorId);
		upsertVendor(vendor, updateImmediately);
	}

	private static Inkooprelatie__c getVendor(Id vendorId){
		return [SELECT Id, Business_Central_Id__c, Name, Adres__City__s, Adres__CountryCode__s,
				Adres__PostalCode__s, Adres__Street__s, Business_Central_Nummer__c, Profit_Id__c,
				Leverancierstype__c, NEN_Code__c, SelfBilling_email__c, G_rekening__c, G_rekening_percentage__c,
				Bank_account_number__c, BTW_nummer__c, KvK_nummer__c
				FROM Inkooprelatie__c WHERE Id = :vendorId];
	}

	public static void upsertVendor(Inkooprelatie__c vendor, Boolean updateImmediately){
		BusinessCentralService service = new BusinessCentralService();

		DataWeave.Script script = new DataWeaveScriptResource.BCVendor();
        DataWeave.Result result = script.execute(new Map<String, Object>{'vendor' => JSON.serialize(vendor)});

		HttpResponse response = service.makeBusinessCentralCallout('upsertVendor', result.getValueAsString(), vendor.Business_Central_Id__c);

		if(vendor.Business_Central_Nummer__c == null){
			Map<String, String> getBCValuesFromResponse = getBCNummerFromResponse(response);
			vendor.Business_Central_Nummer__c = getBCValuesFromResponse.get('No');
			vendor.Business_Central_Id__c = getBCValuesFromResponse.get('Id');

			if(updateImmediately){
				update vendor;
			}else{
				recordsToUpdate.add(vendor);
				recordsNoMap.put('vendor', vendor.Business_Central_Nummer__c);
			}
		}else{
			if(response.getStatusCode() != 200){
				System.debug('Error in upsertVendor: Status code ' + response.getStatusCode() + ' - ' + response.getBody());
				throw new BusinessCentralService.BusinessCentralErrorException('Error upserting vendor: ' + response.getBody());
			}
		}
	}

	public static void upsertJobPrices(Id placementId, Boolean forceDatedPrices){
		cxsrec__Placement__c placement = getPlacement(placementId);
		upsertJobPrices(placement, forceDatedPrices);
	}

	public static void upsertJobPrices(cxsrec__Placement__c placement, Boolean forceDatedPrices){
		BusinessCentralService service = new BusinessCentralService();

		String useDatedPrices = forceDatedPrices ? 'true' : 'false'; //placement.Status__c == 'Actieve plaatsing' || 
		DataWeave.Script script = new DataWeaveScriptResource.BCProjectPrices();
		DataWeave.Result result = script.execute(new Map<String, Object>{'placement' => JSON.serialize(placement), 'useDatedPrices' => useDatedPrices, 'recordsNoMap' => JSON.serialize(recordsNoMap)});
		System.debug('result');
		System.debug(result.getValueAsString());

		HttpResponse response = service.makeBusinessCentralCallout('upsertJobPrices', result.getValueAsString(), null);

		if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
			System.debug('Error in upsertJobPrice (Standard Prices): Status code ' + response.getStatusCode() + ' - ' + response.getBody());
			throw new BusinessCentralService.BusinessCentralErrorException('Error upserting job prices Standard: ' + response.getBody());
		}
	}


	private static Map<String, String> getBCNummerFromResponse(HttpResponse response){
		Map<String, String> BCValues = new Map<String, String>();
		if(response.getStatusCode() == 200 || response.getStatusCode() == 201){
			BusinessCentralService.BCResponse responseSerialized = (BusinessCentralService.BCResponse) JSON.deserialize(String.valueOf(response.getBody()).replace('number', 'number_x'), BusinessCentralService.BCResponse.class);
            System.debug(JSON.serialize(responseSerialized));
            String nr = responseSerialized.No != null ? responseSerialized.No : responseSerialized.number_x;
            System.debug(nr);
            BCValues.put('No', nr);
			BCValues.put('Id', responseSerialized.Id);
		}else if(response.getStatusCode() == 400 && response.getBody().contains('SalesforceID already exists.')){
			BusinessCentralService.BusinessCentralErrorResponse errorResponse = (BusinessCentralService.BusinessCentralErrorResponse) JSON.deserialize(String.valueOf(response.getBody()), BusinessCentralService.BusinessCentralErrorResponse.class);
			BusinessCentralService.BusinessCentralErrorMessage errorMessageResponse = (BusinessCentralService.BusinessCentralErrorMessage) JSON.deserialize(String.valueOf(errorResponse.error.message), BusinessCentralService.BusinessCentralErrorMessage.class);
			if(errorMessageResponse.Error.No != null && errorMessageResponse.Error.Id != null){
				BCValues.put('No', errorMessageResponse.Error.No);
				BCValues.put('Id', errorMessageResponse.Error.Id);
			}
		}else{
			throw new BusinessCentralService.BusinessCentralErrorException(response.getStatusCode() + ': ' + String.valueOf(response.getBody()));
		}
		return BCValues;
	}
}