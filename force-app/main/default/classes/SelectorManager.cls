public with sharing class SelectorManager {
    private static SelectorManager instance;

    // Dossiers
    private DossierSelector dossierSelector;
    private DossierPhaseInfoSelector dossierPhaseInfoSelector;
    private DossierItemSelector dossierItemSelector;

    // Placements
    private PlacementSelector placementSelector;

    // Accounts
    private AccountSelector accountSelector;

    // Dossier Items
    private DossierItemDefinitionSelector dossierItemDefinitionSelector;
    private DossierItemApplicabilitySelector dossierItemApplicabilitySelector;

    // SObjects
    private SObjectSelector objectSelector;

    // Emails
    private EmailSelector emailSelector;

    // Users
    private UserSelector userSelector;

    // Contacts
    private ContactSelector contactSelector;

    // Portals
    private PortalSelector portalSelector;

    // Approvals
    private ApprovalSelector approvalSelector;

    // Agreements
    private AgreementSelector agreementSelector;

    // Placement Premium Services
    private PlacementPremiumServiceSelector placementPremiumServiceSelector;

    // Documentation
    private DocumentationTemplateSelector documentationTemplateSelector;
    private DocumentationSelector documentationSelector;

    public static SelectorManager getInstance() {
        if (instance == null) {
            instance = new SelectorManager();
        }
        return instance;
    }
    
    // Getters for selectors
    public AccountSelector getAccountSelector() {
        if (this.accountSelector == null) {
            this.accountSelector = new AccountSelectorImpl();
        }
        return this.accountSelector;
    }

    public PlacementSelector getPlacementSelector() {
        if (this.placementSelector == null) {
            this.placementSelector = new PlacementSelectorImpl();
        }
        return this.placementSelector;
    }

    public DossierSelector getDossierSelector() {
        if (this.dossierSelector == null) {
            this.dossierSelector = new DossierSelectorImpl();
        }
        return this.dossierSelector;
    }

    public DossierPhaseInfoSelector getDossierPhaseInfoSelector() {
        if (this.dossierPhaseInfoSelector == null) {
            this.dossierPhaseInfoSelector = new DossierPhaseInfoSelectorImpl();
        }
        return this.dossierPhaseInfoSelector;
    }

    public DossierItemSelector getDossierItemSelector() {
        if (this.dossierItemSelector == null) {
            this.dossierItemSelector = new DossierItemSelectorImpl();
        }
        return this.dossierItemSelector;
    }

    public DossierItemDefinitionSelector getDossierItemDefinitionSelector() {
        if (this.dossierItemDefinitionSelector == null) {
            this.dossierItemDefinitionSelector = new DossierItemDefinitionSelectorImpl();
        }
        return this.dossierItemDefinitionSelector;
    }

    public DossierItemApplicabilitySelector getDossierItemApplicabilitySelector() {
        if (this.dossierItemApplicabilitySelector == null) {
            this.dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImpl();
        }
        return this.dossierItemApplicabilitySelector;
    }

    public SObjectSelector getSObjectSelector() {
        if (this.objectSelector == null) {
            this.objectSelector = new SObjectSelectorImpl();
        }
        return this.objectSelector;
    }

    public EmailSelector getEmailSelector() {
        if (this.emailSelector == null) {
            this.emailSelector = new EmailSelectorImpl();
        }
        return this.emailSelector;
    }

    public UserSelector getUserSelector() {
        if (this.userSelector == null) {
            this.userSelector = new UserSelectorImpl();
        }
        return this.userSelector;
    }

    public ContactSelector getContactSelector() {
        if (this.contactSelector == null) {
            this.contactSelector = new ContactSelectorImpl();
        }
        return this.contactSelector;
    }

    public PortalSelector getPortalSelector() {
        if (this.portalSelector == null) {
            this.portalSelector = new PortalSelectorImpl();
        }
        return this.portalSelector;
    }

    public ApprovalSelector getApprovalSelector() {
        if (this.approvalSelector == null) {
            this.approvalSelector = new ApprovalSelectorImpl();
        }
        return this.approvalSelector;
    }

    public AgreementSelector getAgreementSelector() {
        if (this.agreementSelector == null) {
            this.agreementSelector = new AgreementSelectorImpl();
        }
        return this.agreementSelector;
    }

    public PlacementPremiumServiceSelector getPlacementPremiumServiceSelector() {
        if (this.placementPremiumServiceSelector == null) {
            this.placementPremiumServiceSelector = new PlacementPremiumServiceSelectorImpl();
        }
        return this.placementPremiumServiceSelector;
    }

    public DocumentationTemplateSelector getDocumentationTemplateSelector() {
        if (this.documentationTemplateSelector == null) {
            this.documentationTemplateSelector = new DocumentationTemplateSelectorImpl();
        }
        return this.documentationTemplateSelector;
    }

    public DocumentationSelector getDocumentationSelector() {
        if (this.documentationSelector == null) {
            this.documentationSelector = new DocumentationSelectorImpl();
        }
        return this.documentationSelector;
    }

    // Setters for mock selectors
    public void setPlacementPremiumServiceSelector(PlacementPremiumServiceSelector mockSelector) {
        this.placementPremiumServiceSelector = mockSelector;
    }

    public void setAccountSelector(AccountSelector mockSelector) {
        this.accountSelector = mockSelector;
    }

    public void setPlacementSelector(PlacementSelector mockSelector) {
        this.placementSelector = mockSelector;
    }

    public void setDossierSelector(DossierSelector mockSelector) {
        this.dossierSelector = mockSelector;
    }

    public void setDossierPhaseInfoSelector(DossierPhaseInfoSelector mockSelector) {
        this.dossierPhaseInfoSelector = mockSelector;
    }

    public void setDossierItemSelector(DossierItemSelector mockSelector) {
        this.dossierItemSelector = mockSelector;
    }

    public void setDossierItemDefinitionSelector(DossierItemDefinitionSelector mockSelector) {
        this.dossierItemDefinitionSelector = mockSelector;
    }

    public void setDossierItemApplicabilitySelector(DossierItemApplicabilitySelector mockSelector) {
        this.dossierItemApplicabilitySelector = mockSelector;
    }

    public void setSObjectSelector(SObjectSelector mockSelector) {
        this.objectSelector = mockSelector;
    }

    public void setEmailSelector(EmailSelector mockSelector) {
        this.emailSelector = mockSelector;
    }

    public void setUserSelector(UserSelector mockSelector) {
        this.userSelector = mockSelector;
    }

    public void setContactSelector(ContactSelector mockSelector) {
        this.contactSelector = mockSelector;
    }

    public void setPortalSelector(PortalSelector mockSelector) {
        this.portalSelector = mockSelector;
    }

    public void setApprovalSelector(ApprovalSelector mockSelector) {
        this.approvalSelector = mockSelector;
    }

    public void setAgreementSelector(AgreementSelector mockSelector) {
        this.agreementSelector = mockSelector;
    }

    public void setDocumentationTemplateSelector(DocumentationTemplateSelector mockSelector) {
        this.documentationTemplateSelector = mockSelector;
    }

    public void setDocumentationSelector(DocumentationSelector mockSelector) {
        this.documentationSelector = mockSelector;
    }
}