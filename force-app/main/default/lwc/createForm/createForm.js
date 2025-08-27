import { LightningElement, api } from 'lwc';

export default class CreateForm extends LightningElement {
    @api layoutName;
    @api showSaveButton = false;
    @api showCancelButton = false;
    @api viewMode = 'sections'; // or tabs or fields
    @api saveMode = 'record'; // or mutation
    @api recordId;
    @api loadDefaultValues = false;

    connectedCallback() {
        // console.log('CreateForm connectedCallback');
        // console.log('layoutName ', this.layoutName);
        // console.log('showSaveButton ', this.showSaveButton);
        // console.log('showCancelButton ', this.showCancelButton);
        // console.log('viewMode ', this.viewMode);
        // console.log('saveMode ', this.saveMode);
        // console.log('recordId ', this.recordId);
        // console.log('loadDefaultValues ', this.loadDefaultValues);
    }

    @api save() {
        return this.refs.customForm.save();
    }

    handleMutationRequestCreated(event) {
        this.dispatchEvent(new CustomEvent('mutationrequestcreated', {
            detail: {mutationRequestId: event.detail.recordId}
        }));
    }
}