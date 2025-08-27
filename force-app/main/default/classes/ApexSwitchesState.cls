public with sharing class ApexSwitchesState {
    private static Map<String, Boolean> overriddenValues = new Map<String, Boolean>();
    
    public static Boolean userProvisioningEnabled {
        get {
            if (overriddenValues.containsKey('UserProvisioning')) {
                return overriddenValues.get('UserProvisioning');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('UserProvisioning').Enabled__c;
        }
        set {
            overriddenValues.put('UserProvisioning', value);
        }
    }

    public static Boolean accountTriggerEnabled {
        get {
            if (overriddenValues.containsKey('AccountTrigger')) {
                return overriddenValues.get('AccountTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('AccountTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('AccountTrigger', value);
        }
    }

    public static Boolean agreementTriggerEnabled {
        get {
            if (overriddenValues.containsKey('AgreementTrigger')) {
                return overriddenValues.get('AgreementTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('AgreementTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('AgreementTrigger', value);
        }
    }
    
    public static Boolean placementTriggerEnabled {
        get {
            if (overriddenValues.containsKey('PlacementTrigger')) {
                return overriddenValues.get('PlacementTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('PlacementTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('PlacementTrigger', value);
        }
    }

    public static Boolean oldPlacementTriggerEnabled {
        get {
            if (overriddenValues.containsKey('OldPlacementTrigger')) {
                return overriddenValues.get('OldPlacementTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('OldPlacementTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('OldPlacementTrigger', value);
        }
    }

    public static Boolean dossierItemTriggerEnabled {
        get {
            if (overriddenValues.containsKey('DossierItemTrigger')) {
                return overriddenValues.get('DossierItemTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('DossierItemTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('DossierItemTrigger', value);
        }
    }

    public static Boolean dossierTriggerEnabled {
        get {
            if (overriddenValues.containsKey('DossierTrigger')) {
                return overriddenValues.get('DossierTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('DossierTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('DossierTrigger', value);
        }
    }

    public static Boolean userTriggerEnabled {
        get {
            if (overriddenValues.containsKey('UserTrigger')) {
                return overriddenValues.get('UserTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('UserTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('UserTrigger', value);
        }
    }

    public static Boolean congaSignTransactionTriggerEnabled {
        get {
            if (overriddenValues.containsKey('CongaSignTransactionTrigger')) {
                return overriddenValues.get('CongaSignTransactionTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('CongaSignTransactionTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('CongaSignTransactionTrigger', value);
        }
    }

    public static Boolean contactTriggerEnabled {
        get {
            if (overriddenValues.containsKey('ContactTrigger')) {
                return overriddenValues.get('ContactTrigger');
            }
            if (Test.isRunningTest()) {
                return true;
            }
            return Apex_Switch__mdt.getInstance('ContactTrigger').Enabled__c;
        }
        set {
            overriddenValues.put('ContactTrigger', value);
        }
    }
}