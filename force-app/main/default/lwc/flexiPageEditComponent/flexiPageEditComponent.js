import { LightningElement, api } from 'lwc';
import { toggleSection, validateFlexiPageTemplates } from 'c/flexiPageUtility';

export default class FlexiPageEditComponent extends LightningElement {
    @api saveMode;
    @api viewMode;
    @api objectName;
    @api recordId;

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
        const templates = this.template.querySelectorAll('c-flexi-page-edit-template');
        if (templates.length != 0) {
            return validateFlexiPageTemplates(templates);
        }
        return true;
    }
}