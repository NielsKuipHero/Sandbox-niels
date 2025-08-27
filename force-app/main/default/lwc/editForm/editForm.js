import { LightningElement, api } from 'lwc';

export default class EditForm extends LightningElement {
    @api recordId;
    @api layoutName;
    @api recordIdsByRelationshipToBaseObject;
    @api showSaveButton = false;
    @api showCancelButton = false;
    @api viewMode = 'sections'; // or tabs or fields
    @api saveMode = 'record'; // or mutation
    
    @api save() {
        return this.refs.customForm.save();
    }

    handleMutationRequestCreated(event) {
        this.dispatchEvent(new CustomEvent('mutationrequestcreated', {
            detail: {mutationRequestId: event.detail.recordId}
        }));
    }
}