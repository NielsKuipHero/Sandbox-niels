@isTest
public class CVControllerTest
{
	@isTest
	public static void TestCVController()
	{
		cxsrec__cxsCandidate__c can = TestDataFactory.getCandidate();
		insert can;

		Textkernel1__ImportedCandidate__c candidate = TestDataFactory.getImportedCandidate();
		candidate.Candidate__c = can.Id;
		candidate.Textkernel1__FirstName__c = 'Voornaam';
		candidate.Textkernel1__MiddleName__c = 'Tweede Naam';
		candidate.Textkernel1__LastName__c = 'Achternaam';
		candidate.Textkernel1__BirthDate__c = Date.newInstance(1990, 1, 1);
		candidate.Textkernel1__StreetName__c = 'Geert Scholtenslaan';
		candidate.Textkernel1__StreetNumber__c = '9H';
		candidate.Textkernel1__PostalCode__c = '1687 CL';
		candidate.Textkernel1__City__c = 'Wognum';
		candidate.Textkernel1__Email1__c = 'vasco.van.der.eng@hero.eu';
		candidate.Textkernel1__CurrentJob__c = 'Software Developer';
		candidate.Textkernel1__SummaryAmbitionSection__c = 'Hallo, ik ben Vasco.';
		insert candidate;

		Textkernel1__ImportedEducation__c education = new Textkernel1__ImportedEducation__c();
		education.Textkernel1__ImportedCandidate__c = candidate.Id;
		education.Textkernel1__DegreeName__c = 'Programming Mastermind';
		education.Textkernel1__Institute__c = 'MIT';
		education.Textkernel1__StartDate__c = Date.newInstance(1990, 1, 1);
		education.Textkernel1__EndDate__c = Date.newInstance(1991, 1, 1);
		insert education;

		Textkernel1__ImportedWorkExperience__c experience = new Textkernel1__ImportedWorkExperience__c();
		experience.Textkernel1__ImportedCandidate__c = candidate.Id;
		experience.Textkernel1__JobTitle__c = 'Software Developer';
		experience.Textkernel1__Organization__c = 'Hero';
		experience.Textkernel1__Description__c = 'Vrijmibo is b est mibo';
		experience.Textkernel1__StartDate__c = Date.newInstance(1991, 1, 1);
		experience.Textkernel1__EndDate__c = Date.today();
		insert experience;

		List<Textkernel1__ImportedSkill__c> skillList = new List<Textkernel1__ImportedSkill__c>();

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'IT',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'Salesforce'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Professional',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'Salesforce'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Soft',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'Salesforce'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Language',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'Dutch'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Language',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'English'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Language',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'German'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Language',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'French'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Language',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'Spanish'
		));

		skillList.add(new Textkernel1__ImportedSkill__c(
			Textkernel1__ImportedCandidate__c = candidate.Id,
			Textkernel1__TKCategory__c = 'Language',
			Textkernel1__Text__c = 'Programming',
			Textkernel1__CodeDescription__c = 'Arabic'
		));
		
		insert skillList;

		PageReference thePage = new PageReference('/apex/HeroCV');
		thePage.getParameters().put('candidate_id', can.Id);
		Test.setCurrentPage(thePage);

		Test.startTest();
		CVController controller = new CVController();
		Test.stopTest();

		System.assertEquals(candidate.Id, controller.candidate.Id, 'Candidate Id should match');
	}
}