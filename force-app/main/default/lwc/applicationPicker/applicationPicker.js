import getRelevantApplications from '@salesforce/apex/ApplicationPickerController.getRelevantApplications';
import sendApplications from '@salesforce/apex/ApplicationPickerController.sendApplications';

import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import somethingWentWrong from '@salesforce/label/c.Something_went_wrong';
import applicationsSentSuccessfully from '@salesforce/label/c.Applications_sent_successfully';

const labels = {
    somethingWentWrong: somethingWentWrong,
    applicationsSentSuccessfully: applicationsSentSuccessfully
};

export default class ApplicationPicker extends LightningElement {
	@api recordId; 
	@track applications;
	@track disabled = false;
	@track loading = false;
	applicationsVisible = false;
	selectedApplications = [];
	error;
	labels = labels;

	showToast(title, message, variant) {
		const event = new ShowToastEvent({
			title: title,
			message: message,
			variant: variant
		});

		this.dispatchEvent(event);
	}

	closeAlert() {
		this.alertVisible = false;
	}

	@wire(getRelevantApplications, {jobId: '$recordId'}) wiredMatchedApplications({data, error}){
		if(data && data.length >= 1){
			this.error = undefined;
			this.applications = data;
			this.applicationsVisible = true;
			this.selectedApplications = data.map(application => application.Id);
		}else if (error) {
			this.error = error;
			this.applicationsVisible = false;
			this.selectedApplications = []; // Clear selected applications in case of error

			console.log('this.error matching');
			console.log(this.error);
		}
	}

	handleCheckboxChange(event) {
		const applicationId = event.target.value;
		const checked = event.target.checked;
		
		if (checked && !this.selectedApplications.includes(applicationId)) {
			// Add application ID to the selectedApplications array if the checkbox is checked and not already in the array
			this.selectedApplications.push(applicationId);
		} else if (!checked) {
			// Remove application ID from selectedApplications array if the checkbox is unchecked
			this.selectedApplications = this.selectedApplications.filter(id => id !== applicationId);
		}
	}

	handleSubmit() {
		this.disabled = true;
		this.loading = true;
		
		sendApplications({
			jobId: this.recordId,
			applicationIds: JSON.stringify(this.selectedApplications)
		})
		.then(() => {
			// console.log('then reached');

			this.showToast(this.labels.success, this.labels.applicationsSentSuccessfully, 'success');

			this.disabled = false;
			this.loading = false;

			this.dispatchEvent(new CloseActionScreenEvent());
			// this.dispatchEvent(new RefreshEvent());
		})
		.catch((error) => {
			this.showToast(this.labels.somethingWentWrong, error.body.message, 'error');
			this.disabled = false;
			this.loading = false;
		});
	}
}