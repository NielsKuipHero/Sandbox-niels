import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

// Define the fields to check
const FIELDS = [
    'Placement__c.Cost_center__c',
    'Placement__c.Notes__c'
];

export default class PlacementBar extends LightningElement {
    @api recordId;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    placement;

    get isCostCenterEmpty() {
        return !getFieldValue(this.placement.data, 'Placement__c.Cost_center__c');
    }

    get isNotesEmpty() {
        return !getFieldValue(this.placement.data, 'Placement__c.Notes__c');
    }
}