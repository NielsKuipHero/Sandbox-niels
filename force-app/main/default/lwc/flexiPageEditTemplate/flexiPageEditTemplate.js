import { LightningElement, api } from 'lwc';
import { validateEditForms, labels, getFieldChangeEvent, getAddressValues } from 'c/flexiPageUtility';

export default class FlexiPageEditTemplate extends LightningElement {
    _section;
    _processedSection;
    
    @api
    get section() {
        return this._section;
    }
    
    set section(value) {
        if (value) {
            this.sectionId = value.id;
            // Process fields to add recordIdForForm based on access
            this._processedSection = this.processFieldsForAccess(value);
        }
        this._section = value;
    }
    @api objectName;
    @api recordId;

    sectionId;
    labels = labels;

    // Computed property for main object record ID based on access
    get mainObjectRecordId() {
        // Check if any field has write access to determine if we should pass the record ID
        if (this._section && this._section.columns) {
            for (const column of this._section.columns) {
                for (const field of column.fields) {
                    if (field.writeAccess) {
                        return this.recordId;
                    }
                }
            }
        }
        // If no fields have write access, return undefined to make it a create form
        return undefined;
    }

    // Getter for processed section that returns the section with processed fields
    get processedSection() {
        return this._processedSection;
    }

    processFieldsForAccess(section) {
        if (!section) {
            return null;
        }

        // Create a deep copy of the section
        const processedSection = JSON.parse(JSON.stringify(section));
        
        if (processedSection.columns) {
            processedSection.columns.forEach(column => {
                if (column.fields) {
                    column.fields = column.fields.map(field => {
                        // Create a new field object with all existing properties plus recordIdForForm
                        return {
                            ...field,
                            recordIdForForm: field.writeAccess ? field.recordId : undefined
                        };
                    });
                }
            });
        }
        
        return processedSection;
    }

    @api validate() {
        return validateEditForms(this.template.querySelectorAll('lightning-record-edit-form'));
    }

    // @api collectValues() {
    //     return collectValuesForUpdate(this.template.querySelectorAll('lightning-record-edit-form'));
    // }

    handleAddressChange(event) {
        let fieldId = event.target.dataset.fieldId;
        let addressFieldValues = event.detail;//addressValuesToFields(event.target.dataset.hasPicklistValues, event.target.dataset.fieldId, event.detail);
        // console.log('addressFieldValues ' + JSON.stringify(addressFieldValues));
        // let addressChangeEvent = getAddressChangeEventCreate(fieldId, addressFieldValues, this.sectionId);
        
        let parsedAddressFieldValues = getAddressValues(addressFieldValues, event.target.dataset.hasPicklistValues);
        let fieldChangeEvent = getFieldChangeEvent(fieldId, parsedAddressFieldValues, this.sectionId);
        this.dispatchEvent(fieldChangeEvent);
    }

    handleFieldChange(event) {
        let fieldId = event.target.dataset.fieldId;
        let value = event.target.value;

        let fieldChangeEvent = getFieldChangeEvent(fieldId, value, this.sectionId);
        // console.log('fieldChangeEvent ' + JSON.stringify(fieldChangeEvent));
        this.dispatchEvent(fieldChangeEvent);
    }
}