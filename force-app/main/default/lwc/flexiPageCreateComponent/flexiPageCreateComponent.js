import { LightningElement, api, track } from 'lwc';
import { loadLayout, validateFlexiPageTemplates, validateFieldValuesForCreate, 
    setErrorsOnFields, toggleSection, processSections, labels,
    handleCancelClick, parseFieldsForCreate } from 'c/flexiPageUtility';
import createRecord from '@salesforce/apex/FlexiPageController.createRecord';

export default class FlexiPageCreateComponent extends LightningElement {
    @api viewMode;
    @api objectName;

    connectedCallback() {

    }

    _visibleSections;
    @api get visibleSections() {
        return this._visibleSections;
    }
    set visibleSections(value) {
        if (value) {
            this._visibleSections = [...value];
            this.loaded = true;
        }
    }

    get asSections() {
        return this.viewMode === 'sections';
    }

    get asFields() {
        return this.viewMode === 'fields';
    }

    get asTabs() {
        return this.viewMode === 'tabs';
    }

    loaded = false;
    error = null;
    saving = false;

    toggleSection(event) {
        const sectionId = event.target.dataset.id;
        this.visibleSections = toggleSection(sectionId, this.visibleSections);
    }

    handleFieldChange(event) {
        let fieldId = event.detail.fieldId;
        let value = event.detail.value;

        this.dispatchEvent(new CustomEvent('fieldchange', {
            detail: {
                fieldId: fieldId,
                value: value
            }
        }));
    }

    @api validate() {
        const templates = this.template.querySelectorAll('c-flexi-page-create-template');
        if (templates.length != 0) {
            return validateFlexiPageTemplates(templates);
        }
        return true;
    }
}