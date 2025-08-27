import { LightningElement, api, wire, track } from 'lwc';
import {refreshApex} from '@salesforce/apex';

import getTSESpecifications from '@salesforce/apex/TimesheetEntrySpecificationSelector.getTSESpecifications';
import saveTSESpecificaties from '@salesforce/apex/TimesheetEntrySpecificationSelector.saveTSESpecificaties';

import header from '@salesforce/label/c.Timesheet_entry_specifications';
import selectOptions from '@salesforce/label/c.Select_options';
import available from '@salesforce/label/c.Available';
import selected from '@salesforce/label/c.Selected';
import save from '@salesforce/label/c.Save';
import edit from '@salesforce/label/c.Edit';

export default class EntrySpecificationSelector extends LightningElement {
	@api recordId;
	view = true;

	options = [];
	values = [];
	requiredOptions = [];

	selectedItems;
	selectedItemsUpdate;

	labels = {
		header : header,
		selectOptions : selectOptions,
		available : available,
		save : save,
		edit : edit,
		selected : selected,
	};

	@wire(getTSESpecifications, {recordId: '$recordId'}) wiredTSESpecifications(result){
		this.refreshView = result;
		if(result.data){
			this.selectedItems = result.data.selectedTSESList;
			result.data.selectedTSESList.forEach(item => {
				if(item.Timesheet_entry_specification__r.Is_standard__c){
					this.requiredOptions.push(item.Timesheet_entry_specification__c);
				}else{
					this.values.push(item.Timesheet_entry_specification__c);
				}
			});

			result.data.notSelectedTSESList.forEach(item => {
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
		saveTSESpecificaties({TSESpecificatieIds: this.selectedItemsUpdate, recordId: this.recordId})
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