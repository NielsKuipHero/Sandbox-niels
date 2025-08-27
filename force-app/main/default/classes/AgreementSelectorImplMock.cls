public with sharing class AgreementSelectorImplMock implements AgreementSelector, SelectorMock {
	public SelectorUtils.DMLTracker dmlTracker;
	List<Agreement__c> agreements;

	public AgreementSelectorImplMock() {
		this.dmlTracker = new SelectorUtils.DMLTracker();
	}

	public AgreementSelectorImplMock(List<Agreement__c> agreements) {
		this();
		this.agreements = agreements;
	}

	public List<Agreement__c> getActiveAgreementsByPlacementId(Id placementId) {
		List<Agreement__c> agreements = new List<Agreement__c>();
		for (Agreement__c agreement : this.agreements) {
			if (agreement.Placement__c == placementId && agreement.Active__c == true) {
				agreements.add(agreement);
			}
		}
		return agreements;
	}

	public List<Agreement__c> getAgreementsById(Set<Id> agreementIds) {
		List<Agreement__c> agreements = new List<Agreement__c>();
		for (Agreement__c agreement : this.agreements) {
			if (agreementIds.contains(agreement.Id)) {
				agreements.add(agreement);
			}
		}
		return agreements;
	}

	public List<AggregateResult> getLatestExpiryDatesByTypeByPlacementIds(Set<Id> placementIds) {
		return new List<AggregateResult>();
	}

	public List<Agreement__c> getAgreementsByTypeByPlacementIdsOrderedByEndDateDesc(Set<Id> placementIds) {
		List<Agreement__c> agreementToReturn = new List<Agreement__c>();

		for (Agreement__c agreement : this.agreements) {
			if (placementIds.contains(agreement.Placement__c)) {
				agreementToReturn.add(agreement);
			}
		}

		agreementToReturn.sort(new AgreementEndDateComparator());
		return agreementToReturn;
	}

	public void insertAgreements(List<Agreement__c> agreements) {
		dmlTracker.recordsInserted += agreements.size();
	}

	public void updateAgreements(List<Agreement__c> agreements) {
		dmlTracker.recordsUpdated += agreements.size();
	}

	public void clearState() {
		this.agreements = null;
		this.dmlTracker = new SelectorUtils.DMLTracker();
	}

	private class AgreementEndDateComparator implements Comparator<Agreement__c> {
		public Integer compare(Agreement__c a1, Agreement__c a2) {
			if (a1.End_date__c == null && a2.End_date__c == null) return 0;
			if (a1.End_date__c == null) return 1;
			if (a2.End_date__c == null) return -1;
			
			if (a1.End_date__c > a2.End_date__c) return -1;
			if (a1.End_date__c < a2.End_date__c) return 1;
			return 0;
		}
	}
}