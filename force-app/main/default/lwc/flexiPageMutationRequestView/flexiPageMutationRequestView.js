import { LightningElement, api } from 'lwc';
import {handleToggleSection} from 'c/flexiPageViewComponent';

export default class FlexiPageMutationRequestView extends LightningElement {
    @api viewMode;

    _visibleSections;
    @api get visibleSections() {
        return this._visibleSections;
    }
    set visibleSections(value) {
        if (value) {
            this._visibleSections = JSON.parse(JSON.stringify(value));
            this.setClasses();
            this.loaded = true;
        }
    }

    setClasses() {
        this.visibleSections.forEach(section => {
            section.columns.forEach(column => {
                column.fields.forEach(field => {
                    field.classList.push('slds-col slds-size_6-of-12')
                    field.oldClassList = ['slds-col slds-size_6-of-12'];
                    if (field.hasChanged) {
                        field.classList.push('new-value');
                        field.oldClassList.push('old-value');
                    }
                    else {
                        // field.classList.push('slds-form-element__control');
                        // field.oldClassList = ['slds-form-element__control'];
                    }

                    field.cssClass = field.classList.join(' ');
                    field.oldCssClass = field.oldClassList.join(' ');
                });
            });
        });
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

    toggleSection(event) {
        handleToggleSection(event, this.visibleSections);
    }

    toggleOldValueVisibility(event) {
        const fieldId = event.target.dataset.id;
        let tmp = [...this.visibleSections];
        tmp.forEach(section => {
            section.columns.forEach(column => {
                column.fields.forEach(field => {
                    if (field.fieldId === fieldId) {
                        // Toggle the hidden state instead of just removing
                        if (field.oldClassList.includes('hidden')) {
                            field.oldClassList = field.oldClassList.filter(className => className !== 'hidden');
                        } else {
                            field.oldClassList.push('hidden');
                        }
                        field.oldCssClass = field.oldClassList.join(' ');
                    }
                });
            });
        });
        
        // Force re-render by creating a new array reference
        this._visibleSections = JSON.parse(JSON.stringify(tmp));
    }
}