export default class UXHelper {
	constructor(component) {
		this.component = component;
	}

	handleTabClick(e) {
		const tabLabel = e.target.dataset.tabLabel;

		if(tabLabel === 'Hours') {
			this.component.states.hoursView = true;
			this.component.states.commuteView = false;
		} else if(tabLabel === 'Commutes') {
			this.component.states.hoursView = false;
			this.component.states.commuteView = true;
		}

		this.component.tabs.forEach(tab => {
			tab.selected = tab.label === tabLabel;
			tab.class = tab.label === tabLabel ? 'slds-tabs_default__item slds-is-active' : 'slds-tabs_default__item';
			tab.index = tab.label === tabLabel ? 0 : -1;
		});
	}

	calculateStates(forceSaveDisabled = false) {
		const status = this.component.timesheetStatus;
		
		// Reset all states to defaults first
		this.resetAllStates();
		
		// Apply state configuration based on timesheet status
		if (this.isEditableStatus(status)) {
			this.applyEditableStates(forceSaveDisabled);
		} else if (status === 'Submitted') {
			this.applySubmittedStates();
		} else if (status === 'Approved') {
			this.applyApprovedStates();
		}

		// Always check for changes at the end
		// Check this after all other state calculations so we don't accidentally
		// detect differences during the initial load
		this.checkForChanges();
	}

	isEditableStatus(status) {
		return ['Open', 'Withdrawn', 'Rejected'].includes(status);
	}

	resetAllStates() {
		// Set all action buttons to hidden by default
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewRowButton = false;
		this.component.states.showSubmitButton = false;
		this.component.states.showRecallButton = false;
		this.component.states.showExpenseButton = false;
		
		// Set all inputs to disabled by default
		this.component.states.inputsDisabled = true;
		this.component.states.disableSave = true;
		this.component.states.disableSubmit = true;
		this.component.states.disableAddNewRow = true;
	}

	applyEditableStates(forceSaveDisabled) {
		// Show action buttons for editable states
		this.component.states.showSaveButton = true;
		this.component.states.showAddNewRowButton = true;
		this.component.states.showSubmitButton = true;
		this.component.states.showRecallButton = false;
		this.component.states.showExpenseButton = true;
		this.component.states.inputsDisabled = false;
		
		// Handle save button logic (disable unless there are changes)
		const noChanges = JSON.stringify(this.component.rows) === JSON.stringify(this.component.rowsOriginal);
		this.component.states.disableSave = noChanges || forceSaveDisabled;
		
		// Disable submit and add row only if force disabled
		this.component.states.disableSubmit = forceSaveDisabled;
		this.component.states.disableAddNewRow = forceSaveDisabled;
		
		// Force disable inputs if saving in progress
		if (forceSaveDisabled) {
			this.component.states.inputsDisabled = true;
		}
	}

	applySubmittedStates() {
		// Only recall button available for submitted timesheets
		this.component.states.showRecallButton = true;
		
		// All other actions remain disabled (set in resetAllStates)
	}

	applyApprovedStates() {
		// No actions available for approved timesheets
		// All states remain disabled (set in resetAllStates)
	}

	handlePlacementChange(e) {
		// this.component.selectedPlacement = this.component.placements.find(placement => placement.Id === e.detail.value);

		// if (this.component.selectedPlacement) {
		// 	this.component.selectedPlacementId = this.component.selectedPlacement.Id;
		// }

		this.component.selectedPlacementId = e.detail.value;
		this.component.helpers.dateHelper.processDates(this.component.helpers.dateHelper.dateToYYYYMMDD(new Date()));
		this.component.helpers.initHelper.buildRows();
	}

	handleAddRow(e) {
		// console.warn('Rows before adding new row', JSON.stringify(this.component.rows, null, 2));

		// Create a new empty row directly in this method (merged from createEmptyRow)
		const row = {
			uuid: this.component.helpers.initHelper.generateUUID(),
			Timesheet_entry_specification__c: null,
			Rate_percentage__c: null,
			days: []
			// disableCostCenter: false
		};
		
		this.component.timesheetIdPerDayMap.forEach((timesheetId, dateStr) => {
			// Create a Date object from the dateStr
			const dayDate = new Date(dateStr);
			
			// Determine if it's a weekend day (Saturday or Sunday)
			const dayOfWeek = dayDate.getDay(); // 0 = Sunday, 6 = Saturday
			const isWeekend = dayOfWeek === 0 || dayOfWeek === 6;
			
			// Define the base class and add weekend class if applicable
			const baseClass = 'slds-col slds-size_1-of-7 hover-cursor-pointer registration-cell';
			const cellClass = isWeekend ? `${baseClass} is-weekend` : baseClass;
			
			row.days.push({
				uuid: this.component.helpers.initHelper.generateUUID(),
				Id: null,
				Timesheet__c: timesheetId,
				Date__c: dateStr,
				Duration__c: null,
				Timesheet_entry_specification__c: null,
				Rate_percentage__c: null,
				RecordTypeId: this.component.defaultRecordTypeId,
				isWeekend: isWeekend,
				class: cellClass,
				render: timesheetId !== null
			});
		});
		
		// Create a new array with the existing rows plus the new one
		// This ensures reactivity by creating a new array reference
		this.component.rows = [...this.component.rows, row];
		this.component.states.entriesFound = true;

		console.error('Rows after adding new row', JSON.stringify(this.component.rows, null, 2));

		// console.log('rows after adding new row', JSON.stringify(this.component.rows, null, 2));
	}

	handleRemoveRow(e) {
		const uuid = e.detail.uuid;
		const rowIndex = this.component.rows.findIndex(row => row.uuid === uuid);

		// console.log('uuid', uuid);
		// console.log('rowIndex', rowIndex);
		
		if (rowIndex !== -1) {
			// Store any entries with IDs for deletion
			this.component.rows[rowIndex].days.forEach(day => {
				if (day.Id) {
					this.component.deletedEntries.set(day.uuid, day);
				}
			});
			
			// Create a new array without the removed row to ensure reactivity
			this.component.rows = [
				...this.component.rows.slice(0, rowIndex),
				...this.component.rows.slice(rowIndex + 1)
			];

			this.component.states.entriesFound = this.component.rows.length > 0;
			
			// console.log('deletedEntries', JSON.stringify(Object.fromEntries(this.component.deletedEntries), null, 2));
			
			this.checkForChanges();
		}
	}

	checkForChanges() {
		// Check if rows have changed
		// console.log('checkForChanges() ::: rows');
		const changedRows = this.hasDataChanged(
			this.component.rows, 
			this.component.rowsOriginal
		);
		
		// Check if commutes have changed
		// console.log('checkForChanges() ::: commutes');
		const changedCommutes = this.hasDataChanged(
			this.component.commutes, 
			this.component.commutesOriginal
		);

		// Update component state
		this.component.states.rowsChanged = changedRows;
		this.component.states.commutesChanged = changedCommutes;
		this.component.states.changesMade = changedRows || changedCommutes;

		// if(changedRows) {
		// 	console.log('this.component.rows', JSON.stringify(this.component.rows, null, 2));
		// 	console.log('this.component.rowsOriginal', JSON.stringify(this.component.rowsOriginal, null, 2));
		// }

		// if(changedCommutes) {
		// 	console.log('this.component.commutes', JSON.stringify(this.component.commutes, null, 2));
		// 	console.log('this.component.commutesOriginal', JSON.stringify(this.component.commutesOriginal, null, 2));
		// }
		
		// Update UI states based on changes
		this.component.states.disableSave = !this.component.states.changesMade;
		this.component.states.showUnsavedChanges = this.component.states.changesMade;
		
		// Log changes for debugging
		// console.log('checkForChanges() ::: changesMade', this.component.states.changesMade);
	}

	// Helper method to compare data objects
	hasDataChanged(currentData, originalData) {
		if (!currentData || !originalData) return false;
		
		const hasChanged = JSON.stringify(currentData) !== JSON.stringify(originalData);
		
		// if (hasChanged) {
		// 	console.log('Original data: ', JSON.stringify(originalData, null, 2));
		// 	console.log('Current data: ', JSON.stringify(currentData, null, 2));
		// }
		
		return hasChanged;
	}

	handleInputChange(e) {
		const { uuid, field, value } = e.detail;
		
		// Find the row or day that needs to be updated
		if (field === 'Timesheet_entry_specification__c' || field === 'Rate_percentage__c') {
			// These fields are at the row level
			const rowIndex = this.component.rows.findIndex(row => row.uuid === uuid);
			if (rowIndex !== -1) {
				this.component.rows[rowIndex][field] = value;
				console.log(`Row ${uuid} ${field} changed to ${value}`);
				this.checkForChanges();
			}
		} else if (field === 'Duration__c') {
			// Duration is at the day level
			let found = false;
			
			// Loop through all rows to find the day with matching uuid
			for (let i = 0; i < this.component.rows.length; i++) {
				const row = this.component.rows[i];
				if (!row.days) continue;
				
				const dayIndex = row.days.findIndex(day => day.uuid === uuid);
				if (dayIndex !== -1) {
					row.days[dayIndex].Duration__c = value;
					found = true;
					break;
				}
			}
			
			if (found) {
				this.checkForChanges();
			}
		}
	}

	handleCommuteToggle(event) {
		const day = event.target.dataset.day;
		const checked = event.target.checked;
		
		// Find the entry for this day and update its value
		const entry = this.component.commutes.find(e => e.Date__c === day);

		if (entry) {
			entry.value = checked;
		}
		
		this.checkForChanges();
	}

	setComponentStateToLoading() {
		// Set loading state
		this.component.states.loading = true;
		
		// Disable all interactive elements during loading
		this.component.states.inputsDisabled = true;
		this.component.states.actionsDisabled = true;
		this.component.states.disableAddNewRow = true;
		this.component.states.disableSave = true;
		this.component.states.disableSubmit = true;
		this.component.states.showTimesheetSwitch = false;
	}

	setComponentStateToEditable() {
		// Clear loading state
		this.component.states.loading = false;
		
		// Re-enable UI elements according to timesheet status
		this.component.states.actionsDisabled = false;
		this.component.states.showTimesheetSwitch = true;
		
		// Recalculate all states based on current data and timesheet status
		this.calculateStates(false);
		
		// Check for unsaved changes
		this.checkForChanges();
	}
	
	setComponentStateToSubmitted() {
		this.component.states.showSubmitButton = false;
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewRowButton = false;
		this.component.states.showRecallButton = true;
		this.component.states.showExpenseButton = false;
		this.component.states.inputsDisabled = true;
	}

	handleRowCostCenterChange(e) { 
		// Adapt the event detail to match the expected format
		const detail = {
			uuid: e.detail.uuid,
			field: 'Timesheet_entry_specification__c',
			value: e.detail.value
		};
		this.handleInputChange({ detail });
	}

	handleRowRatePercentageChange(e) { 
		// Adapt the event detail to match the expected format
		const detail = {
			uuid: e.detail.uuid,
			field: 'Rate_percentage__c',
			value: e.detail.value
		};
		this.handleInputChange({ detail });
	}

	handleRowTimeChange(e) { 
		// Adapt the event detail to match the expected format
		const detail = {
			uuid: e.detail.uuid,
			field: 'Duration__c',
			value: e.detail.value
		};
		this.handleInputChange({ detail });
	}

	/**
	 * Set the visibility states for timesheet period switches based on available timesheets
	 * @param {Map} timesheetMap - Map of dates to timesheet IDs
	 * @param {string|Date} currentDate - Current selected date
	 */
	setTimesheetSwitchStates(timesheetMap, currentDate) {
		const currentDateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(currentDate);
		console.log('DEBUG setTimesheetSwitchStates: currentDateStr', currentDateStr);
		console.log('DEBUG setTimesheetSwitchStates: timesheetMap', JSON.stringify(Object.fromEntries(timesheetMap)));
		
		// Initialize flags for arrow visibility
		let hasNullBefore = false;
		let hasNullAfter = false;

		// Convert map entries to array and sort by date
		const sortedDates = Array.from(timesheetMap.entries()).sort((a, b) => a[0].localeCompare(b[0]));
		console.log('DEBUG setTimesheetSwitchStates: sortedDates', JSON.stringify(sortedDates));

		// Find index of current date
		const currentIndex = sortedDates.findIndex(([date]) => date === currentDateStr);
		console.log('DEBUG setTimesheetSwitchStates: currentIndex', currentIndex);

		// Standard logic: check for null values before and after current date
		if (currentIndex !== -1) {
			// Check dates before current date
			for (let i = 0; i < currentIndex; i++) {
				if (sortedDates[i][1] === null) {
					hasNullBefore = true;
					console.log('DEBUG setTimesheetSwitchStates: Found null before at index', i);
					break;
				}
			}

			// Check dates after current date
			for (let i = currentIndex + 1; i < sortedDates.length; i++) {
				if (sortedDates[i][1] === null) {
					hasNullAfter = true;
					console.log('DEBUG setTimesheetSwitchStates: Found null after at index', i);
					break;
				}
			}
		}

		console.log('DEBUG setTimesheetSwitchStates: Standard logic - hasNullBefore:', hasNullBefore, 'hasNullAfter:', hasNullAfter);

		// Special handling for two-month weeks: use smart direction logic
		if (!this.component.states.timesheetsFound && this.component.helpers.dateHelper.weekSpansTwoMonths(this.component.entryWeek)) {
			console.log('DEBUG setTimesheetSwitchStates: Week spans two months - applying smart logic');
			
			const entryDate = new Date(currentDateStr);
			const entryDayOfWeek = entryDate.getDay(); // 0=Sunday, 1=Monday, etc.
			const entryMonth = entryDate.getMonth();
			
			console.log('DEBUG setTimesheetSwitchStates: entryDate:', entryDate.toISOString());
			console.log('DEBUG setTimesheetSwitchStates: entryDayOfWeek:', entryDayOfWeek);
			console.log('DEBUG setTimesheetSwitchStates: entryMonth:', entryMonth);
			
			// Check if there are different months in the week relative to entry date
			let hasOtherMonthLeft = false;
			let hasOtherMonthRight = false;
			
			this.component.entryWeek.forEach((dayInfo, index) => {
				const dayMonth = dayInfo.date.getMonth();
				const dayOfWeek = dayInfo.date.getDay();
				
				if (dayMonth !== entryMonth) {
					// Different month found - check if it's left or right of entry date
					if (dayOfWeek < entryDayOfWeek || (entryDayOfWeek === 0 && dayOfWeek === 6)) {
						// Day is before entry date in the week (handle Sunday=0 edge case)
						hasOtherMonthLeft = true;
						console.log('DEBUG setTimesheetSwitchStates: Found other month LEFT at day', dayOfWeek, 'month', dayMonth);
					}
					if (dayOfWeek > entryDayOfWeek || (entryDayOfWeek === 6 && dayOfWeek === 0)) {
						// Day is after entry date in the week (handle Saturday=6 to Sunday=0 edge case)
						hasOtherMonthRight = true;
						console.log('DEBUG setTimesheetSwitchStates: Found other month RIGHT at day', dayOfWeek, 'month', dayMonth);
					}
				}
			});
			
			console.log('DEBUG setTimesheetSwitchStates: hasOtherMonthLeft:', hasOtherMonthLeft);
			console.log('DEBUG setTimesheetSwitchStates: hasOtherMonthRight:', hasOtherMonthRight);
			
			// Apply the smart logic:
			// - If entry date is Monday (from week navigation): only show right arrow if other month exists
			// - If entry date is specific day (from date picker/today): show arrows based on direction
			if (entryDayOfWeek === 1) {
				// Entry date is Monday (from week navigation)
				console.log('DEBUG setTimesheetSwitchStates: Entry date is Monday - week navigation mode');
				hasNullBefore = false; // Never show left arrow from Monday
				hasNullAfter = hasOtherMonthRight; // Show right arrow only if second month exists
			} else {
				// Entry date is specific day (from date picker/today button)
				console.log('DEBUG setTimesheetSwitchStates: Entry date is specific day - date picker mode');
				hasNullBefore = hasOtherMonthLeft; // Show left arrow if other month exists to the left
				hasNullAfter = hasOtherMonthRight; // Show right arrow if other month exists to the right
			}
		}

		console.log('DEBUG setTimesheetSwitchStates: Final values - hasNullBefore:', hasNullBefore, 'hasNullAfter:', hasNullAfter);

		// Set the visibility states for timesheet switches
		this.component.states.showTimesheetSwitchLeft = hasNullBefore;
		this.component.states.showTimesheetSwitchRight = hasNullAfter;
		
		console.log('DEBUG setTimesheetSwitchStates: showTimesheetSwitchLeft:', this.component.states.showTimesheetSwitchLeft);
		console.log('DEBUG setTimesheetSwitchStates: showTimesheetSwitchRight:', this.component.states.showTimesheetSwitchRight);
	}

	/**
	 * Set the baseline for change tracking by storing deep copies of current data
	 * Called after initial data load and after successful saves
	 */
	setChangeTrackingBaseline() {
		this.component.rowsOriginal = JSON.parse(JSON.stringify(this.component.rows));

		if(this.component.states.commutesEnabled) {
			this.component.commutesOriginal = JSON.parse(JSON.stringify(this.component.commutes));
		}
	}
}