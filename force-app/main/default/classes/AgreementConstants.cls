public with sharing class AgreementConstants {
	public static final List<Schema.PicklistEntry> TYPE_PICKLIST_ENTRIES = SchemaUtils.getPicklistEntries(Agreement__c.Type__c);

	public static final String PURCHASE_AGREEMENT = 'Purchase agreement';
	public static final String SALES_AGREEMENT = 'Sales agreement';
	public static final String MARGIN_ONLY_AGREEMENT = 'Margin-only agreement';
	public static final String THREE_PARTY_AGREEMENT = '3 party agreement';
	public static final String FOUR_PARTY_AGREEMENT = '4 party agreement';
	public static final String FRAMEWORK_AGREEMENT_PURCHASE = 'Framework agreement Purchase';
	public static final String FRAMEWORK_AGREEMENT_SALES = 'Framework agreement Sales';

	/* Statusses */
	public static final String STATUS_DRAFT = 'Concept';
	public static final String STATUS_SENT = 'Sent';
	public static final String STATUS_SIGNED = 'Signed';
	public static final String STATUS_DECLINED = 'Declined';
	public static final String STATUS_CANCELLED = 'Cancelled';

	public enum AgreementType {
		PURCHASE,
		SALES,
		MARGIN_ONLY,
		THREE_PARTY,
		FOUR_PARTY,
		FRAMEWORK_PURCHASE,
		FRAMEWORK_SALES
	}

	public static final Map<String, AgreementType> TYPE_MAP = new Map<String, AgreementType>{
		PURCHASE_AGREEMENT => AgreementType.PURCHASE,
		SALES_AGREEMENT => AgreementType.SALES,
		MARGIN_ONLY_AGREEMENT => AgreementType.MARGIN_ONLY,
		THREE_PARTY_AGREEMENT => AgreementType.THREE_PARTY,
		FOUR_PARTY_AGREEMENT => AgreementType.FOUR_PARTY,
		FRAMEWORK_AGREEMENT_PURCHASE => AgreementType.FRAMEWORK_PURCHASE,
		FRAMEWORK_AGREEMENT_SALES => AgreementType.FRAMEWORK_SALES
	};

	public static final Map<AgreementType, String> TYPE_MAP_REVERSE = new Map<AgreementType, String>{
		AgreementType.PURCHASE => PURCHASE_AGREEMENT,
		AgreementType.SALES => SALES_AGREEMENT,
		AgreementType.MARGIN_ONLY => MARGIN_ONLY_AGREEMENT,
		AgreementType.THREE_PARTY => THREE_PARTY_AGREEMENT,
		AgreementType.FOUR_PARTY => FOUR_PARTY_AGREEMENT,
		AgreementType.FRAMEWORK_PURCHASE => FRAMEWORK_AGREEMENT_PURCHASE,
		AgreementType.FRAMEWORK_SALES => FRAMEWORK_AGREEMENT_SALES
	};

	public static final Set<String> TYPE_SET = new Set<String>{
		PURCHASE_AGREEMENT,
		SALES_AGREEMENT,
		MARGIN_ONLY_AGREEMENT,
		THREE_PARTY_AGREEMENT,
		FOUR_PARTY_AGREEMENT,
		FRAMEWORK_AGREEMENT_PURCHASE,
		FRAMEWORK_AGREEMENT_SALES
	};
}