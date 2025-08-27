public class CongaUtil {
    
    public static Map<Id, List<APXT_Redlining__Sub_Clause__c>> getSubclausesToInsert(Map<Id, List<APXT_Redlining__Bundle_Clause__c>> bundleClauseByClauseBundleId){
        Map<Id, List<APXT_Redlining__Sub_Clause__c>> subclausesToCreateByParentClauseId = new Map<Id, List<APXT_Redlining__Sub_Clause__c>>();
        Set<Id> parentClauseConfigIds = new Set<Id>();
        for(String clauseBundleId : bundleClauseByClauseBundleId.keySet()){
            for(APXT_Redlining__Bundle_Clause__c bundleClause : bundleClauseByClauseBundleId.get(clauseBundleId)){
                parentClauseConfigIds.add(bundleClause.APXT_Redlining__Clause_Configuration__c);
            }
        }

        List<APXT_Redlining__Sub_Clause__c> subClausesToInsert = [SELECT id, APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__c,
                                                                        APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__c,
                                                                        APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.Name,
                                                                        APXT_Redlining__Sub_Clause_Configuration__c,
                                                                        APXT_Redlining__Sort_Order__c,
                                                                        APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text_Rich__c,
                                                                        APXT_Redlining__Sub_Clause_Configuration__r.APXT_Redlining__Clause__r.APXT_Redlining__Latest_Revision__r.APXT_Redlining__Text__c,
                                                                        APXT_Redlining__Clause_Configuration__c 
                                                                        FROM APXT_Redlining__Sub_Clause__c 
                                                                        WHERE APXT_Redlining__Clause_Configuration__c IN :parentClauseConfigIds];


        for(APXT_Redlining__Sub_Clause__c subclause : subClausesToInsert) {
            if (subclausesToCreateByParentClauseId.containsKey(subclause.APXT_Redlining__Clause_Configuration__c)){
                subclausesToCreateByParentClauseId.get(subclause.APXT_Redlining__Clause_Configuration__c).add(subclause); 
            } else {
                subclausesToCreateByParentClauseId.put(subclause.APXT_Redlining__Clause_Configuration__c, new List<APXT_Redlining__Sub_Clause__c>{subclause}); 
            }
        }
        return subclausesToCreateByParentClauseId;
    }

    public class ClauseBundlesByContactIdsWrapper {
		Map<Id, Set<Id>> inkoop;
		Map<Id, Set<Id>> verkoop;
		ClauseBundlesByContactIdsWrapper(Map<Id, Set<Id>> inkoopBundles, Map<Id, Set<Id>> verkoopBundles) {
			inkoop = inkoopBundles;
			verkoop = verkoopBundles;
		}
	}

	private static ClauseBundlesByContactIdsWrapper		getRelationClauseBundlesById(Set<Id> inkooprelatieIds, Set<Id> verkooprelatieIds) {
		Map<Id, Inkooprelatie__c> inkooprelatiesById = new Map<Id, Inkooprelatie__c>([
			SELECT id, Modelovereenkomst_Clausule_Set__c, Raamovereenkomst_inkoop_Clausule_Set__c, 
			Deelovereenkomst_inkoop_clause_bundle__c 
			FROM Inkooprelatie__c 
			WHERE Id IN :inkooprelatieIds]);
        
		Map<Id, Verkooprelatie__c> verkooprelatiesById = new Map<Id, Verkooprelatie__c>([
			SELECT id, Raamovereenkomst_verkoop_clausule_set__c, Deelovereenkomst_verkoop_clause_bundle__c 
			FROM Verkooprelatie__c 
			WHERE Id IN :verkooprelatieIds]);

		Map<Id, Set<Id>> clauseBundleInkoopByContactId = new Map<Id, Set<Id>>();
		Map<Id, Set<Id>> clauseBundleVerkoopByContactId = new Map<Id, Set<Id>>();

		for (Id inkooprelatieId: inkooprelatiesById.keySet()) {
			Inkooprelatie__c inkooprelatie = inkooprelatiesById.get(inkooprelatieId);
			Set<Id> clauseBundleIds = new Set<Id>{	inkooprelatie.Modelovereenkomst_Clausule_Set__c, 
													inkooprelatie.Raamovereenkomst_inkoop_Clausule_Set__c,
													inkooprelatie.Deelovereenkomst_inkoop_clause_bundle__c};
			clauseBundleIds.remove(null);
			clauseBundleInkoopByContactId.put(inkooprelatieId, clauseBundleIds);
		}

		for (Id verkooprelatieId: verkooprelatiesById.keySet()) {
			Verkooprelatie__c verkooprelatie = verkooprelatiesById.get(verkooprelatieId);
			Set<Id> clauseBundleIds = new Set<Id>{	verkooprelatie.Raamovereenkomst_verkoop_clausule_set__c, 
													verkooprelatie.Deelovereenkomst_verkoop_clause_bundle__c};
			clauseBundleIds.remove(null);
			clauseBundleVerkoopByContactId.put(verkooprelatieId, clauseBundleIds);
		}

		ClauseBundlesByContactIdsWrapper clauseBundlesByContactId = new ClauseBundlesByContactIdsWrapper(clauseBundleInkoopByContactId, clauseBundleVerkoopByContactId);

		return clauseBundlesByContactId;
	}

	private static Set<Id>	getContractIdsWithPremiumFee(List<Conga_Contract__c> contracts) {
		Set<Id> contractIds = new Set<Id>();

		for (Conga_Contract__c contract: contracts) {
			contractIds.add(contract.Id);
		}

		Set<Id> contractIdsWithPremiumFee = new Set<Id>(new Map<Id, Conga_Contract__c>([
			SELECT Id, Type__c, Plaatsing__r.Hero_premium_fee__c
			FROM Conga_Contract__c
			WHERE (Type__c = 'Inkoop'
			AND Status__c = 'Concept'
			AND Plaatsing__r.Hero_premium_fee__c > 0
			AND Id IN :contractIds)
		]).keySet());

		return contractIdsWithPremiumFee;
	}

	public static Map<Id, Set<Id>>	getClauseBundlesByContractId(List<Conga_Contract__c> contracts) {
		Set<Id> inkooprelatieIds = new Set<Id>();
        Set<Id> verkooprelatieIds = new Set<Id>();
	
		// Get appropriate contact ids depending on contract types
		for(Conga_Contract__c contract: contracts) {
			if (contract.Type__c == 'Inkoop') {
				inkooprelatieIds.add(contract.Inkooprelatie__c);
			}
			if (contract.Type__c == 'Verkoop') {
	            verkooprelatieIds.add(contract.Verkooprelatie__c);
			}
        }

		inkooprelatieIds.remove(null);
		verkooprelatieIds.remove(null);

		// Get clause bundle ids associated with contacts (which are in turn associated with contracts)
		ClauseBundlesByContactIdsWrapper clauseBundlesByContactIds = getRelationClauseBundlesById(inkooprelatieIds, verkooprelatieIds);

		// Filters contract Ids that have to have a hero premium fee added to the contract
		Set<Id> contractIdsWithPremiumFee = getContractIdsWithPremiumFee(contracts);

		Map<Id, Set<Id>> clauseBundleByCongaContractId = new Map<Id, Set<Id>>();

		for (Conga_Contract__c contract : contracts) {
			if (inkooprelatieIds.contains(contract.Inkooprelatie__c) && contract.Type__c == 'Inkoop') {
				Set<Id> clauseBundleIds = clauseBundlesByContactIds.inkoop.get(contract.Inkooprelatie__c);
				if (clauseBundleIds.size() > 0) {
					clauseBundleByCongaContractId.put(contract.id, clauseBundleIds);
				}
			}
			if (verkooprelatieIds.contains(contract.Verkooprelatie__c) && contract.Type__c == 'Verkoop') {
				Set<Id> clauseBundleIds = clauseBundlesByContactIds.verkoop.get(contract.Verkooprelatie__c);
				if (clauseBundleIds.size() > 0) {
					clauseBundleByCongaContractId.put(contract.id, clauseBundleIds);
				}
            }
			if (contractIdsWithPremiumFee.contains(contract.Id)) {
				if (clauseBundleByCongaContractId.get(contract.Id) == null) {
					clauseBundleByCongaContractId.put(contract.id, new Set<Id>{LABEL.Hero_premium_clause_bundle_id});
				}
				else {
					clauseBundleByCongaContractId.get(contract.Id).add(LABEL.Hero_premium_clause_bundle_id);
				}
			}
		}

		// Only contains contract Ids that have clause bundles associated with them. Clause bundles may or may not have
		// clauses associated with them though
		return clauseBundleByCongaContractId;
	}
}