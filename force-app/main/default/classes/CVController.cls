public with sharing class CVController
{
	public Textkernel1__ImportedCandidate__c candidate{get;set;}
	public List<Textkernel1__ImportedEducation__c> education{get;set;}
	public List<Textkernel1__ImportedWorkExperience__c> experience{get;set;}
	public List<AggregateResult> allSkillsAggregate{get;set;}
	public List<String> skillsIT{get;set;}
	public List<String> skillsProfessional{get;set;}
	public List<String> skillsLanguage{get;set;}
	public List<String> skillsSoft{get;set;}
	public List<SkillList> skillLists{get;set;}
	
	public List<List<String>> skillsITGrouped3PerRow{get;set;}
	public List<List<String>> skillsProfessionalGrouped3PerRow{get;set;}
	public List<List<String>> skillsLanguageGrouped3PerRow{get;set;}
	public List<List<String>> skillsSoftGrouped3PerRow{get;set;}

	// public List<List<String>> skillsITGroupedPer3Columns{get;set;}
	// public List<List<String>> skillsProfessionalGroupedPer3Columns{get;set;}
	// public List<List<String>> skillsLanguageGroupedPer3Columns{get;set;}
	// public List<List<String>> skillsSoftGroupedPer3Columns{get;set;}

	public List<SkillList> groupedSkillLists{get;set;}
	public String blankCell{get;set;}

	public CVController(){
		// https://heroint--herotest--c.sandbox.vf.force.com/apex/HeroCV?candidate_id=a0AAZ000003YCcz2AG

		blankCell = blankCell();
		
		String candidateId = ApexPages.currentPage().getParameters().get('candidate_id');
		String importedCandidateId = ApexPages.currentPage().getParameters().get('tic_id');

		skillsIT = new List<String>();
		skillsProfessional = new List<String>();
		skillsLanguage = new List<String>();
		skillsSoft = new List<String>();

		getCandidate(candidateId, importedCandidateId);

		if(candidate != null){
			User recruiter = getRecruiter();

			if(candidate.Textkernel1__SummaryAmbitionSection__c != null && candidate.Textkernel1__SummaryAmbitionSection__c != ''){
				candidate.Textkernel1__SummaryAmbitionSection__c = candidate.Textkernel1__SummaryAmbitionSection__c.replaceFirst('(?i)Persoonsprofiel\\s*', '');
				candidate.Textkernel1__SummaryAmbitionSection__c = candidate.Textkernel1__SummaryAmbitionSection__c.replaceFirst('(?i)Profiel\\s*', '');
				candidate.Textkernel1__SummaryAmbitionSection__c = candidate.Textkernel1__SummaryAmbitionSection__c.replaceFirst('(?i)Omschrijving\\s*', '');
				candidate.Textkernel1__SummaryAmbitionSection__c = candidate.Textkernel1__SummaryAmbitionSection__c.replaceAll('\r\n', '<br/>');
				candidate.Textkernel1__SummaryAmbitionSection__c = candidate.Textkernel1__SummaryAmbitionSection__c.replaceAll('\n', ' <br/>');
				candidate.Textkernel1__SummaryAmbitionSection__c = formatList(candidate.Textkernel1__SummaryAmbitionSection__c);
			}

			education = [
				SELECT Textkernel1__DegreeName__c, Textkernel1__Institute__c, OrderBy__c, Text_to_place_in_CV__c
				FROM Textkernel1__ImportedEducation__c
				WHERE Textkernel1__ImportedCandidate__c = :candidate.Id
				ORDER BY OrderBy__c DESC
			];

			// Old formula
			// IF(
			// 	AND(
			// 		NOT(ISNULL(Textkernel1__StartDate__c)), 
			// 		NOT(ISNULL(Textkernel1__EndDate__c))
			// 	), 
			// 	TEXT(YEAR(Textkernel1__EndDate__c)) &  TEXT(MONTH(Textkernel1__EndDate__c))  , 
			// 	IF(
			// 		NOT(ISNULL(Textkernel1__EndDate__c)),
			// 		TEXT(YEAR(Textkernel1__EndDate__c )) &  TEXT(MONTH(Textkernel1__EndDate__c)),
			// 		IF(
			// 			NOT(ISNULL(Textkernel1__StartDate__c)),
			// 			TEXT(YEAR(Textkernel1__StartDate__c)) &  TEXT(MONTH(Textkernel1__StartDate__c)),
			// 			"Z"
			// 		)
			// 	)
			// )

			experience = [
				SELECT Textkernel1__JobTitle__c, Textkernel1__Organization__c, Textkernel1__Description__c, OrderBy__c, Text_to_place_in_CV__c
				FROM Textkernel1__ImportedWorkExperience__c
				WHERE Textkernel1__ImportedCandidate__c = :candidate.Id
				ORDER BY OrderBy__c DESC
			];

			allSkillsAggregate = [
				SELECT Textkernel1__CodeDescription__c, COUNT(Textkernel1__CodeID__c) countCode,Textkernel1__ISOCode__c, Textkernel1__ProficiencyCode__c, Textkernel1__ProficiencyLevel__c, Textkernel1__TKCategory__c, SUM(Textkernel1__YearsExperience__c) yearsExp 
				FROM Textkernel1__ImportedSkill__c 
				WHERE Textkernel1__ImportedCandidate__c = :candidate.Id 
				GROUP BY Textkernel1__CodeDescription__c, Textkernel1__ISOCode__c, Textkernel1__ProficiencyCode__c, Textkernel1__ProficiencyLevel__c, Textkernel1__TKCategory__c 
				ORDER BY Textkernel1__TKCategory__c DESC
			];
			
			for(Textkernel1__ImportedWorkExperience__c experienceItem : experience){
				String description = experienceItem.Textkernel1__Description__c;

				// Old code that used to work
				if(description != null){
					// description = description.replaceAll('\r\n\r\n', '<p style=\'line-height:normal\'><span style=\'font-size: 10pt; font-family: "Arial",sans-serif;\'>&nbsp;</span></p>');
					// description = description.replaceAll('\n\n', '<p style=\'line-height:normal\'><span style=\'font-size: 10pt; font-family: "Arial",sans-serif;\'>&nbsp;</span></p>');
					description = description.replaceAll('\r\n', ' <br/>');
					description = description.replaceAll('\n', ' <br/>');
					description = formatList(description);
					experienceItem.Textkernel1__Description__c = description;
				}
			}

			for (AggregateResult result : allSkillsAggregate) {
				String category = String.valueOf(result.get('Textkernel1__TKCategory__c'));
				
				switch on category{
					when 'IT' {
						if(result.get('Textkernel1__CodeDescription__c') != null){
							skillsIT.add(String.valueOf(result.get('Textkernel1__CodeDescription__c')));
						}
					}
					when 'Professional' {
						if(result.get('Textkernel1__CodeDescription__c') != null){
							skillsProfessional.add(String.valueOf(result.get('Textkernel1__CodeDescription__c')));
						}
					}
					when 'Soft' {
						if(result.get('Textkernel1__CodeDescription__c') != null){
							skillsSoft.add(String.valueOf(result.get('Textkernel1__CodeDescription__c')));
						}
					}
					when 'Language' {
						if(result.get('Textkernel1__CodeDescription__c') != null){
							String language = String.valueOf(result.get('Textkernel1__CodeDescription__c'));
							
							switch on language{
								when 'Dutch'{
									skillsLanguage.add('Nederlands');
								}
								when 'English'{
									skillsLanguage.add('Engels');
								}
								when 'German'{
									skillsLanguage.add('Duits');
								}
								when 'French'{
									skillsLanguage.add('Frans');
								}
								when 'Spanish'{
									skillsLanguage.add('Spaans');
								}
								when 'Arabic'{
									skillsLanguage.add('Arabisch');
								}
								when 'Chinese'{
									skillsLanguage.add('Chinees');
								}
							}
						}
					}
				}
			}

			// List<List<Object>> listOfLists = new List<List<Object>>{skillsIT, skillsProfessional, skillsSoft};

			// Integer highestListTotal = getLargestListSize(listOfLists);

			// List<SkillList> skillListsTemp = new List<SkillList>();

			// for(Integer i = 0; i < highestListTotal; i++) {
			// 	SkillList skillList = new SkillList();

			// 	skillList.IT = i < skillsIT.size() ? skillsIT[i] : blankCell();
			// 	skillList.Professional = i < skillsProfessional.size() ? skillsProfessional[i] : blankCell();
			// 	skillList.Soft = i < skillsSoft.size() ? skillsSoft[i] : blankCell();

			// 	skillListsTemp.add(skillList);
			// }

			skillsITGrouped3PerRow = groupStrings3PerRow(skillsIT);
			skillsProfessionalGrouped3PerRow = groupStrings3PerRow(skillsProfessional);
			skillsSoftGrouped3PerRow = groupStrings3PerRow(skillsSoft);
			skillsLanguageGrouped3PerRow = groupStrings3PerRow(skillsLanguage);
		}
	}

	public void getCandidate(String candidateId, String importedCandidateId){
		if (candidateId != null || importedCandidateId != null) {
			String query = 'SELECT Id, Name, Fancy_Name__c, '
				+ 'Textkernel1__LastName__c, Fancy_Birthdate__c, Fancy_Address__c, Textkernel1__PostalCode__c, Textkernel1__City__c, '
				+ 'Textkernel1__Email1__c, Textkernel1__CurrentJob__c, Textkernel1__SummaryAmbitionSection__c, Candidate__c '
				+ 'FROM Textkernel1__ImportedCandidate__c ';

			if(candidateId != null){
				query += 'WHERE Candidate__c = :candidateId ';
			}else if(importedCandidateId != null){
				query += 'WHERE Id = :importedCandidateId ';
			}
			
			query += 'ORDER BY CreatedDate DESC Limit 1';

			candidate = Database.query(query);
		}
	}

	public static User getRecruiter(){
		return [
			SELECT Id, Name, MobilePhone, Phone, Email
			FROM User
			WHERE Id = :UserInfo.getUserId()
		];
	}

	public static String formatList(String text){
		String[] lines = text.split('<br/>');
		String listTypeRegex = '(\\s)*(\\*|-|\\+|>|\\?)'; // Regex to match list item indicators
		Pattern listPattern = Pattern.compile(listTypeRegex);
		Pattern capitalLetterPattern = Pattern.compile('^[A-Z]'); // Regex to check for a capital letter

		System.debug('text before parsing');
		System.debug(JSON.serialize(text));

		text = '';
		Boolean isListActive = false;
		String previousLine = null;

		for (String line : lines) {
			Matcher listMatcher = listPattern.matcher(line);
			Matcher capitalLetterMatcher = capitalLetterPattern.matcher(line);
			
			if (listMatcher.lookingAt()) {
				// Close previous list item if needed
				if (previousLine != null) {
					text += previousLine + '</li>';
					previousLine = null;
				}
				
				// Start a new list item
				// line = line.replaceFirst(listTypeRegex + ' ', '<li>') + line.substring(listMatcher.end());
				line = line.replaceFirst(listTypeRegex + ' ', '<li>');
				previousLine = line;
				
				if (!isListActive) {
					// If it's the beginning of a list, prepend <ul>
					previousLine = '<ul>' + previousLine;
					isListActive = true;
				}
			} else if (previousLine != null && !capitalLetterMatcher.find()) {
				// Append the line to the previous list item, not starting with a capital letter
				previousLine += line;
			} else {
				// If it is not a continuation, complete the previous list item if it exists
				if (previousLine != null) {
					text += previousLine + '</li>';
					previousLine = null;
				}

				if(isListActive){
					isListActive = false;
					line = '</ul>' + line;
				}
				
				// Not a list item
				text += line;
			}
		}

		// Close the list and the last item if the text ends in a list
		if (previousLine != null) {
			text += previousLine;
			if (isListActive) {
				text += '</li></ul>';
			}
		} else if (isListActive) {
			text += '</ul>';
		}

		System.debug('text after parsing');
		System.debug(JSON.serialize(text));

		return text;
	}

	public static Integer getLargestListSize(List<List<Object>> listOfLists) {
        Integer maxSize = 0;

        for (List<Object> objectList : listOfLists) {
            if (!objectList.isEmpty()) {
                Integer currentSize = objectList.size();
                maxSize = Math.max(maxSize, currentSize);
            }
        }

        return maxSize;
    }

	public static List<List<String>> groupStrings3PerRow(List<String> stringListSrc) {
		// Initialize the list that will hold the groups of strings
		List<List<String>> groupedStrings = new List<List<String>>();
		
		// Initialize a temporary list to hold the current group of strings
		List<String> currentGroup = new List<String>();

		for (Integer i = 0; i < stringListSrc.size(); i++) {
			// Add the current string to the temporary group
			currentGroup.add(stringListSrc[i]);
			
			// Check if the group has reached 3 strings or if it’s the last item in the source list
			if (currentGroup.size() == 3 || i == stringListSrc.size() - 1) {
				// If the last group has fewer than 3 items, fill it with blank cells
				while (currentGroup.size() < 3) {
					currentGroup.add(blankCell());
				}

				// Add the current group to the list of grouped strings
				groupedStrings.add(currentGroup);
				// Start a new group for the next set of strings
				currentGroup = new List<String>();
			}
		}
		
		return groupedStrings;
	}

	// Humand code here. AI optimized above
	// public static List<List<String>> groupStrings3PerRow(List<String> stringListSrc) {
	// 	List<List<String>> groupedStrings = new List<List<String>>();
	// 	List<String> stringList = new List<String>();
	// 	Integer counter = 0;
		
	// 	for(Integer i = 0; i < stringListSrc.size(); i++) {
	// 		// If counter is less than 3, add to stringList
	// 		// Else, close that list and create a new one
			
	// 		if(counter < 3) {
	// 			stringList.add(stringListSrc[i]);
	// 			counter++;
	// 		}

	// 		if(counter == 3) {
	// 			groupedStrings.add(stringList);

	// 			if(i != stringListSrc.size() - 1) {
	// 				stringList = new List<String>();
	// 				stringList.add(stringListSrc[i]);
	// 				counter = 1;
	// 			}
	// 		}

	// 		if(i == stringListSrc.size() - 1 && counter < 3) {
	// 			// Check how many empty places are left in the row and fill them
	// 			// Otherwise you will have borderless cells in the word file and that looks weird
	// 			Integer cellsToAdd = 3 - counter;

	// 			if(cellsToAdd > 0) {
	// 				for(Integer j = 0; j < cellsToAdd; j++) {
	// 					stringList.add(blankCell());
	// 				}
	// 			}

	// 			groupedStrings.add(stringList);
	// 		}
	// 	}

    //     return groupedStrings;
    // }

	public static String blankCell() {
		return '<span style=\'font-size: 10pt; font-family: "Arial",sans-serif;\'>&nbsp;</span>';
	}

	// public static List<List<String>> groupStringsPer3Columns(List<String> stringListSrc) {
	// 	List<List<String>> groupedStrings = new List<List<String>>();
	// 	List<String> stringList = new List<String>();
	// 	Integer counter = 0;
		
	// 	for(Integer i = 0; i < stringListSrc.size(); i++) {
	// 		// If counter is less than 3, add to stringList
	// 		// Else, close that list and create a new one
	// 		if(counter < 3) {
	// 			stringList.add(stringListSrc[i]);
	// 			counter++;
	// 		} else {
	// 			groupedStrings.add(stringList);
	// 			stringList = new List<String>();
	// 			counter = 0;
	// 		}

	// 		if(i == stringListSrc.size() && counter < 3) {
	// 			groupedStrings.add(stringList);
	// 		}
	// 	}

    //     return groupedStrings;
    // }
	
	public class SkillList {
		public String IT {get;set;}
		public String Professional {get;set;}
		public String Soft {get;set;}
	}

	// Old sorting:
	// IF(
	// 	AND(
	// 		NOT(ISNULL(Textkernel1__StartDate__c)),
	// 		ISNULL(Textkernel1__EndDate__c)
	// 	),
	// 	"B" & TEXT(Textkernel1__StartDate__c),
	// 	IF(
	// 		AND(
	// 			ISNULL(Textkernel1__StartDate__c),
	// 			ISNULL(Textkernel1__EndDate__c)
	// 		),
	// 		"C",
	// 		"A" & TEXT(Textkernel1__EndDate__c) & TEXT(Textkernel1__StartDate__c)
	// 	)
	// )


	// TODO
	/*
		Piece of code to detect if candidate you're trying to parse CV for should be a Defensie CV or not
		Maybe for later use because it's not dynamic right now but instead 2 buttons: 1 for generic CV and 1 for Defensie
	*/
	// public static Boolean checkIfDefensie(){
	// 	Boolean isDefensie = false;

	// 	if(candidate.Candidate__c != null){
	// 		// Only get job applications that are not finished by filtering out any status starting with 8 and 9
	// 		Set<String> statusStartsWith = new Set<String>{'8%','9%'};

	// 		// Get all job applications which are active and have the account 'Ministerie of Defensie'
	// 		List<cxsrec__cxsJob_application__c> jobApplicationList = [
	// 			SELECT Id, cxsrec__Candidate__c, cxsrec__Position__r.cxsrec__Account__c, cxsrec__Status__c
	// 			FROM cxsrec__cxsJob_application__c
	// 			WHERE cxsrec__Candidate__c = :candidate.Candidate__c
	// 			AND cxsrec__Position__r.cxsrec__Account__c = :Label.defensieID
	// 			AND (NOT cxsrec__Status__c LIKE :statusStartsWith)
	// 		];

	// 		Map<Id, cxsrec__cxsJob_application__c> jobApplications = new Map<Id, cxsrec__cxsJob_application__c>();

	// 		// Group jobApplicationList per candidate id
	// 		for(cxsrec__cxsJob_application__c jobApplication : jobApplicationList) {
	// 			jobApplications.put(jobApplication.cxsrec__Candidate__c, jobApplication);
	// 		}

	// 		// Check if jobApplications contains the candidate ID. If it does, it is a resume for Defensie
	// 		isDefensie = jobApplications.containsKey(candidate.Candidate__c);
	// 	}
	// }

	// @AuraEnabled(cacheable=true)
	// public static List<cxsrec__cxsCandidate__c> getCandidateEmail(String candidateId) {
	// 	// System.debug(candidateId);

	// 	// return 'dicky_derooij@hotmail.nl';

	// 	return [
	// 		SELECT
	// 			cxsrec__E_mail_address__c
	// 		FROM
	// 			cxsrec__cxsCandidate__c
	// 		WHERE
	// 			Id = :candidateId
	// 		LIMIT 1
	// 	];
	// }






	// // Replace newlines with line breaks for HTML layout v1.0
	// description = description.replaceAll('\r\n', '<br/>');

	// // The regex pattern matches *, -, +, > followed by text until the next <br/>
	// // Note: Apex does not support groups within [] character classes so we can't negate a group like <br/>
	// // It will be simpler to split and reconstruct the description
	// String[] lines = description.split('<br/>');
	// String listTypeRegex = '(\\*|-|\\+|>)'; // Regex to match list item indicators
	// Pattern listPattern = Pattern.compile(listTypeRegex);
	
	// description = '';
	// Boolean isListActive = false;

	// for (String line : lines) {
	// 	Matcher listMatcher = listPattern.matcher(line);
	// 	if (listMatcher.lookingAt()) {
	// 		// If the line starts with a list indicator, replace it with <li></li>
	// 		line = line.replaceFirst(listTypeRegex+' ', '<li>') + '</li>';
			
	// 		if (!isListActive) {
	// 			// If it's the beginning of a list, prepend <ul>
	// 			line = '<ul>' + line;
	// 			isListActive = true;
	// 		}
	// 	} else if (isListActive) {
	// 		// If it's the end of a list, append </ul>
	// 		description += '</ul>';
	// 		isListActive = false;
	// 	}
		
	// 	description += line;
	// }

	// experienceItem.Textkernel1__Description__c = description;
}