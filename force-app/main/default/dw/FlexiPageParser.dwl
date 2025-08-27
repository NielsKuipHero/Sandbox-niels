%dw 2.0
import firstWith from dw::core::Arrays
output application/json
input payload application/json

fun findProp(props, name) = (props firstWith ($.name == name)).value default ""

fun onOtherObject(fieldInstance) = do {
    var fieldName = fieldInstance.fieldItem replace "Record." with ""
    ---
    fieldName contains "."
}

fun isFieldRequired(fieldInstance, nonRequiredFieldNames) = do {
    var uiBehaviors = (fieldInstance.fieldInstanceProperties default [] filter $.name == "uiBehavior" map $.value)
    var fieldName = fieldInstance.fieldItem replace "Record." with ""
    ---
    if (not onOtherObject(fieldInstance))
        uiBehaviors contains "required"
    else 
        not (nonRequiredFieldNames contains fieldName)
}

fun isFieldReadOnly(fieldInstanceProperties) = do {
    var uiBehavior = (fieldInstanceProperties default [] filter $.name == "uiBehavior" map $.value)[0] default ""
    ---
    uiBehavior contains "readonly"
}

fun findNonRequiredFieldNames(flexiPageJson) = do {
    var nonRequiredSection = (flatten(flexiPageJson.flexiPageRegions flatMap $.itemInstances) 
        filter ($.componentInstance.componentName == "flexipage:fieldSection" 
                and sizeOf($.componentInstance.componentInstanceProperties filter ($.name == "label" and $.value == "Non-required")) > 0)
        default [])[0]
    var sectionId = (nonRequiredSection.componentInstance.componentInstanceProperties 
        filter ($.name == "columns"))[0].value default ""

    var columns = (flexiPageJson.flexiPageRegions
        filter ($.name == sectionId)
        default [])

    var columnIds = (flatten(columns.itemInstances..*componentInstanceProperties) 
    filter ($.name == "body")).value

    var fields = (flexiPageJson.flexiPageRegions
        filter (columnIds contains $.name)
        default [])
    
    var fieldNames = flatten(fields..*fieldItem) map ($ replace 'Record.' with '')
    ---
    fieldNames
}

fun parseFlexiPageJson(flexiPageJson) = do {
    var nonRequiredFieldNames = findNonRequiredFieldNames(flexiPageJson)

    // First pass: Collect sections and their labels as an array
    var sections = flexiPageJson.flexiPageRegions flatMap (region) -> 
        (region.itemInstances filter ($.componentInstance.componentName == "flexipage:fieldSection") 
        filter (findProp($.componentInstance.componentInstanceProperties, "label") != "Non-required")) 
        map (itemInstance) -> {
            id: findProp(itemInstance.componentInstance.componentInstanceProperties, "columns"),
            label: findProp(itemInstance.componentInstance.componentInstanceProperties, "label") default "Unnamed Section",
            columns: [],
            numCols: 0,
            visibilityRule: itemInstance.componentInstance.visibilityRule
        }
    
    // Second pass: Collect columns as an array
    var columns = flexiPageJson.flexiPageRegions flatMap (region) -> 
        region.itemInstances filter ($.componentInstance.componentName == "flexipage:column") map (itemInstance) -> {
            id: findProp(itemInstance.componentInstance.componentInstanceProperties, "body"),
            sectionId: region.name,
            fields: []
        }
    
    // Third pass: Collect fields as an array
    var fields = flexiPageJson.flexiPageRegions filter ($.'type' == "Facet") flatMap (region) -> 
        region.itemInstances filter ($.fieldInstance != null) map (itemInstance) -> {
            id: itemInstance.fieldInstance.fieldItem replace "Record." with "",
            columnId: region.name,
            isRequired: isFieldRequired(itemInstance.fieldInstance, nonRequiredFieldNames),
            isReadOnly: isFieldReadOnly(itemInstance.fieldInstance.fieldInstanceProperties),
            visibilityRule: itemInstance.fieldInstance.visibilityRule
        }
    
    // Assign fields to their columns
    var columnsWithFields = columns map (column) -> {
        id: column.id,
        sectionId: column.sectionId,
        fields: fields filter ($.columnId == column.id)
    }
    
    // Assign columns to their sections
    var sectionsWithColumns = sections map (section) -> {
        id: section.id,
        label: section.label,
        columns: (columnsWithFields filter ($.sectionId == section.id)) 
            map (column, index) -> {
                id: column.id,
                sectionId: column.sectionId,
                side: if (index == 0) "left" else "right",
                fields: column.fields
            },
        numCols: sizeOf(columnsWithFields filter ($.sectionId == section.id)),
        visibilityRule: section.visibilityRule
    }

    // Get all fields from visibility rules
    var visibilityFields = flatten([
        // Fields from section visibility rules
        flatten(sectionsWithColumns.visibilityRule..*leftValue default []),
        // Fields from field visibility rules
        flatten(fields.visibilityRule..*leftValue default [])])
        map ($ as String replace "{!Record." with "" replace "}" with "")
        distinctBy $        

    var finalResult = {
        sections: sectionsWithColumns,
        fieldsForVisibility: visibilityFields,
        regularFields: (fields map $.id) distinctBy $,
        fields: (
            // Regular field
            visibilityFields
            ++
            (fields map $.id)
        ) distinctBy $,
        sobjectType: flexiPageJson.sobjectType
    }

    ---
    finalResult
}
---
parseFlexiPageJson(payload)