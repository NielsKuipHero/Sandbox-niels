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
			this.component.states.addNewEntry = false;
		}

		this.component.tabs.forEach(tab => {
			tab.selected = tab.label === tabLabel;
			tab.class = tab.label === tabLabel ? 'slds-tabs_default__item slds-is-active' : 'slds-tabs_default__item';
			tab.index = tab.label === tabLabel ? 0 : -1;
		});
		
		this.component.helpers.uxHelper.calculateStates();
		this.component.helpers.initHelper.buildFloatingMenuItems();

		// console.log('handleTabClick() ::: floatingMenuItems', JSON.stringify(this.component.floatingMenuItems, null, 2));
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
		this.checkForChanges();
	}

	isEditableStatus(status) {
		return ['Open', 'Withdrawn', 'Rejected'].includes(status);
	}

	resetAllStates() {
		// Set all action buttons to hidden by default
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewEntryButton = false;
		this.component.states.showSubmitButton = false;
		this.component.states.showRecallButton = false;
		this.component.states.showExpenseButton = false;
		
		// Set all inputs to disabled by default
		this.component.states.actionsDisabled = true;
		this.component.states.inputsDisabled = true;
		this.component.states.disableSave = true;
		this.component.states.disableSubmit = true;
		this.component.states.disableAddNewEntry = true;
	}

	applyEditableStates(forceSaveDisabled) {
		// Show action buttons for editable states
		this.component.states.showSaveButton = true;
		this.component.states.showAddNewEntryButton = this.component.states.hoursView;
		this.component.states.showSubmitButton = true;
		this.component.states.showRecallButton = false;
		this.component.states.showExpenseButton = true;
		
		// Enable inputs and actions (unless force disabled)
		this.component.states.actionsDisabled = forceSaveDisabled;
		this.component.states.inputsDisabled = forceSaveDisabled;
		this.component.states.disableSave = forceSaveDisabled;
		this.component.states.disableSubmit = forceSaveDisabled;
		this.component.states.disableAddNewEntry = forceSaveDisabled;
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
		this.component.selectedPlacementId = e.detail.value;
		
		// Reset the entry date to today when changing placements
		this.component.entryDate = this.component.helpers.dateHelper.dateToYYYYMMDD(new Date());
		
		// Reset the refresh counter to trigger a data reload
		this.component.refreshCounter = (this.component.refreshCounter || 0) + 1;
	}

	handleRemoveEntry(e) {
		const uuid = e.target.dataset.uuid;
		const entryIndex = this.component.entries.findIndex(entry => entry.uuid === uuid);
		
		if (entryIndex !== -1) {
			// Store any entries with IDs for deletion
			if (this.component.entries[entryIndex].Id) {
				this.component.deletedEntries.set(uuid, this.component.entries[entryIndex]);
			}
			
			// Create a new array without the removed entry to ensure reactivity
			this.component.entries = [
				...this.component.entries.slice(0, entryIndex),
				...this.component.entries.slice(entryIndex + 1)
			];

			this.component.states.entriesFound = this.component.entries.length > 0;
			
			// Check for changes
			this.checkForChanges();
		}
	}

	checkForChanges() {
		// Check if entries have changed
		// console.log('checkForChanges() ::: entries');
		const changedEntries = this.hasDataChanged(
			this.component.entries, 
			this.component.entriesOriginal
		);
		
		// Check if commutes have changed
		// console.log('checkForChanges() ::: commutes');
		const changedCommutes = this.hasDataChanged(
			this.component.commutes, 
			this.component.commutesOriginal
		);

		// Update component state
		this.component.states.entriesChanged = changedEntries;
		this.component.states.commutesChanged = changedCommutes;
		this.component.states.changesMade = changedEntries || changedCommutes;

		// if(changedEntries) {
		// 	console.log('this.component.entries', JSON.stringify(this.component.entries, null, 2));
		// 	console.log('this.component.entriesOriginal', JSON.stringify(this.component.entriesOriginal, null, 2));
		// }

		// if(changedCommutes) {
		// 	console.log('this.component.commutes', JSON.stringify(this.component.commutes, null, 2));
		// 	console.log('this.component.commutesOriginal', JSON.stringify(this.component.commutesOriginal, null, 2));
		// }
		
		// Update UI states based on changes
		this.component.states.disableSave = !this.component.states.changesMade;
		this.component.states.showUnsavedChanges = this.component.states.changesMade;

		// Update the floating menu items to reflect the change in save button state
		this.component.helpers.initHelper.buildFloatingMenuItems();
		
		// Log changes for debugging
		// console.log('checkForChanges() ::: changesMade', this.component.states.changesMade);
	}

	/**
	 * Set the baseline for change tracking by storing deep copies of current data
	 * Called after initial data load and after successful saves
	 */
	setChangeTrackingBaseline() {
		this.component.entriesOriginal = JSON.parse(JSON.stringify(this.component.entries));

		if(this.component.states.commutesEnabled) {
			this.component.commutesOriginal = JSON.parse(JSON.stringify(this.component.commutes));
		}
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
		const uuid = e.target.dataset.uuid;
		const field = e.target.dataset.field;
		const value = e.detail.value;
		
		// Find the entry that needs to be updated
		const entryIndex = this.component.entries.findIndex(entry => entry.uuid === uuid);
		
		if (entryIndex !== -1) {
			// Create a new entry object with the updated field
			const updatedEntry = {
				...this.component.entries[entryIndex],
				[field]: value
			};
			
			// Create a new array with the updated entry
			this.component.entries = [
				...this.component.entries.slice(0, entryIndex),
				updatedEntry,
				...this.component.entries.slice(entryIndex + 1)
			];
			
			console.log(`Entry ${uuid} ${field} changed to ${value}`);
			
			// Check for changes
			this.checkForChanges();
		}
	}

	handleCommuteToggle(e) {
		const day = e.target.dataset.day;
		const checked = e.target.checked;
		
		// Find the entry for this day and update its value
		const entry = this.component.commutes.find(e => e.Date__c === day);

		if (entry) {
			entry.value = checked;
		}
		
		this.checkForChanges();
	}

	handleFloatingButtonClick(e) {
		// Toggle the floating menu state for mobile devices
		e.stopPropagation();
		this.component.states.floatingMenuOpen = !this.component.states.floatingMenuOpen;
		
		// Add event listener to close menu when clicking outside (mobile-friendly)
		if (this.component.states.floatingMenuOpen) {
			// Use setTimeout to ensure the event listener is added after this click event
			setTimeout(() => {
				document.addEventListener('click', this.closeFloatingMenuOnOutsideClick.bind(this), { once: true });
			}, 0);
		}
	}

	closeFloatingMenuOnOutsideClick(e) {
		// Close menu when clicking outside of the floating action button
		const floatingButton = this.component.template.querySelector('.floating-action-button');
		if (floatingButton && !floatingButton.contains(e.target)) {
			this.component.states.floatingMenuOpen = false;
		}
	}

	handleFloatingMenuClick(e) {
		// Prevent event bubbling
		e.stopPropagation();
		
		const element = e.target.closest('[data-action]');

		if(element) {
			const action = element.dataset.action;
			
			// Always close the menu after clicking any item (mobile-friendly)
			this.component.states.floatingMenuOpen = false;
			
			// Only execute action if the item is not disabled
			if (action === 'addNewEntry' && !this.component.states.disableAddNewEntry) {
				this.addNewEntry();
			} else if (action === 'save' && !this.component.states.disableSave) {
				this.component.handleSave();
			} else if (action === 'summary') {
				this.component.handleSummary();
			}
			// If item is disabled, menu still closes but no action is executed
		}
	}

	addNewEntry() {
		// Create a new empty entry
		const currentDateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(this.component.entryDate);
		const currentDate = new Date(currentDateStr);
		const dayOfWeek = currentDate.getDay(); // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
		const isWeekend = dayOfWeek === 0 || dayOfWeek === 6;
		
		const newEntry = {
			uuid: this.component.helpers.initHelper.generateUUID(),
			Id: null,
			Timesheet__c: this.component.timesheetId,
			Date__c: currentDateStr,
			Duration__c: null,
			RecordTypeId: this.component.defaultRecordTypeId,
			Timesheet_entry_specification__c: null,
			Rate_percentage__c: null,
			isWeekend: isWeekend
		};
		
		// Add the new entry to the entries array
		this.component.entries = [...this.component.entries, newEntry];
		this.component.states.entriesFound = true;
		
		// Check for changes
		this.checkForChanges();
	}
	
	setComponentStateToLoading() {
		this.component.states.loading = true;
		this.component.states.showFloatingButton = false;
		this.component.states.actionsDisabled = true;
		this.component.states.inputsDisabled = true;
	}

	setComponentStateToEditable() {
		this.component.states.loading = false;
		this.component.states.showFloatingButton = true;
		this.component.states.actionsDisabled = false;
		this.component.states.inputsDisabled = false;
	}
	
	setComponentStateToSubmitted() {
		this.component.states.showSubmitButton = false;
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewEntryButton = false;
		this.component.states.showRecallButton = true;
		this.component.states.actionsDisabled = true;
		this.component.states.inputsDisabled = true;
	}
	
	setComponentStateToApproved() {
		this.component.states.showSubmitButton = false;
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewEntryButton = false;
		this.component.states.showRecallButton = false; // ← Key difference: no recall for Approved!
		this.component.states.actionsDisabled = true;
		this.component.states.inputsDisabled = true;
	}
}