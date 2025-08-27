import { LightningElement, api, track } from 'lwc';
import streetAddressLabel from '@salesforce/label/c.Street_address';
import countryLabel from '@salesforce/label/c.Country';
import provinceLabel from '@salesforce/label/c.Province';
import postalCodeLabel from '@salesforce/label/c.Postal_code';
import cityLabel from '@salesforce/label/c.City';

const labels = {
    streetAddress: streetAddressLabel,
    country: countryLabel,
    province: provinceLabel,
    postalCode: postalCodeLabel,
    city: cityLabel
};

export default class FlexiPageFieldDisplayTemplate extends LightningElement {
    loaded = false;
    @api readOnly = false;
    @api recordId = null;
    @api sectionId = null;
    @api objectApiName = null;
    _section = "";

    addressValues = {};

    labels = labels;

    @api
    get section() {
        return this._section;
    }
    set section(value) {
        try {
            // Check if value is already an object
            this._section = typeof value === 'string' ? JSON.parse(value) : value;
            this.validateSection(this._section);
        } catch (error) {
            console.error('Error parsing section:', error);
            this._section = null;
        }
        this.loaded = true;
    }

    validateSection(value) {
        if (!value) {
            console.error('Section is not defined');
            return;
        }

        value.columns.forEach(column => {
            column.fields.forEach(field => {
                if (field.onOtherObject && !field.recordId) {
                    console.warn(`Field ${field.fieldId} has onOtherObject set to true but does not have a recordId.`);
                }
            });
        });
    }

    handleSuccess(event) {
        this.dispatchEvent(new CustomEvent('saved', {
            detail: {
                recordId: this.recordId
            }
        }));
    }

    handleError(event) {
        this.dispatchEvent(new CustomEvent('error', {
            detail: {
                recordId: this.recordId,
                error: event.detail
            }
        }));
    }

    handleAddressChange(event) {
        const fieldName = event.target.dataset.fieldName;
        const recordId = event.target.dataset.recordId;
        const fieldId = event.target.dataset.fieldId;
        const hasPicklistValues = event.target.dataset.hasPicklistValues === 'true';

        if (!this.addressValues[recordId]) {
            this.addressValues[recordId] = {};
        }

        let address = {};

        if (!hasPicklistValues) {
            address.country = event.detail.country;
            address.province = event.detail.province;
        }
        else {
            address.countryCode = event.detail.country;
            address.provinceCode = event.detail.province;
        }
        address.postalCode = event.detail.postalCode;
        address.city = event.detail.city;
        address.street = event.detail.street;
        
        this.addressValues[recordId][fieldName] = this.parseAddress(fieldName, address);
    }

    parseAddress(fieldName, address) {
        let result = {};

        for (const key in address) {
            let fn = fieldName;
            let fnKey = key.charAt(0).toUpperCase() + key.slice(1);
            if (fieldName.endsWith('__c')) {
                fn = fn.replace('__c', '__') + fnKey + '__s';
            }
            else {
                fn = fn.replace('Address', '') + fnKey;
            }
            result[fn] = address[key];
        }
        return result;
    }

    handleFieldChange(event) {
        let fieldId = event.target.dataset.fieldId;
        let value = event.target.value;
        let recordId = event.target.dataset.recordId;

        this.dispatchEvent(new CustomEvent('fieldchange', {
            detail: {
                fieldId: fieldId,
                value: value,
                recordId: recordId,
                sectionId: this.sectionId
            }
        }));
    }

    @api validate() {
        let allValid = true;
        const recordEditForms = this.template.querySelectorAll('lightning-record-edit-form');
        recordEditForms.forEach(form => {
            const inputFields = form.querySelectorAll('lightning-input-field');
            inputFields.forEach(field => {
                if (!field.reportValidity()) {
                    allValid = false;
                }
            });

            const addressFields = form.querySelectorAll('lightning-input-address');
            addressFields.forEach(addressField => {
                addressFields.forEach(addressField => {
                    if (!addressField.reportValidity()) {
                        allValid = false;
                    }
                });
            });
        });

        return allValid;
    }

    @api collectValues() {
        if (this.readOnly) {
            return;
        }

        const recordEditForms = this.template.querySelectorAll('lightning-record-edit-form');
        const fieldValuesMap = {};

        recordEditForms.forEach(form => {
            const recordId = form.recordId;
            const inputFields = form.querySelectorAll('lightning-input-field');
            const fieldsMap = {};

            inputFields.forEach(field => {
                fieldsMap[field.fieldName] = field.value;
            });

            if (this.addressValues[recordId]) {
                Object.values(this.addressValues[recordId]).forEach(addressField => {
                    Object.keys(addressField).forEach(key => {
                        fieldsMap[key] = addressField[key];
                    });
                });
            }

            if (fieldValuesMap.hasOwnProperty(recordId)) {
                const existingFieldsMap = fieldValuesMap[recordId];
                Object.keys(fieldsMap).forEach(key => {
                    existingFieldsMap[key] = fieldsMap[key];
                });
                fieldValuesMap[recordId] = existingFieldsMap;
            } else {
                fieldValuesMap[recordId] = fieldsMap;
            }
        });

        return fieldValuesMap;
    }
}