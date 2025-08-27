import { LightningElement, wire, api } from 'lwc';
import getTimesheetSummary from '@salesforce/apex/TimesheetSummaryController.getTimesheetSummary';
import { subscribe, MessageContext } from 'lightning/messageService';
import {refreshApex} from '@salesforce/apex';
import totalLabel from '@salesforce/label/c.Total';
import manageExpensesLabel from '@salesforce/label/c.Manage_expenses';
import submitLabel from '@salesforce/label/c.Submit';
import recallLabel from '@salesforce/label/c.Recall';
	

import {
	registerRefreshContainer,
	unregisterRefreshContainer,
} from "lightning/refresh";

export default class TimesheetSummary extends LightningElement {
	@api loading
	@api recordId;
	@api showSubmit = false;
	@api showRecall = false;
	@api showExpenses = false;

	refreshContainerID;
	subscription = null;

	expenses;
	travelCost;
	hours;
	onCallServices;
	total;
	provisionedData;

	labels = {
		totalLabel: totalLabel,
		manageExpensesLabel: manageExpensesLabel,
		submitLabel: submitLabel,
		recallLabel: recallLabel
	}

	connectedCallback() {
		// console.log('TimesheetSummary connectedCallback()');
		// console.log('recordId', this.recordId);
		// console.log('showSubmit', this.showSubmit);
		// console.log('showRecall', this.showRecall);

		this.subscribeToMessageChannel();
		// console.log('REGISTER REFRESH CONTAINER APPLICATION');
		this.refreshContainerID = registerRefreshContainer(
			this.template.host,
			this.refreshContainer.bind(this),
		);
	}
	
	@wire (getTimesheetSummary, {timesheetId: '$recordId'}) 
	wiredData(result) {
		this.provisionedData = result;
		const {error, data} = result;
		
		if (data) {
			this.expenses = data.timesheetExpenses;
			this.travelCost = data.travelCost;
			this.hours = data.timesheetHours;
			this.onCallServices = data.onCallServices;
			this.total = data.total;
		}
		else if (error) {
			console.error('ERROR FETCHING SUMMARY DATA:', JSON.stringify(error, null, 2));
		}
	}

	@wire(MessageContext)
	messageContext;
	
	subscribeToMessageChannel() {
		this.subscription = subscribe(
			this.messageContext,
			TIMESHEET_REFRESH_CHANNEL,
			(message) => this.handleMessage(message)
		);
	}

	handleMessage(message) {
		console.log('HANDLE REFRESH');
		return refreshApex(this.provisionedData);
	}

	disconnectedCallback() {
		unregisterRefreshContainer(this.refreshContainerID);
	}

	refreshContainer(refreshPromise) {
		console.log("REFRESHING APPLICATION\n\n");
		return refreshPromise.then((status) => {
		// publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, {});
		return refreshApex(this.provisionedData);
		});
	}

	handleSubmit(e) {
		this.dispatchEvent(new CustomEvent('submitted', { 
			detail: {
				recordId: this.recordId
			}
		}));
	}

	handleRecall() {
		this.dispatchEvent(new CustomEvent('recalled', { 
			detail: {
				recordId: this.recordId
			}
		}));
	}

	handleExpenses() {
		this.dispatchEvent(new CustomEvent('expenses', { 
			detail: {
				recordId: this.recordId
			}
		}));
	}
}