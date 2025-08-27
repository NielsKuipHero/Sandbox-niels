%dw 2.0
output application/json
input customer application/json
input placements application/json
---

{
	'state': "active",
	'name': customer.Name,
	'customercategory': "Klanten",
	'contactpersons': placements map ((pl) -> 
	  {
		'lastname': pl.Approver_timesheets__r.LastName,
		'firstname':  pl.Approver_timesheets__r.FirstName,
		'e-mail':  pl.Approver_timesheets__r.Email,
	  }),
	'code': customer.Yoobi_organization_id__c,
  }