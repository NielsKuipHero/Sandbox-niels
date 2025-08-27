%dw 2.0
input tasks application/json
output application/json

fun mapStatus(s) =
  s match {
    case "Verwijderd" -> "Deleted"
    case "Open" -> "Open"
    case "Geannuleerd" -> "Canceled"
    case "Voltooid" -> "Completed"
}
---
{
"records": 
tasks map ((item, index) -> (
    {
        attributes : {"type" : "Dossier_task__c", referenceId : item.Id},
        Status__c: mapStatus(item.Status__c),
        Contracts_Id__c: item.Id,
        Deadline__c: item.Deadline_datum__c,
        Name: item.Name,
        Task_name__c: item.Dossier_object_naam__c, // These fields are NOT of same length
        Number__c: item.Dossier_taak_nummer__c,
        Placement__c: item.Placement__r.VMS_Placement_Id__c,
        Professional__c: item.Candidate__r.VMS_id__c
    }
))
}