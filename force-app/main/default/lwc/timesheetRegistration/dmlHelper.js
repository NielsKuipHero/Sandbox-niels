import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import saveEntriesApex from '@salesforce/apex/TimesheetRegistrationController.saveTimesheetEntries';
import submitTimesheetApex from '@salesforce/apex/TimesheetRegistrationController.submitTimesheet';

export default class DMLHelper {
	constructor(component) {
		this.component = component;
	}

	entriesToInsert = {};
	entriesToUpdate = {};
	entriesToDelete = {};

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
		console.error('saveEntries error', error);
		this.component.states.loading = false;
		
		this.component.dispatchEvent(
			new ShowToastEvent({
				title: 'Error',
				message: 'Error saving timesheet entries: ' + (error.body?.message || error.message || 'Unknown error'),
				variant: 'error'
			})
		);
	}

	handleSave(date = null) {
		console.log('handleSave');
		// If rows is provided, use it; otherwise, prepare the rows
		this.component.helpers.uxHelper.setComponentStateToLoading();
		
		// Merge rows with the same cost center and rate percentage before saving
		if(this.component.states.rowsChanged) {
			this.mergeIdenticalRows();
			this.prepareSaveEntries();
		}
		
		// console.log('this.component.states.commutesEnabled', this.component.states.commutesEnabled);
		// console.log('this.component.commutes', JSON.stringify(this.component.commutes).length);
		// console.log('this.component.commutesOriginal', JSON.stringify(this.component.commutesOriginal).length);

		if(this.component.states.commutesChanged) {
			this.prepareSaveCommutes();
		}

		if(this.component.states.changesMade) {
			// console.log('handleSave() ::: Changes have been made, saving entries');
			this.saveEntries(date);
		} else {
			this.component.helpers.uxHelper.setComponentStateToEditable();
		}
	}

	mergeIdenticalRows() {
		// Create a map to group rows by their cost center and rate percentage combination
		const rowGroups = new Map();
		
		// Group rows by cost center and rate percentage
		this.component.rows.forEach(row => {
			// Create a key using the specification and rate percentage
			// Use 'null' string for null values to ensure consistent keys
			const specId = row.Timesheet_entry_specification__c || 'null';
			const rateId = row.Rate_percentage__c || 'null';
			const key = `${specId}:${rateId}`;
			
			if (!rowGroups.has(key)) {
				rowGroups.set(key, []);
			}
			
			rowGroups.get(key).push(row);
		});
		
		// Create new merged rows array
		const mergedRows = [];
		
		// Process each group of rows with the same key
		rowGroups.forEach((rows, key) => {
			// If there's only one row in this group, no merging needed
			if (rows.length === 1) {
				mergedRows.push(rows[0]);
				return;
			}
			
			// Create a new merged row with the same specification and rate
			const [specId, rateId] = key.split(':');
			const mergedRow = {
				uuid: this.component.helpers.initHelper.generateUUID(),
				Timesheet_entry_specification__c: specId === 'null' ? null : specId,
				Rate_percentage__c: rateId === 'null' ? null : rateId,
				days: []
			};
			
			// Get all unique dates across all rows in this group
			const allDates = new Set();
			rows.forEach(row => {
				row.days.forEach(day => {
					allDates.add(day.Date__c);
				});
			});
			
			// For each date, merge the entries from all rows
			allDates.forEach(dateStr => {
				// Find all day entries for this date across all rows in the group
				const dayEntries = [];
				rows.forEach(row => {
					const dayEntry = row.days.find(day => day.Date__c === dateStr);
					if (dayEntry) {
						dayEntries.push(dayEntry);
					}
				});
				
				// If no entries found for this date, skip
				if (dayEntries.length === 0) return;
				
				// Create a merged day entry
				const mergedDay = {
					uuid: this.component.helpers.initHelper.generateUUID(),
					Id: null, // Will be set later if any of the original entries had an ID
					Timesheet__c: dayEntries[0].Timesheet__c,
					Date__c: dateStr,
					Duration__c: 0, // Will sum up all durations
					RecordTypeId: this.component.defaultRecordTypeId,
					Timesheet_entry_specification__c: mergedRow.Timesheet_entry_specification__c,
					Rate_percentage__c: mergedRow.Rate_percentage__c,
					isWeekend: dayEntries[0].isWeekend,
					class: dayEntries[0].class
				};
				
				// Sum up durations and find an existing ID if available
				let totalDuration = 0;
				dayEntries.forEach(entry => {
					if (entry.Duration__c) {
						totalDuration += entry.Duration__c;
					}
					// Use the first available ID
					if (entry.Id && !mergedDay.Id) {
						mergedDay.Id = entry.Id;
					}
				});
				
				// Cap duration at 1439 minutes (23 hours and 59 minutes)
				mergedDay.Duration__c = totalDuration > 0 ? Math.min(totalDuration, 1439) : null;
				
				// Add the merged day to the merged row
				mergedRow.days.push(mergedDay);
			});
			
			// Add the merged row to the results
			mergedRows.push(mergedRow);
		});
		
		// Replace the component's rows with the merged rows
		this.component.rows = mergedRows;
		// console.log('Rows after merging:', JSON.stringify(this.component.rows, null, 2));
	}

	prepareSaveEntries() {
		// Initialize maps for entries to insert, update, and delete
		this.entriesToInsert = {};
		this.entriesToUpdate = {};
		this.entriesToDelete = {};
		
		// Loop through all rows
		this.component.rows.forEach(row => {
			// Process each day in the row
			if (row.days && Array.isArray(row.days)) {
				console.log('Row rate percentage', row.Rate_percentage__c);

				row.days.forEach(day => {
					// Update the day's rate percentage and specification to match the row
					day.Rate_percentage__c = row.Rate_percentage__c;
					day.Timesheet_entry_specification__c = row.Timesheet_entry_specification__c;
					
					console.log('Entry rate percentage (after update)', day.Rate_percentage__c);
					
					// Create a copy of the day entry with necessary fields
					const entry = {
						Id: day.Id,
						Timesheet__c: day.Timesheet__c,
						Date__c: day.Date__c,
						Duration__c: day.Duration__c,
						RecordTypeId: day.RecordTypeId,
						Timesheet_entry_specification__c: row.Timesheet_entry_specification__c,
						Rate_percentage__c: row.Rate_percentage__c
					};

					// Use the helper function to find the old entry
					const oldEntry = this.findOldEntry(day.Id);

					// Case 1: insert (no Id and minimum required fields)
					if (!entry.Id && entry.Duration__c && row.Rate_percentage__c) {
						this.entriesToInsert[day.uuid] = entry;
					}
					// Case 2: update (has Id and oldEntry exists and one of the fields has changed)
					else if (entry.Id && oldEntry) {
						if (entry.Duration__c !== oldEntry.Duration__c
						|| entry.Rate_percentage__c !== oldEntry.Rate_percentage__c
						|| entry.Timesheet_entry_specification__c !== oldEntry.Timesheet_entry_specification__c) {
							// If duration, update the entry
							if(entry.Duration__c) {
								this.entriesToUpdate[day.uuid] = entry;
							}
							// If no duration, delete the entry
							else {
								this.entriesToDelete[day.uuid] = entry; 
							}
						}
					} 
				});
			}
		});

		if(this.component.deletedEntries.size > 0) {
			this.component.deletedEntries.forEach((entry, uuid) => {
				this.entriesToDelete[uuid] = entry;
			});
		}
	}

	findOldEntry(dayId) {
		// First find the original row that contains this day
		const originalRow = this.component.rowsOriginal.find(row => {
			// Check if this row has the day we're looking for
			return row.days && row.days.some(day => day.Id === dayId);
		});
		
		// If we found a row, find the specific day in that row
		if (originalRow && originalRow.days) {
			return originalRow.days.find(day => day.Id === dayId);
		}
		
		// Return null if not found
		return null;
	}

	prepareSaveCommutes() {
		console.log('prepareSaveCommutes');
		if (!this.component.commutes || !this.component.commutesOriginal) return;
		
		// Compare current entries with original entries
		this.component.commutes.forEach(currentEntry => {
			// Find the corresponding original entry
			const originalEntry = this.component.commutesOriginal.find(e => e.Date__c === currentEntry.Date__c);
			
			if (!originalEntry) {
				console.warn('No original entry found for current entry', JSON.stringify(currentEntry, null, 2));
				return;
			}
			
			// Case 1: false -> true (Insert)
			if (currentEntry.value && !originalEntry.value) {
				// New entry - Insert
				this.entriesToInsert[currentEntry.uuid] = {
					Timesheet__c: currentEntry.Timesheet__c,
					Date__c: currentEntry.Date__c,
					RecordTypeId: this.component.commuteRecordTypeId,
					Travel_expenses__c: true
				};
			} 
			// Case 2: true -> false (Delete)
			else if (!currentEntry.value && originalEntry.value && currentEntry.Id) {
				this.entriesToDelete[currentEntry.uuid] = {
					Id: currentEntry.Id,
					Timesheet__c: currentEntry.Timesheet__c,
					Date__c: currentEntry.Date__c
				};
			}
		});
	}
	
	saveEntries(date = null) {
		console.log('Switching dates to:', date);
		console.log('this.entriesToInsert', JSON.stringify(this.entriesToInsert, null, 2));
		console.log('this.entriesToUpdate', JSON.stringify(this.entriesToUpdate, null, 2));
		console.log('this.entriesToDelete', JSON.stringify(this.entriesToDelete, null, 2));
		
		saveEntriesApex({
			timesheetEntriesToInsert: this.entriesToInsert, 
			timesheetEntriesToUpdate: this.entriesToUpdate,
			timesheetEntriesToDelete: this.entriesToDelete
		})
		.then(result => {
			// Clear entries collections
			this.entriesToInsert = {};
			this.entriesToUpdate = {};
			this.entriesToDelete = {};

			console.log('saveEntries result', JSON.stringify(result, null, 2));
			this.showSuccessToast('Timesheet entries saved successfully');

			console.log('refreshCounter before counting', this.component.refreshCounter);

			// OPTIMIZE Dit refresht de data in de wire service
			// OPTIMIZE Ja we hebben afgesproken dit niet doen
			// OPTIMIZE Maar er zit een bug (eerder feature) waarbij de data per week niet meer wordt vernieuwd als je heen en weer schakelt van datums
			// OPTIMIZE Iets met caching. Dus dan kost het maar tijdelijk iets meer server calls, het werkt tenminste wel voor livegang
			// OPTIMIZE Ik heb geen zin of tijd om het uit te zoeken, dus dan maar zo #daddystuff
			
			// Batch updates to reactive properties to avoid multiple wire refreshes
			Promise.resolve().then(() => {
				// Update the date if a new date was provided
				if(date) {
					this.component.entryDate = date instanceof Date ? date : new Date(date);
				}

				// Always increment the counter to ensure a refresh
				this.component.refreshCounter++;
				
				// Set the component back to editable state
				if (!date) {
					// Only restore editable state if we're not changing dates
					// (if changing dates, the wire service will handle it)
					this.component.helpers.uxHelper.setComponentStateToEditable();
				}
				this.component.publishRefresh();
			});

			this.processResults(result);
			
			// this.component.helpers.uxHelper.resetRows();
			// this.component.helpers.uxHelper.setComponentStateToEditable();

			console.log('Rows after save', JSON.stringify(this.component.rows, null, 2));
		})
		.catch(error => {
			// Always restore editable state on error
			this.component.helpers.uxHelper.setComponentStateToEditable();
			this.showErrorToast(error);
		});
	}

	processResults(result) {
		if (!result) return;
		
		console.log('Processing save results:', JSON.stringify(result, null, 2));
		
		// Process each entry in the result
		Object.entries(result).forEach(([uuid, entry]) => {
			console.log('Processing entry with uuid:', uuid);
			
			if (entry && entry.Id) {
				this.processInsertedOrUpdatedEntry(uuid, entry);
			} else {
				this.processDeletedEntry(uuid);
			}
		});
		
		this.removeEmptyRows();
	}
	
	processInsertedOrUpdatedEntry(uuid, entry) {
		console.log(`Entry ${uuid} has Id ${entry.Id} - processing as insert/update`);
		
		// Find the row and day that matches this uuid
		let found = this.updateRegularEntryId(uuid, entry.Id);
		
		// Also check commutes if not found in regular entries
		if (!found && this.component.states.commutesEnabled) {
			found = this.updateCommuteEntryId(uuid, entry.Id);
		}
	}
	
	updateRegularEntryId(uuid, entryId) {
		let found = false;
		
		this.component.rows.forEach(row => {
			if (!row.days || !Array.isArray(row.days)) return;
			
			const dayEntry = row.days.find(day => day.uuid === uuid);
			if (dayEntry) {
				// Update the entry with the new ID
				dayEntry.Id = entryId;
				console.log(`Updated ID for entry with uuid ${uuid} to ${entryId}`);
				found = true;
			}
		});
		
		return found;
	}
	
	updateCommuteEntryId(uuid, entryId) {
		if (!this.component.states.commutesEnabled || !this.component.commutes) return false;
		
		const commuteEntry = this.component.commutes.find(e => e.uuid === uuid);
		if (commuteEntry) {
			commuteEntry.Id = entryId;
			console.log(`Updated ID for commute entry with uuid ${uuid} to ${entryId}`);
			return true;
		}
		
		return false;
	}
	
	processDeletedEntry(uuid) {
		console.log(`Entry ${uuid} has no data - processing as delete`);
		
		this.removeRegularEntry(uuid);
		this.resetCommuteEntry(uuid);
	}
	
	removeRegularEntry(uuid) {
		this.component.rows.forEach(row => {
			if (!row.days || !Array.isArray(row.days)) return;
			
			// Check if this row contains the day to be deleted
			const dayIndex = row.days.findIndex(day => day.uuid === uuid);
			if (dayIndex !== -1) {
				console.log(`Removing day entry with uuid ${uuid} from row`);
				// Filter out the deleted day entry
				row.days = row.days.filter(day => day.uuid !== uuid);
			}
		});
	}
	
	resetCommuteEntry(uuid) {
		if (!this.component.states.commutesEnabled || !this.component.commutes) return;
		
		const commuteIndex = this.component.commutes.findIndex(entry => entry.uuid === uuid);
		if (commuteIndex !== -1) {
			console.log(`Resetting commute entry with uuid ${uuid}`);
			// Reset the commute value to false instead of removing it
			this.component.commutes[commuteIndex].value = false;
			this.component.commutes[commuteIndex].Id = null;
		}
	}
	
	removeEmptyRows() {
		// Remove any rows that now have no days with duration
		const initialRowCount = this.component.rows.length;
		this.component.rows = this.component.rows.filter(row => {
			return row.days && row.days.some(day => day.Duration__c);
		});
		
		if (initialRowCount !== this.component.rows.length) {
			console.log(`Removed ${initialRowCount - this.component.rows.length} empty rows`);
		}
	}
	
	handleSubmit(e) {
		this.component.states.loading = true;
		this.component.states.inputsDisabled = true;
		const timesheetId = this.component.timesheetId;

		console.log('timesheetId', timesheetId);
	
		if(!timesheetId) {
			console.error('No timesheet ID found');
			return;
		}

		submitTimesheetApex({ timesheetId: timesheetId })
		.then(result => {
			console.log('this.component.rows', JSON.stringify(this.component.rows, null, 2));

			this.component.helpers.uxHelper.setChangeTrackingBaseline();

			// Increment refresh counter to trigger fresh data fetch with updated status
			this.component.refreshCounter++;
			
			this.showSuccessToast('Timesheet submitted successfully');
			this.component.states.loading = false;
		})
		.catch(error => {
			this.showErrorToast(error);
			this.component.states.loading = false;
			this.component.states.inputsDisabled = false;
		});
	}

	handleRecall() {
		console.log('handleRecall');
		console.log('this.component.timesheetId', this.component.timesheetId);
		
		// this.component.states.loading = true;
		
		// Prepare the flow input variables
		const input = [{
			name: 'recordId',
			type: 'String',
			value: this.component.timesheetId
		}];

		// Set properties to show the flow modal in the parent component		
		
		this.component.flowInputVariables = input;

		this.component.states.recallModalOpen = true;
	}

	handleExpense() {
		console.log('handleExpense');
		console.log('this.component.timesheetId', this.component.timesheetId);
		
		// this.component.states.loading = true;
		
		// Prepare the flow input variables
		// Build SObject record with Id
		const input = [{
			name: 'recordId',
			type: 'SObject',
			value: {
				Id: this.component.timesheetId,
				attributes: { type: 'Timesheet__c' }
			}
	}];

		// Set properties to show the flow modal in the parent component		
		
		this.component.flowInputVariables = input;
		this.component.states.expenseModalOpen = true;
	}

	handleRecallFinish(e) {
		console.log('Recall flow finished', e.detail);

		// Only process if the flow actually completed successfully
		if (e.detail.status === 'FINISHED') {
			// Close the modal
			this.component.states.recallModalOpen = false;

			// Increment refresh counter to trigger fresh data fetch with updated status
			this.component.refreshCounter++;
			this.component.states.loading = false;
		}
	}
	
	handleExpenseFinish(e) {
		console.log('Expense flow finished', e.detail);

		// Only process if the flow actually completed successfully
		if (e.detail.status === 'FINISHED') {
			// Close the modal
			this.component.states.expenseModalOpen = false;

			// Increment refresh counter to trigger fresh data fetch
			this.component.refreshCounter++;
			this.component.states.loading = false;
		}
	}

	handleRecallFlowModalClose() {
		console.log('Recall flow modal closed');
		this.component.states.recallModalOpen = false;
		this.component.states.loading = false;
	}

	handleExpenseFlowModalClose() {
		console.log('Expense flow modal closed');
		this.component.states.expenseModalOpen = false;
		this.component.states.loading = false;
	}
}