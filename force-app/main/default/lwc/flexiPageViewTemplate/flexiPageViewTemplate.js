import { LightningElement, api } from 'lwc';

export default class FlexiPageViewTemplate extends LightningElement {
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