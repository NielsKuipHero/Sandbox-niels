import { LightningElement, api } from 'lwc';
import instructions from '@salesforce/label/c.Instructions';

const labels = {
    instructions: instructions
};

export default class DossierItemInstructions extends LightningElement {
    @api recordId;
    labels = labels;
}