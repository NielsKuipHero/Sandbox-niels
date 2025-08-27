import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import saveEntriesApex from '@salesforce/apex/TimesheetRegistrationController.saveTimesheetEntries';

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
		// Disable actions before saving
		this.component.helpers.uxHelper.setComponentStateToLoading();
		
		// Merge similar entries before preparing them for saving
		if(this.component.states.entriesChanged) {
			this.mergeIdenticalEntries();
			this.prepareSaveEntries();
		}
		
		// Prepare commute entries if enabled
		if(this.component.states.commutesEnabled && this.component.states.commutesChanged) {
			this.prepareSaveCommutes();
		}
		
		// Only save if changes were made
		if(this.component.states.changesMade) {
			// console.log('handleSave() ::: Changes have been made, saving entries');
			this.saveEntries(date);
		} else {
			this.component.helpers.uxHelper.setComponentStateToEditable();
		}
	}

	mergeIdenticalEntries() {
		// Create a map to group entries by date, specification, and rate percentage
		const entryGroups = new Map();
		
		// Group entries by their key attributes
		this.component.entries.forEach(entry => {
			// Skip entries with no duration
			if (!entry.Duration__c && !entry.Id) return;
			
			// Create a key using date, specification and rate percentage
			// Use 'null' string for null values to ensure consistent keys
			const dateStr = entry.Date__c;
			const specId = entry.Timesheet_entry_specification__c || 'null';
			const rateId = entry.Rate_percentage__c || 'null';
			const key = `${dateStr}:${specId}:${rateId}`;
			
			if (!entryGroups.has(key)) {
				entryGroups.set(key, []);
			}
			
			entryGroups.get(key).push(entry);
		});
		
		// Create new merged entries array
		const mergedEntries = [];
		
		// Process each group of entries with the same key
		entryGroups.forEach((entries, key) => {
			// If there's only one entry in this group, no merging needed
			if (entries.length === 1) {
				mergedEntries.push(entries[0]);
				return;
			}
			
			// Create a new merged entry with the same date, specification and rate
			const [dateStr, specId, rateId] = key.split(':');
			const mergedEntry = {
				uuid: entries[0].uuid, // Use the first entry's UUID to maintain reference
				Timesheet__c: entries[0].Timesheet__c,
				Date__c: dateStr,
				RecordTypeId: this.component.defaultRecordTypeId,
				Timesheet_entry_specification__c: specId === 'null' ? null : specId,
				Rate_percentage__c: rateId === 'null' ? null : rateId,
				Duration__c: 0 // Will sum up all durations
			};
			
			// Sum up durations and find an existing ID if available
			let totalDuration = 0;
			entries.forEach(entry => {
				if (entry.Duration__c) {
					totalDuration += entry.Duration__c;
				}
				// Use the first available ID
				if (entry.Id && !mergedEntry.Id) {
					mergedEntry.Id = entry.Id;
				}
			});
			
			// Cap duration at 1439 minutes (23 hours and 59 minutes)
			mergedEntry.Duration__c = totalDuration > 0 ? Math.min(totalDuration, 1439) : null;
			
			// Add the merged entry to the results
			mergedEntries.push(mergedEntry);
			
			// Add other entries to be deleted if they have IDs
			// Skip the first entry as it's being used for the merge
			for (let i = 1; i < entries.length; i++) {
				if (entries[i].Id) {
					this.entriesToDelete[entries[i].uuid] = {
						Id: entries[i].Id,
						Timesheet__c: entries[i].Timesheet__c,
						Date__c: entries[i].Date__c
					};
				}
			}
		});
		
		// Replace the component's entries with the merged entries
		this.component.entries = mergedEntries;
	}

	prepareSaveEntries() {
		// Initialize maps for entries to insert, update, and delete
		this.entriesToInsert = {};
		this.entriesToUpdate = {};
		// Don't reset entriesToDelete as it may already contain entries from mergeIdenticalEntries
		if (!this.entriesToDelete) {
			this.entriesToDelete = {};
		}
		
		// Loop through all entries directly
		this.component.entries.forEach(entry => {
			// Skip entries with no duration
			if (!entry.Duration__c && !entry.Id) return;
			
			// Create a copy of the entry with necessary fields
			const entryData = {
				Id: entry.Id,
				Timesheet__c: entry.Timesheet__c,
				Date__c: entry.Date__c,
				Duration__c: entry.Duration__c,
				RecordTypeId: entry.RecordTypeId,
				Timesheet_entry_specification__c: entry.Timesheet_entry_specification__c,
				Rate_percentage__c: entry.Rate_percentage__c
			};

			// Use the helper function to find the old entry
			const oldEntry = this.findOldEntry(entry.uuid);

			// Case 1: insert (no Id and has Duration and Rate_percentage)
			if (!entry.Id && entry.Duration__c && entry.Rate_percentage__c) {
				this.entriesToInsert[entry.uuid] = entryData;
			}
			// Case 2: update (has Id and oldEntry exists and one of the fields has changed)
			else if (entry.Id && oldEntry) {
				if (entry.Duration__c !== oldEntry.Duration__c 
					|| entry.Rate_percentage__c !== oldEntry.Rate_percentage__c 
					|| entry.Timesheet_entry_specification__c !== oldEntry.Timesheet_entry_specification__c) {
					
					// If has duration, update the entry
					if(entry.Duration__c) {
						this.entriesToUpdate[entry.uuid] = entryData;
					}
					// If no duration, delete the entry
					else {
						this.entriesToDelete[entry.uuid] = entryData; 
					}
				}
			} 
			// Case 3: Merged entry with ID but no matching original entry
			else if (entry.Id && !oldEntry && entry.Duration__c) {
				// This is likely a merged entry, so we should update it
				this.entriesToUpdate[entry.uuid] = entryData;
			}
		});

		// Add deleted entries to the delete map
		if(this.component.deletedEntries.size > 0) {
			this.component.deletedEntries.forEach((entry, uuid) => {
				this.entriesToDelete[uuid] = entry;
			});
		}
	}

	findOldEntry(uuid) {
		// Find the original entry with matching uuid
		if (this.component.entriesOriginal) {
			return this.component.entriesOriginal.find(entry => entry.uuid === uuid);
		}
		return null;
	}

	prepareSaveCommutes() {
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
					RecordTypeId: this.component.commuteRecordTypeId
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
			});

			this.processResults(result);
			
			console.log('Entries after save', JSON.stringify(this.component.entries, null, 2));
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
	}

	processInsertedOrUpdatedEntry(uuid, entry) {
		console.log(`Entry ${uuid} has Id ${entry.Id} - processing as insert/update`);
		
		// Find the entry in the current entries
		let found = this.updateRegularEntryId(uuid, entry.Id);
		
		// Also check commutes if not found in regular entries
		if (!found && this.component.states.commutesEnabled) {
			found = this.updateCommuteEntryId(uuid, entry.Id);
		}
	}

	updateRegularEntryId(uuid, entryId) {
		// Find the entry in the current entries
		const entryIndex = this.component.entries.findIndex(e => e.uuid === uuid);
		
		if (entryIndex !== -1) {
			// Update the entry with the new ID
			this.component.entries[entryIndex].Id = entryId;
			console.log(`Updated entry with uuid ${uuid} with ID ${entryId}`);
			return true;
		}
		
		return false;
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
		
		// Find the entry in the current entries
		const entryIndex = this.component.entries.findIndex(e => e.uuid === uuid);
		
		if (entryIndex !== -1) {
			// Delete the entry from the current entries
			this.component.entries.splice(entryIndex, 1);
			console.log(`Deleted entry with uuid ${uuid}`);
		}
		
		// Also check if this is a commute entry
		this.resetCommuteEntry(uuid);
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
}