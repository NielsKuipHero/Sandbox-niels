import { LightningElement, api, track, wire } from 'lwc';
import getFieldValues from '@salesforce/apex/FlexiPageController.getFieldValues';
import FLEXIPAGE_LAYOUTS from "@salesforce/resourceUrl/Flexipage_layouts";
import updateFieldValues from '@salesforce/apex/FlexiPageController.updateFieldValues';

export default class FlexiPage extends LightningElement {
    error = null;
    @api layoutName = null;
    @api
    get recordId() {
        return this._recordId;
    }
    set recordId(value) {
        this.dataLoaded = false;
        this._recordId = value;
        this.updateConfiguration();
    }
    @api
    get objectApiName() {
        return this._objectApiName;
    }
    set objectApiName(value) {
        this._objectApiName = value;
        this.updateConfiguration();
    }

    // used for relationship fields that are not on the same object as the main record
    // the value is a map of objectName (on field) to recordId
    // if onOtherObject is true but there is no recordId, then we will attempt
    // to find the recordId and field Values by querying the related object

    @track parsedSections = {};
    @track sections = [];
    @track fieldNamesByObjectName = null;
    @track _recordIdsByObjectName = {};
    
    @api
    get recordIdsByObjectName() {
        return this._recordIdsByObjectName;
    }
    set recordIdsByObjectName(value) {
        this._recordIdsByObjectName = value;
    }

    @track fieldsConfiguration = null;
    fieldTypes = null;
    @track recordData = {};
    @track error;

    @api readOnly=false;
    @api hideSections=false;
    @api mode = 'sections';

    asSections = false;
    asTabs = false;
    asFields = false;

    error = null;

    _dataLoaded = false;
    _configLoaded = false;

    get dataLoaded() {
        return this._dataLoaded;
    }
    set dataLoaded(value) {
        this._dataLoaded = value;
        this.updateLoadedStatus();
    }

    get configLoaded() {
        return this._configLoaded;
    }
    set configLoaded(value) {
        this._configLoaded = value;
        this.updateLoadedStatus();
    }

    connectedCallback() {
        let flexipageUrl = FLEXIPAGE_LAYOUTS + "/Layouts/" + this.layoutName + ".json";
        fetch(flexipageUrl)
            .then((response) =>{ return response.json()})
            .then((data) => {
                let tmp = JSON.parse(JSON.stringify(data));
                let sections = tmp.parsedConfig;
                let fieldWrappers = tmp.fieldWrappers;
                this.fieldTypes = tmp.fieldTypes;
                this.parseStructure(sections, fieldWrappers, this.fieldTypes);
                this.parsedSections = sections;
                this.updateConfiguration();
            })
            .catch((error) => console.error('Error loading flexipage layout: ' + error));


        if (this.mode == 'sections') {
            this.asSections = true;
        }
        else if (this.mode == 'tabs') {
            this.asTabs = true;
        }
        else if (this.mode == 'fields') {
            this.asFields = true;
        }
        else {
            console.warn('Unknown mode: ' + this.mode + ' setting mode to sections');
            this.mode = 'sections';
            this.asSections = true;
        }
    }

    updateConfiguration() {
        if (this.objectApiName && this.recordId && this.parsedSections	) {
            this.fieldsConfiguration = this.getFieldsConfiguration(this.parsedSections);
            this.configLoaded = true;
        }
    }

    updateLoadedStatus() {
        this.loaded = this._dataLoaded && this._configLoaded;
    }
    loaded = false;

    // @wire (getFlexiPageConfiguration, {objectName: '$objectApiName', layoutName: '$layoutName'})
    // wiredConfiguration({data, error}) {
    //     if (data) {
    //         let tmp = JSON.parse(JSON.stringify(data));

    //         let sections = tmp.parsedConfig;
    //         let fieldWrappers = tmp.fieldWrappers;
    //         let fieldTypes = tmp.fieldTypes;


    //         this.parseStructure(sections, fieldWrappers, fieldTypes);
    //         this.parsedSections = sections;

    //         this.fieldsConfiguration = this.getFieldsConfiguration(this.parsedSections);
    //         this.configLoaded = true;
    //     }
    //     else if (error) {
    //         console.error('error: ' + JSON.stringify(error));
    //         this.error = error;
    //         this.configLoaded = true;
    //     }
    // }

    processCriterion(criterion, fieldInfo, fieldName) {
        criterion.fieldId = fieldName;
        if (fieldInfo != null) {
            criterion.objectName = fieldInfo.objectName;
            criterion.onOtherObject = fieldInfo.onOtherObject;
            criterion.relationshipFromBaseObject = fieldInfo.relationshipFromBaseObject;
            criterion.objectRelativeFieldName = fieldInfo.objectRelativeFieldName;
        }
    }

    processField(field, fieldInfo, fieldType, fieldId) {
        field.fieldId = fieldId;
        field.fieldType = fieldType;
        field.isAddress = fieldType == 'ADDRESS';

        if (fieldInfo != null) {
            field.recordId = fieldInfo.recordId;
            field.objectName = fieldInfo.objectName;
            field.onOtherObject = fieldInfo.onOtherObject;
            field.relationshipFromBaseObject = fieldInfo.relationshipFromBaseObject;
            field.objectRelativeFieldName = fieldInfo.objectRelativeFieldName;
        }
    }

    parseStructure(sections, fieldWrappers, fieldTypes) {
        Object.keys(sections).forEach(sectionKey => {
            const section = sections[sectionKey];
            if (section.visibilityRule != null) {
                section.visibilityRule.criteria.forEach(criterion => {
                    let fieldName = criterion.leftValue.replace('{!Record.', '').replace('}', '');
                    const fieldInfo = fieldWrappers[fieldName];
                    this.processCriterion(criterion, fieldInfo, fieldName);
                });
            }
            Object.keys(section.columns).forEach(columnKey => {
                const column = section.columns[columnKey];
                Object.keys(column.fields).forEach(fieldKey => {
                    const field = column.fields[fieldKey];
                    this.processField(field, fieldWrappers[fieldKey], fieldTypes[fieldKey], fieldKey);
                    if (field.visibilityRule != null) {
                        field.visibilityRule.criteria.forEach(criterion => {
                            let fieldName = criterion.leftValue.replace('{!Record.', '').replace('}', '');
                            const fieldInfo = fieldWrappers[fieldName];
                            if (!fieldInfo) {
                                console.warn('Skipping field configuration due to missing required properties:', fieldName);
                                return;
                            }
                            this.processCriterion(criterion, fieldInfo, fieldName);
                        });
                    }
                });
            });
        });
    }

    addFieldConfigurations(fieldNamesByObjectName, relationshipFromBaseObjectByObjectName, field) {
        if (!field || !field.objectName || !field.objectRelativeFieldName) {
            console.warn('Skipping field configuration due to missing required properties:', field);
            return;
        }
        if (fieldNamesByObjectName[field.objectName] == null) {
            fieldNamesByObjectName[field.objectName] = [];
        }
        if (!fieldNamesByObjectName[field.objectName].includes(field.objectRelativeFieldName)) {
            fieldNamesByObjectName[field.objectName].push(field.objectRelativeFieldName);
        }
        if (relationshipFromBaseObjectByObjectName[field.objectName] == null) {
            relationshipFromBaseObjectByObjectName[field.objectName] = field.relationshipFromBaseObject;
        }
    }

    getFieldsConfiguration(sections) {
        let fieldsConfiguration = {};
        let fieldNamesByObjectName = {};
        let relationshipFromBaseObjectByObjectName = {};

        Object.keys(sections).forEach(sectionKey => {
            const section = sections[sectionKey];

            if (section.visibilityRule != null) {
                section.visibilityRule.criteria.forEach(criterion => {
                    this.addFieldConfigurations(
                        fieldNamesByObjectName, 
                        relationshipFromBaseObjectByObjectName, 
                        criterion
                    );
                });
            }

            Object.keys(section.columns).forEach(columnKey => {
                const column = section.columns[columnKey];
                Object.keys(column.fields).forEach(fieldKey => {
                    const field = column.fields[fieldKey];
                    this.addFieldConfigurations(
                        fieldNamesByObjectName, 
                        relationshipFromBaseObjectByObjectName, 
                        field);
                    if (field.visibilityRule != null) {
                        field.visibilityRule.criteria.forEach(criterion => {
                            this.addFieldConfigurations(
                                fieldNamesByObjectName, 
                                relationshipFromBaseObjectByObjectName, 
                                criterion
                            );
                        });
                    }
                });
            });
        });

        const initialRecordIds = {
            ...(this.recordIdsByObjectName || {}),
        };

        // Only add the base object record ID if both objectApiName and recordId are present
        if (this.objectApiName && this.recordId) {
            if (!this.recordId) {
                console.error('recordId is required');
            }
            initialRecordIds[this.objectApiName] = this.recordId;
        }

        if (!this.objectApiName) {
            console.warn('objectApiName is required');
        }
        if (!this.recordId) {
            console.warn('recordId is required');
        }
        
        fieldsConfiguration.fieldNamesByObjectName = fieldNamesByObjectName;
        fieldsConfiguration.relationshipFromBaseObjectByObjectName = relationshipFromBaseObjectByObjectName;
        fieldsConfiguration.baseObjectName = this.objectApiName;
        fieldsConfiguration.recordIdsByObjectName = initialRecordIds;
        fieldsConfiguration.fieldTypes = this.fieldTypes;
        this.recordIdsByObjectName = initialRecordIds;
        
        return fieldsConfiguration;
    }

    @wire (getFieldValues, {fieldsConfiguration: '$fieldsConfiguration'})
    wiredFieldValues({data, error}) {
        if (data) {
            this.recordData = JSON.parse(JSON.stringify(data));
            this.calculateVisibility(this.parsedSections, this.recordData);
            // Add validation before processing sections
            if (this.parsedSections && Object.keys(this.parsedSections).length > 0) {
                this.sections = this.processSections(this.parsedSections, this.recordData);
                this.dataLoaded = true;
            } else {
                console.error('No valid sections found in parsedSections');
            }
        }
        else if (error) {
            console.error('error: ' + JSON.stringify(error));
            this.error = error;
        }
    }

    calculateVisibility(parsedSections, recordData) {
        Object.keys(parsedSections).forEach(sectionKey => {
            const section = parsedSections[sectionKey];
            section.isVisible = this.evaluateVisibilityRule(section.visibilityRule, recordData);
            if (section.isVisible) {
                Object.keys(section.columns).forEach(columnKey => {
                    const column = section.columns[columnKey];
                    Object.keys(column.fields).forEach(fieldKey => {
                        const field = column.fields[fieldKey];
                        if (field.visibilityRule) {
                            field.isVisible = this.evaluateVisibilityRule(field.visibilityRule, recordData);
                        } else {
                            field.isVisible = true;
                        }
                    });
                });
            }
        });
    }

    handleDismiss() {
        this.error = null;
    }

    /* {"criteria":
        [
            {"rightValue":"Vendor",
            "operator":"EQUAL",
            "leftValue":"{!Record.Dossier__r.Type__c}"
            },
            {"rightValue":"Vendor",
            "operator":"EQUAL",
            "leftValue":"{!Record.Dossier__r.Type__c}"
            }
        ],
        "booleanFilter":"(1 AND 2)"
    } */

    evaluateVisibilityRule(visibilityRule, recordData) {
        if (!visibilityRule || !visibilityRule.criteria) {
            return true;
        }
        const results = visibilityRule.criteria.map(criterion => {
            const leftFieldApiName = criterion.fieldId;//leftValue.replace('{!Record.', '').replace('}', '');
            const fieldData = recordData[leftFieldApiName];

            if (!fieldData) {
                return false;
            }
            const leftValue = fieldData.value;
            const rightValue = criterion.rightValue;
            let conditionMet = false;
    
            if (leftValue === undefined) {
                return false;
            }
    
            try {
                switch (criterion.operator) {
                    case 'CONTAINS':
                        conditionMet = typeof leftValue === 'string' && leftValue.includes(rightValue);
                        break;
                    case 'EQUAL':
                        conditionMet = leftValue.toString() == rightValue;
                        break;
                    case 'NE':
                        conditionMet = leftValue.toString() != rightValue;
                        break;
                    default:
                        console.error('operator not recognized: ' + criterion.operator);
                        conditionMet = false;
                }
                    
            } catch (e) {
                console.error('error: ' + JSON.stringify(e));
                conditionMet = false;
            }
    
            return conditionMet;
        });

        let isVisible = true;
        const booleanFilter = visibilityRule.booleanFilter ? visibilityRule.booleanFilter.toUpperCase() : 'AND';
        if (booleanFilter.includes('AND')) {
            isVisible = results.every(result => result);
        } else if (booleanFilter.includes('OR')) {
            isVisible = results.some(result => result);
        }
        return isVisible;
    }

    processSections(parsedSections, recordData) {
        let processedSections = [];
        Object.keys(parsedSections).forEach(sectionKey => {
            const section = parsedSections[sectionKey];
            const numColumns = section.numCols;
            if (section.isVisible) {
                let processedColumns = [];
                Object.keys(section.columns).forEach(columnKey => {
                    const column = section.columns[columnKey];
                    const visibleFields = Object.keys(column.fields).filter(
                    fieldId => column.fields[fieldId].isVisible
                );

                const fieldsToRender = visibleFields.map(fieldId => {
                    const fieldData = recordData[fieldId] || {};
                    const fieldConfig = column.fields[fieldId] || {};
                    
                    return {
                            fieldId: fieldId,
                            objectRelativeFieldName: fieldConfig.objectRelativeFieldName,
                            isRequired: fieldConfig.isRequired,
                            isReadOnly: fieldConfig.isReadOnly,
                            onOtherObject: fieldConfig.onOtherObject,
                            objectName: fieldData.objectName || '',
                            recordId: fieldData.recordId || '', // TODO: this is not the correct recordId, it is the recordId of the main record
                            fieldName: fieldConfig.fieldName || '',
                            isAddress: fieldConfig.isAddress,
                            value: (fieldData.value == null || fieldData.value == undefined) ? '' : fieldData.value,
                            hasError: false,
                            addressLabel: fieldData.addressLabel,
                            usePicklistValues: fieldData.usePicklistValues,
                            countryPicklistValues: fieldData.countryPicklistValues,
                            provincePicklistValues: fieldData.provincePicklistValues
                        };
                    });
                    if (fieldsToRender.length > 0) {
                        const classes = `slds-col ${numColumns == 2 ? 'slds-size_1-of-2' : 'slds-size_2-of-2'}`;
                        processedColumns.push({
                            side: column.side,
                            fields: fieldsToRender,
                            class: classes
                        });
                    }
                });
                if (processedColumns.length > 0) {
                    processedSections.push({
                        sectionName: section.label || 'Section',
                        sectionId: sectionKey,
                        columns: processedColumns,
                        isOpen: true,
                        class: 'slds-section slds-is-open'
                    });
                }
            }
        });

        return processedSections;
    }

    toggleSection(event) {
        const sectionName = event.target.dataset.name;
        this.sections = this.sections.map(section => {
            if (section.sectionName === sectionName) {
                const isOpen = !section.isOpen;
                return {
                    ...section,
                    isOpen,
                    class: `slds-section ${isOpen ? 'slds-is-open' : ''}`
                };
            }
            return section;
        });
    }

    handleFieldChange(event) {
        let fieldId = event.detail.fieldId;
        let value = event.detail.value;
        let recordId = event.detail.recordId;
        let sectionId = event.detail.sectionId;
        let newObj = {...this.recordData[fieldId]};
        newObj.value = value;

        this.recordData = { ...this.recordData, [fieldId]: newObj };
        this.calculateVisibility(this.parsedSections, this.recordData);
        this.sections = this.processSections(this.parsedSections, this.recordData);
    }

    validate(fieldDisplayTemplates) {
        let allValid = true;

        fieldDisplayTemplates.forEach(fieldDisplayTemplate => {
            if (!fieldDisplayTemplate.validate()) {
                allValid = false;
            }
        });

        return allValid;
    }

    collectValues(fieldDisplayTemplates) {
        let collectedValues = {};
        fieldDisplayTemplates.forEach(fieldDisplayTemplate => {
            const values = fieldDisplayTemplate.collectValues();
            Object.keys(values).forEach(key => {
                collectedValues[key] = values[key];
            });
        });

        Object.keys(collectedValues).forEach(recordId => {
            Object.keys(collectedValues[recordId]).forEach(fieldId => {
                if (collectedValues[recordId][fieldId] === null || collectedValues[recordId][fieldId] === undefined) {
                    delete collectedValues[recordId][fieldId];
                }
            });
            if (Object.keys(collectedValues[recordId]).length === 0) {
                delete collectedValues[recordId];
            }
        });

        return collectedValues;
    }

    @api save() {
        const fieldDisplayTemplates = this.template.querySelectorAll('c-flexi-page-field-display-template');
        let allValid = this.validate(fieldDisplayTemplates);
        if (!allValid) {
            return false;
        }

        let collectedValues = this.collectValues(fieldDisplayTemplates);
        return updateFieldValues({recordFieldValuesMap: collectedValues})
        .then(result => {
            if (!result.success) {
                this.error = result.message;
                console.error('updateFieldValues error:', JSON.stringify(result));
                this.setErrorOnFields(result.fields, result.recordId);
                return false;
            }
            else {
                this.error = null;
                return true;
            }
        })
        .catch(error => {
            console.error('updateFieldValues error:', JSON.stringify(error));
            return false;
        });
    }

    setErrorOnFields(fields, recordId) {
        let tmp = JSON.parse(JSON.stringify(this.sections));
        tmp.forEach(section => {
            section.columns.forEach(column => {
                column.fields.forEach(field => {
                    for (const fieldName of fields) {
                        if (field.recordId == recordId && field.objectRelativeFieldName == fieldName) {
                            field.class = 'slds-has-error';
                        }
                    }
                });
            });
        });
        this.sections = tmp;
    }
}