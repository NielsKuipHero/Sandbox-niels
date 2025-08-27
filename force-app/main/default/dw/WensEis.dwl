%dw 2.5
output application/json
input payload application/json

---
[
    {
        "application_requirements_1__c": payload.application_requirements_quality_1__c.valueString default '',
        "application_requirements_2__c": payload.application_requirements_quality_2__c.valueString default '',
        "application_requirements_3__c": payload.application_requirements_quality_3__c.valueString default '',
        "application_requirements_4__c": payload.application_requirements_quality_4__c.valueString default '',
        "application_other_1__c": payload.application_requirements_other_1__c.valueString default '',
        "application_other_2__c": payload.application_requirements_other_2__c.valueString default '',
        "application_other_3__c": payload.application_requirements_other_3__c.valueString default '',
        "application_other_4__c": payload.application_requirements_other_4__c.valueString default '',
        "application_experience_1__c": payload.application_requirements_experience_1__c.valueString default '',
        "application_experience_2__c": payload.application_requirements_experience_2__c.valueString default '',
        "application_experience_3__c": payload.application_requirements_experience_3__c.valueString default '',
        "application_experience_4__c": payload.application_requirements_experience_4__c.valueString default '',
        "application_experience_year_1__c": payload.experience_aantal_jaar_1__c.valueString as Number default null,
        "application_experience_year_2__c": payload.experience_aantal_jaar_2__c.valueString as Number default null,
        "application_experience_year_3__c": payload.experience_aantal_jaar_3__c.valueString as Number default null,
        "application_experience_year_4__c": payload.experience_aantal_jaar_4__c.valueString as Number default null,
        "wishes_additional__c": payload.wishes_additional__c.valueString default '',
        "wishes_other__c": payload.wishes_other__c.valueString default '',
        "Competenties__c": payload.wishes_competention__c.valueString default ''
    }
]
