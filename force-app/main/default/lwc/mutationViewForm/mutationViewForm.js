import { LightningElement, api } from 'lwc';

export default class MutationViewForm extends LightningElement {
    @api mutationRequestId;
    @api viewMode = 'sections'; // or tabs or fields
    @api showSaveButton = false;
    @api showCancelButton = false;

    @api save() {
        return this.refs.customForm.save();
    }
}