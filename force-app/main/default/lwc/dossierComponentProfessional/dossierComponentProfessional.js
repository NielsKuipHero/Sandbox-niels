import { track, wire } from 'lwc';
import DossierComponentBase from 'c/dossierComponentBase';
import getDossierItems from '@salesforce/apex/DossierComponentProfessionalController.getDossierItems';
import setStatusToCancelled from '@salesforce/apex/DossierComponentProfessionalController.setStatusToCancelled';
import getFilesInfoForRecords from '@salesforce/apex/DossierComponentProfessionalController.getFileInfoForRecords';
import submitRequest from '@salesforce/apex/DossierComponentProfessionalController.submitDossierItem';
import recallRequest from '@salesforce/apex/DossierComponentProfessionalController.recallDossierItem';
import { refreshApex } from '@salesforce/apex';
import Helper from './helper';

export default class DossierComponentProfessional extends DossierComponentBase {
    @track items = [];
    @track openItems = [];
    @track pendingSpecificationItems = [];
    @track submittedItems = [];
    @track approvedItems = [];
    @track dossierItemIds = [];
    @track dossierItemDefinitionIds = [];
    
    dossierItemsResult;
    filesResult;
    dossierItemDefinitionFiles;

    // Menu selection state
    selectedMenuItem = 'openActions';
    showOpenItems = true;
    showSubmittedItems = false;
    showApprovedItems = false;

    expandedItems = [];
    
    helper = new Helper();

	loading = false;

    constructor() {
        super();
        this.labels = this.helper.getLabels();
        this.uploadModeToggleLabel = this.labels.expandAll;
    }

    get itemsInOpenList() {
        return (this.openItems && this.openItems.length > 0) || (this.pendingSpecificationItems && this.pendingSpecificationItems.length > 0);
    }
    
    @wire(getDossierItems)
    wiredDossierItems(result) {
        this.dossierItemsResult = result;
        this.loading = true;
        const {data, error} = result;

        if (data) {
            // Clone data to avoid modifying the original
            this.items = JSON.parse(JSON.stringify(data));
            
            // Sort items into appropriate categories
            this.categorizeItems();
            
            // Apply expanded state from tracking array
            this.processItems();
            
            // Extract IDs for file queries
            this.dossierItemIds = this.items.map(item => item.Id);
            this.dossierItemDefinitionIds = this.items
                .filter(item => item.Dossier_item_definition__r?.Submit_type__c === 'Document')
                .map(item => item.Dossier_item_definition__c);
            
            this.loading = false;
        }
        
        if (error) {
            console.error(error);
            this.loading = false;
        }
    }

	@wire(getFilesInfoForRecords, { 
        recordIds: '$dossierItemDefinitionIds'
    })
    wiredDossierItemDefinitionFiles(result) {
        this.dossierItemDefinitionFiles = result;
		const { data, error } = result;
		if (data) {

			let tmp = [...this.items];
			tmp.forEach(item => {
				// Check if data exists for this definition ID
				if (item.Dossier_item_definition__c && data[item.Dossier_item_definition__c]) {
					// Get the inner map for this definition
					const innerMap = data[item.Dossier_item_definition__c];
					
					// Get the first value from the inner map
					const firstValue = Object.values(innerMap)[0];
					
					if (firstValue) {
						item.formDownloadLink = firstValue.experienceCloudDownloadUrl;
					}
				}
			});

			this.items = [...tmp];
		} else if (error) {
			console.error('Error retrieving files:', error);
		}
    }
    
    @wire(getFilesInfoForRecords, { 
        recordIds: '$dossierItemIds'
    })
    wiredFileInfo(result) {
        this.filesResult = result;
        const { data, error } = result;
        
        if (data) {
            // Update items with file information
            this.updateItemsWithFileInfo(data);
        }
        
        if (error) {
            console.error('Error loading files:', error);
        }
    }
    
    // Sort items into categories based on status
    categorizeItems() {
        this.openItems = [];
        this.submittedItems = [];
        this.approvedItems = [];
        
        this.items.forEach(item => {
            if (item.Status__c === 'Approved' || item.Status__c === 'Completed') {
                this.approvedItems.push(item);
            } else if (item.Status__c === 'Submitted') {
                this.submittedItems.push(item);
            } else if(item.Status__c === 'Pending specification') {
                this.pendingSpecificationItems.push(item);
            } else {
                // Both Open and Rejected go into openItems
                this.openItems.push(item);
            }
        });
    }
    
    // Override base method for processing items
    processItems() {
        this.items.forEach(item => {
            // Apply expansion state from the tracking array
            item.itemExpanded = this.expandedItems.includes(item.Id);
            
            // No need to set most UI state flags - they're calculated in the tile
            // Just set any non-standard ones that the tile doesn't handle
            
            // Add any custom properties needed for parent component processing
            item.loading = false;
            item.showInOpenItems = item.Status__c === 'Open' || item.Status__c === 'Rejected';
            item.showInSubmittedItems = item.Status__c === 'Submitted';
            item.showInApprovedItems = item.Status__c === 'Approved' || item.Status__c === 'Completed';
        });
    }
    
    // Update items with file information from the server
    updateItemsWithFileInfo(fileInfo) {
        if (!fileInfo) return;
        
		let tmp = [...this.items];
        tmp.forEach(item => {
            const itemFiles = fileInfo[item.Id];
            if (itemFiles) {
                item.files = itemFiles;
                item.filesCount = itemFiles.length;
            } else {
                item.files = [];
                item.filesCount = 0;
            }
        });

		this.items = [...tmp];
    }
    
    // Override base methods
    updateExpandAllToggleState() {
        // Only update for open items
        if (this.openItems.length > 0) {
            const allOpen = this.openItems.length === this.expandedItems.length;
            const allClosed = this.expandedItems.length === 0;

            if (allOpen) {
                this.uploadModeToggleState = true;
                this.uploadModeToggleLabel = this.labels.collapseAll;
            } else if (allClosed) {
                this.uploadModeToggleState = false;
                this.uploadModeToggleLabel = this.labels.expandAll;
            }
        }
    }
    
    getAllItemIds() {
        return this.items.map(item => item.Id);
    }
    
    findItemById(id) {
        return this.items.find(item => item.Id === id);
    }
    
    getOpenItems() {
        return this.openItems;
    }
    
    getSubmittedItems() {
        return this.submittedItems;
    }
    
    // Handle menu selection for open/submitted/approved views
    handleSelectMenuItem(event) {
        const selected = event.detail.name;
        this.selectedMenuItem = selected;
        
        // Update visibility flags
        this.showOpenItems = selected === 'openActions';
        this.showSubmittedItems = selected === 'submitted'; 
        this.showApprovedItems = selected === 'approved';
        
        // Refresh files when switching to ensure proper display
        refreshApex(this.filesResult);
    }
    
    // File handling
    handleFileAdded(event) {
        const { itemId } = event.detail;
        const item = this.findItemById(itemId);
        
        if (item) {
            item.filesCount = (item.filesCount || 0) + 1;
            
            // Refresh files to update UI
            refreshApex(this.filesResult);
        }
    }

    handleFileSetForDeletion(event) {
        const item = this.findItemById(event.detail.itemId);
        if (item) {
            item.filesCount = (item.filesCount || 0) - 1;
            // Refresh files to update UI
            refreshApex(this.filesResult);
        }
    }
    
    handleFileDeleted(event) {
        // Refresh to get updated file info
        refreshApex(this.filesResult);
    }
    
    handleDownloadFile(event) {
        const downloadLink = event.target.dataset.downloadLink;
        if (downloadLink) {
            window.open(downloadLink, '_blank');
        }
    }
    
    // Approval actions
    handleSubmit(event) {
        const recordId = event.detail.target.dataset.recordId;
        const item = this.findItemById(recordId);
        
        if (item) {
            this.addLoadingStateToItem(item);
        }

        submitRequest({
            dossierItemId: recordId
        })
        .then(() => {
            refreshApex(this.dossierItemsResult);
        })
        .catch(error => {
			this.removeLoadingStateFromItem(item);
            console.error(JSON.stringify(error.body, null, 2));
        });
    }
    
    handleRecall(event) {
        const recordId = event.detail.target.dataset.recordId;
        const item = this.findItemById(recordId);
        
        if (item) {
            this.addLoadingStateToItem(item);
        }
        
        recallRequest({
            dossierItemId: recordId
        })
        .then(() => {
            refreshApex(this.dossierItemsResult);
        })
        .catch(error => {
            this.removeLoadingStateFromItem(item);
            console.error(JSON.stringify(error.body, null, 2));
        });
    }
    
    handleCancel(event) {
        const recordId = event.detail.recordId;
        const item = this.findItemById(recordId);
        
        if (item) {
            this.addLoadingStateToItem(item);
        }
        
        setStatusToCancelled({
            recordId: recordId
        })
        .then(() => {
            refreshApex(this.dossierItemsResult);
        })
        .catch(error => {
            this.removeLoadingStateFromItem(item);
            console.error(JSON.stringify(error.body, null, 2));
        });
    }

    handleItemToggle(event) {
		const recordId = event.detail.recordId;
		const expanded = event.detail.expanded;

        let item = this.findItemById(recordId);
        item.itemExpanded = expanded;

        if (expanded) {
            this.expandedItems.push(recordId);
        } else {
            this.expandedItems = this.expandedItems.filter(id => id !== recordId);
        }

        this.updateExpandAllToggleState();
	}

	/**
 * Handles the upload mode toggle event
 * @param {Event} event - The event
 */
	handleUploadModeToggle(event) {
		const checked = event.target.checked;

        if (checked) {
            this.expandedItems = this.openItems.map(item => item.Id);
        } else {
            this.expandedItems = [];
        }
		
        for (let item of this.items) {
            item.itemExpanded = checked;
        }
		
        this.updateExpandAllToggleState();
	}
}