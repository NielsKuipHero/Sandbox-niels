import { LightningElement, api } from 'lwc';

export default class MutationViewForm extends LightningElement {
    @api mutationRequestId;
    @api viewMode = 'fields'; // or tabs or fields

    @api save() {
        return this.refs.customForm.save();
    }

    handleMutationRequestCreated(event) {
        console.log('handleMutationRequestCreated in mutationRequestEditForm', event.detail);
        this.dispatchEvent(new CustomEvent('mutationrequestcreated', {
            detail: {mutationRequestId: event.detail.recordId}
        }));
    }
}