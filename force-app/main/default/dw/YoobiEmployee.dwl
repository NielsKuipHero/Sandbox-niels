%dw 2.0
input professional application/json
input dates application/json

output application/json

fun stripR0(val) = if (!isEmpty(val) and (val as String startsWith 'R')) 
  do {
    var withoutR = (val as String)[1 to -1]
    var trimmedZeros = withoutR replace /^0+/ with ""
    ---
    if (isEmpty(trimmedZeros)) "0" else trimmedZeros
  }
  else val

---
{
	'user': {
	  // 'state': if(professional.Yoobi_deactivate_date__c != null and (professional.Yoobi_deactivate_date__c as Date <= now())) "inactive" else "active",
	  'language': "nl_NL",
	   (if (professional.Exists_in_yoobi__c == false) {
		  'name': professional.Email,
          'email': professional.Email 
      } else {})
	},
	'state': "active",
	'startregistrationdate': dates.Startdate as Date as String {format: "d-MM-u"},
	'startdate': dates.Startdate as Date as String {format: "d-MM-u"},
	'lastname': professional.LastName,
	'gender': "O",
	'firstname': professional.FirstName,
	// 'enddate': if(professional.Yoobi_deactivate_date__c != null) (professional.Yoobi_deactivate_date__c as Date as String {format: "d-MM-u"}) else if(dates.Enddate != null) ((dates.Enddate as Date + ("P30D" as Period)) as String {format: "d-MM-u"}) else null,
	'employeeid': stripR0(professional.Business_Central_Number__c) as String default professional.Id,
	'allowOverTime': if(professional.Allow_overtime_in_yoobi__c == true) "1" else "0"
}
