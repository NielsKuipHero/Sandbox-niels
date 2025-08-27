import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import SummaryModal from './summaryModal';
import submitTimesheetApex from '@salesforce/apex/TimesheetRegistrationController.submitTimesheet';

// TODO: Uncomment when cross-component communication is needed
// import { publish, MessageContext } from "lightning/messageService";
// import TIMESHEET_REFRESH_CHANNEL from "@salesforce/messageChannel/Timesheet_refresh__c";

export default class ModalHelper {
	constructor(component) {
		this.component = component;
	}

	showSuccessToast(message) {
		this.component.dispatchEvent(
			new ShowToastEvent({
				title: 'Success',
				message: message,
				variant: 'success'
			})
		);
	}

	showErrorToast(error) {
		console.error('Submit error', error);
		this.component.states.loading = false;
		
		this.component.dispatchEvent(
			new ShowToastEvent({
				title: 'Error',
				message: 'Error submitting timesheet: ' + (error.body?.message || error.message || 'Unknown error'),
				variant: 'error'
			})
		);
	}

	// Helper method for future message service implementation
	// publishRefresh() {
	//     // TODO: Uncomment when MessageContext is available
	//     // publish(this.component.messageContext, TIMESHEET_REFRESH_CHANNEL, null);
	// }

	forceDataRefresh() {
		// Current approach: Force wire service refresh via counter increment
		// This triggers @wire(getTimesheetData) to re-execute and fetch fresh data
		this.component.refreshCounter++;
		
		// Future approach: Also publish message for cross-component communication
		// this.publishRefresh();
	}

	handleSummary() {
		this.openSummaryModal();
	}

	async openSummaryModal() {
		console.log('=== OPENING SUMMARY MODAL ===');
		console.log('timesheetId being passed:', this.component.timesheetId);
		console.log('loading state:', this.component.states.loading);
		console.log('showSubmit:', this.component.states.showSubmitButton);
		console.log('showRecall:', this.component.states.showRecallButton);
		console.log('showExpenses:', this.component.states.showExpenseButton);
		
		SummaryModal.open({
			size: 'small',
			label: this.component.labels.timesheetSummary,
			description: 'Accessible description of modal\'s purpose',
			loading: this.component.states.loading,
			recordId: this.component.timesheetId,
			showSubmit: this.component.states.showSubmitButton,
			showRecall: this.component.states.showRecallButton,
			showExpenses: this.component.states.showExpenseButton
		})
		.then((result) => {
			console.log('Summary modal result:', result);

			if(result == 'Submitted') {
				this.handleSubmit();
			} else if(result == 'Withdrawn') {
				this.handleRecall();
			} else if(result == 'Expenses') {
				this.handleExpenses();
			}
		})
		.catch(error => {
			console.error('Error:', error);
		});
	}

	handleSubmit(e) {
		this.component.helpers.uxHelper.setComponentStateToLoading();
		
		// Use direct timesheetId instead of getting from event
		const timesheetId = this.component.timesheetId;
		
		if(!timesheetId) {
			console.error('No timesheet ID found');
			return;
		}

		submitTimesheetApex({ timesheetId: timesheetId })
		.then(result => {
			console.log('this.component.entries', JSON.stringify(this.component.entries, null, 2));

			// Force data refresh to get updated status from server
			this.forceDataRefresh();
			
			this.showSuccessToast('Timesheet submitted successfully');
			this.component.states.loading = false;
		})
		.catch(error => {
			this.showErrorToast(error);
			this.component.states.loading = false;
		});
	}

	handleRecall() {
		// Prepare flow input variables
		this.component.flowInputVariables = [
			{
				name: 'recordId',
				type: 'String', 
				value: this.component.timesheetId
			}
		];
		
		// Open the recall modal
		this.component.states.recallModalOpen = true;
	}

	handleRecallFinish(e) {
		console.log('Recall flow finished', e.detail);

		// Only process if the flow actually completed successfully
		if (e.detail.status === 'FINISHED') {
			// Close the modal
			this.component.states.recallModalOpen = false;

			// Force data refresh to get updated status from server
			this.forceDataRefresh();
			
			this.component.states.loading = false;
		}
	}

	handleFlowModalClose() {
		this.component.states.recallModalOpen = false;
	}

	handleExpenseFinish(e) {
		console.log('Expense flow finished', e.detail);

		if(e.detail.status === 'FINISHED') {
			this.showSuccessToast('Expenses processed successfully');

			// Close the expense modal
			this.component.states.expenseModalOpen = false;

			// Force data refresh to get updated status from server
			this.forceDataRefresh();
			
			this.component.states.loading = false;
		}
	}

	handleExpenseFlowModalClose() {
		this.component.states.expenseModalOpen = false;
	}

	handleExpenses() {
		console.log('handleExpenses');
		console.log('this.component.timesheetId', this.component.timesheetId);
		
		// Prepare the flow input variables (same as desktop version)
		const input = [{
			name: 'recordId',
			type: 'SObject',
			value: {
				Id: this.component.timesheetId,
				attributes: { type: 'Timesheet__c' }
			}
		}];

		// Set properties to show the flow modal
		this.component.flowInputVariables = input;
		this.component.states.expenseModalOpen = true;
	}
}