public with sharing class DossierConstants {
    public final static Integer NUM_PHASE_INFOS_PER_ACCOUNT = 4; //Customer, Vendor, Broker, Margin Only Vendor
    public final static Integer NUM_PHASE_INFOS_PER_PROFESSIONAL = 1;
    public final static Integer NUM_PHASE_INFOS_PER_PLACEMENT = 1;

    public final static String CONTRACTING_PHASE_STRING = 'Contracting';
    public final static String INVOICING_PHASE_STRING = 'Invoicing';
    public final static String OTHER_PHASE_STRING = 'Other';

    public final static String APPROVED_STATUS = 'Approved';
    public final static String COMPLETED_STATUS = 'Completed';
    public final static String REJECTED_STATUS = 'Rejected';
    public final static String CANCELLED_STATUS = 'Cancelled';
    public final static String NON_APPLICABLE_STATUS = 'Not applicable';
    public final static String SUBMITTED_STATUS = 'Submitted';
    public final static String OPEN_STATUS = 'Open';
    public final static String PENDING_SPECIFICATION_STATUS = 'Pending specification';
    public static final List<Schema.PicklistEntry> STATUS_PICKLIST_ENTRIES = SchemaUtils.getPicklistEntries(Dossier_item__c.Status__c);
    public static final List<Schema.PicklistEntry> PHASE_PICKLIST_ENTRIES = SchemaUtils.getPicklistEntries(Dossier_item_definition__c.Prerequisite_for__c);

    public final static Map<String, Integer> STATUS_ORDER = getStatusOrder();
    public final static Map<String, Integer> PHASE_ORDER = getPhaseOrder();

    public final static Map<String, Integer> STATUS_ORDER_OVERVIEW = new Map<String, Integer>{
        OPEN_STATUS => 1,
        PENDING_SPECIFICATION_STATUS => 2,
        REJECTED_STATUS => 2,
        SUBMITTED_STATUS => 3,
        APPROVED_STATUS => 4,
        COMPLETED_STATUS => 5,
        CANCELLED_STATUS => 6	
    };

    public final static Map<String, Integer> STATUS_ORDER_REVIEW = new Map<String, Integer>{
        SUBMITTED_STATUS => 1,
        OPEN_STATUS => 2,
        PENDING_SPECIFICATION_STATUS => 2,
        REJECTED_STATUS => 3,
        APPROVED_STATUS => 4,
        COMPLETED_STATUS => 5,
        CANCELLED_STATUS => 6
    };

    private static Map<String, Integer> getStatusOrder() {
        Map<String, Integer> statusOrder = new Map<String, Integer>();
		for (Integer i = 0; i < STATUS_PICKLIST_ENTRIES.size(); i++) {
			statusOrder.put(STATUS_PICKLIST_ENTRIES[i].getValue(), i + 1);
		}

        return statusOrder;
	}

	private static Map<String, Integer> getPhaseOrder() {
		Map<String, Integer> phaseOrder = new Map<String, Integer>();
		for (Integer i = 0; i < PHASE_PICKLIST_ENTRIES.size(); i++) {
			phaseOrder.put(PHASE_PICKLIST_ENTRIES[i].getValue(), i + 1);
		}

        return phaseOrder;
	}

    public enum LookupType {
        ACCOUNT,
        CONTACT,
        PLACEMENT
    }

    public enum REQUIRED_FOR {
        VENDOR,
        MARGIN_ONLY_VENDOR,
        BROKER,
        CUSTOMER,
        PROFESSIONAL,
        PLACEMENT
    }

    public enum STATUS {
        PENDING_SPECIFICATION,
        OPEN,
        SUBMITTED,
        APPROVED,
        CANCELLED,
        COMPLETED,
        NON_APPLICABLE
    }

    public enum APPLIES_TO {
		ALL,
		CUSTOMER,
		VENDOR_TYPE,
		BROKER,
        PLACEMENT
	}

    public enum ROLE {
        VENDOR,
        VENDOR_CONTACT,
        MARGIN_ONLY_VENDOR,
        SECOND_MARGIN_ONLY_VENDOR,
        BROKER,
        CUSTOMER,
        PROFESSIONAL,
        PLACEMENT
    }

	public static final Map<APPLIES_TO, String> APPLIES_TO_MAP = new Map<APPLIES_TO, String>{
		APPLIES_TO.ALL => 'All',
		APPLIES_TO.CUSTOMER => 'Customer',
		APPLIES_TO.VENDOR_TYPE => 'Vendor type',
		APPLIES_TO.BROKER => 'Broker',
        APPLIES_TO.PLACEMENT => 'Placement'
	};

    public static final Map<STATUS, String> STATUS_MAP = new Map<STATUS, String>{
        STATUS.PENDING_SPECIFICATION => 'Pending specification',
        STATUS.OPEN => 'Open',
        STATUS.SUBMITTED => 'Submitted',
        STATUS.APPROVED => 'Approved',
        STATUS.CANCELLED => 'Cancelled',
        STATUS.COMPLETED => 'Completed',
        STATUS.NON_APPLICABLE => 'Not applicable'
    };

    public static final Map<String, STATUS> STATUS_REVERSE_MAP = new Map<String, STATUS>{
        'Pending specification' => STATUS.PENDING_SPECIFICATION,
        'Open' => STATUS.OPEN,
        'Submitted' => STATUS.SUBMITTED,
        'Approved' => STATUS.APPROVED,
        'Cancelled' => STATUS.CANCELLED,
        'Completed' => STATUS.COMPLETED,
        'Not applicable' => STATUS.NON_APPLICABLE
    };

    public static final Map<PHASE, String> phaseToFieldPrefixMap = new Map<PHASE, String>{
        PHASE.CONTRACTING => 'Contracting_',
        PHASE.INVOICING => 'Invoicing_',
        PHASE.OTHER => 'Other_'
    };

    public static final Map<String, REQUIRED_FOR> REQUIRED_FOR_MAP = new Map<String, REQUIRED_FOR>{
        'Vendor' => REQUIRED_FOR.VENDOR,
        'Broker' => REQUIRED_FOR.BROKER,
        'Customer' => REQUIRED_FOR.CUSTOMER,
        'Professional' => REQUIRED_FOR.PROFESSIONAL,
        'Placement' => REQUIRED_FOR.PLACEMENT,
        'Margin only vendor' => REQUIRED_FOR.MARGIN_ONLY_VENDOR
    };

    public static final Map<String, String> PHASE_INFO_BY_REQUIRED_FOR = initPhaseInfoMap();
    
    private static Map<String, String> initPhaseInfoMap() {
        Map<String, String> phaseMap = new Map<String, String>();
        phaseMap.put('Vendor', 'Dossier_phase_info_vendor__r');
        phaseMap.put('Margin only vendor', 'Dossier_phase_info_margin_only__r');
        phaseMap.put('Broker', 'Dossier_phase_info_broker__r');
        phaseMap.put('Customer', 'Dossier_phase_info_customer__r');
        phaseMap.put('Professional', 'Dossier_phase_info_professional__r');
        phaseMap.put('Placement', 'Dossier_phase_info_placement__r');
        return phaseMap;
    }


    public static final Map<REQUIRED_FOR, String> REQUIRED_FOR_REVERSE_MAP = new Map<REQUIRED_FOR, String>{
        REQUIRED_FOR.VENDOR => 'Vendor',
        REQUIRED_FOR.BROKER => 'Broker',
        REQUIRED_FOR.CUSTOMER => 'Customer',
        REQUIRED_FOR.PROFESSIONAL => 'Professional',
        REQUIRED_FOR.PLACEMENT => 'Placement',
        REQUIRED_FOR.MARGIN_ONLY_VENDOR => 'Margin only vendor'
    };

    public static final Map<String, ROLE> ROLES_MAP = new Map<String, ROLE>{
        'Vendor' => ROLE.VENDOR,
        'Vendor contact' => ROLE.VENDOR_CONTACT,
        'Margin only vendor' => ROLE.MARGIN_ONLY_VENDOR,
        'Second margin only vendor' => ROLE.SECOND_MARGIN_ONLY_VENDOR,
        'Broker' => ROLE.BROKER,
        'Customer' => ROLE.CUSTOMER,
        'Professional' => ROLE.PROFESSIONAL,
        'Placement' => ROLE.PLACEMENT
    };

    public static final Map<ROLE, String> ROLES_REVERSE_MAP = new Map<ROLE, String>{
        ROLE.VENDOR => 'Vendor',
        ROLE.VENDOR_CONTACT => 'Vendor contact',
        ROLE.BROKER => 'Broker',
        ROLE.CUSTOMER => 'Customer',
        ROLE.PROFESSIONAL => 'Professional',
        ROLE.PLACEMENT => 'Placement',
        ROLE.MARGIN_ONLY_VENDOR => 'Margin only vendor',
        ROLE.SECOND_MARGIN_ONLY_VENDOR => 'Second margin only vendor'
    };


    public enum PHASE {
        CONTRACTING,
        INVOICING,
        OTHER
    }
    
    public static final Map<String, PHASE> PHASE_MAP = new Map<String, PHASE>{
        'Contracting' => PHASE.CONTRACTING,
        'Invoicing' => PHASE.INVOICING,
        'Other' => PHASE.OTHER
    };

    public static final Map<String, String> requiredForToLabelMap = new Map<String, String>{
        'Vendor' => System.Label.Vendor,
        'Vendor contact' => System.Label.Vendor_contact,
        'Margin only vendor' => System.Label.Vendor,
        'Broker' => System.Label.Broker,
        'Customer' => System.Label.Customer,
        'Professional' => System.Label.Professional,
        'Placement' => System.Label.Placement
    };

    public static final Map<String, String> phaseToLabelMap = new Map<String, String>{
        'Contracting' => System.Label.Contracting,
        'Invoicing' => System.Label.Invoicing,
        'Other' => System.Label.Other
    };
}