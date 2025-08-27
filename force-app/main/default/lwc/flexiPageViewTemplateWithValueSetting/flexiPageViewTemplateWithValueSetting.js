import { LightningElement, api } from 'lwc';

export default class FlexiPageViewTemplateWithValueSetting extends LightningElement {
    _section;
    
    @api
    get section() {
        return this._section;
    }  
    
    set section(value) {
        this._section = value;
    }

    _readOnly = false;

    @api
    get readOnly() {
        return this._readOnly;
    }

    set readOnly(value) {
        this._readOnly = value;
    }

    @api recordId;
    @api objectName;

    get formClass() {
        return (this.readOnly == true || this.readOnly == 'true') ? 'slds-col slds-size_12-of-12' : 'slds-col slds-size_11-of-12';
    }

    get canSwitchToEditMode() {
        return (this.readOnly == 'false' || !this.readOnly);
    }

    handleSwitchToEditMode() {
        this.dispatchEvent(new CustomEvent('switchmode', {
            detail: {
                recordId: this.recordId,
                objectName: this.objectName,
                sectionId: this.section.id,
                mode: 'edit'
            },
            bubbles: true,
            composed: true
        }));
    }
}