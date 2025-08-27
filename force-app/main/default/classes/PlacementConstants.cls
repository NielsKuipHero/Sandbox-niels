public with sharing class PlacementConstants {
    public enum RelationType {
        PROFESSIONAL,
        VENDOR,
        MARGIN_ONLY_VENDOR,
        MARGIN_ONLY_VENDOR_SECOND,
        CUSTOMER,
        BROKER,
        PLACEMENT
    }

    private enum PlacementStatus {
        ACTIVE,
        ENDED,
        CANCELLED,
        NOT_STARTED
    }

    public enum OperationType {
        ADD,
        REMOVE
    }

    public enum VendorTypeForAgreement {
        INDEPENDENT_CONTRACTOR,
        VENDOR
    }

    public static final Map<String, VendorTypeForAgreement> VENDOR_TYPE_FOR_AGREEMENT = new Map<String, VendorTypeForAgreement>{
        'Vendor' => VendorTypeForAgreement.VENDOR,
        'Independent contractor' => VendorTypeForAgreement.INDEPENDENT_CONTRACTOR
    };

    public static final Map<VendorTypeForAgreement, String> VENDOR_TYPE_FOR_AGREEMENT_NAME = new Map<VendorTypeForAgreement, String>{
        VendorTypeForAgreement.VENDOR => 'Vendor',
        VendorTypeForAgreement.INDEPENDENT_CONTRACTOR => 'Independent contractor'
    };

    public static final String ID_FIELD_NAME = 'Id';
    public static final String CUSTOMER_FIELD_NAME = 'Customer__c';
    public static final String VENDOR_FIELD_NAME = 'Vendor__c';
    public static final String BROKER_FIELD_NAME = 'Broker__c';
    public static final String PROFESSIONAL_FIELD_NAME = 'Professional__c';
    public static final String MARGIN_ONLY_VENDOR_FIELD_NAME = 'Margin_only_vendor__c';
    public static final String MARGIN_ONLY_VENDOR_SECOND_FIELD_NAME = 'Margin_only_vendor_second__c';

    public static final String PLACEMENT_RELATION_VENDOR = 'Vendor';
    public static final String PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR = 'Independent contractor';

    private static final String RELATIONS_WITH_DOSSIERS_FIELD_SET_NAME = 'RelationsWithDossiers';
    public static List<String> relationFields = SchemaUtils.getFieldsFromFieldSet(Schema.SObjectType.Placement__c.getName(), RELATIONS_WITH_DOSSIERS_FIELD_SET_NAME);

    private static final Map<PlacementStatus, String> PLACEMENT_STATUS = new Map<PlacementStatus, String>{
        PlacementStatus.ACTIVE => 'Active',
        PlacementStatus.ENDED => 'Ended',
        PlacementStatus.CANCELLED => 'Cancelled',
        PlacementStatus.NOT_STARTED => 'Not started'
    };

    public static String activeStatus = PLACEMENT_STATUS.get(PlacementStatus.ACTIVE);
    public static String endedStatus = PLACEMENT_STATUS.get(PlacementStatus.ENDED);
    public static String cancelledStatus = PLACEMENT_STATUS.get(PlacementStatus.CANCELLED);
    public static String newStatus = 'Not started';

    public enum SystemCancelledReason {
        RELATION_CHANGED
    }
    
    public static final Map<SystemCancelledReason, String> SYSTEM_CANCELLED_REASON = new Map<SystemCancelledReason, String>{
        SystemCancelledReason.RELATION_CHANGED => 'Relation changed'
    };

    public static final Set<String> INACTIVE_STATUSES = new Set<String>{
        PLACEMENT_STATUS.get(PlacementStatus.ENDED),
        PLACEMENT_STATUS.get(PlacementStatus.CANCELLED)
    };

    public static final Set<String> ACTIVE_STATUSES = new Set<String>{
        PLACEMENT_STATUS.get(PlacementStatus.ACTIVE)
    };

    public static final String INTENT_TO_EXTEND_UNKNOWN = 'Unknown';
    public static final String INTENT_TO_EXTEND_YES = 'Yes';
    public static final String INTENT_TO_EXTEND_NO = 'No';

    public static final String AGREEMENT_STATUS_NOT_REQUIRED = 'Not required';
    public static final String AGREEMENT_STATUS_NOT_STARTED = 'Not started';
    public static final String AGREEMENT_STATUS_DRAFTED = 'Drafted';
    public static final String AGREEMENT_STATUS_SENT = 'Sent';
    public static final String AGREEMENT_STATUS_SIGNED = 'Signed';
    public static final String AGREEMENT_STATUS_DECLINED = 'Declined';
    public static final String AGREEMENT_STATUS_CANCELLED = 'Cancelled';
}