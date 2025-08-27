public with sharing class PlacementEmailService {
	private static final String WELCOME_EMAIL_TEMPLATE_KNOWN_PROFESSIONAL = 'Welcome_email_known_professional_1747202708299';
	private static final String WELCOME_EMAIL_TEMPLATE_KNOWN_VENDOR = 'Welcome_email_known_vendor_1747202791088';
	private static final String WELCOME_EMAIL_TEMPLATE_NEW_PROFESSIONAL = 'Welcome_email_new_professional_1747203007785';
	private static final String WELCOME_EMAIL_TEMPLATE_NEW_VENDOR = 'Welcome_email_new_vendor_1747202769665';
	private static final String ORG_WIDE_EMAIL_ADDRESS = 'contracts@hero.eu';

	@TestVisible
	private EmailService emailService;
	private PortalSelector portalSelector;
	private PlacementSelector placementSelector;
	private EmailSelector emailSelector;

	@TestVisible
	private PlacementEmailService() {}

	public PlacementEmailService(PlacementSelector placementSelector, EmailSelector emailSelector, PortalSelector portalSelector) {
		this.emailService = new EmailService(emailSelector);
		this.placementSelector = placementSelector;
		this.portalSelector = portalSelector;
	}

	public void sendWelcomeEmail(List<Placement__c> placements) {
		OrgWideEmailAddress orgWideEmail = this.emailService.getOrgWideEmail(ORG_WIDE_EMAIL_ADDRESS);
		
		List<EmailService.EmailConfiguration> configurations = getWelcomeEmailConfigurations(placements, orgWideEmail);

		this.emailService.sendEmails(configurations);
		
		List<Placement__c> placementsToUpdate = getPlacementsToUpdate(placements);
		if (!placementsToUpdate.isEmpty()) {
			this.placementSelector.updatePlacements(placementsToUpdate);
		}
	}

	@TestVisible
	private List<Placement__c> getPlacementsToUpdate(List<Placement__c> placements) {
		List<Placement__c> placementsToUpdate = new List<Placement__c>();
		
		for (Placement__c placement : placements) {
			placementsToUpdate.add(new Placement__c(Id = placement.Id, Timestamp_welcome_email_sent__c = System.now()));
		}
		
		return placementsToUpdate;
	}

	@TestVisible
	private List<EmailService.EmailConfiguration> getWelcomeEmailConfigurations(List<Placement__c> placements, OrgWideEmailAddress orgWideEmail) {
		List<EmailService.EmailConfiguration> configurations = new List<EmailService.EmailConfiguration>();
		
		Set<Id> relevantContactIds = DeveloperUtils.getIdFieldSet(placements, 'Vendor_contact__c');
		relevantContactIds.remove(null);
		Set<Id> activePortalContactIds = this.portalSelector.getActivePortalContactIdOfSelection(PortalConstants.HERO_PORTAL_SITE_NAME, relevantContactIds);

		for (Placement__c placement : placements) {
			Boolean isContactActiveInPortal = activePortalContactIds.contains(placement.Vendor_contact__c);
			String templateDeveloperName = selectTemplate(isContactActiveInPortal, placement.Placement_vendor_relation__c);
			EmailService.EmailConfiguration configuration = new EmailService.EmailConfiguration(templateDeveloperName, placement.Vendor_contact__c, placement.Id);
			configuration.setOrgWideEmail(orgWideEmail);
			configurations.add(configuration);
		}

		return configurations;
	}

	@TestVisible
	private String selectTemplate(Boolean isContactActiveInPortal, String placementRelation) {
		if (placementRelation == PlacementConstants.PLACEMENT_RELATION_INDEPENDENT_CONTRACTOR) {
			return isContactActiveInPortal ? WELCOME_EMAIL_TEMPLATE_KNOWN_PROFESSIONAL : WELCOME_EMAIL_TEMPLATE_NEW_PROFESSIONAL;
		}

		return isContactActiveInPortal ? WELCOME_EMAIL_TEMPLATE_KNOWN_VENDOR : WELCOME_EMAIL_TEMPLATE_NEW_VENDOR;
	}
}