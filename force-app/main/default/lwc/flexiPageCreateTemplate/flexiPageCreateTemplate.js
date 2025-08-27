import { LightningElement, api } from 'lwc';
import { validateEditForms, getFieldChangeEvent, labels } from 'c/flexiPageUtility';

export default class FlexiPageCreateTemplate extends LightningElement {
    _section;
    
    @api
    get section() {
        return this._section;
    }
    
    set section(value) {
        if (value) {
            this.sectionId = value.id;
        }
        this._section = value;
    }
    @api objectName;

    sectionId;
    labels = labels;

    @api validate() {
        return validateEditForms(this.template.querySelectorAll('lightning-record-edit-form'));
    }
    
    handleAddressChange(event) {
        let fieldId = event.target.dataset.fieldId;
        let addressFieldValues = event.detail;
        let fieldChangeEvent = getFieldChangeEvent(fieldId, addressFieldValues, this.sectionId);
        this.dispatchEvent(fieldChangeEvent);
    }

    handleFieldChange(event) {
        let fieldId = event.target.dataset.fieldId;
        let value = event.target.value;

        let fieldChangeEvent = getFieldChangeEvent(fieldId, value, this.sectionId);
        this.dispatchEvent(fieldChangeEvent);
    }
}