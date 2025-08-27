public class CongaContractTriggerHandler {
	private System.TriggerOperation triggerOperation;
	private List<Conga_Contract__c> newList;
	private List<Conga_Contract__c> oldList;
	private Map<Id, Conga_Contract__c> newMap;
	private Map<Id, Conga_Contract__c> oldMap;

	public CongaContractTriggerHandler(System.TriggerOperation triggerOperation, List<Conga_Contract__c> newList, List<Conga_Contract__c> oldList, Map<Id, Conga_Contract__c> newMap, Map<Id, Conga_Contract__c> oldMap) {
		this.triggerOperation = triggerOperation;
		this.newList = newList;
		this.newMap = newMap;
		this.oldMap = oldMap;
		this.oldList = oldList;
	}

	public void execute() {
		switch on this.triggerOperation {
			when BEFORE_INSERT {
				fillBasicFields(this.newList);
			}
			when AFTER_INSERT {
				insertManagedClauses(newMap.keySet());
				fillLookup(this.newList);
			}
			when BEFORE_UPDATE{
				fillBasicFields(this.newList);
				updateVerwerkingsstatus(newMap, oldMap);
				setTimestamps(newMap, oldMap);
			}
			when AFTER_UPDATE {
				PlacementUtil.updatePlacementVerwerkingsstatus(newMap, oldMap);
				updateAllowSignature(newMap, oldMap);
				if (VMSService.enabled) {
					System.debug('VMS Service enabled');
					updateVMSPlacement(oldMap, newMap);
				}
				else {
					System.debug(LoggingLevel.WARN, 'VMS updates to placements disabled');
				}
			}
			when AFTER_DELETE{
			}
		}
	}

	public static void setTimestamps(Map<Id, Conga_Contract__c> newMap, Map<Id, Conga_Contract__c> oldMap){
		for(Id ccId : newMap.keySet()){
			newMap.get(ccId).Timestamp_in_behandeling__c = newMap.get(ccId).Verwerkingsstatus__c == 'In behandeling' && oldMap.get(ccId).Verwerkingsstatus__c != 'In behandeling' ? Datetime.now() : newMap.get(ccId).Timestamp_in_behandeling__c;
			newMap.get(ccId).Timestamp_valideren__c = newMap.get(ccId).Verwerkingsstatus__c == 'Valideren' && oldMap.get(ccId).Verwerkingsstatus__c != 'Valideren' ? Datetime.now() : newMap.get(ccId).Timestamp_valideren__c;
			newMap.get(ccId).Timestamp_ter_ondertekening__c = newMap.get(ccId).Verwerkingsstatus__c == 'Ter ondertekening' && oldMap.get(ccId).Verwerkingsstatus__c != 'Ter ondertekening' ? Datetime.now() : newMap.get(ccId).Timestamp_ter_ondertekening__c;
			newMap.get(ccId).Timestamp_gereed__c = newMap.get(ccId).Verwerkingsstatus__c == 'Gereed' && oldMap.get(ccId).Verwerkingsstatus__c != 'Gereed' ? Datetime.now() : newMap.get(ccId).Timestamp_gereed__c;
		}
	}

	public static void updateVMSPlacement(Map<Id, Conga_Contract__c> oldMap, Map<Id, Conga_Contract__c> newMap) {
		Set<Id> contractIdsWithPlacementUpdate = new Set<Id>();
		Set<Id> contractIds = newMap.keySet();

		Set<Id> placementIds = new Set<Id>();

		for (Conga_Contract__c contract: newMap.values()) {
			if (String.isNotBlank(contract.Plaatsing__c)) {
				placementIds.add(contract.Plaatsing__c);
			}
		}

		System.debug('PlacementIds ' + placementIds);

		Set<Id> VMSPlacementIds = new Map<Id, cxsrec__Placement__c>([SELECT Id FROM cxsrec__Placement__c WHERE Id IN :placementIds AND VMS_Placement_Id__c != null AND VMS_Placement_Id__c != '']).keySet();

		System.debug('VMS PlacementIds ' + VMSPlacementIds);
		for (Id key: oldMap.keySet()) {
			System.debug('Key: ' + key);
			Conga_contract__c oldContr = oldMap.get(key);
			Conga_contract__c nwContr = newMap.get(key);

			/* Check if this is a VMS related placement, only update is status has changed and has changed to a value we are interested in. */
			System.debug('old: ' + oldContr);
			System.debug('new: ' + nwContr);
			System.debug('plaatsing nwContr: ' + nwContr.Plaatsing__c);
			System.debug('verw nwContr: ' + nwContr.Verwerkingsstatus__c);
			System.debug('verw oldContr: ' + oldContr.Verwerkingsstatus__c);

			if (VMSPlacementIds.contains(nwContr.Plaatsing__c)
			&& oldContr.Verwerkingsstatus__c != nwContr.Verwerkingsstatus__c 
			&& (nwContr.Verwerkingsstatus__c == 'Ter ondertekening' || nwContr.Verwerkingsstatus__c == 'Gereed')) {
				contractIdsWithPlacementUpdate.add(nwContr.Id);
			}
		}

		System.debug('updateVMSPlacement ' + contractIdsWithPlacementUpdate);

		AsyncUtil.runAsyncScript(contractIdsWithPlacementUpdate, 'VMSUpdatePlacement');
	}

	public static void fillBasicFields(List<Conga_contract__c> newList)
	{
		for(Conga_contract__c c : newList){
			c.Overige_bepalingen_tekstueel__c = Utility.richTextToArial14(c.Overige_bepalingen_tekstueel__c);
			c.Werkzaamheden_deskundige__c = Utility.richTextToArial14(c.Werkzaamheden_deskundige__c);
		//	c.Facturatievereisten__c = Utility.richTextToArial14(c.Facturatievereisten__c);
		}
	}

	public static void fillLookup(List<Conga_Contract__c> newList) {
		Set<Id> placementIds = new Set<Id>();
		
		for (Conga_Contract__c contract : newList) {
			placementIds.add(contract.Plaatsing__c);
		}
	
		List<cxsrec__Placement__c> placements = [SELECT Id FROM cxsrec__Placement__c WHERE Id IN :placementIds];
		Map<Id, List<Conga_Contract__c>> placementIdToContractsMap = new Map<Id, List<Conga_Contract__c>>();
	
		for (Conga_Contract__c contract : newList) {
			if (!placementIdToContractsMap.containsKey(contract.Plaatsing__c)) {
				placementIdToContractsMap.put(contract.Plaatsing__c, new List<Conga_Contract__c>());
			}
			placementIdToContractsMap.get(contract.Plaatsing__c).add(contract);
		}
	
		for (cxsrec__Placement__c placement : placements) {
			if (placementIdToContractsMap.containsKey(placement.Id)) {
				for (Conga_Contract__c contract : placementIdToContractsMap.get(placement.Id)) {
					if (contract.Type__c == 'Inkoop') {
						placement.Conga_Contract_Inkoop__c = contract.Id;
					} else if (contract.Type__c == 'Verkoop') {
						placement.Conga_Contract_Verkoop__c = contract.Id;
					}
				}
			}
		}
		update placements;
	}
	
	public static void updateVerwerkingsstatus(Map<Id, Conga_Contract__c> newMap, Map<Id, Conga_Contract__c> oldMap){
		for(Id contractId : newMap.keySet()){
			Conga_Contract__c newValue = newMap.get(contractId);
			Conga_Contract__c oldValue = oldMap.get(contractId);
			if(newValue.Verwerkingsstatus__c != 'Gereed'){
				if(newValue.Laatste_Conga_Sign_Transactie__c != null && (newValue.Laatste_Conga_Sign_Transactie_Status__c == 'SENT' || newValue.Laatste_Conga_Sign_Transactie_Status__c == 'PENDING_EXPIRATION')){
					newValue.Verwerkingsstatus__c = 'Ter ondertekening';
				}else if(newValue.Laatste_Conga_Sign_Transactie__c != null && newValue.Laatste_Conga_Sign_Transactie_Status__c == 'CANCELLED'){
					newValue.Verwerkingsstatus__c = 'In behandeling';
				}else if(newValue.Laatste_Conga_Sign_Transactie_Status__c != oldValue.Laatste_Conga_Sign_Transactie_Status__c && newValue.Laatste_Conga_Sign_Transactie_Status__c == 'COMPLETE'){
					newValue.Verwerkingsstatus__c = 'Gereed';
					if(newValue.Startdatum__c > Date.today()){
						newValue.Status__c = 'Ondertekend - in afwachting van start';
					}else{
						newValue.Status__c = 'Actief';
					}
				}else if(newValue.Richting_laatste_contact__c == 'Vanuit Hero' && newValue.Verwerkingsstatus_nummer__c <= 3){
					newValue.Verwerkingsstatus__c = 'Valideren';
				}else if(newValue.Richting_laatste_contact__c == 'Vanuit Contact' && newValue.Verwerkingsstatus_nummer__c <= 3){
					newValue.Verwerkingsstatus__c = 'In behandeling';
				}
			}
		}
	}

	public static void updateAllowSignature(Map<Id, Conga_Contract__c> newMap, Map<Id, Conga_Contract__c> oldMap)
	{
		List<String> placementIdArray = new List<String>();

		for(Id contractId : newMap.keySet()){
			Conga_Contract__c newValue = newMap.get(contractId);
			Conga_Contract__c oldValue = oldMap.get(contractId);

			if(newValue.Type__c == 'Verkoop' && oldValue.Verwerkingsstatus__c != 'Gereed' && newValue.Verwerkingsstatus__c == 'Gereed'){
				placementIdArray.add(newValue.Plaatsing__c);
			}
		}

		System.debug(placementIdArray);

		if(!placementIdArray.isEmpty()) {
			List<Conga_Contract__c> inkoopContracts = [
				SELECT
					Id, Plaatsing__c, Sta_ondertekening_toe__c, Verwerkingsstatus__c
				FROM
					Conga_Contract__c
				WHERE
					Type__c = 'Inkoop'
				AND
					Plaatsing__c IN :placementIdArray
			];

			if(!inkoopContracts.isEmpty()){
				System.debug(inkoopContracts);
				
				for(Conga_Contract__c inkoopContract : inkoopContracts){
					inkoopContract.Sta_ondertekening_toe__c = true;
				}

				update inkoopContracts;
			}
		}
	}

	public static Map<Id, List<APXT_Redlining__Bundle_Clause__c>>	getBundleClausesByClauseBundleId(Map<Id, Set<Id>> clauseBundleByCongaContractId) {
		Set<Id> clauseBundleIds = new Set<Id>();

		for (Set<Id> Ids: clauseBundleByCongaContractId.values()) {
			clauseBundleIds.addAll(Ids);
		}
		
		List<APXT_Redlining__Bundle_Clause__c> bundleClauses = [
			SELECT Id, APXT_Redlining__Clause_Bundle__c,  APXT_Redlining__Clause_Configuration__c, 
			APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__c,
			APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__c,
			APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.Name,
			APXT_Redlining__Order__c,
			APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text_Rich__c,
			APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text__c
			FROM APXT_Redlining__Bundle_Clause__c
			WHERE APXT_Redlining__Clause_Bundle__c IN :clauseBundleIds
		];

		Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClausesByClauseBundleId = new Map<Id, List<APXT_Redlining__Bundle_Clause__c>>();

		for(APXT_Redlining__Bundle_Clause__c bundleClause: bundleClauses) {
			if(!bundleClausesByClauseBundleId.containsKey(bundleClause.APXT_Redlining__Clause_Bundle__c))
				bundleClausesByClauseBundleId.put(bundleClause.APXT_Redlining__Clause_Bundle__c, new List<APXT_Redlining__Bundle_Clause__c>());
			bundleClausesByClauseBundleId.get(bundleClause.APXT_Redlining__Clause_Bundle__c).add(bundleClause);
		}

		return bundleClausesByClauseBundleId;
	}

	public static Map<Id, List<APXT_Redlining__Bundle_Clause__c>>	getBundleClausesByContractId(Map<Id, Set<Id>> clauseBundlesByCongaContractId,
	Map<Id, Set<APXT_Redlining__Bundle_Clause__c>> bundleClausesOnContractByContractId, Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClausesByClauseBundleId) {
		Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClausesByContractId = new Map<Id, List<APXT_Redlining__Bundle_Clause__c>>();
		
		// Get bundleClause Ids on contract by contract Ids
		Map<Id, Set<ID>>	existingClauseBundleIdsByContractIds = new Map<Id, Set<Id>>();

		for (Id contractId: clauseBundlesByCongaContractId.keySet()) {
			Set<APXT_Redlining__Bundle_Clause__c> bundleClausesOnContract = bundleClausesOnContractByContractId.get(contractId);
			Set<Id> bundleClauseIdsContract = (new Map<Id, APXT_Redlining__Bundle_Clause__c>(new List<APXT_Redlining__Bundle_Clause__c>(bundleClausesOnContract))).keySet();
			existingClauseBundleIdsByContractIds.put(contractId, bundleClauseIdsContract);
		}

		// Combine bundleClausesOnContractByContractId and clauseBundlesByCongaContractId into bundleClausesByContractId
		for (Id contractId: clauseBundlesByCongaContractId.keySet()) {
			List<APXT_Redlining__Bundle_Clause__c> bundleClauses = new List<APXT_Redlining__Bundle_Clause__c>();

			for (Id clauseBundleId: clauseBundlesByCongaContractId.get(contractId)) {
				// Check for empty clause bundles
				List<APXT_Redlining__Bundle_Clause__c> bundleClausesInClauseBundle = bundleClausesByClauseBundleId.get(clauseBundleId);
				if (bundleClausesInClauseBundle != null) {
                	bundleClauses.addAll(bundleClausesInClauseBundle);
				}
            }

			// Duplicate removal (don't add if already in contract)
			List<APXT_Redlining__Bundle_Clause__c> 	bundleClausesToAdd = getBundleClausesToAdd(bundleClauses, existingClauseBundleIdsByContractIds.get(contractId));
			if (bundleClausesToAdd != null && bundleClausesToAdd.size() > 0) {
				bundleClausesByContractId.put(contractId, bundleClausesToAdd);
			}
		}

		return bundleClausesByContractId;
	}

	private static List<APXT_Redlining__Managed_Clause__c> getManagedSubclausesToInsert(Map<Id, APXT_Redlining__Managed_Clause__c> managedClauseByBundleClauseId,
	Map<Id, List<APXT_Redlining__Sub_Clause__c>> subclausesToCreateByParentClauseId) {
		List<APXT_Redlining__Managed_Clause__c> subclausesToInsert = new List<APXT_Redlining__Managed_Clause__c>();

		for(String bundleClauseId : managedClauseByBundleClauseId.KeySet()){
			APXT_Redlining__Managed_Clause__c mc = managedClauseByBundleClauseId.get(bundleClauseId);
			if(subclausesToCreateByParentClauseId.containsKey(mc.APXT_Redlining__Clause_Configuration__c)) {
				for(APXT_Redlining__Sub_Clause__c subclause : subclausesToCreateByParentClauseId.get(mc.APXT_Redlining__Clause_Configuration__c)){
					APXT_Redlining__Managed_Clause__c newSubMC = new APXT_Redlining__Managed_Clause__c();
					newSubMC.RecordTypeId = Schema.SObjectType.APXT_Redlining__Managed_Clause__c.getRecordTypeInfosByName().get('Managed Sub Clause').getRecordTypeId();
					newSubMC.APXT_Redlining__Parent_Managed_Clause__c = mc.id;
					newSubMC.APXT_Redlining__Clause_Configuration__c = subclause.APXT_Redlining__Sub_Clause_Configuration__c;
					newSubMC.APXT_Redlining__Clause_Revision__c = subclause.APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__c;
					newSubMC.APXT_Redlining__Label__c = subclause.APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.Name;
					newSubMC.APXT_Redlining__Order__c = subclause.APXT_Redlining__Sort_Order__c;
					newSubMC.APXT_Redlining__Source_Action__c = 'Original';
					newSubMC.APXT_Redlining__Text_Rich__c = subclause.APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text_Rich__c;
					newSubMC.APXT_Redlining__Latest_Revision_Text__c = subclause.APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text__c;
					subclausesToInsert.add(newSubMC);
				}
			}
		}

		return subclausesToInsert;
	}

	private static List<APXT_Redlining__Managed_Clause_Revision__c> 		getManagedClauseRevisionByBundleClauseId(Map<Id, APXT_Redlining__Managed_Clause__c> managedClauseByBundleClauseId, 
	List<APXT_Redlining__Bundle_Clause__c> allBundleClauses) {
		List<APXT_Redlining__Managed_Clause_Revision__c> mcRevisionByBundleClauseId = new List<APXT_Redlining__Managed_Clause_Revision__c>();

		for(APXT_Redlining__Bundle_Clause__c bundleClause : allBundleClauses){
			APXT_Redlining__Managed_Clause_Revision__c newRevision = new APXT_Redlining__Managed_Clause_Revision__c();
			newRevision.APXT_Redlining__Clause_Revision__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__c;
			newRevision.APXT_Redlining__Text_Rich__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text_Rich__c;
			newRevision.APXT_Redlining__Text__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text__c;
			newRevision.APXT_Redlining__Is_Recursive_Merge__c = true;
			newRevision.APXT_Redlining__Managed_Clause__c = managedClauseByBundleClauseId.get(bundleClause.id).id;
			mcRevisionByBundleClauseId.add(newRevision);
		}

		return mcRevisionByBundleClauseId;
	}

	private static APXT_Redlining__Managed_Clause__c	createManagedClause(APXT_Redlining__Bundle_Clause__c bundleClause, Id contractId, Double sortOrder) {
		APXT_Redlining__Managed_Clause__c newMC = new APXT_Redlining__Managed_Clause__c();
		newMC.Parent_a2S__c = contractId;
		newMC.APXT_Redlining__Clause_Configuration__c = bundleClause.APXT_Redlining__Clause_Configuration__c;
		newMC.APXT_Redlining__Clause_Revision__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__c;
		newMC.APXT_Redlining__Label__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.Name;
		newMC.APXT_Redlining__Order__c = sortOrder;
		newMC.APXT_Redlining__Source_Action__c = 'Original';
		newMc.APXT_Redlining__Text_Rich__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text_Rich__c;
		newMc.APXT_Redlining__Latest_Revision_Text__c = bundleClause.APXT_Redlining__Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text__c;
		return newMC;
	}

	private class ContractSortingWrapper {
		private Id									clauseBundle;
		private Double 								highestClauseBundleSortOrder;
		private Double								highestManagedClauseSortOrder;

		ContractSortingWrapper(APXT_Redlining__Bundle_Clause__c bundleClause, Double highestManagedClauseSortOrder) {
			this.clauseBundle = bundleClause.APXT_Redlining__Clause_Bundle__c;
			this.highestManagedClauseSortOrder = highestManagedClauseSortOrder;
			this.highestClauseBundleSortOrder = bundleClause.APXT_Redlining__Order__c;
		}

		public void				updateSortHelper(APXT_Redlining__Bundle_Clause__c bundleClause) {
			if (this.clauseBundle != bundleClause.APXT_Redlining__Clause_Bundle__c) {
				this.clauseBundle = bundleClause.APXT_Redlining__Clause_Bundle__c;
				this.highestManagedClauseSortOrder += this.highestClauseBundleSortOrder;
				this.highestClauseBundleSortOrder = bundleClause.APXT_Redlining__Order__c;
			}
			else {
				if (bundleClause.APXT_Redlining__Order__c > this.highestClauseBundleSortOrder) {
					this.highestClauseBundleSortOrder = bundleClause.APXT_Redlining__Order__c;
				}
			}
		}

		public Double		getManagedClauseOrder() {
			return this.highestManagedClauseSortOrder;
		}
	}

	private static Map<Id, APXT_Redlining__Managed_Clause__c>	getManagedClausesByBundleClauseId(Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClausesByContractId, 
	Map<Id, Double> maxSortOrderByContractId) {
		Map<Id, APXT_Redlining__Managed_Clause__c> managedClausesbyBundleClauseId = new Map<Id, APXT_Redlining__Managed_Clause__c>();

		for (Id contractId: bundleClausesByContractId.keySet()) {
			List<APXT_Redlining__Bundle_Clause__c> bundleClauses = bundleClausesByContractId.get(contractId);
			if (bundleClauses.size() > 0) {
				ContractSortingWrapper sortHelper = new ContractSortingWrapper(bundleClauses[0], maxSortOrderByContractId.get(contractId));
				for (APXT_Redlining__Bundle_Clause__c bundleClause: bundleClauses) {
					sortHelper.updateSortHelper(bundleClause);
					managedClausesbyBundleClauseId.put(bundleClause.Id, createManagedClause(bundleClause, contractId, (Double)(sortHelper.getManagedClauseOrder() + bundleClause.APXT_Redlining__Order__c)));
				}
			}
		}
		return managedClausesbyBundleClauseId;
	}

	public static Map<Id, Double>		getMaxSortOrderByContractId(Set<Id> contractIds) {
		
		map<Id, Double>			maxSortOrderByCongaContractId = new Map<Id, Double>();

		/* Get highest managed clause sort order that currently exists on a contract. */
		List<AggregateResult>	groupedResults = [
			SELECT Parent_a2S__c contractId, MAX(APXT_Redlining__Order__c) maxSortOrder
			FROM APXT_Redlining__Managed_Clause__c
			WHERE Parent_a2S__c IN :contractIds
			GROUP BY Parent_a2S__c
		];
		
		for (AggregateResult ar: groupedResults) {
			Id contractId = (Id)ar.get('contractId');
			Double maxSortOrder = (Double)ar.get('maxSortOrder');
			maxSortOrderByCongaContractId.put(contractId, maxSortOrder);
		}
		
		for (Id contractId: contractIds) {
			if(!maxSortOrderByCongaContractId.containsKey(contractId))
				maxSortOrderByCongaContractId.put(contractId, 0);
		}

		return maxSortOrderByCongaContractId;
	}

	private	static Map<Id, Set<Id>> getConfigIdsByContractId(Set<Id> contractIds) {
		List<APXT_Redlining__Managed_Clause__c>		configsWithContract = [
			SELECT APXT_Redlining__Clause_Configuration__c, Parent_A2s__c
			FROM APXT_Redlining__Managed_Clause__c
			WHERE Parent_A2s__c IN :contractIds
			ORDER BY Parent_A2s__c
		];

		Map<Id, Set<Id>> configIdsByContractId = new Map<Id, Set<Id>>();
		for (APXT_Redlining__Managed_Clause__c config: configsWithContract) {
			if (configIdsByContractId.get(config.Parent_A2s__c) == null) {
				configIdsByContractId.put(config.Parent_A2s__c, new Set<Id>());
			}
			configIdsByContractId.get(config.Parent_A2s__c).add(config.APXT_Redlining__Clause_Configuration__c);
		}
		return configIdsByContractId;
	}

	private static Map<Id, Set<APXT_Redlining__Bundle_Clause__c>> getBundleClausesByConfigId(Set<Id> allConfigIds) {
		List<APXT_Redlining__Bundle_Clause__c> bundleClausesWithConfigs = [
			SELECT Id, APXT_Redlining__Clause_Configuration__c
			FROM APXT_Redlining__Bundle_Clause__c
			WHERE APXT_Redlining__Clause_Configuration__r.Id IN :allConfigIds
			ORDER BY APXT_Redlining__Clause_Configuration__c
		];

		Map<Id, Set<APXT_Redlining__Bundle_Clause__c>> configIdsByContractId = new Map<Id, Set<APXT_Redlining__Bundle_Clause__c>>();
		for (APXT_Redlining__Bundle_Clause__c bundleClause: bundleClausesWithConfigs) {
			if (configIdsByContractId.get(bundleClause.APXT_Redlining__Clause_Configuration__c) == null) {
				configIdsByContractId.put(bundleClause.APXT_Redlining__Clause_Configuration__c, new Set<APXT_Redlining__Bundle_Clause__c>());
			}
			configIdsByContractId.get(bundleClause.APXT_Redlining__Clause_Configuration__c).add(bundleClause);
		}
        return configIdsByContractId;
	}

	public static Map<Id, Set<APXT_Redlining__Bundle_Clause__c>>	getBundleClausesOnContractById(Set<Id> contractIds) {
		/* Collects id's of all bundle clauses that are already on a contract. We need them to make sure we don't add
		duplicate clauses to a contract. */
		Map<Id, Set<Id>> configIdsByContractId = getConfigIdsByContractId(contractIds);

        Set<Id> allConfigIds = new Set<Id>();
        for (Set<Id> ids: configIdsByContractId.values()) {
            allConfigIds.addAll(ids);
        }
		allConfigIds.remove(null);

		Map<Id, Set<APXT_Redlining__Bundle_Clause__c>> bundleClausesByConfigId = getBundleClausesByConfigId(allConfigIds);

		Map<Id, Set<APXT_Redlining__Bundle_Clause__c>>	bundleClausesByContract = new Map<Id, Set<APXT_Redlining__Bundle_Clause__c>>();
		for (Id contractId: configIdsByContractId.keySet()) {
			Set<APXT_Redlining__Bundle_Clause__c> bundleClauses = new Set<APXT_Redlining__Bundle_Clause__c>();
			for (Id configId: configIdsByContractId.get(contractId)) {
				bundleClauses.addAll(bundleClausesByConfigId.get(configId));
			}
			bundleClauses.remove(null);
			bundleClausesByContract.put(contractId, bundleClauses);
		}

		return bundleClausesByContract;
	}

	private static List<APXT_Redlining__Bundle_Clause__c> getBundleClausesToAdd(List<APXT_Redlining__Bundle_Clause__c> bundleClauses, 
	Set<Id> existingClauses) {
		List<APXT_Redlining__Bundle_Clause__c> bundleClausesToAdd = new List<APXT_Redlining__Bundle_Clause__c>();

		if (existingClauses == null) {
			return null;
		}
		for (APXT_Redlining__Bundle_Clause__c bundleClause: bundleClauses) {
			if (!existingClauses.contains(bundleClause.Id)) {
				bundleClausesToAdd.add(bundleClause);
			}
		}

		return bundleClausesToAdd;
	}

	public static void	insertManagedClausesContract(Map<Id, Set<Id>> clauseBundlesByCongaContractId) {
        System.debug('Insert managed clauses contract');
        System.debug(clauseBundlesByCongaContractId);
		Map<Id, Set<APXT_Redlining__Bundle_Clause__c>> bundleClausesOnContractByContractId = getBundleClausesOnContractById(clauseBundlesByCongaContractId.keySet());
		Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClausesByClauseBundleId = getBundleClausesByClauseBundleId(clauseBundlesByCongaContractId);
		Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClausesByContractId = getBundleClausesByContractId(clauseBundlesByCongaContractId, bundleClausesOnContractByContractId, bundleClausesByClauseBundleId);

        System.debug('bundle clauses by contract');
        System.debug(bundleClausesByContractId);
		Map<Id, Double> maxSortOrderByContractId = getMaxSortOrderByContractId(bundleClausesByContractId.keySet());
		// Clauses
		Map<Id, APXT_Redlining__Managed_Clause__c> managedClausesByBundleClauseId = getManagedClausesByBundleClauseId(bundleClausesByContractId, maxSortOrderByContractId);
		insert managedClausesByBundleClauseId.values();

		// Subclauses
		Map<Id, List<APXT_Redlining__Sub_Clause__c>> subclausesByParentClauseId = CongaUtil.getSubclausesToInsert(bundleClausesByClauseBundleId);
		List<APXT_Redlining__Managed_Clause__c> managedSubclausesToInsert = getManagedSubclausesToInsert(managedClausesByBundleClauseId, subclausesByParentClauseId);

		insert managedSubclausesToInsert;
		// Revisions
		List<APXT_Redlining__Bundle_Clause__c> allBundleClauses = new List<APXT_Redlining__Bundle_Clause__c>();
		for (List<APXT_Redlining__Bundle_Clause__c> clauseBundles: bundleClausesByContractId.values()) {
			allBundleClauses.addAll(clauseBundles);
		}

		List<APXT_Redlining__Managed_Clause_Revision__c> managedClauseRevisions = getManagedClauseRevisionByBundleClauseId(managedClausesByBundleClauseId, allBundleClauses);

		insert managedClauseRevisions;
	}

	@future
	public static void	insertManagedClauses(Set<Id> contractIds) {
		System.debug('Insert managed clauses.');
		/* Using a queueable would eleminate the select contracts because it supports passing non-native types (possibly for future) */
		List<Conga_Contract__c> contracts = [SELECT Id, Inkooprelatie__c, Verkooprelatie__c, Type__c, Verlenging_van__c FROM Conga_Contract__c WHERE Id in :contractIds];
		List<Conga_Contract__c> newContracts = new List<Conga_Contract__c>();
		List<Conga_Contract__c> contractExtensions = new List<Conga_Contract__c>();

		for (Conga_Contract__c contract: contracts) {
			if (contract.Verlenging_van__c == null) {
				newContracts.add(contract);
			}
			else {
				contractExtensions.add(contract);
			}
		}

		if (newContracts.size() > 0) {
			System.debug('Going to insert managed clauses contracts');
			Map<Id, Set<Id>> clauseBundleByCongaContractId = CongaUtil.getClauseBundlesByContractId(contracts);
			insertManagedClausesContract(clauseBundleByCongaContractId);
		}
		if (contractExtensions.size() > 0) {
			Map<String, Conga_Contract__c> contractsByVerlengingVanId = new Map<String, Conga_Contract__c>();
			contractsByVerlengingVanId = (Map<String, Conga_Contract__c>) Utility.createMapWithStringFieldAsKey('Verlenging_van__c', contractExtensions);
			createManagedClausesVerlenging(contractsByVerlengingVanId);
		}
	}

	public static void createManagedClausesVerlenging(Map<String, Conga_Contract__c> contractsByVerlengingVanId) {
		Map<Id, APXT_Redlining__Managed_Clause__c> managedClausesById = new Map<Id, APXT_Redlining__Managed_Clause__c>([
		SELECT Id, Parent_a2S__c, APXT_Redlining__Clause_Configuration__c, APXT_Redlining__Clause_Revision__c,
		APXT_Redlining__Label__c, APXT_Redlining__Order__c, APXT_Redlining__Source_Action__c, 
		APXT_Redlining__Text_Rich__c, APXT_Redlining__Latest_Revision_Text__c
		FROM APXT_Redlining__Managed_Clause__c 
		WHERE Parent_a2S__c IN :contractsByVerlengingVanId.keySet()]
		);
	  
		Map<Id, APXT_Redlining__Managed_Clause__c> managedSubClausesById = new Map<Id, APXT_Redlining__Managed_Clause__c>([
		SELECT Id, RecordTypeId, APXT_Redlining__Parent_Managed_Clause__c, APXT_Redlining__Clause_Configuration__c, 
		APXT_Redlining__Clause_Revision__c, APXT_Redlining__Label__c, APXT_Redlining__Order__c,  
		APXT_Redlining__Source_Action__c, APXT_Redlining__Text_Rich__c, APXT_Redlining__Latest_Revision_Text__c
		FROM APXT_Redlining__Managed_Clause__c 
		WHERE APXT_Redlining__Parent_Managed_Clause__c IN :managedClausesById.keySet()]
		);

		Set<Id> allManagedClauseIds = new Set<Id>();
		allManagedClauseIds.addAll(managedSubClausesById.keySet());
		allManagedClauseIds.addAll(managedClausesById.keySet());

		Map<Id, APXT_Redlining__Managed_Clause_Revision__c> managedClauseRevisions = new Map<Id, APXT_Redlining__Managed_Clause_Revision__c>(
		[SELECT Id, APXT_Redlining__Managed_Clause__c , APXT_Redlining__Clause_Revision__c, APXT_Redlining__Text_Rich__c,
		APXT_Redlining__Text__c, APXT_Redlining__Is_Recursive_Merge__c
		FROM APXT_Redlining__Managed_Clause_Revision__c 
		WHERE APXT_Redlining__Managed_Clause__c IN :allManagedClauseIds]
		);

		Map<Id,APXT_Redlining__Managed_Clause__c> newManagedClauseByClonedFromId = new Map<Id, APXT_Redlining__Managed_Clause__c>();
		for(Id mcId : managedClausesById.keySet()){
			APXT_Redlining__Managed_Clause__c oldClause = managedClausesById.get(mcId);
			APXT_Redlining__Managed_Clause__c newClause = oldClause.clone(false,true,false,false);
			newClause.Id = null;
			newClause.Parent_a2S__c = contractsByVerlengingVanId.get(oldClause.Parent_a2S__c).Id;
			newManagedClauseByClonedFromId.put(oldClause.Id, newClause);
		}

		System.debug('Inserting' + newManagedClauseByClonedFromId.size());

		insert newManagedClauseByClonedFromId.values();

		Map<Id,APXT_Redlining__Managed_Clause__c> newManagedSubClauseByClonedFromId = new Map<Id, APXT_Redlining__Managed_Clause__c>();
		for(Id mcId : managedSubClausesById.keySet()){
			APXT_Redlining__Managed_Clause__c oldClause = managedSubClausesById.get(mcId);
			APXT_Redlining__Managed_Clause__c newClause = oldClause.clone(false,true,false,false);
			newClause.Id = null;
			newClause.APXT_Redlining__Parent_Managed_Clause__c = newManagedClauseByClonedFromId.get(oldClause.APXT_Redlining__Parent_Managed_Clause__c).Id;
			newManagedSubClauseByClonedFromId.put(oldClause.Id, newClause);
		}

		insert newManagedSubClauseByClonedFromId.values();

		Map<Id,APXT_Redlining__Managed_Clause_Revision__c> newManagedRevisionByClonedFromId = new Map<Id, APXT_Redlining__Managed_Clause_Revision__c>();
		for(Id mcId : managedClauseRevisions.keySet()){
			APXT_Redlining__Managed_Clause_Revision__c oldRevision = managedClauseRevisions.get(mcId);
			APXT_Redlining__Managed_Clause_Revision__c newRevision = oldRevision.clone(false,true,false,false);
			newRevision.Id = null;
			if(newManagedSubClauseByClonedFromId.containsKey(oldRevision.APXT_Redlining__Managed_Clause__c)){
				newRevision.APXT_Redlining__Managed_Clause__c = newManagedSubClauseByClonedFromId.get(oldRevision.APXT_Redlining__Managed_Clause__c).Id;
			}else{
				newRevision.APXT_Redlining__Managed_Clause__c = newManagedClauseByClonedFromId.get(oldRevision.APXT_Redlining__Managed_Clause__c).Id;
			}

			newManagedRevisionByClonedFromId.put(oldRevision.Id, newRevision);
		}

		insert newManagedRevisionByClonedFromId.values();
	}
}