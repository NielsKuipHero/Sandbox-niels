%dw 2.0
input steps application/json
input professionalsByStepId application/json
output application/apex

fun DutchToEnglish(word) = word match {
	case "Ja" -> "Yes"
	case "Nee" -> "No"
	case "Onbekend" -> "Unknown"
	case "ZZP'er" -> "Independent contractor"
	case "ZZP'er aangeleverd door bureau" -> "Contractor employed at bureau"
	case "In dienst bij bureau" -> "Employed at bureau"
	else -> word
}

---

steps map (s) -> {
	Type__c: 'Interim',
	Function_professional__c: s.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Position_name__c,
	Purchase_rate__c: s.cxsrec__Job_application__r.HERO_Rental_Rate__c,
	Sales_rate__c: s.cxsrec__Job_application__r.HERO_Agreed_rate__c,
	Start_date__c: s.HERO_Start_date__c as Date {format: "yyyy-MM-dd"},
	Expected_end_date__c: s.HERO_End_date__c as Date {format: "yyyy-MM-dd"},
	Hours__c: s.cxsrec__Job_application__r.Number_of_hours_job__c,
	Notes__c: s.HERO_Other_relevant_details__c,
	Office__c: s.cxsrec__Job_application__r.Vestiging__c,
	Assignment_description__c: s.cxsrec__Job_application__r.Project_description__c,
	Application__c: s.cxsrec__Job_application__c,
	Candidate_is__c: DutchToEnglish(s.Kandidaat_is__c),
	Cost_center__c: s.Kostenplaats__c,
	Job__c: s.cxsrec__Job_application__r.cxsrec__Position__c,
	Travel_expenses_amount__c: s.Reiskosten_bedrag__c,
	Does_client_work_with_broker__c: DutchToEnglish(s.Werkt_klant_met_broker__c),
	Customer__c: s.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Account__c,
	Candidate__c: s.cxsrec__Job_application__r.cxsrec__Candidate__c,
	Travel_expenses__c: s.Reiskosten__c == 'Ja',
	Hunter__c: s.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__r.cxsrec__User__c,
	Hunter_contact__c: s.cxsrec__Job_application__r.cxsrec__Position__r.cxsrec__Recruiter__c,
	Professional__c: professionalsByStepId[s.Id].Id,
	Placement_vendor_relation__c: if (s.Placement_vendor_relation__c == null) "" else s.Placement_vendor_relation__c,
	Vendor_contact__c: if (s.Placement_vendor_relation__c == 'Independent contractor') professionalsByStepId[s.Id].Id else s.cxsrec__Job_application__r.cxsrec__Recruitment_agency_contact__c,
	Vendor__c: professionalsByStepId[s.Id].AccountId,
	Location_of_the_job__c: s.HERO_Place_location_of_the_job__c
} as Object{class: 'Placement__c'}