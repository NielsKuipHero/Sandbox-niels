import { LightningElement, api, wire, track } from 'lwc';
import TIMESHEET_ENTRY_OBJECT from "@salesforce/schema/Timesheet_entry__c";
import { getObjectInfo } from "lightning/uiObjectInfoApi";

import { loadStyle } from 'lightning/platformResourceLoader';
import FontAwesome6 from '@salesforce/resourceUrl/FontAwesome6';
import globalStyles from '@salesforce/resourceUrl/globalStyles';

import InitHelper from './initHelper';
import UXHelper from './uxHelper';
import DateHelper from './dateHelper';
import ModalHelper from './modalHelper';
import DMLHelper from './dmlHelper';

import getPlacementsForContact from '@salesforce/apex/TimesheetRegistrationController.getPlacementsForContact';
import getTimesheetData from '@salesforce/apex/TimesheetRegistrationController.getTimesheetData';

import { publish, MessageContext } from "lightning/messageService";
import TIMESHEET_REFRESH_CHANNEL from "@salesforce/messageChannel/Timesheet_refresh__c";

export default class TimesheetRegistration extends LightningElement {
	@api contactId;

	placementsResult;
	timesheetDataResult;
	timesheetData;

	labels;
	
	@track states = {
		loading: 					true,
		showTabs: 					false,
		showSaveButton: 			false,
		showAddNewRowButton: 		false,
		showSubmitButton: 			false,
		showUnsavedChanges: 		false,
		showTimesheetSwitch: 		false,
		placementsFound: 			false,
		timesheetsFound: 			false,
		entriesFound: 				false,
		disableSave: 				true,
		disableAddNewRow: 			true,
		disableCostCenter: 			false, // For frontend
		recallModalOpen: 			false,
		expenseModalOpen: 			false,
		hoursView: 					true,
		commuteView: 				false,
		commutesEnabled: 			false,
		actionsDisabled: 			false,
		inputsDisabled: 			false,
		changesMade: 				false,
		rowsChanged: 				false,
		commutesChanged: 			false,
		costCenterEnabled: 			false, // For backend
		showTimesheetSwitchLeft: 	false,
		showTimesheetSwitchRight:	false,
		showRecallButton: 			false,
		showExpenseButton: 			false
	}

	helpers = {
		initHelper: new InitHelper(this),
		uxHelper: new UXHelper(this),
		dateHelper: new DateHelper(this),
		modalHelper: new ModalHelper(this),
		dmlHelper: new DMLHelper(this)
	}

	tabs = [];

	entryDate;
	entryWeek;

	placements = [];
	originalSelectedPlacementId;
	selectedPlacement;
	selectedPlacementId;

	placementOptions = [];
	costCenterOptions = [];
	ratePercentageOptions = [];
	standardRatePercentage;

	rows = [];
	rowsOriginal = [];
	
	commutes = [];
	commutesOriginal = []

	timesheetIdPerDayMap = new Map();
	timesheetStatus = 'Open'; // Default status

	timesheetId;
	timesheetStartDateRaw;
	timesheetEndDateRaw;
	timesheetStatusTranslated;
	timesheetRejected = false;
	// timesheetRejectedReason;
	flowInputVariables;

	defaultRecordTypeId;
	commuteRecordTypeId;

	refreshCounter = 0;
	
	deletedEntries = new Map();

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
		// console.log('wiredTimeSheetData');
		this.helpers.initHelper.reset();

		this.timesheetDataResult = result;
		const {data, error} = this.timesheetDataResult;

		console.log('wiredTimesheetData', JSON.stringify(data, null, 2));
		console.log('DEBUG: selectedPlacementId', this.selectedPlacementId);
		console.log('DEBUG: entryDate', this.entryDate);
		
		// Additional debugging for timesheet data
		if(data && data.placements && data.placements.length > 0) {
			const placement = data.placements[0];
			console.log('DEBUG: Placement found:', placement.Name);
			console.log('DEBUG: Timesheets__r:', placement.Timesheets__r);
			
			if(placement.Timesheets__r && placement.Timesheets__r.length > 0) {
				placement.Timesheets__r.forEach((timesheet, index) => {
					console.log(`DEBUG: Timesheet ${index}:`, {
						Id: timesheet.Id,
						Start_date__c: timesheet.Start_date__c,
						End_date__c: timesheet.End_date__c,
						Approval_status__c: timesheet.Approval_status__c
					});
				});
			} else {
				console.warn('DEBUG: No timesheets found in Timesheets__r for entryDate:', this.entryDate);
			}
		}

		if(data) {
			if(this.selectedPlacementId !== this.originalSelectedPlacementId) {
				const selectedPlacement = this.placements.find(placement => placement.Id === this.selectedPlacementId);
				this.helpers.initHelper.buildPlacementConfig(selectedPlacement);
				this.originalSelectedPlacementId = selectedPlacement.Id;
			}
			
			this.timesheetData = data;
			
			this.entryWeek = this.helpers.dateHelper.getWeekArray(this.entryDate);
			this.helpers.initHelper.checkForData();

			// Always build the timesheetIdPerDayMap to determine which days have timesheets
			this.helpers.initHelper.buildTimesheetIdPerDayMap();

			// Check if any timesheet ID is null (meaning there's a day without a timesheet)
			// This should happen regardless of whether timesheets were found for this specific query
			const hasNullTimesheetId = Array.from(this.timesheetIdPerDayMap.values()).includes(null);

			// Also check if week spans 2 different months (potential mid-week start scenario)
			const hasTwoDifferentMonths = this.helpers.dateHelper.weekSpansTwoMonths(this.entryWeek);

			if(hasNullTimesheetId || hasTwoDifferentMonths) {
				this.states.showTimesheetSwitch = true;
				this.helpers.uxHelper.setTimesheetSwitchStates(this.timesheetIdPerDayMap, this.entryDate);
			} else {
				this.states.showTimesheetSwitch = false;
			}

			if(this.states.timesheetsFound) {
				this.helpers.initHelper.buildTimesheetConfig(data.placements[0].Timesheets__r[0]);
				
				if(this.states.entriesFound) {
					this.helpers.initHelper.buildRows();
				}

				if(this.states.commutesEnabled) {
					this.helpers.initHelper.buildCommuteEntries();
				}
				
				// Reset change tracking before calculating states
				this.helpers.uxHelper.setChangeTrackingBaseline();
				
				// Calculate overall component state
				this.helpers.uxHelper.calculateStates();
				
				// Reset change tracking after loading
			}

			// Set the component to editable state now that data is loaded
			this.states.loading = false;
			this.states.actionsDisabled = false;
			
			// fetch('https://api.ipify.org?format=json').then(response => response.json()).then(data => {
			// 	if (data.ip === '195.35.249.134') {
					this.debugInit();
			// 	}
			// });
		}
		
		if (error) {
			console.error(error);
			this.states.loading = false;
			this.states.actionsDisabled = false;
		}
	}

	@wire(MessageContext)
	messageContext;

	debugInit() {
		console.log('Selected placement ID: ', this.selectedPlacementId);
		console.log('Entry date: ', this.entryDate);
		console.log('Refresh counter: ', this.refreshCounter);

		console.log('Queried placement data: ', this.placements);
		console.log('Queried timesheet data: ', this.timesheetData);
		console.warn('Timesheet ID per day: ', JSON.stringify(Object.fromEntries(this.timesheetIdPerDayMap), null, 2));
		console.warn('Current timesheet status: ', this.timesheetStatus);
		console.log('showTimesheetSwitch: ', this.states.showTimesheetSwitch);
		console.log('disabledTimesheetSwitchLeft: ', this.states.disabledTimesheetSwitchLeft);
		console.log('disabledTimesheetSwitchRight: ', this.states.disabledTimesheetSwitchRight);
		console.log('Built rows', JSON.stringify(this.rows, null, 2));
		console.log('Commute entries: ', JSON.stringify(this.commutes, null, 2));
		console.log('Tabs after processing: ', JSON.stringify(this.tabs, null, 2));
		console.log('States after processing: ', JSON.stringify(this.states, null, 2));
	}

	publishRefresh(){
		publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL ,null);
	}

	// DML handling methods - delegate to dmlHelper
	handleSave() 					{ this.helpers.dmlHelper.handleSave(); }
	handleSubmit(e) 				{ this.helpers.dmlHelper.handleSubmit(e); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);}
	handleRecall() 					{ this.helpers.dmlHelper.handleRecall(); }
	handleRecallFinish(e) 			{ this.helpers.dmlHelper.handleRecallFinish(e); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);} 
	handleRecallFlowModalClose() 	{ this.helpers.dmlHelper.handleRecallFlowModalClose(); }
	handleExpense() 				{ this.helpers.dmlHelper.handleExpense(); }
	handleExpenseFinish(e) 			{ this.helpers.dmlHelper.handleExpenseFinish(e); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);} 
	handleExpenseFlowModalClose() 	{ this.helpers.dmlHelper.handleExpenseFlowModalClose(); }

	// Date manipulation methods - delegate to dateHelper
	handleDateSelected(e) 		{ this.helpers.dateHelper.handleDateSelected(e); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);}
	handlePreviousWeek() 		{ this.helpers.dateHelper.handlePreviousWeek(); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);}
	handleToday() 				{ this.helpers.dateHelper.handleToday(); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);}
	handleNextWeek() 			{ this.helpers.dateHelper.handleNextWeek(); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);}
	toggleDatePicker() 			{ this.helpers.dateHelper.toggleDatePicker(); }
	handleSwitchTimesheet(e) 	{ this.helpers.dateHelper.handleSwitchTimesheet(e); publish(this.messageContext, TIMESHEET_REFRESH_CHANNEL, null);}

	// Modal handling methods - delegate to modalHelper
	handleOpenDayOverview(e) 	{ this.helpers.modalHelper.handleOpenDayOverview(e); }
	handleEditRegistration(e) 	{ this.helpers.modalHelper.handleEditRegistration(e); }
	handleAddRegistration(e) 	{ this.helpers.modalHelper.handleAddRegistration(e); }
	// handleRowOpenEditModal(e) 	{ this.helpers.modalHelper.handleRowOpenEditModal(e); }
	handleDayClose(e) 			{ this.helpers.modalHelper.handleDayClose(e); }
	handleOpenRecallModal() 	{ this.helpers.modalHelper.handleOpenRecallModal(); }
	handleEditModalClose() 		{ this.helpers.modalHelper.handleEditModalClose(); }
	handleEditModalSave() 		{ this.helpers.modalHelper.handleEditModalSave(); }
	handleDaySave() 			{ this.helpers.modalHelper.handleDaySave(); }

	// Interactive methods - delegate to uxHelper
	handleTabClick(e) 			{ this.helpers.uxHelper.handleTabClick(e); }
	handlePlacementChange(e) 	{ this.helpers.uxHelper.handlePlacementChange(e); }
	handleAddRow(e) 			{ this.helpers.uxHelper.handleAddRow(e); }
	handleRemoveRow(e) 			{ this.helpers.uxHelper.handleRemoveRow(e); }
	checkForChanges() 			{ this.helpers.uxHelper.checkForChanges(); }
	// handleRowCostCenterChange(e) 		{ this.helpers.uxHelper.handleRowCostCenterChange(e); }
	// handleRowRatePercentageChange(e) 	{ this.helpers.uxHelper.handleRowRatePercentageChange(e); }
	// handleRowTimeChange(e) 				{ this.helpers.uxHelper.handleRowTimeChange(e); }
	handleInputChange(e) 	{ this.helpers.uxHelper.handleInputChange(e); }
	handleCommuteToggle(e) 	{ this.helpers.uxHelper.handleCommuteToggle(e); }

	get entriesFound() 				{ return this.states.entriesFound; }
	get actionsDisabled() 			{ return this.states.actionsDisabled; }
	get inputsDisabled() 			{ return this.states.inputsDisabled; }
	get disableAddNewRow() 			{ return this.states.disableAddNewRow; }
	get disableSave() 				{ return this.states.disableSave; }
	get disableSubmit() 			{ return this.states.disableSubmit; }
	get loading() 					{ return this.states.loading; }
	get recallModalOpen() 			{ return this.states.recallModalOpen; }
	get expenseModalOpen() 			{ return this.states.expenseModalOpen; }
	get timesheetsFound() 			{ return this.states.timesheetsFound; }
	get commuteView() 				{ return this.states.commuteView; }
	get hoursView() 				{ return this.states.hoursView; }
	get recallFlowApiName() 		{ return 'Approvals_Recall_Approvals_for_Record_s'; }
	get expenseFlowApiName() 		{ return 'Timesheets_Expenses_Actions'; }
	get showAddNewRowButton() 		{ return this.states.showAddNewRowButton; }
	get showUnsavedChanges() 		{ return this.states.showUnsavedChanges; }
	get showSaveButton() 			{ return this.states.showSaveButton; }
	get showSubmitButton() 			{ return this.states.showSubmitButton; }
	get showTabs() 					{ return this.states.showTabs; }
	get showRecallButton() 			{ return this.states.showRecallButton; }
	get showExpenseButton() 		{ return this.states.showExpenseButton; }
	
	get showTimesheetSwitch() 		{ return this.states.showTimesheetSwitch; }
	get showTimesheetSwitchLeft() 	{ return this.states.showTimesheetSwitchLeft; }
	get showTimesheetSwitchRight() 	{ return this.states.showTimesheetSwitchRight; }
	
	get timesheetSwitchLeftClass() {
		return this.states.showTimesheetSwitchLeft ? '' : 'slds-disabled';
	}
	
	get timesheetSwitchRightClass() {
		return this.states.showTimesheetSwitchRight ? '' : 'slds-disabled';
	}

	get showTimesheetInfoTile() {
		// Show if timesheet is found (always show timesheet info when available)
		if (this.states.timesheetsFound) {
			return true;
		}
		
		// Show if no timesheet found BUT week spans multiple periods (can switch)
		if (!this.states.timesheetsFound && this.states.showTimesheetSwitch) {
			return true;
		}
		
		// Don't show if only 1 period and no timesheet
		return false;
	}
	
	get timesheetStartDate() 		{ return this.helpers.dateHelper.formatDateForDisplay(this.timesheetStartDateRaw) || ''; }
	get timesheetEndDate() 			{ return this.helpers.dateHelper.formatDateForDisplay(this.timesheetEndDateRaw) || ''; }
	get timesheetStatusTranslated() { return this.timesheetStatusTranslated; }
	get timesheetRejected() 		{ return this.timesheetRejected; }
	// get timesheetRejectedReason() 	{ return this.timesheetRejectedReason; }

	get placementId() 				{ return this.selectedPlacement?.Id || ''; }
	get placementName() 			{ return this.selectedPlacement?.Display_name__c || ''; }
	get placementStartDate() 		{ return this.helpers.dateHelper.formatDateForDisplay(this.selectedPlacement?.Start_date__c) || ''; }
	get placementExpectedEndDate() 	{ return this.helpers.dateHelper.formatDateForDisplay(this.selectedPlacement?.Expected_end_date__c) || ''; }
	get placementEndDate() 			{ return this.helpers.dateHelper.formatDateForDisplay(this.selectedPlacement?.End_date__c) || '-'; }
	get placementStatus() 			{ return this.selectedPlacement?.translatedStatus || ''; }

	// Raw dates for date input min/max attributes (need ISO format)
	get placementStartDateRaw() 		{ return this.selectedPlacement?.Start_date__c || ''; }
	get placementExpectedEndDateRaw() 	{ return this.selectedPlacement?.Expected_end_date__c || ''; }

	get weekMonth() {
		const month = this.entryWeek && this.entryWeek.length > 0 ? 
			this.helpers.dateHelper.getMonthName(this.entryWeek[0].date) : '';

		const week = this.entryWeek && this.entryWeek.length > 0 ? 
			this.helpers.dateHelper.getWeekNumber(this.entryWeek[0].date) : '';
			
		return `${month} - week ${week}`;
	}

	get costCenterEnabled() { return this.states.costCenterEnabled; }

	get headerSpacerClass() {
		// Only add spacer when inputs are enabled (remove buttons are visible)
		return this.states.inputsDisabled 
			? 'slds-col slds-size_2-of-3' 
			: 'slds-col slds-size_2-of-3 spacer';
	}
}