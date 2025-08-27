export function getRelevantFields(parsedFieldSections) {
    let fields = [];

    Object.keys(parsedFieldSections).forEach(sectionKey => {
        let section = parsedFieldSections[sectionKey];
        if (section.visibilityRule) {
            fields.push.apply(fields, getCriteriaFields(section.visibilityRule.criteria));
        }
        Object.keys(section.columns).forEach(columnKey => {
            let column = section.columns[columnKey];
            Object.keys(column.fields).forEach(fieldKey => {
                let field = column.fields[fieldKey];
                fields.push(fieldKey);

                if (field.visibilityRule) {
                    fields.push.apply(fields, getCriteriaFields(field.visibilityRule.criteria));
                }
            });
        });
    });

    return [...new Set(fields)];
}

function getCriteriaFields(criteria) {
    let fields = [];

    criteria.forEach(criterium => {
        let leftFieldApiName = criterium.leftValue.replace('{!Record.', '').replace('}', '');
        fields.push(leftFieldApiName);
    });

    return fields;
}

export function parseFlexiPageJson(flexiPageJson) {
    // console.log('Parse flexipage json');
    const sections = {}; // Object to store sections and their fields

    // First pass: Collect sections and their labels
    flexiPageJson.flexiPageRegions.forEach(region => {
        region.itemInstances.forEach(itemInstance => {
            if (itemInstance.componentInstance && itemInstance.componentInstance.componentName === 'flexipage:fieldSection') {
                const sectionFacetId = itemInstance.componentInstance.componentInstanceProperties.find(prop => prop.name === 'columns').value;
                const sectionLabel = itemInstance.componentInstance.componentInstanceProperties.find(prop => prop.name === 'label').value || 'Unnamed Section';
                const sectionVisibilityRule = itemInstance.componentInstance.visibilityRule;
                if (!sections[sectionFacetId]) {
                    sections[sectionFacetId] = { label: sectionLabel, columns: {}, numCols: 0, visibilityRule: sectionVisibilityRule};
                }
            }
        });
    });
    // Second pass: Collect columns and assign to sections
    flexiPageJson.flexiPageRegions.forEach(region => {
        region.itemInstances.forEach(itemInstance => {
            if (itemInstance.componentInstance && itemInstance.componentInstance.componentName === 'flexipage:column') {
                const columnFacetId = itemInstance.componentInstance.componentInstanceProperties.find(prop => prop.name === 'body').value;
                const sectionFacetId = region.name;
                const side = parseInt(itemInstance.componentInstance.identifier.replace('flexipage_column', ''), 10) % 2 === 0 ? 'right' : 'left';
                if (sections[sectionFacetId]) {
                    sections[sectionFacetId].numCols++;
                    sections[sectionFacetId].columns[columnFacetId] = { side: side, fields: {} };
                }
            }
        });
    });
    // Third pass: Assign fields to columns
    flexiPageJson.flexiPageRegions.forEach(region => {
        if (region.type === 'Facet') {
            region.itemInstances.forEach(itemInstance => {
                if (itemInstance.fieldInstance) {
                    const fieldApiName = itemInstance.fieldInstance.fieldItem.replace('Record.', '');
                    const columnFacetId = region.name;
                    const sectionFacetId = Object.keys(sections).find(sectionId =>
                        Object.keys(sections[sectionId].columns).includes(columnFacetId)
                    );
                    if (sectionFacetId && sections[sectionFacetId].columns[columnFacetId]) {
                        const fieldValue = itemInstance.fieldInstance?.fieldInstanceProperties?.find(prop => prop.name === 'value')?.value || '';
                        const isVisible = true; // Initially set all fields to visible
                        const isRequired = itemInstance.fieldInstance?.fieldInstanceProperties?.find(prop => prop.name === 'uiBehavior')?.value === 'required';
                        const isReadOnly = itemInstance.fieldInstance?.fieldInstanceProperties?.find(prop => prop.name === 'uiBehavior')?.value === 'readonly';
                        const visibilityRule = itemInstance.fieldInstance?.visibilityRule;

                        let onOtherObject = false;
                        if (fieldApiName) {
                            onOtherObject = fieldApiName.includes(".");
                        }
                        sections[sectionFacetId].columns[columnFacetId].fields[fieldApiName] = {
                            value: fieldValue,
                            isVisible: isVisible,
                            isRequired: isRequired,
                            isReadOnly: isReadOnly,
                            onOtherObject: onOtherObject,
                            visibilityRule: visibilityRule // Add visibility rule to the field
                        };
                    }
                }
            });
        }
    });
    // Remove sections with no fields
    Object.keys(sections).forEach(sectionKey => {
        const section = sections[sectionKey];
        const hasFields = Object.values(section.columns).some(column => Object.keys(column.fields).length > 0);
        if (!hasFields) {
            delete sections[sectionKey];
        }
    });
    return sections;
}