public without sharing class BusinessCentralConnectorV2 {
    
    @TestVisible
    private List<Account> accountsToUpdate;
    @TestVisible
    private List<Contact> contactsToUpdate;
    @TestVisible
    private List<Placement__c> placementsToUpdate;
    @TestVisible
    private Map<String, String> recordsNoMap;
    private PlacementSelector placementSelector;
    private ContactSelector contactSelector;
    private AccountSelector accountSelector; 

    public BusinessCentralConnectorV2(PlacementSelector placementSelectorImpl, ContactSelector contactSelectorImpl, AccountSelector accountSelectorImpl) {
        this.placementSelector = placementSelectorImpl;
        this.contactSelector = contactSelectorImpl;
        this.accountSelector = accountSelectorImpl;
        this.accountsToUpdate = new List<Account>();
        this.contactsToUpdate = new List<Contact>();
        this.placementsToUpdate = new List<Placement__c>();
        this.recordsNoMap = new Map<String, String>();
    }

    public void insertProjectRelatedRecords(Id placementId){
        if(placementId.getSobjectType().toString() == 'Placement__c'){
            insertProjectRelatedRecords(placementSelector.getPlacementById(placementId));
        }
    }

    private void insertProjectRelatedRecords(Placement__c placement){
        try{
            if(placement.Professional__r.Business_Central_Number__c == null){
                upsertResource(placement.Professional__r, false);
            }
            if(placement.Customer__r.Customer_business_central_number__c == null){
                upsertCustomer(placement.Customer__r, false, 'customer');
            }
            if(placement.Customer__r.ParentId != null && placement.Customer__r.Parent.Customer_business_central_number__c == null){
                upsertCustomer(placement.Customer__r.Parent, false, 'parentCustomer');
            }
            if(placement.Broker__r != null && placement.Broker__r.Customer_business_central_number__c == null){
                upsertCustomer(placement.Broker__r, false, 'broker');
            }
            if(placement.Vendor__r.Vendor_business_central_number__c == null){
                upsertVendor(placement.Vendor__r, false, 'vendor');
            }
            if(placement.Margin_only_vendor__r != null && placement.Margin_only_vendor__r.Vendor_business_central_number__c == null){
                upsertVendor(placement.Margin_only_vendor__r, false, 'PurMarFeeVendor');
            }
            if(placement.Margin_only_vendor_second__r != null && placement.Margin_only_vendor_second__r.Vendor_business_central_number__c == null){
                upsertVendor(placement.Margin_only_vendor_second__r, false, 'PurMarFee2Vendor');
            }
            
            Boolean createdProject = upsertProject(placement, false);

            upsertJobPrices(placement, false, createdProject);

            accountSelector.updateAccounts(accountsToUpdate);

            contactSelector.updateContacts(contactsToUpdate);

            placementSelector.updatePlacements(placementsToUpdate);
        }catch(Exception e){
            System.debug('Error in insertProjectRelatedRecords: ' + e.getMessage() + '\n' + e.getStackTraceString());
            accountSelector.updateAccounts(accountsToUpdate);

            contactSelector.updateContacts(contactsToUpdate);

            placementSelector.updatePlacements(placementsToUpdate);

            throw new BusinessCentralService.BusinessCentralErrorException('Error inserting project related records: ' + e.getMessage());
        }
    }

    public void upsertResource(String candidateId, Boolean updateImmediately){
        upsertResource(contactSelector.getContactById(candidateId), updateImmediately);
    }


    public void upsertResource(Contact candidate, Boolean updateImmediately){
        BusinessCentralService service = new BusinessCentralService();

        Map<String, Object> inputMap = new Map<String, Object>{'contact' => JSON.serialize(candidate)};
        DataWeave.Result result = executeDataWeaveScript('BCResourceV2', inputMap); 

        HttpResponse response = service.makeBusinessCentralCallout('upsertResource', result.getValueAsString(), candidate.Business_Central_Id__c);

        System.debug('DH: ' + response);

        if(response.getStatusCode() == 200 || response.getStatusCode() == 201 || (response.getStatusCode() == 400 && response.getBody().contains('SalesforceID already exists.'))){
            if(candidate.Business_Central_Id__c == null){
                Map<String, String> getBCValuesFromResponse = getBCNumberFromResponse(response);
                candidate.Business_Central_Number__c = getBCValuesFromResponse.get('No');
                candidate.Business_Central_Id__c = getBCValuesFromResponse.get('Id');
    
                if(updateImmediately){
                    contactSelector.updateContact(candidate);
                }else{
                    contactsToUpdate.add(candidate);
                    recordsNoMap.put('candidate', candidate.Business_Central_Number__c);
                }
            }
        }else{
            throw new BusinessCentralService.BusinessCentralErrorException('Error upserting candidate: ' + response.getBody() + ' - ' + response.getStatusCode());
        }
    }

    public void upsertCustomer(String customerId, Boolean updateImmediately, String type){
        upsertCustomer(accountSelector.getAccountById(customerId), updateImmediately, type);
    }

    public void upsertCustomer(Account customer, Boolean updateImmediately, String type){
        BusinessCentralService service = new BusinessCentralService();

        Map<String, Object> inputMap = new Map<String, Object>{'customer' => JSON.serialize(customer)};
        DataWeave.Result result = executeDataWeaveScript('BCCustomerV2', inputMap); 

        HttpResponse response = service.makeBusinessCentralCallout('upsertCustomer', result.getValueAsString(), customer.Customer_business_central_id__c);

        if(response.getStatusCode() == 200 || response.getStatusCode() == 201 || (response.getStatusCode() == 400 && response.getBody().contains('SalesforceID already exists.'))){
            if(customer.Customer_business_central_id__c == null){
                Map<String, String> getBCValuesFromResponse = getBCNumberFromResponse(response);
                customer.Customer_business_central_number__c = getBCValuesFromResponse.get('No');
                customer.Customer_business_central_id__c = getBCValuesFromResponse.get('Id');

                if(updateImmediately){
                    accountSelector.updateAccount(customer);
                }else{
                    accountsToUpdate.add(customer);
                    recordsNoMap.put(type, customer.Customer_business_central_number__c);
                }
            }
        }else{
            throw new BusinessCentralService.BusinessCentralErrorException('Error upserting customer: ' + response.getBody() + ' - ' + response.getStatusCode());
        }
    }

    public void upsertVendor(String vendorId, Boolean updateImmediately, String type){
        upsertVendor(accountSelector.getAccountById(vendorId), updateImmediately, type);
    }

    public void upsertVendor(Account vendor, Boolean updateImmediately, String type){
        BusinessCentralService service = new BusinessCentralService();

        Map<String, Object> inputMap = new Map<String, Object>{'vendor' => JSON.serialize(vendor)};
        DataWeave.Result result = executeDataWeaveScript('BCVendorV2', inputMap); 

        HttpResponse response = service.makeBusinessCentralCallout('upsertVendor', result.getValueAsString(), vendor.Vendor_business_central_id__c);

        if(response.getStatusCode() == 200 || response.getStatusCode() == 201 || (response.getStatusCode() == 400 && response.getBody().contains('SalesforceID already exists.'))){
            if(vendor.Vendor_business_central_id__c == null){
                Map<String, String> getBCValuesFromResponse = getBCNumberFromResponse(response);
                vendor.Vendor_business_central_number__c = getBCValuesFromResponse.get('No');
                vendor.Vendor_business_central_id__c = getBCValuesFromResponse.get('Id');

                if(updateImmediately){
                    accountSelector.updateAccount(vendor);
                }else{
                    accountsToUpdate.add(vendor);
                    recordsNoMap.put(type, vendor.Vendor_business_central_number__c);
                }
            }
        }else{
            throw new BusinessCentralService.BusinessCentralErrorException('Error upserting vendor: ' + response.getBody() + ' - ' + response.getStatusCode());
        }
    }

    public Boolean upsertProject(String placementId, Boolean updateImmediately){
        return upsertProject(placementSelector.getPlacementById(placementId), updateImmediately);
    }
  
    public Boolean upsertProject(Placement__c placement, Boolean updateImmediately){
        Boolean createdProject = placement.Business_Central_Id__c == null;
        BusinessCentralService service = new BusinessCentralService();
    
        Map<String, Object> inputMap = new Map<String, Object>{'placement' => JSON.serialize(placement), 'bcValues' => JSON.serialize(service.bcValues), 'insertedRecordsMap' => JSON.serialize(recordsNoMap)};
        DataWeave.Result result = executeDataWeaveScript('BCProjectV2', inputMap);
    
        HttpResponse response = service.makeBusinessCentralCallout('upsertJob', result.getValueAsString().stripHtmlTags(), placement.Business_Central_Id__c);
    
        if(response.getStatusCode() == 200 || response.getStatusCode() == 201 || (response.getStatusCode() == 400 && response.getBody().contains('SalesforceID already exists.'))){
            if(placement.Business_Central_Id__c == null){
                Map<String, String> getBCValuesFromResponse = getBCNumberFromResponse(response);
                placement.Business_Central_Number__c = getBCValuesFromResponse.get('No');
                placement.Business_Central_Id__c = getBCValuesFromResponse.get('Id');
    
                if(updateImmediately){
                    placementSelector.updatePlacement(placement);
                }else{
                    placementsToUpdate.add(placement);
                    recordsNoMap.put('placement', placement.Business_Central_Number__c);
                }
            }
        }else{
            throw new BusinessCentralService.BusinessCentralErrorException('Error upserting project: ' + response.getBody() + ' - ' + response.getStatusCode());
        }
        return createdProject;
    }

    public void upsertJobPrices(String placementId, Boolean forceDatedPrices, Boolean createdProject){
        upsertJobPrices(placementSelector.getPlacementById(placementId), forceDatedPrices, createdProject);
    }
    
    public void upsertJobPrices(Placement__c placement, Boolean forceDatedPrices, Boolean createdProject){
        BusinessCentralService service = new BusinessCentralService();

        System.debug('Created Project: ' + createdProject);
        System.debug('Placement Status: ' + placement.Status__c);
        System.debug('Force Dated Prices: ' + forceDatedPrices);
        String useDatedPrices = createdProject ? 'false' : (placement.Status__c == 'Active' || forceDatedPrices ? 'true' : 'false');
        System.debug('Use Dated Prices: ' + useDatedPrices);
        
        if((useDatedPrices == 'true' && placement.Date_start_new_rates__c != null) || useDatedPrices == 'false'){
        
            Map<String, Object> inputMap = new Map<String, Object>{'placement' => JSON.serialize(placement), 'useDatedPrices' => useDatedPrices, 'recordsNoMap' => JSON.serialize(recordsNoMap)};
            DataWeave.Result result = executeDataWeaveScript('BCProjectPricesV2', inputMap);
            System.debug('Upsert Job Prices: ' + result.getValueAsString());

            HttpResponse response = service.makeBusinessCentralCallout('upsertJobPrices', result.getValueAsString(), null);

            if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
                System.debug('Error in upsertJobPrice (Standard Prices): Status code ' + response.getStatusCode() + ' - ' + response.getBody());
                throw new BusinessCentralService.BusinessCentralErrorException('Error upserting job prices Standard: ' + response.getBody());
            }
        }else{
            System.debug('No new rates');
        }
    }

    public void upsertPremiumServices(Id premiumServiceId){
        // Query single premium service with required placement relationship fields
        Placement_Premium_Services__c premiumService = [
            SELECT Id, Price__c, Placement__c,
                   Placement__r.Business_Central_Number__c, 
                   Placement__r.Customer__r.Customer_business_central_number__c,
                   Placement__r.Vendor__r.Vendor_business_central_number__c,
                   Placement__r.Start_date__c,
                   Premium_Service__r.Business_central_article_number__c
            FROM Placement_Premium_Services__c 
            WHERE Id = :premiumServiceId
            LIMIT 1
        ];
        
        upsertPremiumService(premiumService);
    }

    public void upsertPremiumService(Placement_Premium_Services__c premiumService){
        BusinessCentralService service = new BusinessCentralService();
        
        try{
            Map<String, Object> inputMap = new Map<String, Object>{
                'premiumService' => JSON.serialize(premiumService)
            };
            
            DataWeave.Result result = executeDataWeaveScript('BCUpsellingItems', inputMap);
            
            HttpResponse response = service.makeBusinessCentralCallout('upsertPremiumServices', result.getValueAsString(), null);

            if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
                throw new BusinessCentralService.BusinessCentralErrorException('Error upserting premium service: ' + response.getBody());
            } else {
               
                Map<String, String> bcValues = getBCNumberFromResponse(response);
                String bcId = bcValues.get('Id');
                if (String.isNotBlank(bcId)) {
                    premiumService.Business_central_Id__c = bcId;
                    update premiumService;
                }
            }
        }catch(Exception e){
            throw new BusinessCentralService.BusinessCentralErrorException('Error upserting premium service: ' + e.getMessage());
        }
    }

    @TestVisible
    private DataWeave.Result executeDataWeaveScript(String scriptName, Map<String, Object> inputMap){
        DataWeave.Script script = DataWeave.Script.createScript(scriptName);
        DataWeave.Result result = script.execute(inputMap);
        System.debug('DataWeave Script: ' + scriptName + ' - Result: ' + result.getValueAsString());
        return result;
    }


    @TestVisible
    private Map<String, String> getBCNumberFromResponse(HttpResponse response){
		Map<String, String> BCValues = new Map<String, String>();
		if(response.getStatusCode() == 200 || response.getStatusCode() == 201){
			BusinessCentralService.BCResponse responseSerialized = (BusinessCentralService.BCResponse) JSON.deserialize(String.valueOf(response.getBody()).replace('number', 'number_x'), BusinessCentralService.BCResponse.class);
            System.debug(JSON.serialize(responseSerialized));
            String nr = responseSerialized.No != null ? responseSerialized.No : responseSerialized.number_x;
            BCValues.put('No', nr);
			BCValues.put('Id', String.isNotBlank(responseSerialized.systemId) ? responseSerialized.systemId : responseSerialized.Id);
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