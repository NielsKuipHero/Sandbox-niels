import { ShowToastEvent } from 'lightning/platformShowToastEvent';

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

	handleOpenDayOverview(event) {
		// Get the day data from the clicked element
		const dayDate = event.currentTarget.dataset.day;
		console.log('Opening day overview for date:', dayDate);
		
		// Try a more general selector first
		const allComponents = this.component.template.querySelectorAll('c-timesheet-day-overview');
		console.log('Found components:', allComponents.length);
		
		// Then try the specific one
		const timesheetDayOverview = this.component.template.querySelector('c-timesheet-day-overview[is-modal="true"]');
		
		if (timesheetDayOverview) {
			// Pass the day date to the component
			timesheetDayOverview.dayDate = dayDate;
			timesheetDayOverview.show();
		} else {
			// If not found with the attribute, try without it
			const anyTimesheetDayOverview = this.component.template.querySelector('c-timesheet-day-overview');
			if (anyTimesheetDayOverview) {
				console.log('Found component without is-modal attribute');
				anyTimesheetDayOverview.dayDate = dayDate;
				anyTimesheetDayOverview.show();
			} else {
				console.error('Timesheet day overview component not found at all');
			}
		}
	}

	handleEditRegistration(event) {
		// Get the registration data from the event
		const { registration, dayData } = event.detail;
		
		// Show the edit modal
		const editModal = this.component.template.querySelector('c-timesheet-registration-edit-modal');
		if (editModal) {
			editModal.registration = registration;
			editModal.dayData = dayData;
			editModal.show();
		} else {
			console.error('Edit modal component not found');
		}
	}

	handleAddRegistration(event) {
		// Get the day data from the event
		const { dayData } = event.detail;
		
		// Show the edit modal with a new registration
		const editModal = this.component.template.querySelector('c-timesheet-registration-edit-modal');
		if (editModal) {
			editModal.registration = {
				id: null, // New registration
				costCenter: '',
				type: '',
				hours: 0
			};
			editModal.dayData = dayData;
			editModal.show();
		} else {
			console.error('Edit modal component not found');
		}
	}

	// handleRowOpenEditModal(event) {
	// 	const { rowId, day, timeEntry } = event.detail;
	// 	console.log(`Opening edit modal for row ${rowId}, day ${day}`);
		
	// 	// Show the edit modal
	// 	const editModal = this.component.template.querySelector('c-timesheet-registration-edit-modal');
	// 	if (editModal) {
	// 		// Find the row
	// 		const row = this.component.rows.find(r => r.uuid === rowId);
			
	// 		editModal.registration = {
	// 			id: rowId,
	// 			day: day,
	// 			costCenter: row?.costCenter,
	// 			ratePercentage: row?.ratePercentage,
	// 			timeEntry: timeEntry
	// 		};
			
	// 		editModal.show();
	// 	} else {
	// 		console.error('Edit modal component not found');
	// 	}
	// }

	handleDayClose(event) {
		console.log('timesheetRegistration handleDayClose');
	}

	handleEditModalClose(event) {
		console.log('Edit modal closed');
	}

	handleEditModalSave(event) {
		console.log('Edit modal saved', event.detail);
		// Process the saved data if needed
		this.component.helpers.uxHelper.checkForChanges();
	}

	handleDaySave(event) {
		console.log('Day overview saved', event.detail);
		// Process the saved data if needed
		this.component.helpers.uxHelper.checkForChanges();
	}
}