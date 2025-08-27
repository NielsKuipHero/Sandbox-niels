public with sharing class DossierPhaseInfoSelectorImplMock implements DossierPhaseInfoSelector {
    public SelectorUtils.DMLTracker dmlTracker;

    public DossierPhaseInfoSelectorImplMock() {
        dmlTracker = new SelectorUtils.DMLTracker();
    }

    public void insertDossierPhaseInfos(List<Dossier_phase_info__c> dossierPhaseInfos) {
        dmlTracker.recordsInserted += dossierPhaseInfos.size();
    }

    public void clearState() {
    }
}