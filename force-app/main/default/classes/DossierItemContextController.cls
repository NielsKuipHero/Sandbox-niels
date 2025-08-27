public with sharing class DossierItemContextController {
    @AuraEnabled(cacheable=true)
    public static String getDefinitionName(Id dossierItemId) {
        DossierItemSelector selector = SelectorManager.getInstance().getDossierItemSelector();
        return selector.getDefinitionName(dossierItemId);
    }
}