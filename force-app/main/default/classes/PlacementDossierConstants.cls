public with sharing class PlacementDossierConstants {
    public static Map<DossierConstants.REQUIRED_FOR, String> fieldNameOnPlacementByRequiredFor = new Map<DossierConstants.REQUIRED_FOR, String>{
        DossierConstants.REQUIRED_FOR.VENDOR => 'Vendor__c',
        DossierConstants.REQUIRED_FOR.CUSTOMER => 'Customer__c',
        DossierConstants.REQUIRED_FOR.BROKER => 'Broker__c',
        DossierConstants.REQUIRED_FOR.MARGIN_ONLY_VENDOR => 'Margin_only_vendor__c',
        DossierConstants.REQUIRED_FOR.PROFESSIONAL => 'Professional__c',
        DossierConstants.REQUIRED_FOR.PLACEMENT => 'Id'
    };

    public static final List<String> dossierProgressFields = new List<String>{
        'Contracting_completed_items__c',
        'Contracting_total_items__c',
        'Contracting_open_items__c',
        'Contracting_pending_specification_items__c',
        'Contracting_submitted_items__c',
        'Invoicing_completed_items__c',
        'Invoicing_total_items__c',
        'Invoicing_open_items__c',
        'Invoicing_pending_specification_items__c',
        'Invoicing_submitted_items__c',
        'Other_completed_items__c',
        'Other_total_items__c',
        'Other_open_items__c',
        'Other_pending_specification_items__c',
        'Other_submitted_items__c'
    };

    public static final Map<DossierConstants.PHASE, String> dossierProgressPhaseFields = new Map<DossierConstants.PHASE, String>{
        DossierConstants.PHASE.CONTRACTING => 'Contracting_',
        DossierConstants.PHASE.INVOICING => 'Invoicing_',
        DossierConstants.PHASE.OTHER => 'Other_'
    };

    public static final List<String> dossierProgressFieldPostFixes = new List<String>{
        'completed_items__c',
        'total_items__c',
        'open_items__c',
        'submitted_items__c',
        'pending_specification_items__c'
    };

    public static final Map<String, String> fieldNamePostFixesByStatus = new Map<String, String>{
        'Completed' => 'completed_items__c',
        'Total' => 'total_items__c',
        'Open' => 'open_items__c',
        'Submitted' => 'submitted_items__c',
        'Pending specification' => 'pending_specification_items__c'
    };

    public static final Map<DossierConstants.PHASE, String> progressCompletedFieldNames = new Map<DossierConstants.PHASE, String>{
        DossierConstants.PHASE.CONTRACTING => 'Contracting_phase_complete__c',
        DossierConstants.PHASE.INVOICING => 'Invoicing_phase_complete__c',
        DossierConstants.PHASE.OTHER => 'Other_phase_complete__c'
    };

    public static final String totalItemsFieldPostFix = 'total_items__c';
}