public with sharing class DossierItemServiceManager {
    private static DossierItemServiceManager instance;

    // Selectors
    private DossierItemSelector dossierItemSelector;
    private DossierItemDefinitionSelector dossierItemDefinitionSelector;
    private DossierItemApplicabilitySelector dossierItemApplicabilitySelector;
    private DossierSelector dossierSelector;
    private PlacementSelector placementSelector;
    private SObjectSelector objectSelector;
    private FormulaEvaluator formulaEvaluator;
    private EmailSelector emailSelector;
    private ApprovalSelector approvalSelector;
    // Services (lazy loaded)
    private DossierItemVersionService dossierItemVersionService;
    private DossierItemStatusService dossierItemStatusService;
    private DossierItemAgreementService dossierItemAgreementService;
    private DossierItemAutomatedFieldService dossierItemAutomatedFieldService;
    private DossierItemCreationService dossierItemCreationService;
    private DossierItemEligibilityService creationEligibilityService;
    private DossierItemEligibilityService renewalEligibilityService;
    private DossierItemRenewalService dossierItemRenewalService;
    private DossierItemFullfillmentService dossierItemFullfillmentService;
    private DossierItemUiCollectionService dossierItemUiCollectionService;
    private DossierItemApprovalService dossierItemApprovalService;
    private DossierEmailService dossierEmailService;
    private EmailService emailService;
    private ApprovalService approvalService;
    
    public DossierItemServiceManager() {
        // Initialize selectors only - services will be lazy loaded
        this.dossierSelector = SelectorManager.getInstance().getDossierSelector();
        this.dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
        this.dossierItemDefinitionSelector = SelectorManager.getInstance().getDossierItemDefinitionSelector();
        this.dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImpl();
        this.placementSelector = SelectorManager.getInstance().getPlacementSelector();
        this.objectSelector = new SObjectSelectorImpl(); // TODO: don't initialize here
        this.emailSelector = SelectorManager.getInstance().getEmailSelector();
        this.approvalSelector = SelectorManager.getInstance().getApprovalSelector();
    }
    
    public static DossierItemServiceManager getInstance() {
        if (instance == null) {
            instance = new DossierItemServiceManager();
        }
        return instance;
    }

    public FormulaEvaluator getFormulaEvaluator() {
        if (this.formulaEvaluator == null) {
            this.formulaEvaluator = new FormulaEvaluator(this.objectSelector);
        }
        return this.formulaEvaluator;
    }

    public DossierItemUiCollectionService getDossierItemUiCollectionService() {
        if (this.dossierItemUiCollectionService == null) {
            this.dossierItemUiCollectionService = new DossierItemUiCollectionService(
                PlacementServiceManager.getInstance().getPlacementDossierItemCollectionService(),
                this.dossierItemSelector,
                this.placementSelector
            );
        }
        return this.dossierItemUiCollectionService;
    }

    public DossierItemVersionService getDossierItemVersionService() {
        if (this.dossierItemVersionService == null) {
            this.dossierItemVersionService = new DossierItemVersionService(this.dossierItemSelector);
        }
        return this.dossierItemVersionService;
    }

    public DossierItemStatusService getDossierItemStatusService() {
        if (this.dossierItemStatusService == null) {
            this.dossierItemStatusService = new DossierItemStatusService(this.dossierItemSelector);
        }
        return this.dossierItemStatusService;
    }

    public DossierItemAgreementService getDossierItemAgreementService() {
        if (this.dossierItemAgreementService == null) {
            this.dossierItemAgreementService = new DossierItemAgreementService(
                this.dossierItemSelector, 
                this.getDossierItemVersionService()
            );
        }
        return this.dossierItemAgreementService;
    }

    public DossierItemAutomatedFieldService getDossierItemAutomatedFieldService() {
        if (this.dossierItemAutomatedFieldService == null) {
            this.dossierItemAutomatedFieldService = new DossierItemAutomatedFieldService(
                this.dossierItemDefinitionSelector, 
                this.dossierItemSelector
            );
        }
        return this.dossierItemAutomatedFieldService;
    }

    public DossierItemCreationService getDossierItemCreationService() {
        if (this.dossierItemCreationService == null) {
            this.dossierItemCreationService = new DossierItemCreationService(
                this.dossierSelector, 
                this.dossierItemSelector, 
                this.placementSelector, 
                this.getCreationEligibilityService()
            );
        }
        return this.dossierItemCreationService;
    }

    public DossierItemEligibilityService getCreationEligibilityService() {
        if (this.creationEligibilityService == null) {
            this.creationEligibilityService = new DossierItemEligibilityService(
                this.dossierItemApplicabilitySelector, 
                this.placementSelector, 
                this.getFormulaEvaluator(), 
                DossierItemEligibilityService.EVALUATION_MODE.CREATION
            );
        }
        return this.creationEligibilityService;
    }

    public DossierItemEligibilityService getRenewalEligibilityService() {
        if (this.renewalEligibilityService == null) {
            this.renewalEligibilityService = new DossierItemEligibilityService(
                this.dossierItemApplicabilitySelector, 
                this.placementSelector, 
                this.getFormulaEvaluator(), 
                DossierItemEligibilityService.EVALUATION_MODE.RENEWAL
            );
        }
        return this.renewalEligibilityService;
    }
    
    public DossierItemRenewalService getDossierItemRenewalService() {
        if (this.dossierItemRenewalService == null) {
            this.dossierItemRenewalService = new DossierItemRenewalService(
                this.dossierItemSelector, 
                this.dossierItemApplicabilitySelector, 
                this.placementSelector, 
                this.getRenewalEligibilityService()
            );
        }
        return this.dossierItemRenewalService;
    }

    public DossierItemFullfillmentService getDossierItemFullfillmentService() {
        if (this.dossierItemFullfillmentService == null) {
            this.dossierItemFullfillmentService = new DossierItemFullfillmentService(this.dossierItemSelector);
        }
        return this.dossierItemFullfillmentService;
    }

    private ApprovalService getApprovalService() {
        if (this.approvalService == null) {
            this.approvalService = new ApprovalService(this.approvalSelector);
        }
        return this.approvalService;
    }

    private EmailService getEmailService() {
        if (this.emailService == null) {
            this.emailService = new EmailService(this.emailSelector);
        }
        return this.emailService;
    }
    

    private DossierEmailService getDossierEmailService() {
        if (this.dossierEmailService == null) {
            this.dossierEmailService = new DossierEmailService(getEmailService(), this.emailSelector);
        }
        return this.dossierEmailService;
    }
    

    public DossierItemApprovalService getDossierItemApprovalService() {
        if (this.dossierItemApprovalService == null) {
            this.dossierItemApprovalService = new DossierItemApprovalService(this.dossierItemSelector, getApprovalService(), getDossierEmailService());
        }
        return this.dossierItemApprovalService;
    }

    // Mock setters for testing
    public void setDossierItemUiCollectionService(DossierItemUiCollectionService mockService) {
        this.dossierItemUiCollectionService = mockService;
    }

    public void setDossierItemVersionService(DossierItemVersionService mockService) {
        this.dossierItemVersionService = mockService;
    }

    public void setDossierItemStatusService(DossierItemStatusService mockService) {
        this.dossierItemStatusService = mockService;
    }

    public void setDossierItemAgreementService(DossierItemAgreementService mockService) {
        this.dossierItemAgreementService = mockService;
    }

    public void setDossierItemAutomatedFieldService(DossierItemAutomatedFieldService mockService) {
        this.dossierItemAutomatedFieldService = mockService;
    }

    public void setDossierItemCreationService(DossierItemCreationService mockService) {
        this.dossierItemCreationService = mockService;
    }

    public void setCreationEligibilityService(DossierItemEligibilityService mockService) {
        this.creationEligibilityService = mockService;
    }

    public void setRenewalEligibilityService(DossierItemEligibilityService mockService) {
        this.renewalEligibilityService = mockService;
    }
    
    public void setDossierItemRenewalService(DossierItemRenewalService mockService) {
        this.dossierItemRenewalService = mockService;
    }

    public void setDossierItemFullfillmentService(DossierItemFullfillmentService mockService) {
        this.dossierItemFullfillmentService = mockService;
    }

    public void clearMockState() {
        if (dossierItemSelector instanceof DossierItemSelectorImplMock) {
            ((DossierItemSelectorImplMock)dossierItemSelector).clearState();
        }
    }
}