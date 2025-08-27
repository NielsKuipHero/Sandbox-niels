%dw 2.6
output application/json
input pl application/json

fun stripP(val) = if (!isEmpty(val) and (val as String startsWith 'P')) (val as String)[1 to -1] else val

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
	'currency': "EUR",
	'state': "active",
	'startdate': pl.Start_date__c as Date as String {format: "d-MM-u"},
	'code': stripP(pl.Business_Central_Number__c) as String default pl.Name,
	'projectcode': stripP(pl.Business_Central_Number__c) as String default pl.Name,
	'name': (
    if(isEmpty(pl.Business_Central_Number__c)) null else (stripP(pl.Business_Central_Number__c) as String ++ ' ' ++ pl.Professional__r.Name)
  ) 
  default (pl.Name ++ ' ' ++ pl.Professional__r.Name),
	'linkprojectemployee': stripR0(pl.Professional__r.Business_Central_Number__c) as String default pl.Professional__c,
	'externalapproval': {
	  'weekly': 0,
	  'reportcomment': 0,
	  'reminderdays': 2,
	  'languageCode': "nl_NL",
	  'email': pl.Approver_timesheets__r.Email
	},
	'enddate': if(pl.End_date__c != null) pl.End_date__c as Date as String {format: "d-MM-u"} else pl.Expected_end_date__c as Date as String {format: "d-MM-u"},
	'customer': {
	  'state': null,
	  'self': null,
	  'name': null,
	  'description': null,
	  'customerid': null,
	  'code': pl.Customer__r.Yoobi_organization_id__c default pl.Customer__c
	},
	'classification': "project",
	'activities': [
	  {
		'type': "time",
		'state': "active",
		'startdate': pl.Start_date__c as Date as String {format: "d-MM-u"},
		'Name': "Projecturen",
		'isbillable': 1,
		'exclude_approval': 0,
		'enddate': if(pl.End_date__c != null) pl.End_date__c as Date as String {format: "d-MM-u"} else pl.Expected_end_date__c as Date as String {format: "d-MM-u"},
		'description': stripP(pl.Business_Central_Number__c) as String ++ ' ' ++ pl.Professional__r.Name default pl.Name ++ ' ' ++ pl.Professional__r.Name,
		'budget': {
		  'timeactive': 1,
		  'numberactive': 0,
		  'costactive': 0,
		  'budgettime': 11,
		  'budgetnumber': 0,
		  'budgetcost': 0
		}
	  },
	  ({
		'state': "active",
		'Name': "Zakelijke kilometers",
		'isbillable': 1,
		'exclude_approval': 0,
		'declarationtype':"number",
		'keywords':"KM Zakelijk"
	  }) if (pl.Travel_expenses__c == true)
	]
  } 