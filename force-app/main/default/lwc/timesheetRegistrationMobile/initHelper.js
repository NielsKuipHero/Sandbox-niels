import notInterestedLabel from '@salesforce/label/c.Not_interested';
import startDateLabel from '@salesforce/label/c.Start_date';
import endDateLabel from '@salesforce/label/c.End_date';
import expectedEndDateLabel from '@salesforce/label/c.Expected_end_date';
import statusLabel from '@salesforce/label/c.Status';
import noEntriesFoundLabel from '@salesforce/label/c.No_entries_found';
import addNewLabel from '@salesforce/label/c.Add_new';
import saveLabel from '@salesforce/label/c.Save';
import submitLabel from '@salesforce/label/c.Submit';
import manageExpensesLabel from '@salesforce/label/c.Manage_expenses';
import todayLabel from '@salesforce/label/c.Today';
import previousWeekLabel from '@salesforce/label/c.Previous_week';
import nextWeekLabel from '@salesforce/label/c.Next_week';
import hoursLabel from '@salesforce/label/c.Hours';
import commutesLabel from '@salesforce/label/c.Commutes';
import selectPlacementLabel from '@salesforce/label/c.Select_placement';
import unsavedChangesLabel from '@salesforce/label/c.Unsaved_changes';
import costCenterLabel from '@salesforce/label/c.Cost_center';
import rateLabel from '@salesforce/label/c.Rate';
import noTimesheetsFoundLabel from '@salesforce/label/c.No_timesheets_found';
import selectDateLabel from '@salesforce/label/c.Select_date';
import timeLabel from '@salesforce/label/c.Time';
import thisWeekLabel from '@salesforce/label/c.This_week';
import openMenuLabel from '@salesforce/label/c.Open_menu';
import summaryLabel from '@salesforce/label/c.Summary';
import loadingLabel from '@salesforce/label/c.Loading';
import timesheetStatusLabel from '@salesforce/label/c.Timesheet_status';
import timesheetSummaryLabel from '@salesforce/label/c.Timesheet_summary';

const labels = {
	notInterested: notInterestedLabel,
	startDate: startDateLabel,
	endDate: endDateLabel,
	expectedEndDate: expectedEndDateLabel,
	status: statusLabel,
	noEntriesFound: noEntriesFoundLabel,
	addNew: addNewLabel,
	save: saveLabel,
	submit: submitLabel,
	manageExpenses: manageExpensesLabel,
	today: todayLabel,
	thisWeek: thisWeekLabel,
	previousWeek: previousWeekLabel,
	nextWeek: nextWeekLabel,
	hours: hoursLabel,
	commutes: commutesLabel,
	selectPlacement: selectPlacementLabel,
	unsavedChanges: unsavedChangesLabel,
	costCenter: costCenterLabel,
	rate: rateLabel,
	noTimesheetsFound: noTimesheetsFoundLabel,
	selectDate: selectDateLabel,
	time: timeLabel,
	thisWeek: thisWeekLabel,
	openMenu: openMenuLabel,
	summary: summaryLabel,
	loading: loadingLabel,
	timesheetStatus: timesheetStatusLabel,
	timesheetSummary: timesheetSummaryLabel
}

export default class InitHelper {
	constructor(component) {
		this.component = component;
	}

	labels = labels;
	getLabels() {
		return this.labels;
	}

	generateUUID() {
		// Simple UUID generator
		return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
			var r = Math.random() * 16 | 0, v = c === 'x' ? r : (r & 0x3 | 0x8);
			return v.toString(16);
		});
	}

	reset() {
		this.component.entries = [];
		this.component.entriesOriginal = [];
		this.component.commutes = [];
		this.component.commutesOriginal = [];

		this.component.states.loading = true;
		this.component.states.timesheetsFound = false;
		this.component.states.entriesFound = false;
		this.component.states.disableSave = true;
		this.component.states.disableAddNewEntry = true;
		this.component.states.actionsDisabled = false;
		this.component.states.inputsDisabled = false;
		this.component.states.showUnsavedChanges = false;
		this.component.states.showSubmitButton = false;
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewEntryButton = false;
		this.component.states.showRecallButton = false;
		this.component.states.recallModalOpen = false;
	}

	buildPlacementConfig(placement) {
		this.component.selectedPlacement = placement;
		this.component.states.costCenterEnabled = placement?.Placement_timesheet_entry_specifications__r?.length > 0;

		this.component.costCenterOptions = this.component.states.costCenterEnabled
		? this.buildCostCenterOptions(placement)
		: [];

		this.component.ratePercentageOptions = placement?.Placement_rate_percentages__r?.length > 0
		? this.buildRatePercentageOptions(placement)
		: [];

		this.component.states.commutesEnabled = placement.Travel_expenses__c;

		this.component.tabs = this.component.states.commutesEnabled
		? this.buildTabs()
		: [];
	}

	buildTimesheetConfig(timesheet) {
		const status = timesheet.Approval_status__c;
		this.component.timesheetId = timesheet.Id;
		this.component.timesheetStatus = status;
		this.component.timesheetStatusTranslated = timesheet.translatedApprovalStatus;
		this.component.timesheetStartDateRaw = timesheet.Start_date__c;
		this.component.timesheetEndDateRaw = timesheet.End_date__c;

		this.component.states.inputsDisabled = status !== 'Open' && status !== 'Withdrawn' && status !== 'Rejected';
	}

	buildRatePercentageOptions(placement) {
		return placement.Placement_rate_percentages__r
			.slice() // Create a copy of the array to avoid modifying the original
			.sort((a, b) => {
				// Sort by Is_standard__c field, placing standard: true first
				if (a.Rate_percentage__r.Is_default__c && !b.Rate_percentage__r.Is_default__c) return -1;
				if (!a.Rate_percentage__r.Is_default__c && b.Rate_percentage__r.Is_default__c) return 1;
				// Secondary sort by name if needed
				return a.Rate_percentage__r.Name.localeCompare(b.Rate_percentage__r.Name);
			})
			.map(ratePercentage => ({
				standard: ratePercentage.Rate_percentage__r.Is_default__c,
				label: ratePercentage.Rate_percentage__r.Name,
				value: ratePercentage.Rate_percentage__c
			}));
	}

	buildCostCenterOptions(placement) {
		return placement.Placement_timesheet_entry_specifications__r.map(entrySpec => ({
			label: entrySpec.Timesheet_entry_specification__r.Name,
			value: entrySpec.Timesheet_entry_specification__c
		}));
	}

	checkForData() {
		// Extract timesheets from placements
		const timesheets = this.component.timesheetData.placements.flatMap(placement => 
			placement.Timesheets__r ? placement.Timesheets__r : []
		);
		
		// Check if timesheets exist
		this.component.states.timesheetsFound = timesheets.length > 0;
		
		// Check if there are any timesheet entries
		this.component.states.entriesFound = timesheets.some(timesheet => 
			timesheet.Timesheet_entries__r && timesheet.Timesheet_entries__r.length > 0
		);
	}

	buildTabs() {
		let tabs = [];
		
		tabs.push({
			label: this.labels.hours,
			icon: 'utility:clock',
			selected: true,
			class: 'slds-tabs_default__item slds-is-active',
			index: 0
		});

		if(this.component.states.commutesEnabled) {
			tabs.push({
				label: this.labels.commutes,
				icon: 'utility:travel_and_places',
				selected: false,
				class: 'slds-tabs_default__item',
				index: -1
			});
		}

		this.component.states.showTabs = tabs.length > 1;
		return tabs;
	}

	buildFloatingMenuItems() {
		this.component.states.showFloatingButton = false;
		let floatingMenuItems = [];

		if(this.component.states.showAddNewEntryButton) {
			floatingMenuItems.push({
				label: this.labels.addNew,
				value: 'addNewEntry',
				icon: 'utility:add',
				disabled: this.component.states.disableAddNewEntry
			});
		}

		if(this.component.states.showSaveButton) {
			floatingMenuItems.push({
				label: this.labels.save,
				value: 'save',
				icon: 'utility:save',
				disabled: this.component.states.disableSave
			});
		}

		if(this.component.states.timesheetsFound) {
			floatingMenuItems.push({
				label: this.labels.summary,
				value: 'summary',
				icon: 'utility:summary',
				disabled: false
			});
		}

		if(floatingMenuItems.length) {
			this.component.states.showFloatingButton = true;
			this.component.floatingMenuItems = floatingMenuItems;
		}
	}

	/**
	 * Builds entry data for timesheet entries for the current date
	 */
	buildEntries() {
		const placement = this.component.timesheetData.placements[0];

		if(placement) {
			this.component.states.placementsFound = true;
		} else {
			console.log('No placement available');
			this.component.states.placementsFound = false;
			this.component.entries = [];
			this.component.entriesOriginal = [];
			return;
		}

		const timesheets = placement.Timesheets__r;
		
		if(timesheets && timesheets.length > 0) {
			this.component.entries = this.processEntriesForCurrentDate(timesheets);
		} else {
			this.component.entries = [];
		}
		
		// Update entries found state
		this.component.states.entriesFound = this.component.entries.length > 0;
	}

	/**
	 * Processes timesheet data into entries for the current date only
	 */
	processEntriesForCurrentDate(timesheets) {
		const currentEntries = [];
		const currentDateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(this.component.entryDate);
		
		// Determine if the current date is a weekend
		const currentDate = new Date(currentDateStr);
		const dayOfWeek = currentDate.getDay(); // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
		const isWeekend = dayOfWeek === 0 || dayOfWeek === 6;
		
		// Collect existing entries from timesheets
		timesheets.forEach(timesheet => {
			if (!timesheet.Timesheet_entries__r?.length) return;
			
			timesheet.Timesheet_entries__r.forEach(entry => {
				// Skip non-default record types (like commutes)
				if (entry.RecordTypeId !== this.component.defaultRecordTypeId) return;
				
				const entryDateStr = entry.Date__c ? entry.Date__c.split('T')[0] : null;
				if (entryDateStr !== currentDateStr) return;
				
				currentEntries.push({
					uuid: this.generateUUID(),
					Id: entry.Id,
					Timesheet__c: entry.Timesheet__c,
					Date__c: currentDateStr,
					Duration__c: entry.Duration__c || null,
					RecordTypeId: this.component.defaultRecordTypeId,
					Timesheet_entry_specification__c: entry.Timesheet_entry_specification__c || null,
					Rate_percentage__c: entry.Rate_percentage__c || null,
					isWeekend: isWeekend
				});
			});
		});
		
		return currentEntries;
	}

	buildCommuteEntries() {
		// Return empty array if no valid timesheets
		if (!this.component.timesheetData?.placements?.length) {
			this.component.commutes = [];
			this.component.commutesOriginal = [];
			return;
		}
		
		const placement = this.component.timesheetData.placements[0];
		if (!placement.Timesheets__r?.length) {
			this.component.commutes = [];
			this.component.commutesOriginal = [];
			return;
		}
		
		// Find the current timesheet based on the timesheetId
		const timesheet = placement.Timesheets__r.find(ts => ts.Id === this.component.timesheetId);
		
		if (!timesheet) {
			this.component.commutes = [];
			this.component.commutesOriginal = [];
			return;
		}
		
		// Use timesheet directly instead of looking up in a map
		const timesheetId = timesheet.Id;
		const timesheetStatus = timesheet.Approval_status__c || 'Open';
		const isEditable = timesheetStatus === 'Open';
		
		// Get start and end dates for the timesheet
		const startDate = new Date(timesheet.Start_date__c.split('T')[0]);
		const endDate = new Date(timesheet.End_date__c.split('T')[0]);
		
		// Initialize date formatter for short weekday names in Dutch locale
		const dayFormatter = new Intl.DateTimeFormat('nl-NL', { weekday: 'short' });
		
		// Create a commute entry for each date in the timesheet's range
		const commutes = [];
		
		// Iterate through all dates in this timesheet's range
		const currentDate = new Date(startDate);
		while (currentDate <= endDate) {
			const dateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(currentDate);
			const dayOfWeek = currentDate.getDay(); // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
			const dayOfMonth = currentDate.getDate();
			
			// Get properly localized short day name (e.g., "ma", "di", "wo")
			const shortDayName = dayFormatter.format(currentDate);
			// Format with first letter capitalized and day of month
			const formattedDate = `${shortDayName.charAt(0).toUpperCase()}${shortDayName.slice(1, 2)} ${dayOfMonth}`;
			
			// Create a new entry with default value of false (no commute)
			commutes.push({
				uuid: this.generateUUID(),
				Id: null, // Will be populated if an existing entry is found
				Date__c: dateStr,
				Timesheet__c: timesheetId,
				RecordTypeId: this.component.commuteRecordType,
				value: false,
				dayLabel: formattedDate,
				isWeekend: (dayOfWeek === 0 || dayOfWeek === 6),
				disabled: !isEditable
			});
			
			// Move to the next day
			currentDate.setDate(currentDate.getDate() + 1);
		}
		
		// Check for existing commute entries
		if (timesheet.Timesheet_entries__r?.length) {
			timesheet.Timesheet_entries__r.forEach(entry => {
				if (entry.RecordTypeId === this.component.commuteRecordTypeId && entry.Date__c) {
					// Get the date string in YYYY-MM-DD format
					const entryDateStr = entry.Date__c.split('T')[0];
					
					// Find the corresponding entry in our array
					const commuteEntry = commutes.find(e => e.Date__c === entryDateStr);
					
					if (commuteEntry) {
						commuteEntry.value = true;
						commuteEntry.Id = entry.Id;
					}
				}
			});
		}
		
		// Sort commutes by date (oldest first)
		commutes.sort((a, b) => new Date(a.Date__c) - new Date(b.Date__c));
		
		// Store the array in the component
		this.component.commutes = commutes;
	}
}