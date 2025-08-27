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
import noTimesheetsFoundNoSummaryLabel from '@salesforce/label/c.No_timesheets_found_no_summary';
import switchTimesheetLabel from '@salesforce/label/c.Switch_timesheet';
import getPreviousTimesheetLabel from '@salesforce/label/c.Get_previous_timesheet';
import getNextTimesheetLabel from '@salesforce/label/c.Get_next_timesheet';
import onTheRightSideYouCanSwitchPeriodsLabel from '@salesforce/label/c.On_the_right_side_you_can_switch_periods';
import periodDetailsLabel from '@salesforce/label/c.Period_details';
import timesheetDetailsLabel from '@salesforce/label/c.Timesheet_details';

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
	noTimesheetsFoundNoSummary: noTimesheetsFoundNoSummaryLabel,
	switchTimesheet: switchTimesheetLabel,
	getPreviousTimesheet: getPreviousTimesheetLabel,
	getNextTimesheet: getNextTimesheetLabel,
	onTheRightSideYouCanSwitchPeriods: onTheRightSideYouCanSwitchPeriodsLabel,
	periodDetails: periodDetailsLabel,
	timesheetDetails: timesheetDetailsLabel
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
		this.component.rows = [];
		this.component.rowsOriginal = [];
		this.component.commutes = [];
		this.component.commutesOriginal = [];
		this.component.deletedEntries = new Map();
		this.component.timesheetStatus = 'Open';
		this.component.timesheetId = null;
		this.component.timesheetIdPerDayMap = new Map();

		this.component.states.loading = true;
		this.component.states.timesheetsFound = false;
		this.component.states.entriesFound = false;
		this.component.states.disableSave = true;
		this.component.states.disableAddNewRow = true;
		this.component.states.disableCostCenter = false;
		this.component.states.actionsDisabled = false;
		this.component.states.inputsDisabled = false;
		this.component.states.showUnsavedChanges = false;
		this.component.states.showSubmitButton = false;
		this.component.states.showSaveButton = false;
		this.component.states.showAddNewRowButton = false;
		this.component.states.recallModalOpen = false;
		this.component.states.changesMade = false;
		this.component.states.rowsChanged = false;
		this.component.states.commutesChanged = false;
		this.component.states.showTimesheetSwitch = false;
		this.component.states.disabledTimesheetSwitchLeft = false;
		this.component.states.disabledTimesheetSwitchRight = false;
		this.component.states.showRecallButton = false;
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
		// console.log('buildTimesheetConfig', JSON.stringify(timesheet, null, 2));
		const status = timesheet.Approval_status__c;

		// console.log('status', status);

		this.component.timesheetId = timesheet.Id;
		this.component.timesheetStatus = status;
		this.component.timesheetStatusTranslated = timesheet.translatedApprovalStatus;
		this.component.timesheetStartDateRaw = timesheet.Start_date__c;
		this.component.timesheetEndDateRaw = timesheet.End_date__c;
		this.component.timesheetRejected = status === 'Rejected';
		// this.component.timesheetRejectedReason = timesheet.Rejected_reason__c;
		this.component.states.inputsDisabled = status !== 'Open' && status !== 'Withdrawn' && status !== 'Rejected';

		// console.log('this.component.states.inputsDisabled', this.component.states.inputsDisabled);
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

	buildTabs() {
		let tabs = [];
		
		tabs.push({
			label: 'Hours',
			icon: 'utility:clock',
			selected: true,
			class: 'slds-tabs_default__item slds-is-active',
			index: 0
		});

		if(this.component.states.commutesEnabled) {
			tabs.push({
				label: 'Commutes',
				icon: 'utility:travel_and_places',
				selected: false,
				class: 'slds-tabs_default__item',
				index: -1
			});
		}

		this.component.states.showTabs = tabs.length > 1;
		return tabs;
	}

	buildTimesheetIdPerDayMap() {
		// Return empty map if no valid entry week
		if (!this.component.entryWeek?.length) {
			console.warn('DEBUG: No entryWeek found for buildTimesheetIdPerDayMap');
			return;
		}
		
		console.log('DEBUG: Building timesheetIdPerDayMap for entryWeek:', this.component.entryWeek.map(day => ({
			date: this.component.helpers.dateHelper.dateToYYYYMMDD(day.date),
			formatted: day.formatted
		})));
		
		// Create a map of date strings to timesheet IDs
		const timesheetMap = new Map();
		
		this.component.entryWeek.forEach(dayInfo => {
			// Format date as YYYY-MM-DD
			const dateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(dayInfo.date);
			
			// Default to null
			timesheetMap.set(dateStr, null);
			console.log(`DEBUG: Set ${dateStr} to null (default)`);
			
			// Find a matching timesheet (only if timesheets exist)
			if (this.component.timesheetData?.placements?.length) {
				let foundMatch = false;
				
				this.component.timesheetData.placements.forEach(placement => {
					// Skip if we already found a match or if there are no timesheets
					if (foundMatch || !placement.Timesheets__r?.length) {
						if (!placement.Timesheets__r?.length) {
							console.log(`DEBUG: No timesheets found in placement ${placement.Name || placement.Id}`);
						}
						return;
					}
					
					placement.Timesheets__r.forEach(timesheet => {
						// Skip if we already found a match
						if (foundMatch) return;
						
						// Compare dates by converting to YYYY-MM-DD strings to ignore time components
						const startDateStr = timesheet.Start_date__c.split('T')[0];
						const endDateStr = timesheet.End_date__c.split('T')[0];
						const dayDateStr = dateStr;
						
						console.log(`DEBUG: Checking timesheet ${timesheet.Id}: ${startDateStr} <= ${dayDateStr} <= ${endDateStr}`);
						console.log(`DEBUG: Start check: ${dayDateStr >= startDateStr}, End check: ${dayDateStr <= endDateStr}`);
						
						if (dayDateStr >= startDateStr && dayDateStr <= endDateStr) {
							timesheetMap.set(dateStr, timesheet.Id);
							foundMatch = true;
							console.log(`DEBUG: Found match! Set ${dateStr} to timesheet ${timesheet.Id}`);
						}
					});
				});
			} else {
				console.log('DEBUG: No placement data found for timesheetIdPerDayMap');
			}
		});
		
		console.log('DEBUG: Final timesheetIdPerDayMap:', Object.fromEntries(timesheetMap));
		
		// this.component.timesheetId = timesheetMap.values().next().value;
		
		// Return the Map directly instead of converting to an object
		this.component.timesheetIdPerDayMap = timesheetMap;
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

	/**
	 * Builds row data for timesheet entries
	 */
	buildRows() {
		const placement = this.component.timesheetData.placements[0];

		if(placement) {
			this.component.states.placementsFound = true;
		} else {
			console.log('No placement available');
			this.component.states.placementsFound = false;
			return [];
		}

		const timesheets = placement.Timesheets__r;

		if(timesheets?.length) {
			this.component.states.timesheetsFound = true;
		} else {
			console.log('No timesheets available for this placement');
			this.component.states.timesheetsFound = false;
			return [];
		}

		const rows = this.processTimesheetsIntoRows(timesheets);
		this.component.rows = rows;
		this.component.rowsOriginal = JSON.parse(JSON.stringify(rows));

		// Check if there are any timesheet entries
		this.component.states.entriesFound = rows.length > 0;
		
		// Mark the used rate percentages as unavailable in the options
		if (this.component.ratePercentageOptions?.length) {
			// Collect all rate percentage IDs that are in use
			const usedRateIds = new Set();
			rows.forEach(row => {
				if (row.Rate_percentage__c) {
					usedRateIds.add(row.Rate_percentage__c);
				}
			});
			
			// Mark used rate percentages as unavailable in the options
			this.component.ratePercentageOptions.forEach(option => {
				if (usedRateIds.has(option.value)) {
					option.available = false;
				}
			});
		}
	}

	processTimesheetsIntoRows(timesheets) {
		const rowMap = this.createRowMapFromTimesheets(timesheets);
		const rows = Array.from(rowMap.values());
		this.sortRowsBySpecAndRate(rows);
		return rows;
	}

	/**
	 * Creates a map of rows from timesheet data
	 */
	createRowMapFromTimesheets(timesheets) {
		const rowMap = new Map();
		
		timesheets.forEach(timesheet => {
			if (!timesheet.Timesheet_entries__r?.length) return;
			
			// Filter out entries that don't have the default record type
			const hourEntries = timesheet.Timesheet_entries__r.filter(entry => 
				entry.RecordTypeId === this.component.defaultRecordTypeId
			);
			
			if (hourEntries.length === 0) return;
			
			// Get entries that are in the current week
			const entriesInCurrentWeek = this.filterEntriesInCurrentWeek(hourEntries);
			
			// Skip if no entries in current week
			if (entriesInCurrentWeek.length === 0) return;
			
			const entriesByDate = this.mapEntriesByDate(entriesInCurrentWeek);
			const entriesBySpecAndRate = this.groupEntriesBySpecAndRate(entriesInCurrentWeek);
			
			this.createRowsForEachSpecRateCombination(rowMap, entriesBySpecAndRate, entriesByDate, timesheet.Id);
		});
		
		return rowMap;
	}

	/**
	 * Filter entries to only include those that fall within the current entry week
	 */
	filterEntriesInCurrentWeek(entries) {
		// Create a Set of date strings in the current week for efficient lookup
		const currentWeekDates = new Set();
		this.component.entryWeek.forEach(dayInfo => {
			const dateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(dayInfo.date);
			currentWeekDates.add(dateStr);
		});
		
		// Filter entries to only include those in the current week
		return entries.filter(entry => {
			if (!entry.Date__c) return false;
			const entryDateStr = entry.Date__c.split('T')[0]; // Handle ISO date format if present
			return currentWeekDates.has(entryDateStr);
		});
	}

	/**
	 * Creates rows for each unique specification and rate combination
	 */
	createRowsForEachSpecRateCombination(rowMap, entriesBySpecAndRate, entriesByDate, timesheetId) {
		entriesBySpecAndRate.forEach((entries, key) => {
			const [specId, rateId] = key.split(':');
			const uuid = this.generateUUID();
			
			rowMap.set(uuid, {
				uuid: uuid,
				Timesheet_entry_specification__c: specId === 'null' ? null : specId,
				Rate_percentage__c: rateId === 'null' ? null : rateId,
				days: []
			});
			
			const row = rowMap.get(uuid);
			this.populateRowDays(row, entriesByDate, timesheetId);
		});
	}

	/**
	 * Creates rows for each unique specification and rate combination
	 */
	mapEntriesByDate(entries) {
		const entriesByDate = new Map();

		entries.forEach(entry => {
			if (entry.Date__c) {
				// If this date already has entries, add to the array
				if (entriesByDate.has(entry.Date__c)) {
					entriesByDate.get(entry.Date__c).push(entry);
				} else {
					// Otherwise create a new array with this entry
					entriesByDate.set(entry.Date__c, [entry]);
				}
			}
		});
		
		return entriesByDate;
	}

	/**
	 * Groups entries by their specification and rate percentage
	 * Now only considers entries that are in the current week
	 */
	groupEntriesBySpecAndRate(entries) {
		const entriesBySpecAndRate = new Map();
		
		entries.forEach(entry => {
			// Create a unique key using the actual values or null
			const specId = entry.Timesheet_entry_specification__c || 'null';
			const rateId = entry.Rate_percentage__c || 'null';
			const key = `${specId}:${rateId}`;
			
			if (!entriesBySpecAndRate.has(key)) {
				entriesBySpecAndRate.set(key, []);
			}
			
			entriesBySpecAndRate.get(key).push(entry);
		});
		
		return entriesBySpecAndRate;
	}

	/**
	 * Adds entry objects for each day of the week to the row
	 */
	populateRowDays(row, entriesByDate, timesheetId) {
		// Use entryWeek directly instead of recalculating dates
		this.component.entryWeek.forEach(dayInfo => {
			const dateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(dayInfo.date);
			const existingEntries = entriesByDate.get(dateStr) || [];
			
			row.days.push(this.createDayEntry(
				existingEntries, 
				row, 
				timesheetId, 
				dateStr, 
				dayInfo.isWeekend, 
				dayInfo.class // Use the class directly from entryWeek
			));
		});
	}

	/**
	 * Creates a day entry object, using existing entry data if available
	 */
	createDayEntry(existingEntries, row, timesheetId, dateStr, isWeekend, cellClass) {
		const specId = row.Timesheet_entry_specification__c;
		const rateId = row.Rate_percentage__c;
		
		// Get timesheet ID from the map for this date
		const mapTimesheetId = this.component.timesheetIdPerDayMap?.get(dateStr);
		
		// Create base entry object with default values
		const baseEntry = {
			uuid: this.generateUUID(),
			Id: null,
			Timesheet__c: timesheetId,
			Date__c: dateStr,
			Duration__c: null,
			RecordTypeId: this.component.defaultRecordTypeId,
			RecordTypeName: 'Default',
			Timesheet_entry_specification__c: row.Timesheet_entry_specification__c,
			Rate_percentage__c: row.Rate_percentage__c,
			isWeekend: isWeekend,
			class: cellClass,
			render: mapTimesheetId !== null
		};
		
		// If there are existing entries, find a matching one
		if (existingEntries && existingEntries.length > 0) {
			const matchingEntry = existingEntries.find(entry => 
				this.isMatchingEntry(entry, specId, rateId)
			);
			
			if (matchingEntry) {
				return {
					...baseEntry,
					Id: matchingEntry.Id,
					Timesheet__c: matchingEntry.Timesheet__c,
					Duration__c: matchingEntry.Duration__c || 0,
					Timesheet_entry_specification__c: matchingEntry.Timesheet_entry_specification__c || null,
					Rate_percentage__c: matchingEntry.Rate_percentage__c || null,
					RecordTypeName: matchingEntry.RecordType.Name
				};
			}
		}
		
		return baseEntry;
	}

	/**
	 * Checks if an entry matches the given specification and rate
	 */
	isMatchingEntry(existingEntry, specId, rateId) {
		if (!existingEntry) return false;
		
		// Check if specification matches - either both are the same or both are null/undefined
		const specMatches = (existingEntry.Timesheet_entry_specification__c === specId) || 
							(!existingEntry.Timesheet_entry_specification__c && !specId);
		
		// Check if rate percentage matches - either both are the same or both are null/undefined
		const rateMatches = (existingEntry.Rate_percentage__c === rateId) ||
							(!existingEntry.Rate_percentage__c && !rateId);
		
		// Check if type is Default or matches the none case
		const typeMatches = existingEntry.RecordTypeId === this.component.defaultRecordTypeId;
		
		return specMatches && rateMatches && typeMatches;
	}

	/**
	 * Sorts rows by specification and rate percentage
	 */
	sortRowsBySpecAndRate(rows) {
		rows.sort((a, b) => {
			if (a.Timesheet_entry_specification__c < b.Timesheet_entry_specification__c) return -1;
			if (a.Timesheet_entry_specification__c > b.Timesheet_entry_specification__c) return 1;
			if (a.Rate_percentage__c < b.Rate_percentage__c) return -1;
			if (a.Rate_percentage__c > b.Rate_percentage__c) return 1;
			return 0;
		});
	}

	buildCommuteEntries() {
		// No need to check timesheet status - will use global state
		
		// Create an array of commute entries
		const commutes = [];
		
		// Initialize entries for all days in the week
		this.component.entryWeek.forEach(dayInfo => {
			const dateStr = this.component.helpers.dateHelper.dateToYYYYMMDD(dayInfo.date);
			
			// Get the timesheet ID for this date
			const timesheetId = this.component.timesheetIdPerDayMap.get(dateStr);
			
			// Create a new entry with default value of false (no commute)
			commutes.push({
				uuid: this.generateUUID(),
				Id: null, // Will be populated if an existing entry is found
				Date__c: dateStr,
				Timesheet__c: timesheetId,
				RecordTypeId: this.component.commuteRecordTypeId,
				value: false,
				dayLabel: dayInfo.formatted,
				render: timesheetId !== null
			});
		});
		
		// Check existing commute entries and update our new array
		this.component.timesheetData.placements.forEach(placement => {
			if (!placement.Timesheets__r?.length) return;
			
			placement.Timesheets__r.forEach(timesheet => {
				if (!timesheet.Timesheet_entries__r?.length) return;
				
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
			});
		});
		
		// Store the array in the component
		this.component.commutes = commutes;
	}
}