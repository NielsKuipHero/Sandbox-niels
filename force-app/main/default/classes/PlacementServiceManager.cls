public with sharing class PlacementServiceManager {
    // Singleton instance
    private static PlacementServiceManager instance;
    
    // Dependencies from SelectorManager
    private final PlacementSelector placementSelector;
    private final DossierSelector dossierSelector;
    private final AccountSelector accountSelector;
    private final DossierItemSelector dossierItemSelector;
    private final DossierPhaseInfoSelector dossierPhaseInfoSelector;
    private final SObjectSelector objectSelector;
    private final DossierItemApplicabilitySelector dossierItemApplicabilitySelector;
    private final EmailSelector emailSelector;
    private final UserSelector userSelector;
    private final PortalSelector portalSelector;
    private final AgreementSelector agreementSelector;
    private final ContactSelector contactSelector;
    private final PlacementPremiumServiceSelector placementPremiumServiceSelector;
    private final DocumentationTemplateSelector documentationTemplateSelector;
    private final DocumentationSelector documentationSelector;
    // Lazy-initialized service instances
    private ActiveOrFuturePlacementService activeOrFuturePlacementService;
    private PlacementFieldService placementFieldService;
    private InsuranceRequirementsService insuranceRequirementsService;
    private DossierCreationService dossierCreationService;
    private CombinedDossierProgressService combinedDossierProgressService;
    private PlacementDossierItemCollectionService placementDossierItemCollectionService;
    private DossierItemEligibilityService dossierItemEligibilityServiceCreation;
    private DossierItemEligibilityService dossierItemEligibilityServiceRenewal;
    private PlacementDossierPhaseService placementDossierPhaseService;
    private PlacementEmailService placementEmailService;
    private PortalActivationService portalActivationService;
    private FormulaEvaluator formulaEvaluator;
    private AgreementGenerationService agreementGenerationService;
    private PlacementStatusService placementStatusService;
    private PlacementPremiumServicesService placementPremiumServicesService;
    private DocumentationGenerationService documentationGenerationService;
    
    // Private constructor with default selectors
    private PlacementServiceManager() {
        this.dossierItemApplicabilitySelector = SelectorManager.getInstance().getDossierItemApplicabilitySelector();
        this.placementSelector = SelectorManager.getInstance().getPlacementSelector();
        this.dossierSelector = SelectorManager.getInstance().getDossierSelector();
        this.accountSelector = SelectorManager.getInstance().getAccountSelector();
        this.objectSelector = SelectorManager.getInstance().getSObjectSelector();
        this.dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
        this.dossierPhaseInfoSelector = SelectorManager.getInstance().getDossierPhaseInfoSelector();
        this.emailSelector = SelectorManager.getInstance().getEmailSelector();
        this.userSelector = SelectorManager.getInstance().getUserSelector();
        this.portalSelector = SelectorManager.getInstance().getPortalSelector();
        this.contactSelector = SelectorManager.getInstance().getContactSelector();
        this.formulaEvaluator = new FormulaEvaluator(this.objectSelector);
        this.agreementSelector = SelectorManager.getInstance().getAgreementSelector();
        this.placementPremiumServiceSelector = SelectorManager.getInstance().getPlacementPremiumServiceSelector();
        this.documentationTemplateSelector = SelectorManager.getInstance().getDocumentationTemplateSelector();
        this.documentationSelector = SelectorManager.getInstance().getDocumentationSelector();
    }
    
    // // Constructor with explicit dependencies for testing
    // @TestVisible
    // private PlacementServiceManager(
    //     PlacementSelector placementSelector,
    //     DossierSelector dossierSelector,
    //     AccountSelector accountSelector,
    //     DossierItemSelector dossierItemSelector,
    //     SObjectSelector objectSelector,
    //     DossierItemApplicabilitySelector dossierItemApplicabilitySelector,
    //     FormulaEvaluator formulaEvaluator,
    //     EmailSelector emailSelector,
    //     UserSelector userSelector,
    //     PortalSelector portalSelector,
    //     AgreementSelector agreementSelector,
    //     ContactSelector contactSelector,
    //     DocumentationTemplateSelector documentationTemplateSelector,
    //     DocumentationSelector documentationSelector
    // ) {
    //     this.placementSelector = placementSelector;
    //     this.dossierSelector = dossierSelector;
    //     this.accountSelector = accountSelector;
    //     this.dossierItemSelector = dossierItemSelector;
    //     this.objectSelector = objectSelector;
    //     this.dossierItemApplicabilitySelector = dossierItemApplicabilitySelector;
    //     this.formulaEvaluator = formulaEvaluator;
    //     this.emailSelector = emailSelector;
    //     this.userSelector = userSelector;
    //     this.portalSelector = portalSelector;
    //     this.agreementSelector = agreementSelector;
    //     this.contactSelector = contactSelector;
    //     this.documentationTemplateSelector = documentationTemplateSelector;
    //     this.documentationSelector = documentationSelector;
    // }
    
    public static PlacementServiceManager getInstance() {
        if (instance == null) {
            instance = new PlacementServiceManager();
        }
        return instance;
    }
    
    // Reset for testing
    @TestVisible
    public static void resetInstance() {
        instance = null;
    }
    
    //------------------------------------------------------------------
    // Service Access Methods
    //------------------------------------------------------------------
    public DocumentationGenerationService getDocumentationGenerationService() {
        if (documentationGenerationService == null) {
            documentationGenerationService = new DocumentationGenerationService(placementSelector, documentationTemplateSelector, documentationSelector);
        }
        return documentationGenerationService;
    }

    public PlacementPremiumServicesService getPlacementPremiumServicesService() {
        if (placementPremiumServicesService == null) {
            placementPremiumServicesService = new PlacementPremiumServicesService(placementPremiumServiceSelector, placementSelector);
        }
        return placementPremiumServicesService;
    }

    public PlacementStatusService getPlacementStatusService() {
        if (placementStatusService == null) {
            placementStatusService = new PlacementStatusService(placementSelector);
        }
        return placementStatusService;
    }

    public AgreementGenerationService getAgreementGenerationService() {
        if (agreementGenerationService == null) {
            agreementGenerationService = new AgreementGenerationService(placementSelector, agreementSelector, accountSelector);
        }
        return agreementGenerationService;
    }

    public PortalActivationService getPortalActivationService() {
        if (portalActivationService == null) {
            portalActivationService = new PortalActivationService(placementSelector, accountSelector, contactSelector, userSelector, portalSelector);
        }
        return portalActivationService;
    }

    public PlacementEmailService getPlacementEmailService() {
        if (placementEmailService == null) {
            placementEmailService = new PlacementEmailService(placementSelector, emailSelector, portalSelector);
        }
        return placementEmailService;
    }

    public PlacementDossierPhaseService getPlacementDossierPhaseService() {
        if (placementDossierPhaseService == null) {
            placementDossierPhaseService = new PlacementDossierPhaseService(
                placementSelector
            );
        }
        return placementDossierPhaseService;
    }

    public DossierItemEligibilityService getDossierItemEligibilityServiceCreation() {
        if (dossierItemEligibilityServiceCreation == null) {
            dossierItemEligibilityServiceCreation = new DossierItemEligibilityService(
                dossierItemApplicabilitySelector, 
                placementSelector, 
                formulaEvaluator, 
                DossierItemEligibilityService.EVALUATION_MODE.CREATION);
        }
        return dossierItemEligibilityServiceCreation;
    }

    public DossierItemEligibilityService getDossierItemEligibilityServiceRenewal() {
        if (dossierItemEligibilityServiceRenewal == null) {
            dossierItemEligibilityServiceRenewal = new DossierItemEligibilityService(
                dossierItemApplicabilitySelector, 
                placementSelector, 
                formulaEvaluator, 
                DossierItemEligibilityService.EVALUATION_MODE.RENEWAL);
        }
        return dossierItemEligibilityServiceRenewal;
    }

    public PlacementDossierItemCollectionService getPlacementDossierItemCollectionService() {
        if (placementDossierItemCollectionService == null) {
            placementDossierItemCollectionService = new PlacementDossierItemCollectionService(dossierItemSelector, this.getDossierItemEligibilityServiceCreation());
        }
        return placementDossierItemCollectionService;
    }

    public CombinedDossierProgressService getCombinedDossierProgressService() {
        if (combinedDossierProgressService == null) {
            combinedDossierProgressService = new CombinedDossierProgressService(placementSelector, this.getPlacementDossierItemCollectionService());
        }
        return combinedDossierProgressService;
    }

    public ActiveOrFuturePlacementService getActiveOrFuturePlacementService() {
        if (activeOrFuturePlacementService == null) {
            activeOrFuturePlacementService = new ActiveOrFuturePlacementService(dossierSelector);
        }
        return activeOrFuturePlacementService;
    }

    public PlacementFieldService getPlacementFieldService() {
        if (placementFieldService == null) {
            placementFieldService = new PlacementFieldService(accountSelector, placementSelector);
        }
        return placementFieldService;
    }

    public InsuranceRequirementsService getInsuranceRequirementsService() {
        if (insuranceRequirementsService == null) {
            insuranceRequirementsService = new InsuranceRequirementsService(dossierSelector, placementSelector);
        }
        return insuranceRequirementsService;
    }

    public DossierCreationService getDossierCreationService() {
        if (dossierCreationService == null) {
            dossierCreationService = new DossierCreationService(dossierSelector, dossierPhaseInfoSelector, objectSelector);
        }
        return dossierCreationService;
    }
    
    // //------------------------------------------------------------------
    // // Selector Access Methods
    // //------------------------------------------------------------------
    // @TestVisible
    // private PlacementSelector getPlacementSelector() {
    //     return placementSelector;
    // }

    // @TestVisible
    // private DossierSelector getDossierSelector() {
    //     return dossierSelector;
    // }

    // @TestVisible
    // private AccountSelector getAccountSelector() {
    //     return accountSelector;
    // }

    // @TestVisible
    // private DossierItemSelector getDossierItemSelector() {
    //     return dossierItemSelector;
    // }

    // @TestVisible
    // private DossierItemApplicabilitySelector getDossierItemApplicabilitySelector() {
    //     return dossierItemApplicabilitySelector;
    // }

    // @TestVisible
    // private FormulaEvaluator getFormulaEvaluator() {
    //     return formulaEvaluator;
    // }

    // @TestVisible
    // private DossierPhaseInfoSelector getDossierPhaseInfoSelector() {
    //     return dossierPhaseInfoSelector;
    // }
    

}