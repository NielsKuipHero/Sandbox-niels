public with sharing class CongaConstants {
    public static final String TRANSACTION_STATUS_DRAFT = 'DRAFT';
	public static final String TRANSACTION_STATUS_SENT = 'SENT';
	public static final String TRANSACTION_STATUS_COMPLETE = 'COMPLETE';
	public static final String TRANSACTION_STATUS_DECLINED = 'DECLINED';
	public static final String TRANSACTION_STATUS_PENDING_EXPIRATION = 'PENDING_EXPIRATION';
	public static final String TRANSACTION_STATUS_EXPIRED = 'EXPIRED';
	public static final String TRANSACTION_STATUS_CANCELLED = 'CANCELLED';

        
	public static final Set<String> TRANSACTION_STATUS_TO_UPDATE_AGREEMENT_STATUS = new Set<String>{
		CongaConstants.TRANSACTION_STATUS_SENT,
		CongaConstants.TRANSACTION_STATUS_COMPLETE,
		CongaConstants.TRANSACTION_STATUS_DECLINED
	};
}