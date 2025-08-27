import { LightningElement, api, wire, track } from 'lwc';
import {refreshApex} from '@salesforce/apex';

import getRatePercentages from '@salesforce/apex/RatePercentageSelector.getRatePercentages';
import saveRatePercentages from '@salesforce/apex/RatePercentageSelector.saveRatePercentages';

import ratePercentages from '@salesforce/label/c.Rate_percentages';
import selectOptions from '@salesforce/label/c.Select_options';
import available from '@salesforce/label/c.Available';
import selected from '@salesforce/label/c.Selected';
import save from '@salesforce/label/c.Save';
import edit from '@salesforce/label/c.Edit';

export default class RatePercentageSelector extends LightningElement {
	@api recordId;
	view = true;

	options = [];
	values = [];
	requiredOptions = [];

	selectedItems;
	selectedItemsUpdate;

	labels = {
		ratePercentages : ratePercentages,
		selectOptions : selectOptions,
		available : available,
		save : save,
		edit : edit,
		selected : selected,
	};

	@wire(getRatePercentages, {recordId: '$recordId'}) wiredRatePercentages(result){
		this.refreshView = result;
		if(result.data){
			this.selectedItems = result.data.selectedRatePercentageList;
			result.data.selectedRatePercentageList.forEach(item => {
				if(item.Rate_percentage__r.Is_standard__c){
					this.requiredOptions.push(item.Rate_percentage__c);
				}else{
					this.values.push(item.Rate_percentage__c);
				}
			});

			result.data.notSelectedRatePercentageList.forEach(item => {
				this.options.push({
					label: item.Name,
					value: item.Id,
				});
			});

			this.loading = false;
			this.visible = true;
		} else if (result.error) {
			this.error = result.error;
			console.log(this.error);
		}
	}

	
	handleEditClick(){
		this.view = !this.view;
	}

	handleChange(event) {
		this.selectedItemsUpdate = event.detail.value;
	}

	handleSaveClick(){
		saveRatePercentages({ratePercentageIds: this.selectedItemsUpdate, recordId: this.recordId})
		.then((result) => {
			console.log(result);
			this.options = [];
			this.values = [];
			this.requiredOptions = [];
			refreshApex(this.refreshView);
			this.view = !this.view;
		})

	}
}