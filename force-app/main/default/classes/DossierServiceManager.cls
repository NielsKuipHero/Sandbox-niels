public with sharing class DossierServiceManager {
    private static DossierServiceManager instance;

    private DossierSelector dossierSelector;
    private DossierItemDefinitionSelector dossierItemDefinitionSelector;
    private DossierPhaseInfoSelector dossierPhaseInfoSelector;
    private SObjectSelector objectSelector;

    private DossierCreationService dossierCreationService;
    private DossierPhaseProgressService dossierPhaseProgressService;

    public DossierServiceManager() {
        this.dossierSelector = SelectorManager.getInstance().getDossierSelector();
        this.dossierItemDefinitionSelector = SelectorManager.getInstance().getDossierItemDefinitionSelector();
        this.dossierPhaseInfoSelector = SelectorManager.getInstance().getDossierPhaseInfoSelector();
        this.objectSelector = SelectorManager.getInstance().getSObjectSelector();
        
        this.dossierPhaseProgressService = new DossierPhaseProgressService(dossierSelector, dossierItemDefinitionSelector);
        this.dossierCreationService = new DossierCreationService(dossierSelector, dossierPhaseInfoSelector, objectSelector);
    }

    public static DossierServiceManager getInstance() {
        if (instance == null) {
            instance = new DossierServiceManager();
        }
        return instance;
    }

    public DossierPhaseProgressService getDossierPhaseProgressService() {
        return dossierPhaseProgressService;
    }

    public void setDossierCreationService(DossierCreationService mockService) {
        this.dossierCreationService = mockService;
    }

    public void setDossierPhaseInfoSelector(DossierPhaseInfoSelector mockSelector) {
        this.dossierPhaseInfoSelector = mockSelector;
    }

    public void setDossierPhaseProgressService(DossierPhaseProgressService mockService) {
        this.dossierPhaseProgressService = mockService;
    }

    public DossierCreationService getDossierCreationService() {
        return dossierCreationService;
    }

    public void clearMockState() {
        if (dossierSelector instanceof DossierSelectorImplMock) {
            ((DossierSelectorImplMock)dossierSelector).clearState();
        }
        if (dossierPhaseInfoSelector instanceof DossierPhaseInfoSelectorImplMock) {
            ((DossierPhaseInfoSelectorImplMock)dossierPhaseInfoSelector).clearState();
        }
    }
}