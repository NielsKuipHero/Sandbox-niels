public with sharing class DossierDomain {
    public class DossierException extends Exception {}

    public static final String RENEW_ON_NEW_PLACEMENT = 'New placement';
    public static final String RENEW_ON_NEW_PLACEMENT_IF_EXPIRED = 'New placement if expired';
    public static final String RENEW_ON_PLACEMENT_EXTENSION = 'Placement extension';
    public static final String RENEW_ON_PLACEMENT_EXTENSION_IF_EXPIRED = 'Placement extension if expired';
    public static final String RENEW_ON_EXPIRATION = 'Expiration';

    public class DossierPhaseProgress {
        public PrerequisiteCount contractingProgress;
        public PrerequisiteCount invoicingProgress;
        public PrerequisiteCount otherProgress;

        public DossierPhaseProgress() {
            this.contractingProgress = new PrerequisiteCount();
            this.invoicingProgress = new PrerequisiteCount();
            this.otherProgress = new PrerequisiteCount();
        }
    }
    
    public class PrerequisiteCount {
        public Integer total;
        public Integer open;
        public Integer submitted;
        public Integer approved;

        public PrerequisiteCount() {
            this.total = 0;
            this.open = 0;
            this.submitted = 0;
            this.approved = 0;
        }
    }

    public class PhaseProgressResult {
        public List<Map<String, Object>> result;
        public Map<Id, Dossier_item_definition__c> dossierItemDefinitions;
    }

    public static DossierConstants.STATUS getStatus(String status) {
        return DossierConstants.STATUS_REVERSE_MAP.get(status);
    }

    public static String getStatusString(DossierConstants.STATUS status) {
        return DossierConstants.STATUS_MAP.get(status);
    }

    
    public static DossierConstants.REQUIRED_FOR getRequiredFor(String requiredFor) {
        return DossierConstants.REQUIRED_FOR_MAP.get(requiredFor);
    }

    public static String getRequiredForString(DossierConstants.REQUIRED_FOR requiredFor) {
        return DossierConstants.REQUIRED_FOR_REVERSE_MAP.get(requiredFor);
    }

    public static DossierConstants.ROLE getRole(String role) {
        return DossierConstants.ROLES_MAP.get(role);
    }

    public static String getRoleString(DossierConstants.ROLE role) {
        return DossierConstants.ROLES_REVERSE_MAP.get(role);
    }

    public static DossierConstants.ROLE getCorrespondingRole(DossierConstants.REQUIRED_FOR requiredFor) {
        if (requiredFor == DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR) {
            return DossierConstants.ROLE.MARGIN_ONLY_VENDOR;
        }
        else if (requiredFor == DossierConstants.REQUIRED_FOR.VENDOR) {
            return DossierConstants.ROLE.VENDOR;
        }
        else if (requiredFor == DossierConstants.REQUIRED_FOR.BROKER) {
            return DossierConstants.ROLE.BROKER;
        }
        else if (requiredFor == DossierConstants.REQUIRED_FOR.CUSTOMER) {
            return DossierConstants.ROLE.CUSTOMER;
        }
        else if (requiredFor == DossierConstants.REQUIRED_FOR.PROFESSIONAL) {
            return DossierConstants.ROLE.PROFESSIONAL;
        }
        else if (requiredFor == DossierConstants.REQUIRED_FOR.PLACEMENT) {
            return DossierConstants.ROLE.PLACEMENT;
        }

        throw new DossierException('Invalid required for: ' + requiredFor);
    }

    public static DossierConstants.PHASE getPhase(String phase) {
        return DossierConstants.PHASE_MAP.get(phase);
    }

    public static Set<String> getFullfillsRequirementsAsSet(String fullfillsRequirements) {
        Set<String> fullfillsRequirementsSet = new Set<String>();

        if (fullfillsRequirements != null && fullfillsRequirements.trim() != '') {
            fullfillsRequirementsSet.addAll(fullfillsRequirements.split(';'));
        }

        return fullfillsRequirementsSet;
    }

    public static Set<Id> getRequiredForIds(Placement__c placement, DossierConstants.REQUIRED_FOR requiredFor) {
		Set<Id> requiredForIds = new Set<Id>();
		if (requiredFor == DossierConstants.REQUIRED_FOR.CUSTOMER) {
			requiredForIds.add(placement.Customer__c);
		}
		else if (requiredFor == DossierConstants.REQUIRED_FOR.VENDOR) {
			requiredForIds.add(placement.Vendor__c);
		}
		else if (requiredFor == DossierConstants.REQUIRED_FOR.BROKER) {
			requiredForIds.add(placement.Broker__c);
		}
		else if (requiredFor == DossierConstants.REQUIRED_FOR.PROFESSIONAL) {
			requiredForIds.add(placement.Professional__c);
		}
		else if (requiredFor == DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR) {
			if (placement.Margin_only_vendor__c != null) {
				requiredForIds.add(placement.Margin_only_vendor__c);
			}
			if (placement.Margin_only_vendor_second__c != null) {
				requiredForIds.add(placement.Margin_only_vendor_second__c);
			}
		}
		else if (requiredFor == DossierConstants.REQUIRED_FOR.PLACEMENT) {
			requiredForIds.add(placement.Id);
		}
		else {
            throw new DossierException('Invalid required for: ' + requiredFor);
		}
		return requiredForIds;
	}
}