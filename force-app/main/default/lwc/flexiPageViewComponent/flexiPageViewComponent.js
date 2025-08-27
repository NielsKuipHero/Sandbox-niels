import { LightningElement, api } from 'lwc';
import { toggleSection } from 'c/flexiPageUtility';

export default class FlexiPageViewComponent extends LightningElement {
    @api valuesSettable = false;
    @api viewMode;
    @api objectName;
    @api recordId;
    @api readOnly;

    connectedCallback() {
        // console.log('flexiPageViewComponent connectedCallback');
        // console.log('objectName ', this.objectName);
        // console.log('recordId ', this.recordId);
        // console.log('readOnly in view component ', this.readOnly);
        // console.log('viewMode ', this.viewMode);
        // console.log('valuesSettable ', this.valuesSettable);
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
}