import { LightningElement, track, api, wire } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { refreshApex } from '@salesforce/apex';
import { publish, subscribe, unsubscribe, createMessageContext, releaseMessageContext } from 'lightning/messageService';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import DOSSIERITEMCHANGE from "@salesforce/messageChannel/dossierItems__c";
import getDossierItems from '@salesforce/apex/DossierOverViewController.getDossierItems';
import completeDossierItem from '@salesforce/apex/DossierOverViewController.completeDossierItem';
import completeDossierItemWithDates from '@salesforce/apex/DossierOverViewController.completeDossierItemWithDates';
import completeDossierItemWithStartDate from '@salesforce/apex/DossierOverViewController.completeDossierItemWithStartDate';
import reopenDossierItem from '@salesforce/apex/DossierOverViewController.reopenDossierItem';
import getFilesForMultipleObjects from '@salesforce/apex/FileUploadController.getFilesForMultipleObjects';
import submitDossierItem from '@salesforce/apex/DossierOverViewController.submitForApproval';
import regenerateDossierItems from '@salesforce/apex/DossierOverViewController.regenerateDossierItems';

import nameLabel from '@salesforce/label/c.Name';
import typeLabel from '@salesforce/label/c.Type';
import phaseLabel from '@salesforce/label/c.Phase';
import StatusLabel from '@salesforce/label/c.Status';
import UploadedLabel from '@salesforce/label/c.Uploaded';
import completedItemsLabel from '@salesforce/label/c.Completed_items';
import notApplicableItemsLabel from '@salesforce/label/c.Not_applicable_items';
import cancelledItemsLabel from '@salesforce/label/c.Cancelled_items';
import uploadModeLabel from '@salesforce/label/c.Upload_mode';
import NoDossierItemsFoundLabel from '@salesforce/label/c.No_dossier_items_found';
import reasonCancelledLabel from '@salesforce/label/c.Reason_cancelled';
import reasonCancelledOtherLabel from '@salesforce/label/c.Reason_cancelled_other';
import notApplicableReason from '@salesforce/label/c.Reason_not_applicable';
import notApplicableReasonOther from '@salesforce/label/c.Reason_not_applicable_other';
import reopenLabel from '@salesforce/label/c.Reopen';
import startDateLabel from '@salesforce/label/c.Start_date';
import endDateLabel from '@salesforce/label/c.End_date';
import setStartDateEndDateLabel from '@salesforce/label/c.Set_start_and_end_date';
import cancelLabel from '@salesforce/label/c.Cancel';
import confirmLabel from '@salesforce/label/c.Confirm';
import itemsPendingSpecificationLabel from '@salesforce/label/c.Items_pending_specification';

import AdditionalDossierItemCreationComponent from 'c/additionalDossierItemCreationComponent';

const labels = {
	name: nameLabel,
	type: typeLabel,
	phase: phaseLabel,
	status: StatusLabel,
	uploaded: UploadedLabel,
	completedItems: completedItemsLabel,
	itemsPendingSpecification: itemsPendingSpecificationLabel,
	notApplicableItems: notApplicableItemsLabel,
	uploadMode: uploadModeLabel,
	noDossierItemsFound: NoDossierItemsFoundLabel,
	cancelledItems: cancelledItemsLabel,
	reasonCancelled: reasonCancelledLabel,
	reasonCancelledOther: reasonCancelledOtherLabel,
	notApplicableReason: notApplicableReason,
	notApplicableReasonOther: notApplicableReasonOther,
	reopen: reopenLabel,
	startDate: startDateLabel,
	endDate: endDateLabel,
	setStartDateEndDate: setStartDateEndDateLabel,
	cancel: cancelLabel,
	confirm: confirmLabel
}

import { loadStyle } from 'lightning/platformResourceLoader';
import globalStyles from '@salesforce/resourceUrl/globalStyles';

export default class DossierItemList extends NavigationMixin(LightningElement) {
	@api allowCreation = false;
	_recordId;
	@api
	get recordId() {
		return this._recordId;
	}
	set recordId(value) {
		this._recordId = value;
	}

	identifier = 'dossierItemList';
	subscription = null;
	context = createMessageContext();

	dossierItemsResult;
	@track filesResult;
	@track _showTypeColumn = false;
	@track phasebarSettings;
	@track picklistValues = null;
	@track dossierItemIds = [];
	@track openItems = [];
	@track typePerDossier = [];
	loading = true;
	itemsNotFound = false;
	activeSections = [];
	completedItems = [];
	notApplicableItems = [];
	cancelledItems = [];
	itemsPendingSpecification = [];
	dossierItems;
	numColumns = 3;
	showDatesModal = false;
	currentSelectedRecordId = null;
	uploadModeActive = false;
	labels = labels;

	connectedCallback() {
		loadStyle(this, globalStyles)
		.catch(error => {
			console.error('Error loading styles:', error);
		});
		this.subscribeMC();
	}

	publishMC() {
		const message = {
			sourceSystem: this.identifier
		};
		publish(this.context, DOSSIERITEMCHANGE, message);
	}

	subscribeMC() {
		if (this.subscription) {
			return;
		}
		this.subscription = subscribe(this.context, DOSSIERITEMCHANGE, (message) => {
			this.displayMessage(message);
		});
	}

	unsubscribeMC() {
		unsubscribe(this.subscription);
		this.subscription = null;
	}

	displayMessage(message) {
		if (message.sourceSystem != this.identifier) {
			this.refresh();
		}
	}

	disconnectedCallback() {
		releaseMessageContext(this.context);
		this.unsubscribeMC();
	}

	updateNumColumns() {
		this.numColumns = this.showTypeColumn ? 4 : 3;
	}

	@api
	get showTypeColumn() {
		return this._showTypeColumn;
	}
	set showTypeColumn(value) {
		this._showTypeColumn = value;
		this.updateNumColumns();
	}

	@wire(getDossierItems, { entityId: '$recordId' })
	async wiredDossierItems(result) {
		this.dossierItemsResult = result;
		this.loading = true;

		const {data, error} = this.dossierItemsResult;

		if (data) {
			console.log('data: ' + JSON.stringify(data));
			if (data.totalItems >= 1) {
				this.dossierItems = JSON.parse(JSON.stringify(data.dossierItems));
				this.phasebarSettings = data.phasebarSettings;
				this.itemsNotFound = false;

				await this.processDossierItems()

			} else {
				this.itemsNotFound = true;
				this.loading = false;
			}
		}

		if (error) {
			console.error(error);
			this.loading = false;
		}
	}

	async processDossierItems() {
		let completedItems = [];
		let cancelledItems = [];
		let openItems = [];
		let itemsPendingSpecification = [];
		let notApplicableItems = [];

		// Generate all URLs first
		const urlPromises = this.dossierItems.map(item =>
			this[NavigationMixin.GenerateUrl]({
				type: 'standard__recordPage',
				attributes: {
					recordId: item.Id,
					actionName: 'view'
				}
			})
		);

		// Wait for all URLs to be generated
		const urls = await Promise.all(urlPromises);

		// Process items with their URLs
		this.dossierItems.forEach((item, index) => {
			item.filesCount = 0;
			item.files = [];
			item.Url = urls[index];
			
			// console.log('item dossier: ' + item.Dossier__c);
			item.Type = this.typePerDossier[item.Dossier__c] || null;
			
			if (item.status === 'Cancelled') {
				cancelledItems.push(item);
			} else if (item.status === 'Not applicable') {
				notApplicableItems.push(item);
			} else if (item.status === 'Approved' || item.status === 'Completed') {
				completedItems.push(item);
			} else if (item.status === 'Pending specification') {
				itemsPendingSpecification.push(item);
			}
			else {
				let rowClasses = ['dossier-item-row'];
				let uploadRowClasses = ['upload-row', 'hide'];

				if (item.status === 'Submitted') {
					rowClasses.push('status-background-submitted');
					uploadRowClasses.push('status-background-submitted');
					uploadRowClasses.push('show');
				}

				item.rowClasses = rowClasses.join(' ');
				item.uploadRowClasses = uploadRowClasses.join(' ');
				item.showChevron = true;
				item.expanded = false;
				openItems.push(item);
			}
		});

		// Add phase headers to all status groups
		this.addPhaseHeaders(openItems);
		this.addPhaseHeaders(itemsPendingSpecification);
		this.addPhaseHeaders(completedItems);
		this.addPhaseHeaders(cancelledItems);
		this.addPhaseHeaders(notApplicableItems);

		this.completedItems = [...completedItems];
		this.openItems = [...openItems];
		this.cancelledItems = [...cancelledItems];
		this.notApplicableItems = [...notApplicableItems];
		this.itemsPendingSpecification = [...itemsPendingSpecification];
		this.dossierItemIds = [...this.openItems.map((item) => item.Id)];
	}

	addPhaseHeaders(items) {
		let currentPhase = null;
		items.forEach((item, index) => {
			const itemPhase = item.phase || 'Unknown Phase';
			item.showPhaseHeader = itemPhase !== currentPhase;
			item.phaseHeaderKey = `phase-${itemPhase}-${index}`;
			currentPhase = itemPhase;
		});
	}

	@wire(getFilesForMultipleObjects, { recordIds: '$dossierItemIds' })
	wiredDossierItemFiles(result) {
		this.filesResult = result;
		const {data, error} = this.filesResult;

		if(data) {
			let tmp = [...this.openItems];
			tmp.map((item) => {
				const relevantFiles = data[item.Id] || [];
				item.filesCount = relevantFiles.length;
				// Format files for c-file-upload component
				item.files = relevantFiles.map(file => ({
					Title: file.Title,
					ContentDocumentId: file.ContentDocumentId,
					CreatedById: file.CreatedById
				}));
			});

			this.openItems = [...tmp];
			this.loading = false;
		}

		if (error) {
			console.error(error);
			this.loading = false;
		}
	}

	handleRegenerateDossierItems() {
		this.loading = true;
		console.log('handleRegenerateDossierItems');
		regenerateDossierItems({
			placementId: this.recordId
		})
		.then(() => {
			this.loading = false;
			refreshApex(this.dossierItemsResult);
		})
		.catch(error => {
			console.error('Error regenerating dossier items:', error);
			this.loading = false;
		});
	}

	async handleCreateDossierItem() {
		const result = await AdditionalDossierItemCreationComponent.open({
			placementId: this.recordId
		});
		console.log('result: ' + JSON.stringify(result));

		if (result === 'success') {
			console.log('success');
			refreshApex(this.dossierItemsResult);
			this.dispatchEvent(new ShowToastEvent({
				title: 'Success',
				message: 'Dossier item created successfully',
				variant: 'success'
			}));
		}
	}

	handleUploadModeToggle(e) {
		const checkedBoolean = e.detail.checked;
		this.uploadModeActive = checkedBoolean;

		if (this.uploadModeActive === false) {
			// We dont want to trigger the dossieritemstatuschanged event when we are in upload mode, because we don't want
			// to interrupt the user when they are uploading files. Instead, we will trigger it when they are done uploading files.
			this.dispatchEvent(new CustomEvent('dossieritemstatuschanged', { detail: { dossierItemId: e.detail.recordId } }));
		}

		this.openItems.forEach((item) => {
			let uploadRowClasses = item.uploadRowClasses.split(' ');

			if (checkedBoolean === true) {
				uploadRowClasses.splice(uploadRowClasses.indexOf('hide'), 1);
				uploadRowClasses.push('show');
			} else {
				uploadRowClasses.splice(uploadRowClasses.indexOf('show'), 1);
				uploadRowClasses.push('hide');
			}

			item.uploadRowClasses = uploadRowClasses.join(' ');
			item.expanded = checkedBoolean;
		});
	}

	handleOpenState(e) {
		const recordId = e.target.dataset.recordId;
		const checkedBoolean = e.target.dataset.checked === 'true' ? true : false;

		let item = this.openItems.find((item) => item.Id === recordId);
		let uploadRowClasses = item.uploadRowClasses.split(' ');

		if (checkedBoolean === true) {
			uploadRowClasses.splice(uploadRowClasses.indexOf('hide'), 1);
			uploadRowClasses.push('show');
		} else {
			uploadRowClasses.splice(uploadRowClasses.indexOf('show'), 1);
			uploadRowClasses.push('hide');
		}

		item.uploadRowClasses = uploadRowClasses.join(' ');
		item.expanded = checkedBoolean;
	}

	async fileAddedHandler(e) {
		console.log('fileAddedHandler');
		this.openItems.find((item) => item.Id === e.detail.recordId).filesCount++;
		const item = this.openItems.find((item) => item.Id === e.detail.recordId);

		const id = item.Id;
		const status = item.status;
		const type = item.itemType;
		const archiveItemNeedsStartEndDates = item.archiveItemNeedsStartDateAndEndDate;
		const requiresApproval = item.requiresApproval;

		try {
			if (type === 'Archive') {
				if (archiveItemNeedsStartEndDates === true) {
					this.showDatesModal = true;
					this.currentSelectedRecordId = id;
				} else {
					await completeDossierItem({ dossierItemId: id });
				}
			}
			else {
				if (requiresApproval === true) {
					await submitDossierItem({
						dossierItemId: id
					});
				}
				else {
					await completeDossierItem({ dossierItemId: id });
				}
			}
			if (this.uploadModeActive === false) {
				this.publishMC();
				refreshApex(this.dossierItemsResult);
			}
		}
		catch (error) {
			console.error('Error in file added handler for dossier item: ', error);
		}
	}

	closeDateModal() {
		this.showDatesModal = false;
	}

	completeDossierItem(startDate, endDate) {
		if (endDate) {
			return completeDossierItemWithDates({
				dossierItemId: this.currentSelectedRecordId,
				startDate: startDate,
				endDate: endDate
			});
		} else {
			return completeDossierItemWithStartDate({
				dossierItemId: this.currentSelectedRecordId,
				startDate: startDate
			});
		}
	}

	handleDatesConfirm() {
		let startDateInput = this.refs.startDateInput;
		let endDateInput = this.refs.endDateInput;

		if (!startDateInput.checkValidity() || !endDateInput.checkValidity()) {
			startDateInput.reportValidity();
			endDateInput.reportValidity();
			return;
		}

		this.completeDossierItem(startDateInput.value, endDateInput.value)
		.then(() => {
			if (this.uploadModeActive === false) {
				this.publishMC();
				refreshApex(this.dossierItemsResult);
			}
		})
		.catch(error => {
			console.error('Error completing dossier item:', error);
		})
		.finally(() => {
			this.showDatesModal = false;
		});
	}

	fileDeletedHandler(e) {
		const recordId = e.detail.recordId;
		const filesCount = e.detail.filesCount;
		
		// Update the files count for the item
		const item = this.openItems.find(item => item.Id === recordId);
		if (item) {
			item.filesCount = filesCount;
		}

		this.dossierItemIds = [...this.dossierItemIds];
		refreshApex(this.filesResult);
	}

	@api refresh() {
		if (this.uploadModeActive === false) {
			refreshApex(this.dossierItemsResult);
		}
	}

	handleActivate(e) {
		const nearestTr = e.target.closest('tr');
		const recordId = nearestTr.dataset.recordId;

		reopenDossierItem({
			dossierItemId: recordId
		})
		.then(() => {
			this.publishMC();
			refreshApex(this.dossierItemsResult);
		})
		.catch(error => {
			console.error('Error reopening dossier item:', error);
		});
	}
}