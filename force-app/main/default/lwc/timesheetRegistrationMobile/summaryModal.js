import { api, wire } from 'lwc';
import LightningModal from 'lightning/modal';
import getTimesheetSummary from '@salesforce/apex/TimesheetSummaryController.getTimesheetSummary';
import totalLabel from '@salesforce/label/c.Total';
import manageExpensesLabel from '@salesforce/label/c.Manage_expenses';
import submitLabel from '@salesforce/label/c.Submit';
import recallLabel from '@salesforce/label/c.Recall';

// Additional labels for hours total component
import hours from '@salesforce/label/c.Hours';
import totalHours from '@salesforce/label/c.Total_hours';

// Additional labels for travel cost component  
import numDays from '@salesforce/label/c.Days';
import kmPerDay from '@salesforce/label/c.Km_day';
import totalKms from '@salesforce/label/c.Total_km';
import compensationKm from '@salesforce/label/c.Compensation_km';
import travelComp from '@salesforce/label/c.Travel_compensation';

export default class SummaryModal extends LightningModal {
	// Data is passed to api properties via .open({ options: [] })
	@api label;
	@api options;
	@api loading;
	@api recordId;
	@api showSubmit;
	@api showRecall;
	@api showExpenses;

	// Summary data properties
	expenses;
	travelCost;
	hours;
	onCallServices;
	total;

	// Processed data properties (matching child components)
	groupedHours;
	totalHours;

	// Labels for translations
	labels = {
		totalLabel: totalLabel,
		manageExpensesLabel: manageExpensesLabel,
		submitLabel: submitLabel,
		recallLabel: recallLabel,
		// Hours component labels
		hours: hours,
		totalHours: totalHours,
		// Travel cost component labels
		numDays: numDays,
		kmPerDay: kmPerDay,
		totalKms: totalKms,
		compensationKm: compensationKm,
		travelComp: travelComp
	}

	@wire(getTimesheetSummary, {timesheetId: '$recordId'}) 
	wiredData(result) {
		// console.log('=== SUMMARY MODAL WIRE CALLED ===');
		// console.log('recordId:', this.recordId);
		// console.log('wire result:', JSON.stringify(result, null, 2));
		
		const {error, data} = result;
		
		if (data) {
			console.log('Summary data received in modal:', JSON.stringify(data, null, 2));
			this.expenses = data.timesheetExpenses;
			this.travelCost = data.travelCost;
			this.hours = data.timesheetHours;
			this.onCallServices = data.onCallServices;
			this.total = data.total;

			// Process hours data like the child component does
			if (this.hours && this.hours.timesheetPercentageRows) {
				this.processTimesheetHours();
			} else {
				this.groupedHours = [];
			}
		}
		else if (error) {
			console.error('ERROR FETCHING SUMMARY DATA IN MODAL:', JSON.stringify(error, null, 2));
		}
		else {
			console.log('No data and no error in modal wire');
		}
	}

	connectedCallback() {
		// console.log('=== SUMMARY MODAL CONNECTED ===');
		// console.log('loading:', this.loading);
		// console.log('recordId:', this.recordId);
		// console.log('showSubmit:', this.showSubmit);
		// console.log('showRecall:', this.showRecall);
		// console.log('showExpenses:', this.showExpenses);
	}

    handleSubmit() {
        this.close('Submitted');
    }

    handleRecall() {
        this.close('Withdrawn');
    }
    
    handleExpenses() {
        this.close('Expenses');
    }

    // Calculated total: should use hours.total if available, otherwise fall back to total
    get calculatedTotal() {
        if (this.hours && this.hours.total) {
            return this.hours.total + (this.travelCost || 0);
        }
        return this.total || 0;
    }

    // Process timesheet hours data (copied from timesheetHoursTotal component)
    processTimesheetHours() {
        const rows = this.hours.timesheetPercentageRows || [];
        this.totalHours = this.hours.totalHours;
        
        // Group by rate percentage name (simplified version of child component logic)
        const grouped = rows.map(row => ({
            name: row.ratePercentageName,
            totalHours: row.totalHours,
            specifications: [] // Simplified - no specifications breakdown for modal
        }));
        
        this.groupedHours = grouped;
    }
}