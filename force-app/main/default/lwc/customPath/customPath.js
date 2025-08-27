import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import PLACEMENT_OBJECT from '@salesforce/schema/Placement__c';
import STATUS_FIELD from '@salesforce/schema/Placement__c.Status__c';
import PHASE_FIELD from '@salesforce/schema/Placement__c.Phase__c';
import ON_HOLD_FIELD from '@salesforce/schema/Placement__c.On_hold__c';
import ON_HOLD_REASON_FIELD from '@salesforce/schema/Placement__c.On_hold_reason__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import ON_HOLD_LABEL from '@salesforce/label/c.Put_on_hold';
import RESUME_LABEL from '@salesforce/label/c.Resume';

export default class CustomPath extends LightningElement {
	@api recordId;
	placementRecordTypeId;
	statusses = [];
	@track selectedStage;
	@track isUpdateDisabled = true;
	@track phases = [];
	@track isLoading = false;
	@track isPaused = false;
	@track onHoldReason;
	@track lastHoldToggleTime;
	onHoldReasonOptions = [];
	wiredPlacementResult; // Store wire result for refresh
	phasesByStatusMap = {};
	placement;

	@wire(getRecord, { recordId: '$recordId', fields: [STATUS_FIELD, PHASE_FIELD, ON_HOLD_FIELD, ON_HOLD_REASON_FIELD] })
	wiredPlacement(result) {
		this.wiredPlacementResult = result;
		if (result.data) {
			this.placement = result.data;

			const currentStatus = getFieldValue(result.data, STATUS_FIELD);
			this.statusses = this.statusses.map(status => ({
				...status,
				isActive: status.value === currentStatus
			}));
			// Set initial paused state based on hold status
			this.isPaused = getFieldValue(result.data, ON_HOLD_FIELD);
			// Set initial on hold reason
			this.onHoldReason = getFieldValue(result.data, ON_HOLD_REASON_FIELD);
			this.updatePhases();

		} else if (result.error) {
			console.error('Error loading placement:', result.error);
		}
	}

	get shouldHidePath() {
		// Check if status is Active and phase is Placement ready
		if(this.placement)
		{
			return this.placement.Status__c === 'Active' && 
			(this.placement.Phase__c === 'Placement ready' || 
			this.getPhaseLabel(this.placement.Phase__c) === 'Placement ready');
		}
		return false;
	}

	get negotiationButtonLabel() {
		return this.isPaused ? RESUME_LABEL : ON_HOLD_LABEL;
	}

	get pathClass() {
		return this.isPaused ? 'paused' : '';
	}

	@wire(getObjectInfo, { objectApiName: PLACEMENT_OBJECT })
	handleObjectInfo({ error, data }) {
		if (data) {
			this.placementRecordTypeId = data.defaultRecordTypeId;
		}
		if (error) {
			console.error(error);
		}
	}

	@wire(getPicklistValues, { recordTypeId: '$placementRecordTypeId', fieldApiName: STATUS_FIELD })
	statusPicklistValues({ error, data }) {
		if (data) {
			const currentStatus = this.placement?.data ? getFieldValue(this.placement.data, STATUS_FIELD) : null;
			this.statusses = data.values.map(value => ({
				label: value.label,
				value: value.value,
				isActive: value.value === currentStatus
			}));
			// Update phases when status changes
			if (this.placement) {
				this.updatePhases();
			}
		}
		if (error) {
			console.error('Error loading picklist values:', error);
		}
	}

	@wire(getPicklistValues, { recordTypeId: '$placementRecordTypeId', fieldApiName: ON_HOLD_REASON_FIELD })
	onHoldReasonPicklistValues({ error, data }) {
		if (data) {
			this.onHoldReasonOptions = data.values.map(value => ({
				label: value.label,
				value: value.value
			}));
		}
		if (error) {
			console.error('Error loading on hold reason picklist:', error);
		}
	}

	@wire(getPicklistValues, { recordTypeId: '$placementRecordTypeId', fieldApiName: PHASE_FIELD })
	phasePicklistValues({ error, data }) {
		console.log('phasePicklistValues');
		console.log(data);
		if (data) {			
			// Create map of status values to their corresponding phases
			if (data.controllerValues) {
				this.phasesByStatusMap = {};
				Object.entries(data.controllerValues).forEach(([statusValue, statusKey]) => {
					// For each status, find all phases that are valid for that status
					this.phasesByStatusMap[statusValue] = data.values
						.filter(phase => phase.validFor.includes(statusKey))
						.map(phase => phase.label);
				});
				
				// After mapping is created, update phases if placement data is already loaded
				if (this.placement) {
					this.updatePhases();
				}
			}
		}
		if (error) {
			console.error('Error loading phase picklist values:', error);
		}
	}

	updatePhases() {
		console.log('updatePhases');
		console.log(this.placement);
		if (!this.placement) return; // Exit if placement data not ready
		
		const currentStatus = getFieldValue(this.placement, STATUS_FIELD);
		const currentPhase = getFieldValue(this.placement, PHASE_FIELD);
		
		if (!currentStatus || !currentPhase) return;
		
		console.log('placement');
		console.log(this.placement);
		
		console.log('updatePhases');
		console.log(currentStatus);
		const phasesForStatus = this.getPhasesByStatus(currentStatus);
		
		const currentPhaseLabel = currentPhase;
		const selectedPhaseLabel = this.selectedStage;
		
		const currentPhaseIndex = phasesForStatus.indexOf(currentPhaseLabel);
		const selectedPhaseIndex = phasesForStatus.indexOf(selectedPhaseLabel);
		
		this.phases = phasesForStatus.map((phase, index) => {
			let itemClass = 'slds-path__item';
			let isComplete = false;
			let assistiveText = 'Stage Not Complete';
			
			if (phase === currentPhaseLabel) {
				itemClass += ' slds-is-current';
				assistiveText = 'Current Stage:';
			}
			
			if (phase === selectedPhaseLabel) {
				itemClass += ' slds-is-active';
			}
			
			if (index < currentPhaseIndex) {
				itemClass += ' slds-is-complete';
				isComplete = true;
				assistiveText = 'Stage Complete';
			} else if (index > currentPhaseIndex) {
				itemClass += ' slds-is-incomplete';
			}

			// If paused, override all styling
			if (this.isPaused) {
				itemClass = 'slds-path__item paused-stage';
				isComplete = false;
				assistiveText = 'Stage Paused';
				
				// Add special class for active phase when paused
				if (phase === currentPhaseLabel) {
					itemClass += ' paused-active';
				}
			}

			return {
				label: phase,
				itemClass: itemClass,
				isComplete: isComplete,
				isCurrent: phase === currentPhaseLabel,
				assistiveText: assistiveText
			};
		});
	}

	handleStageClick(event) {
		event.preventDefault(); // Prevent page refresh
		const stageName = event.currentTarget.dataset.stage;
		this.selectedStage = stageName;
		this.isUpdateDisabled = false;
		this.updatePhases(); // Refresh the phases display
	}

	handleMarkAsCurrent() {
		if (this.selectedStage) {
			const fields = {};
			fields.Id = this.recordId;
			fields.Phase__c = this.selectedStage;

			const recordInput = { fields };

			updateRecord(recordInput)
				.then(() => {
					this.dispatchEvent(
						new ShowToastEvent({
							title: 'Success',
							message: 'Phase updated successfully',
							variant: 'success'
						})
					);
					this.isUpdateDisabled = true;
					
					// Refresh the wire service
					return refreshApex(this.wiredPlacementResult);
				})
				.catch(error => {
					console.error('Error:', error);
					this.dispatchEvent(
						new ShowToastEvent({
							title: 'Error',
							message: error.body.message,
							variant: 'error'
						})
					);
				});
		}
	}

	handleOnHoldReasonChange(event) {
		this.onHoldReason = event.detail.value;
		this.isLoading = true;
		const fields = {};
		fields.Id = this.recordId;
		fields.On_hold_reason__c = this.onHoldReason;

		const recordInput = { fields };

		updateRecord(recordInput)
			.then(() => {
				this.dispatchEvent(
					new ShowToastEvent({
						title: 'Success',
						message: 'On-hold reason updated successfully',
						variant: 'success'
					})
				);
				return refreshApex(this.wiredPlacementResult);
			})
			.catch(error => {
				console.error('Error:', error);
				this.dispatchEvent(
					new ShowToastEvent({
						title: 'Error',
						message: error.body.message,
						variant: 'error'
					})
				);
			})
			.finally(() => {
				this.isLoading = false;
			});
	}

	handleNegotiationClick() {
		this.isLoading = true;
		
		// If we're turning off hold, add fade out animation
		if (this.isPaused) {
			const picklistContainer = this.template.querySelector('.slds-m-left_small');
			if (picklistContainer) {
				picklistContainer.classList.add('fade-out');
				// Wait for animation to complete before updating state
				setTimeout(() => {
					this.isPaused = false;
					this.updatePhases();
					this.updateRecord();
				}, 300); // Match animation duration
				return;
			}
		}
		
		// If we're turning on hold, update immediately
		this.isPaused = !this.isPaused;
		this.updatePhases();
		
		// Set default value when turning on hold
		if (this.isPaused) {
			this.onHoldReason = 'No reason specified';
			this.lastHoldToggleTime = Date.now();
		} else {
			// Check if this is a quick toggle (within 5 seconds)
			const now = Date.now();
			if (this.lastHoldToggleTime && (now - this.lastHoldToggleTime) < 5000) {
				this.onHoldReason = null;
			}
		}
		
		this.updateRecord();
	}

	updateRecord() {
		const fields = {};
		fields.Id = this.recordId;
		fields.On_hold__c = this.isPaused;
		
		// When turning on hold, set the default reason
		if (this.isPaused) {
			fields.On_hold_reason__c = this.onHoldReason;
		} else {
			// Check if this is a quick toggle (within 5 seconds)
			const now = Date.now();
			if (this.lastHoldToggleTime && (now - this.lastHoldToggleTime) < 5000) {
				fields.On_hold_reason__c = null;
			}
		}

		const recordInput = { fields };

		updateRecord(recordInput)
			.then(() => {
				// Refresh the wire service to show updated data
				return refreshApex(this.wiredPlacementResult);
			})
			.catch(error => {
				console.error('Error:', error);
			})
			.finally(() => {
				this.isLoading = false;
			});
	}

	getPhasesByStatus(status) {
		// Use the dynamic mapping if available
		if (this.phasesByStatusMap && this.phasesByStatusMap[status]) {
			return this.phasesByStatusMap[status];
		}
		return [];
	}

	getPhaseLabel(value) {
		return value; // Simply return the value as the label
	}
}