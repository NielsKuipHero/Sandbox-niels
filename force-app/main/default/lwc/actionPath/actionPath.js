import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import PLACEMENT_OBJECT from '@salesforce/schema/Placement__c';
import STATUS_FIELD from '@salesforce/schema/Placement__c.Status__c';
import PHASE_FIELD from '@salesforce/schema/Placement__c.Phase__c';
import ACTION_FIELD from '@salesforce/schema/Placement__c.Action__c';

export default class ActionPath extends LightningElement {
	@api recordId;
	placementRecordTypeId;
	statusses = [];

	@wire(getObjectInfo, { objectApiName: PLACEMENT_OBJECT })
	results({ error, data }) {
		if (data) {
			console.log('objectinfo data: ' + data);
			this.placementRecordTypeId = data.defaultRecordTypeId;
		}
		
		if (error) {
			console.log('objectinfo error: ' + data);
			console.error(error);
		}
	}
	
	@wire(getRecord, { recordId: '$recordId', fields: [STATUS_FIELD, PHASE_FIELD, ACTION_FIELD] })
	placement;

	@wire(getPicklistValues, { recordTypeId: '$placementRecordTypeId', fieldApiName: STATUS_FIELD })
	statusPicklistValues({ error, data }) {
		if (data) {
			console.log('this.placement: ' + JSON.stringify(this.placement), null, 2);

			this.statusses = data.values.map(value => ({
				label: value.label,
				value: value.value,
				isActive: value.value === getFieldValue(this.placement.data, STATUS_FIELD)
			}));
		}
		
		if (error) {
			console.error(error);
		}
	}
	
	get status() {
		return getFieldValue(this.placement.data, STATUS_FIELD);
	}

	get phase() {
		return getFieldValue(this.placement.data, PHASE_FIELD);
	}

	get action() {
		return getFieldValue(this.placement.data, ACTION_FIELD);
	}
}