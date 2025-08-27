import { LightningElement, api } from 'lwc';

import costCenterLabel from '@salesforce/label/c.Cost_center';
import rateLabel from '@salesforce/label/c.Rate';
import timeLabel from '@salesforce/label/c.Time';

const labels = {
	costCenter: costCenterLabel,
	rate: rateLabel,
	time: timeLabel
}

export default class TimesheetRegistrationRow extends LightningElement {
	@api weekDays = [];
	@api costCenterEnabled = false;
	@api costCenterOptions = [];
	@api ratePercentageOptions = [];
	@api rowData;
	@api disabled = false;
	
	// Track selected values
	selectedCostCenter;
	selectedRatePercentage;
	timeEntries = {};
	
	labels = labels;
	
	handleInputChange(event) {
		// Don't process changes if disabled
		if (this.isDisabled) {
			return;
		}
		
		// Get the field and uuid from the data attributes
		const field = event.target.dataset.field;
		const uuid = event.target.dataset.uuid;
		const value = event.detail.value;

		console.log('value', value);
		
		// Dispatch a custom event with the field name and value
		this.dispatchEvent(new CustomEvent('inputchange', {
			detail: {
				uuid: uuid,
				field: field,
				value: event.detail.value
			}
		}));
	}
	
	handleRemoveRow() {
		// Don't process removal if disabled
		if (this.isDisabled) {
			return;
		}
		
		this.dispatchEvent(new CustomEvent('removerow', {
			detail: {
				uuid: this.rowData?.uuid
			}
		}));
	}
	
	get isDisabled() {
		// First check if the whole component is disabled
		if (this.disabled) {
			return true;
		}
		
		// Then check if this specific row is disabled
		if (this.rowData && this.rowData.disabledRow) {
			return true;
		}
		
		return false;
	}

	connectedCallback() {
		console.log('rowData', JSON.stringify(this.rowData, null, 2));
	}
}