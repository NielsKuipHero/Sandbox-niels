@isTest
public with sharing class TextkernelTriggerTest {
	@isTest
	public static void TestAssignCandidateToImportedCandidateOnUpdate()
	{
		String email = 'vasco.van.der.eng@hero.eu';

		cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
		candidate.cxsrec__E_mail_address__c = email;
		insert candidate;

		Textkernel1__ImportedCandidate__c importedCandidate = TestDataFactory.getImportedCandidate();
		insert importedCandidate;
		
		Test.startTest();
		AntiRecursionCheck.firstRunTextKernelTrigger = true;
		importedCandidate.Textkernel1__Email1__c = email;
		update importedCandidate;
		Test.stopTest();

		//QUERY TEXTKERNEL CANDIDATE
		Textkernel1__ImportedCandidate__c updatedCandidate = [
			SELECT
				Id, Candidate__c
			FROM
				Textkernel1__ImportedCandidate__c
			WHERE
				Id = :importedCandidate.Id
		];
		
		System.assert(updatedCandidate.Candidate__c != null);
	}

	@isTest
	public static void TestAssignCandidateToImportedCandidateWithoutEmail()
	{
		String email = 'vasco.van.der.eng@hero.eu';

		cxsrec__cxsCandidate__c candidate = TestDataFactory.getCandidate();
		insert candidate;

		Textkernel1__ImportedCandidate__c importedCandidate = TestDataFactory.getImportedCandidate();
		insert importedCandidate;

		Test.startTest();
		AntiRecursionCheck.firstRunTextKernelTrigger = true;
		importedCandidate.Textkernel1__Email1__c = email;
		update importedCandidate;
		Test.stopTest();

		//QUERY TEXTKERNEL CANDIDATE
		Textkernel1__ImportedCandidate__c updatedCandidate = [
			SELECT
				Id, Textkernel1__Status__c
			FROM
				Textkernel1__ImportedCandidate__c
			WHERE
				Id = :importedCandidate.Id
		];
		
		System.assert(updatedCandidate.Textkernel1__Status__c == 'Candidate not linked');
	}
}