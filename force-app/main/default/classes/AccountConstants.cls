public with sharing class AccountConstants {
    public static final String ACCOUNT_HIERARCHY_FIELD_SET_NAME = 'AccountSpecificTermsFields';

	public static final List<String> accountSpecificFieldNames {
		get {
			if (accountSpecificFieldNames == null) {
				accountSpecificFieldNames = SchemaUtils.getFieldsFromFieldSet(Schema.SObjectType.Account.getName(), ACCOUNT_HIERARCHY_FIELD_SET_NAME);
			}
			return accountSpecificFieldNames;
		}
		private set;
    }
}