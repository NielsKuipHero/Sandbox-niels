import { LightningElement, api, wire, track } from 'lwc';
// import getTimesheetSummary from '@salesforce/apex/TimesheetSummaryController.getTimesheetHours'
import rate from '@salesforce/label/c.Rate';
import percentage from '@salesforce/label/c.Percentage';
import hours from '@salesforce/label/c.Hours';
import totalHours from '@salesforce/label/c.Total_hours';
import hourlyRate from '@salesforce/label/c.Hourly_rate';
import total from '@salesforce/label/c.Total';
import hourlyWagesTotal from '@salesforce/label/c.Total_hours';
import subtotal from '@salesforce/label/c.Subtotal';
/* 
 class TimesheetPercentageRow {
		@AuraEnabled public String ratePercentageName;
		@AuraEnabled public Decimal percentage;
		@AuraEnabled public Decimal totalHours;
		@AuraEnabled public Decimal totalEarnings;
	}

	class TimesheetSummary {
		@AuraEnabled public Decimal rate;
		@AuraEnabled public Decimal total = 0;
		@AuraEnabled public List<TimesheetPercentageRow> timesheetPercentageRows;
	}

*/

export default class TimesheetHoursTotal extends LightningElement {
	rate;
	totalWages;
	totalHours;
	
	@track totalsByRatepercentage;
	@track groupedHours;

	labels = {
		rateName: rate,
		percentage: percentage,
		hours: hours,
		totalHours: totalHours,
		hourlyRate: hourlyRate,
		total: total,
		title: hourlyWagesTotal,
		subtotal: subtotal
	}
	
	_timesheetHours;
	@api 
	get timesheetHours() {
		return this._timesheetHours;
	}
	set timesheetHours(val) {
		if (!val) return;
		
		this._timesheetHours = { ...val };
		this.rate = this._timesheetHours.rate;
		this.totalWages = this._timesheetHours.total;
		this.totalHours = this._timesheetHours.totalHours;
		this.totalsByRatepercentage = this._timesheetHours.timesheetPercentageRows;

		// console.log('Timesheet hours: ' + JSON.stringify(this._timesheetHours, null, 2));
		
		// Process the timesheet hours to group by rate percentages
		if (this._timesheetHours.timesheetPercentageRows) {
			this.processTimesheetHours();
		}else{
			this.groupedHours = [];
		}
	}
	
	processTimesheetHours() {
		const rows = this._timesheetHours.timesheetPercentageRows || [];
		const groupedByPercentage = {};
		
		// First pass: group by percentage
		rows.forEach(row => {
			const percentageKey = row.ratePercentageName || 'Remaining';
			const percentageValue = row.percentage || 0;
			
			if (!groupedByPercentage[percentageKey]) {
				groupedByPercentage[percentageKey] = {
					name: percentageKey,
					percentage: percentageValue,
					totalHours: 0,
					totalEarnings: 0,
					specifications: []
				};
			}
			
			// Add to the specifications array if a specification exists
			if (row.specification) {
				groupedByPercentage[percentageKey].specifications.push({
					name: row.specification,
					hours: row.totalHours || 0,
					earnings: row.totalEarnings || 0
				});
			}
			
			// Add to the totals
			groupedByPercentage[percentageKey].totalHours += row.totalHours || 0;
			groupedByPercentage[percentageKey].totalEarnings += row.totalEarnings || 0;
		});
		
		// Convert to array and sort
		this.groupedHours = Object.values(groupedByPercentage).map(group => {
			// Sort specifications by name
			group.specifications.sort((a, b) => a.name.localeCompare(b.name));
			
			// Move 'Remaining' to the end if it exists
			if (group.specifications.some(spec => spec.name === 'Remaining')) {
				group.specifications.sort((a, b) => {
					if (a.name === 'Remaining') return 1;
					if (b.name === 'Remaining') return -1;
					return a.name.localeCompare(b.name);
				});
			}
			
			return group;
		});
		
		// Sort by percentage name (but keep 'Remaining' at the end)
		this.groupedHours.sort((a, b) => {
			if (a.name === 'Remaining') return 1;
			if (b.name === 'Remaining') return -1;
			return a.name.localeCompare(b.name);
		});

		// console.log('Grouped hours: ' + JSON.stringify(this.groupedHours, null, 2));
	}
}