%dw 2.5
output application/json
input payload application/json

var dutchMonths = {
    "januari": "January",
    "februari": "February",
    "maart": "March",
    "april": "April",
    "mei": "May",
    "juni": "June",
    "juli": "July",
    "augustus": "August",
    "september": "September",
    "oktober": "October",
    "november": "November",
    "december": "December"
}

fun convertDutchDate(dutchDate) =
    do {
        var parts = dutchDate splitBy " "
        var day = parts[1]
        var month = parts[2]
        var year = parts[3]
        var englishMonth = dutchMonths[month] default null
        ---
        if (englishMonth != null) 
            (day ++ " " ++ englishMonth ++ " " ++ year) as Date {format: "d MMMM yyyy"} as Date {format: "yyyy-MM-dd"} 
        else null
    }

fun convertDutchDateTime(inputt: String) = do {
    var months = {
        "januari": "01",
        "februari": "02",
        "maart": "03",
        "april": "04",
        "mei": "05",
        "juni": "06",
        "juli": "07",
        "augustus": "08",
        "september": "09",
        "oktober": "10",
        "november": "11",
        "december": "12"
    }
    var parts = inputt splitBy " "
    var day = parts[1]
    var month = months[parts[2]]
    var year = parts[3]
    var time = parts[-1]
    var datetimeString = year ++ "-" ++ month ++ "-" ++ day ++ "T" ++ time ++ ":00Z"
    var datetime = datetimeString as DateTime {format: "yyyy-MM-dd'T'HH:mm:ssX"}
    ---
    datetime - |PT2H|
}

fun convertCurrency(currencyStr) = do {
    var cleanedStr = currencyStr replace /[^\d,.-]/ with "" 
    var normalizedStr = cleanedStr replace "," with "."
    ---
    normalizedStr as Number
}

fun convertHybride(hybrideValue: String) =
    lower(hybrideValue) match {
        case "ja" -> "Hybride werken bespreekbaar"
        case "nee" -> "Onsite werken"
        else -> ''
}

fun convertDuration(duration: String, extension: String) =
    do {
        var baseDuration = duration ++ " maanden"
        var extendedDuration = if (lower(extension) == "ja") baseDuration ++ " met optie tot verlengen" else baseDuration
        ---
        extendedDuration
    }


fun handleMinicompetitie(value: String): String =
  if (isEmpty(value) or value == null) 'Geen' else value


var confidenceList = payload pluck ((value, key) -> value.confidence)
var averageConfidence = if (confidenceList != null ) avg(confidenceList) else 0.0


---
[
    {
        "opdrachtnummer__c": payload.opdrachtnummer__c.valueString default '',
        "type_aanvraag__c": payload.type_aanvraag__c.valueString default '',
        "aantal_cv_s_aan_te_bieden__c": payload.aantal_cv_s_aan_te_bieden__c.valueString as Number default '',
        "cxsrec__Account__c": '',
        "Account_Name__c": payload.cxrec__account__c.valueString default '',
        "cxsrec__job_description__c": payload.cxsrec__job_description__c.valueString default '',
        "cxsrec_Job_description_background__c": payload.achtergrond_opdracht__c.valueString default '',
        "hero_external_deadline__c": 
        (if (payload.hero_external_deadline__c.valueString != null and payload.hero_external_deadline__c.valueString != '') 
            convertDutchDateTime(payload.hero_external_deadline__c.valueString) 
        else '') default '',
        "Indienen_offertes__c": payload.hero_external_deadline__c.valueString default '',
        "behandelend_inkoper__c":'',
        "Contact_Name__c": payload.behandelend_inkoper__c.valueString default '',
        "cxsrec__job_requirements__c": payload.cxsrec__job_requirements__c.valueString default '',
        "cxsrec__job_start_date__c": (if (payload.cxsrec__job_start_date__c.valueString != null and payload.cxsrec__job_start_date__c.valueString != '') convertDutchDate(payload.cxsrec__job_start_date__c.valueString) as Date {format: "yyyy-MM-dd"} else null) default '',
        "Gewenste_startdatum__c": payload.cxsrec__job_start_date__c.valueString default '',
       "hero_duration__c": convertDuration(payload.hero_duration__c.valueString, payload.optie_op_verlenging__c.valueString),
        "cxsrec__hours_per_week__c": payload.cxsrec__hours_per_week__c.valueString as Number default '',
        "cxsrec__location__c": payload.cxsrec__location__c.valueString default '',
        "hybride__c": convertHybride(payload.hybride__c.valueString),
        "hero_indication_of_rate__c": (if (payload.hero_indication_of_rate__c.valueString != null and payload.hero_indication_of_rate__c.valueString != '') 
            convertCurrency(payload.hero_indication_of_rate__c.valueString) 
        else 0) default 0,
        "hero_indication_of_rate_text__c": payload.hero_indication_of_rate__c.valueString default '',
        "functiegroep__c": payload.functiegroep.valueString default '',
        "cxsrec__Channel_Internet__c": "false",
        "Dominant_profiel__c":  payload.kwaliteitenprofiel.valueString default '',
        "Functieschaal__c": payload.functieschaal_salarisschaal.valueString default '',
        "Postcode__c": payload.postcode_hoofdstandplaats.valueString default '',
        "Soort_minicompetitie__c": handleMinicompetitie(payload.soort_minicompetitie.valueString default ''),
        "Screeningsitems_VOG__c": payload.screeningsitems_VOG.valueString default '',
        "Name": payload.functienaam.valueString default '',
        averageConfidence: averageConfidence
    }
]
