import streetAddressLabel from '@salesforce/label/c.Street_address';
import countryLabel from '@salesforce/label/c.Country';
import provinceLabel from '@salesforce/label/c.Province';
import postalCodeLabel from '@salesforce/label/c.Postal_code';
import cityLabel from '@salesforce/label/c.City';
import saveLabel from '@salesforce/label/c.Save';
import cancelLabel from '@salesforce/label/c.Cancel';
 
import loadLayoutApex from '@salesforce/apex/FlexiPageConfigurationController.loadLayout';
import validateFieldValuesByObjectNameApex from '@salesforce/apex/FlexiPageController.validateFieldValuesByObjectName';
import getFieldValuesApex from '@salesforce/apex/FlexiPageController.getFieldValues';
import validateRecordsForUpdateApex from '@salesforce/apex/FlexiPageController.validateRecordsForUpdate';

import { evaluateVisibilityRule } from './visibilityCalculations';

export const labels = {
    streetAddress: streetAddressLabel,
    country: countryLabel,
    province: provinceLabel,
    postalCode: postalCodeLabel,
    city: cityLabel,
    save: saveLabel,
    cancel: cancelLabel
};

function parseAddressValues(addressValues, hasPicklistValues) {
    let parsedAddressValues = {};
    if (hasPicklistValues) {
        parsedAddressValues = {
            countryCode: addressValues.countryCode,
            provinceCode: addressValues.provinceCode
        };
    }
    else {
        parsedAddressValues = {
            country: addressValues.country,
            province: addressValues.province
        };
    }

    parsedAddressValues.postalCode = addressValues.postalCode;
    parsedAddressValues.city = addressValues.city;
    parsedAddressValues.street = addressValues.street;

    return parsedAddressValues;
}

export function cleanRecordData(recordData, fieldWrappers) {
    let cleanedRecordData = {...recordData};

    Object.keys(recordData).forEach(key => {
        if (fieldWrappers[key].isAddress) {
            if (recordData[key]?.value) {
                cleanedRecordData[key] = {
                    ...cleanedRecordData[key],
                    value: parseAddressValues(recordData[key].value, fieldWrappers[key].usePicklistValues)
                };
            }
        }
    });

    return cleanedRecordData;
}

export function processSections(sections, recordData, fieldWrappers) {
    calculateVisibility(sections, recordData);

    let processedSections = parseSections(sections, recordData, fieldWrappers);
    
    return processedSections;
}

function parseSections(sections, recordData, fieldWrappers) {
    return sections
        .map(section => parseSection(section, recordData, fieldWrappers))
        .filter(section => section !== null && section.columns.length > 0 && section.columns.some(column => column.fields.length > 0));
}

function parseSection(section, recordData, fieldWrappers) {
    const numColumns = section.numCols;
    if (!section.isVisible) return null;

    const processedColumns = parseColumns(section.columns, numColumns, recordData, fieldWrappers);
    
    if (processedColumns.length === 0) return null;

    return {
        label: section.label || 'Section',
        id: section.id,
        columns: processedColumns,
        isOpen: true,
        class: 'slds-section slds-is-open'
    };
}

function parseColumns(columns, numColumns, recordData, fieldWrappers) {
    return columns.map(column => {
        column.class = numColumns == 2 ? 'slds-col slds-size_6-of-12' : 'slds-col slds-size_12-of-12';
        const fieldsToRender = parseFields(column.fields, recordData, fieldWrappers);

        if (fieldsToRender.length === 0) return null;

        return {
            side: column.side,
            fields: fieldsToRender,
            class: `slds-col ${numColumns == 2 ? 'slds-size_1-of-2' : 'slds-size_2-of-2'}`
        };
    }).filter(column => column !== null);
}

function parseFields(fields, recordData, fieldWrappers) {
    return fields
        .filter(field => field.isVisible)
        .map(field => field.id)
        .map(fieldId => {
            const fieldData = recordData ? recordData[fieldId] ?? {} : {};
            const fieldConfig = fieldWrappers[fieldId] ?? {};
            return getField(fieldId, fieldData, fieldConfig);
        });
}

export function parseFieldsForCreate(recordData, fieldWrappers, visibleSections) {
    let newRecordData = {};

    let visibleFields = visibleSections
                        .flatMap(section => section.columns)
                        .flatMap(column => column.fields)
                        .map(field => field.fieldId);

    for (const key in recordData) {
        if (visibleFields.includes(key)) {
            const fieldConfig = fieldWrappers[key] ?? {};

            if (fieldConfig.isAddress) {
                const addressFields = addressValuesToFields(fieldConfig.usePicklistValues, key, recordData[key].value);
                newRecordData = { ...newRecordData, ...addressFields };
                delete newRecordData[key];
            } else {
                newRecordData[key] = recordData[key].value;
            }
        }
    }
    return newRecordData;
}

export function parseForMutation(recordId, objectName, recordIdsByRelationshipToBaseObject, recordData, fieldWrappers, visibleSections, changedFields) {
    let recordMap = {};
    recordMap.recordId = recordId;
    recordMap.objectName = objectName;
    recordMap.recordIdsByRelationshipToBaseObject = recordIdsByRelationshipToBaseObject;
    recordMap.changedFields = changedFields;
    recordMap.fieldValues = {};

    let visibleFields = visibleSections
                        .flatMap(section => section.columns)
                        .flatMap(column => column.fields)
                        .map(field => field.fieldId);

    for (const key in recordData) {
        if (visibleFields.includes(key) && changedFields.includes(key)) { // && updatedFields.includes(key)
            const fieldConfig = fieldWrappers[key] ?? {};
            const fieldData = recordData[key];
            const recordId = fieldData.recordId || '';
            
            // Initialize the record in our map if it doesn't exist
            
            if (fieldConfig.isAddress) {
                const addressFields = addressValuesToFields(fieldConfig.usePicklistValues, fieldConfig.objectRelativeFieldName, fieldData.value);
                
                recordMap.fieldValues[key] = {
                    recordId: recordId,
                    value: fieldData.value,
                    objectRelativeFieldName: fieldConfig.objectRelativeFieldName,
                    objectName: fieldConfig.objectName
                }
                // Add each address field to the record map
                // for (const addressKey in addressFields) {
                //     recordMap.fieldValues[key] = {
                //         recordId: recordId,
                //         value: addressFields[addressKey],
                //         objectRelativeFieldName: addressKey,
                //         objectName: fieldConfig.objectName
                //     }
                // }
            } else {
                recordMap.fieldValues[key] = {
                    recordId: recordId,
                    value: fieldData.value,
                    objectRelativeFieldName: fieldConfig.objectRelativeFieldName,
                    objectName: fieldConfig.objectName
                }
            }
        }
    }
    
    return recordMap;
}

export function parseFieldsForUpdate(recordData, fieldWrappers, visibleSections, changedFields) {
    let recordMap = {};
    let visibleFields = visibleSections
                        .flatMap(section => section.columns)
                        .flatMap(column => column.fields)
                        .map(field => field.fieldId);

    for (const key in recordData) {
        if (visibleFields.includes(key)) { //  && changedFields.includes(key) // && updatedFields.includes(key)
            const fieldConfig = fieldWrappers[key] ?? {};
            const fieldData = recordData[key];
            const recordId = fieldData.recordId || '';
            // Initialize the record in our map if it doesn't exist
            if (!recordMap[recordId]) {
                recordMap[recordId] = {};
            }
            
            if (fieldConfig.isAddress) {
                const addressFields = addressValuesToFields(fieldConfig.usePicklistValues, fieldConfig.objectRelativeFieldName, fieldData.value);
                
                // Add each address field to the record map
                for (const addressKey in addressFields) {
                    recordMap[recordId][addressKey] = addressFields[addressKey];
                }
            } else {
                recordMap[recordId][fieldConfig.objectRelativeFieldName] = fieldData.value;
            }
        }
    }
    
    return recordMap;
}

export function getValidationErrorsFromMap(validationErrorsMap) {
    let allTopLevelErrors = [];
    let allFieldErrors = [];
    
    // Process each record's validation errors in the map
    Object.keys(validationErrorsMap).forEach(recordId => {
        const recordErrors = validationErrorsMap[recordId];
        
        // Extract top-level errors for this record
        const topLevelErrors = recordErrors.filter(error => error.errorDisplayLocation === 'Top');
        allTopLevelErrors = allTopLevelErrors.concat(topLevelErrors);
        
        // Extract field-level errors for this record and add recordId to each
        const fieldErrors = recordErrors
            .filter(error => error.errorDisplayLocation === 'Field')
            .map(error => ({
                ...error,
                recordId: recordId
            }));
        allFieldErrors = allFieldErrors.concat(fieldErrors);
    });

    return {
        allTopLevelErrors: allTopLevelErrors,
        allFieldErrors: allFieldErrors
    };
}


function getField(fieldId, fieldData, fieldConfig) {
    return {
        fieldId: fieldId,
        objectRelativeFieldName: fieldConfig.objectRelativeFieldName,
        isRequired: fieldConfig.isRequired,
        isReadOnly: fieldConfig.isReadOnly,
        onOtherObject: fieldConfig.onOtherObject,
        objectName: fieldConfig.objectName || '',
        recordId: fieldData.recordId || '',
        fieldName: fieldId || '',
        isAddress: fieldConfig.isAddress,
        fieldType: fieldConfig.fieldType,
        label: fieldConfig.label,
        value: (fieldData.value == null || fieldData.value == undefined) ? '' : fieldData.value,
        hasError: false,
        addressLabel: fieldConfig.addressLabel,
        usePicklistValues: fieldConfig.usePicklistValues,
        countryPicklistValues: fieldConfig.countryPicklistValues,
        provincePicklistValues: fieldConfig.provincePicklistValues,
        classList: [],
        hasChanged: fieldData.hasChanged || false,
        oldValue: fieldData.oldValue || '',
        readAccess: fieldData.readAccess !== undefined ? fieldData.readAccess : true,
        writeAccess: fieldData.writeAccess !== undefined ? fieldData.writeAccess : true
    };
}


export function calculateVisibility(parsedSections, recordData) {
    const hasRecordData = recordData && Object.keys(recordData).length > 0;

    parsedSections.forEach(section => {
        section.isVisible = hasRecordData && section.visibilityRule && section.visibilityRule.tokens ? 
        evaluateVisibilityRule(section.visibilityRule.tokens, recordData) : 
        true;

        if (section.isVisible) {
            section.columns.forEach(column => {
                column.fields.forEach(field => {
                    field.isVisible = hasRecordData && field.visibilityRule && field.visibilityRule.tokens ? 
                        evaluateVisibilityRule(field.visibilityRule.tokens, recordData) : 
                        true;
                });
            });
        }
    });
}

export function validateFieldValuesForCreate(objectName, fieldValues) {
    return validateFieldValuesByObjectNameApex({
        objectName: objectName, 
        recordFieldValuesMap: fieldValues
    });
}

export function validateFieldValuesForUpdate(fieldValues) {
    return validateRecordsForUpdateApex({
        recordFieldValuesMap: fieldValues
    });
}
 
export function loadLayout(layoutName) {
    return loadLayoutApex({layoutName: layoutName});
}

export function validateFlexiPageTemplates(flexiPageTemplates) {
    let allValid = true;
    flexiPageTemplates.forEach(template => {
        const isValid = template.validate();
        if (!isValid) {
            allValid = false;
        }
    });

    return allValid;
}
 
export function validateEditForms(recordEditForms) {
    let allValid = true;

    recordEditForms.forEach(form => {
        const inputFields = form.querySelectorAll('lightning-input-field');
        inputFields.forEach(field => {
            if (!field.reportValidity()) {
                allValid = false;
            }
        });

        const addressFields = form.querySelectorAll('lightning-input-address');
        addressFields.forEach(addressField => {
            if (!addressField.reportValidity()) {
                allValid = false;
            }
        });
    });
 
    return allValid;
}
 
export function getAddressValues(addressValues, hasPicklistValues) {
    const address = {
        postalCode: addressValues.postalCode,
        city: addressValues.city,
        street: addressValues.street
    };

    if (hasPicklistValues) {
        address.countryCode = addressValues.country;
        address.provinceCode = addressValues.province;
    }
    else {
        address.country = addressValues.country;
        address.province = addressValues.province;
    }

    return address;
}

export function addressValuesToFields(hasPicklistValues, fieldName, addressValues) {

    let addressFields = {};

    if (fieldName.endsWith('__c')) {
        addressFields[fieldName.slice(0, -1) + (hasPicklistValues ? 'CountryCode__s' : 'Country__s')] = addressValues.country;
        addressFields[fieldName.slice(0, -1) + (hasPicklistValues ? 'StateCode__s' : 'State__s')] = addressValues.province;
        addressFields[fieldName.slice(0, -1) + 'PostalCode__s'] = addressValues.postalCode;
        addressFields[fieldName.slice(0, -1) + 'City__s'] = addressValues.city;
        addressFields[fieldName.slice(0, -1) + 'Street__s'] = addressValues.street;
    }
    else {
        let fn = fieldName.replace('Address', '');
        addressFields[fn + (hasPicklistValues ? 'CountryCode' : 'Country')] = addressValues.country;
        addressFields[fn + (hasPicklistValues ? 'StateCode' : 'State')] = addressValues.province;
        addressFields[fn + 'PostalCode'] = addressValues.postalCode;
        addressFields[fn + 'City'] = addressValues.city;
        addressFields[fn + 'Street'] = addressValues.street;
    }

    return addressFields;
}
 
export function getFieldChangeEvent(fieldId, value) {
    return new CustomEvent('fieldchange', {
        detail: {
            fieldId: fieldId,
            value: value
        },
        bubbles: true,
        composed: true
    });
}

export function handleCancelClick() {
    this.dispatchEvent(new CustomEvent('cancel'));
}

export function setErrorsOnFields(visibleSections, validationErrors) {
    let tmp = visibleSections.map(section => ({
        ...section,
        columns: section.columns.map(column => ({
            ...column,
            fields: column.fields.map(field => {
                const error = validationErrors.find(error => error.field === field.objectRelativeFieldName 
                    && (error.recordId === undefined || (error.recordId === field.recordId)));
                if (error) {
                    return {
                        ...field,
                        errorMessage: error.errorMessage,
                        hasError: true,
                        classList: [...field.classList, 'slds-has-error'],
                        class: [...field.classList, 'slds-has-error'].join(' ')
                    };
                }
                else {
                    return {
                        ...field,
                        errorMessage: null,
                        hasError: false,
                        classList: field.classList.filter(cls => cls !== 'slds-has-error'),
                        class: field.classList.filter(cls => cls !== 'slds-has-error').join(' ')
                    };
                }
            })
        }))
    }));
 
    return tmp;
}

export function toggleSection(sectionId, visibleSections) {
    return visibleSections.map(section => {
        if (section.id === sectionId) {
            const isOpen = !section.isOpen;
            return {
                ...section,
                isOpen: isOpen,
                class: `slds-section ${isOpen ? 'slds-is-open' : ''}`
            };
        }
        return section;
    });
}

export function fetchRecordData(objectName, recordId, recordIdsByRelationshipToBaseObject, fieldWrappersString) {

    let fieldConfiguration = {
        baseObjectName: objectName,
        baseRecordId: recordId,
        recordIdsByRelationshipToBaseObject: recordIdsByRelationshipToBaseObject,
        fieldConfigurationsString: fieldWrappersString
    }

    return getFieldValuesApex({fieldsConfiguration: fieldConfiguration});
}