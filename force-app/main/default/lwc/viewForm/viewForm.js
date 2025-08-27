import { LightningElement, api } from 'lwc';

export default class ViewForm extends LightningElement {
    @api layoutName;
    @api recordId;
    @api valuesSettable = false;

    @api recordIdsByRelationshipToBaseObject;
    @api readOnly = false;
    @api showSaveButton = false;
    @api showCancelButton = false;
    @api saveMode = 'record'; // or mutation
    @api viewMode = 'sections'; // or tabs or fields

    @api 
    save() {
        return this.refs.customForm.save();
    }
}