import { LightningElement, api, wire, track } from 'lwc';
import TIMESHEET_ENTRY_OBJECT from "@salesforce/schema/Timesheet_entry__c";
import { getObjectInfo } from "lightning/uiObjectInfoApi";

import { loadStyle } from 'lightning/platformResourceLoader';
import FontAwesome6 from '@salesforce/resourceUrl/FontAwesome6';
import globalStyles from '@salesforce/resourceUrl/globalStyles';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import InitHelper from './initHelper';
import UXHelper from './uxHelper';
import DateHelper from './dateHelper';
import ModalHelper from './modalHelper';
import DMLHelper from './dmlHelper';

import getPlacementsForContact from '@salesforce/apex/TimesheetRegistrationController.getPlacementsForContact';
import getTimesheetData from '@salesforce/apex/TimesheetRegistrationController.getTimesheetData';

export default class TimesheetRegistrationMobile extends LightningElement {
	@api contactId;

	placementsResult;
	timesheetDataResult;
	timesheetData;

	labels;
	
	@track states = {
		loading: 				true,
		showFloatingButton: 	false,
		showTabs: 				false,
		showSaveButton: 		false,
		showAddNewEntryButton: 	false,
		showSubmitButton: 		false,
		showUnsavedChanges: 	false,
		showRecallButton: 		false,
		showExpenseButton: 		false,
		placementsFound: 		false,
		timesheetsFound: 		false,
		entriesFound: 			false,
		disableSave: 			true,
		disableAddNewEntry: 	true,
		costCenterEnabled: 		false,
		actionsDisabled: 		false,
		inputsDisabled: 		false,
		recallModalOpen: 		false,
		expenseModalOpen: 		false,
		hoursView: 				true,
		commuteView: 			false,
		commutesEnabled: 		false,
		floatingMenuOpen: 		false
	}

	helpers = {
		initHelper: new InitHelper(this),
		uxHelper: new UXHelper(this),
		dateHelper: new DateHelper(this),
		modalHelper: new ModalHelper(this),
		dmlHelper: new DMLHelper(this)
	}

	tabs = [];
	@track floatingMenuItems = [];

	entryWeek = [];
	entryDate;

	placements = [];
	selectedPlacement;

	selectedPlacementId;

	placementOptions = [];
	costCenterOptions = [];
	ratePercentageOptions = [];
	
	entries = [];
	entriesOriginal = [];

	timesheetId;
	timesheetStatus = 'Open';
	timesheetStatusTranslated = 'Open';
	timesheetStartDateRaw;
	timesheetEndDateRaw;
	
	commutes = [];
	commutesOriginal = [];

	flowInputVariables;

	defaultRecordTypeId;
	commuteRecordTypeId;
	
	deletedEntries = new Map();

	refreshCounter = 0;

	recallFlow = 'Approvals_Recall_Approvals_for_Record_s';

	constructor() {
		super();
		this.labels = this.helpers.initHelper.getLabels();
	}

	connectedCallback() {
		// Load styles
		loadStyle(this, FontAwesome6 + '/css/all.min.css')
		.catch(error => {
			console.error('Error loading FontAwesome:', error);
		});

		loadStyle(this, globalStyles)
		.catch(error => {
			console.error('Error loading styles:', error);
		});

		// Initialize with today's date
		this.entryDate = this.helpers.dateHelper.dateToYYYYMMDD(new Date());
	}

	@wire(getObjectInfo, { objectApiName: TIMESHEET_ENTRY_OBJECT }) wireDefaultRecordType(objectInfo, error) {
		if(objectInfo) {
			let recordTypeInfo = objectInfo?.data?.recordTypeInfos;

			if(recordTypeInfo) {
				this.defaultRecordTypeId = Object.keys(recordTypeInfo).find(rtype=>(recordTypeInfo[rtype].name === 'Default'));
			}
		}

		if(error) {
			console.error('Error in wireDefaultRecordType:', error);
		}
	}

	@wire(getObjectInfo, { objectApiName: TIMESHEET_ENTRY_OBJECT }) wireCommuteRecordType(objectInfo, error) {
		if(objectInfo) {
			let recordTypeInfo = objectInfo?.data?.recordTypeInfos;

			if(recordTypeInfo) {
				this.commuteRecordTypeId = Object.keys(recordTypeInfo).find(rtype=>(recordTypeInfo[rtype].name === 'Commute'));
			}
		}

		if(error) {
			console.error('Error in wireCommuteRecordType:', error);
		}
	}

	@wire(getPlacementsForContact, { contactId: '$contactId' })
	wiredPlacements(result) {
		this.placementsResult = result;
		this.states.loading = true;
		const {data, error} = this.placementsResult;

		if(data) {
			// console.log('Queried placements:', data);
			this.placements = data;
			
			this.placementOptions = data.map(placement => ({
				label: placement.Name,
				value: placement.Id
			}));

			const selectedPlacement = data[0];
			this.originalSelectedPlacementId = selectedPlacement.Id;
			this.helpers.initHelper.buildPlacementConfig(selectedPlacement);
			this.states.placementsFound = true;

			// console.log('Selected placement: ', selectedPlacement);

			Promise.resolve().then(() => {
				this.selectedPlacementId = selectedPlacement.Id;
				this.entryDate = this.helpers.dateHelper.dateToYYYYMMDD(new Date());
			});

			this.states.loading = false;
		}
		
		if (error) {
			console.error('Error in wiredPlacements:', error);
			this.states.loading = false;
		}
	}

	@wire(getTimesheetData, { placementId: '$selectedPlacementId', entryDate: '$entryDate', refreshCounter: '$refreshCounter' })
	wiredTimesheetData(result) {
		this.helpers.initHelper.reset();

		this.timesheetDataResult = result;
		const {data, error} = this.timesheetDataResult;

		if(data) {
			if(this.selectedPlacementId !== this.originalSelectedPlacementId) {
				const selectedPlacement = this.placements.find(placement => placement.Id === this.selectedPlacementId);
				this.helpers.initHelper.buildPlacementConfig(selectedPlacement);
				this.originalSelectedPlacementId = selectedPlacement.Id;
			}

			this.timesheetData = data;

			// Update the entry week based on the selected date
			this.entryWeek = this.helpers.dateHelper.getWeekArray(this.entryDate);
			this.helpers.initHelper.checkForData();

			if(this.states.timesheetsFound) {
				this.helpers.initHelper.buildTimesheetConfig(data.placements[0].Timesheets__r[0]);
				
				if(this.states.entriesFound) {
					this.helpers.initHelper.buildEntries();
				}

				if(this.states.commutesEnabled) {
					this.helpers.initHelper.buildCommuteEntries();
				}
				
				// Reset change tracking before calculating states
				this.helpers.uxHelper.setChangeTrackingBaseline();
				this.helpers.uxHelper.calculateStates();
				this.helpers.initHelper.buildFloatingMenuItems();
			}

			this.states.loading = false;

			// this.debugInit();
		}
		
		if (error) {
			console.error(error);
			this.states.loading = false;
		}
	}

	debugInit() {
		console.log('Entry date: ', this.entryDate);
		console.log('Refresh counter: ', this.refreshCounter);
		console.log('Selected placement ID: ', this.selectedPlacementId);
		console.log('Timesheet ID: ', this.timesheetId);
		
		console.log('Queried timesheet data: ', this.timesheetData);
		console.log('Current timesheet status: ', this.timesheetStatus);
		console.log('Entries: ', JSON.stringify(this.entries, null, 2));
		console.log('Commute entries: ', JSON.stringify(this.commutes, null, 2));
		console.log('Tabs after processing: ', JSON.stringify(this.tabs, null, 2));
		console.log('States after processing: ', JSON.stringify(this.states, null, 2));
		
		// Debug specifically for summary modal issue
		console.log('=== SUMMARY DEBUG ===');
		console.log('timesheetsFound:', this.states.timesheetsFound);
		console.log('timesheetId exists:', !!this.timesheetId);
		console.log('timesheetId value:', this.timesheetId);
		console.log('Floating menu items:', JSON.stringify(this.floatingMenuItems, null, 2));
	}

	// DML handling methods - delegate to dmlHelper
	handleSave(e) 	{ this.helpers.dmlHelper.handleSave(e); }

	// Date manipulation methods - delegate to dateHelper
	handleDateSelected(e) 	{ this.helpers.dateHelper.handleDateSelected(e); }
	handlePreviousWeek() 	{ this.helpers.dateHelper.handlePreviousWeek(); }
	handleToday() 			{ this.helpers.dateHelper.handleToday(); }
	handleNextWeek() 		{ this.helpers.dateHelper.handleNextWeek(); }
	toggleDatePicker() 		{ this.helpers.dateHelper.toggleDatePicker(); }
	handleDaySelect(e) 		{ this.helpers.dateHelper.handleDaySelect(e); }

	// Modal handling methods - delegate to modalHelper
	handleSummary() 			{ this.helpers.modalHelper.handleSummary(); }
	handleRecallFinish(e) 		{ this.helpers.modalHelper.handleRecallFinish(e); }
	handleFlowModalClose() 		{ this.helpers.modalHelper.handleFlowModalClose(); }
	handleExpenses() 			{ this.helpers.modalHelper.handleExpenses(); }
	handleExpenseFinish(e) 		{ this.helpers.modalHelper.handleExpenseFinish(e); }
	handleExpenseFlowModalClose() { this.helpers.modalHelper.handleExpenseFlowModalClose(); }

	// Interactive methods - delegate to uxHelper
	handleTabClick(e) 			{ this.helpers.uxHelper.handleTabClick(e); }
	handlePlacementChange(e) 	{ this.helpers.uxHelper.handlePlacementChange(e); }
	handleRemoveEntry(e) 		{ this.helpers.uxHelper.handleRemoveEntry(e); }
	checkForChanges() 			{ this.helpers.uxHelper.checkForChanges(); }
	handleInputChange(e) 		{ this.helpers.uxHelper.handleInputChange(e); }
	handleCommuteToggle(e) 		{ this.helpers.uxHelper.handleCommuteToggle(e); }
	handleFloatingMenuClick(e) 	{ this.helpers.uxHelper.handleFloatingMenuClick(e); }
	handleFloatingButtonClick(e) { this.helpers.uxHelper.handleFloatingButtonClick(e); }

	get entriesFound() 			{ return this.states.entriesFound; }
	get loading() 				{ return this.states.loading; }
	get showTabs() 				{ return this.states.showTabs; }
	get recallModalOpen() 		{ return this.states.recallModalOpen; }
	get expenseModalOpen() 		{ return this.states.expenseModalOpen; }
	get timesheetsFound() 		{ return this.states.timesheetsFound; }
	get commuteView() 			{ return this.states.commuteView; }
	get hoursView() 			{ return this.states.hoursView; }
	get actionsDisabled() 		{ return this.states.actionsDisabled; }
	get inputsDisabled() 		{ return this.states.inputsDisabled; }
	get showUnsavedChanges() 	{ return this.states.showUnsavedChanges; }
	get showFloatingButton()	{ return this.states.showFloatingButton; }
	get costCenterEnabled() 	{ return this.states.costCenterEnabled; }

	get placementId() 				{ return this.selectedPlacement?.Id || ''; }
	get placementName() 			{ return this.selectedPlacement?.Name || ''; }
	get placementStartDate() 		{ return this.helpers.dateHelper.formatDateForDisplay(this.selectedPlacement?.Start_date__c) || ''; }
	get placementExpectedEndDate() 	{ return this.helpers.dateHelper.formatDateForDisplay(this.selectedPlacement?.Expected_end_date__c) || ''; }
	get placementEndDate() 			{ return this.helpers.dateHelper.formatDateForDisplay(this.selectedPlacement?.End_date__c) || '-'; }
	get placementStatus() 			{ return this.selectedPlacement?.translatedStatus || ''; }
	get timesheetStatus() 			{ return this.timesheetStatusTranslated || ''; }
	get timesheetStartDate() 		{ return this.helpers.dateHelper.formatDateForDisplay(this.timesheetStartDateRaw) || ''; }
	get timesheetEndDate() 			{ return this.helpers.dateHelper.formatDateForDisplay(this.timesheetEndDateRaw) || ''; }
	get flowApiName() 				{ return this.recallFlow; }
	get expenseFlowApiName() 		{ return 'Timesheets_Expenses_Actions'; }

	// Raw dates for date input min/max attributes (need ISO format)
	get placementStartDateRaw() 		{ return this.selectedPlacement?.Start_date__c || ''; }
	get placementExpectedEndDateRaw() 	{ return this.selectedPlacement?.Expected_end_date__c || ''; }

	get month() { 
		return this.entryWeek && this.entryWeek.length > 0 ? 
			this.helpers.dateHelper.getMonthName(this.entryWeek[0].date) : '';
	}

	get week() { 
		return this.entryWeek && this.entryWeek.length > 0 ? 
			'Week ' + this.helpers.dateHelper.getWeekNumber(this.entryWeek[0].date) : '';
	}

	get floatingActionButtonClass() {
		return this.states.floatingMenuOpen ? 'floating-action-button menu-open' : 'floating-action-button';
	}
}