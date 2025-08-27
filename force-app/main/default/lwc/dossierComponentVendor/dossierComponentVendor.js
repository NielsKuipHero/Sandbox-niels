import { track, wire } from 'lwc';
import DossierComponentBase from 'c/dossierComponentBase';
import getDossierItems from '@salesforce/apex/DossierComponentVendorController.getDossierItems';

import getFilesInfoForRecords from '@salesforce/apex/DossierComponentVendorController.getFileInfoForRecords';
import submitRequest from '@salesforce/apex/DossierComponentVendorController.submitDossierItem';
import recallRequest from '@salesforce/apex/DossierComponentVendorController.recallDossierItem';
import setStatusToCancelled from '@salesforce/apex/DossierComponentVendorController.setStatusToCancelled';
import { refreshApex } from '@salesforce/apex';
import Helper from './helper';

export default class DossierComponentVendor extends DossierComponentBase {
    @track items = {};
    @track dossierItemIds = [];
	@track dossierItemDefinitionIds = [];
    @track activeSections = ['open'];
    
    dossierItemsResult;
	dossierItemDefinitionFiles;
    filesResult;
    @track wrapperCollections = [];
	@track vendorItems = [];

	expandedItems = [];
	expandedWrappers = [];

    helper = new Helper();

	uploadModeToggleState = false;
	uploadModeToggleLabel;
	numTopLevelItems = 0;

	_expandedTopLevelItems = 0;
	get expandedTopLevelItems() {
		return this._expandedTopLevelItems;
	}

	set expandedTopLevelItems(value) {
		this._expandedTopLevelItems = value;
		this.updateToggleState();
	}
    
    constructor() {
        super();
        this.labels = this.helper.getLabels();
        this.uploadModeToggleLabel = this.labels.expandAll;
    }

	get hasVendorItems() {
		return this.items?.itemsForVendor?.length > 0;
	}
    
    @wire(getDossierItems)
    wiredDossierItems(result) {
        this.dossierItemsResult = result;
        this.loading = true;
        const {data, error} = result;

        if (data) {
            // Clone data to avoid modifying the original
            this.items = JSON.parse(JSON.stringify(data));

			this.wrapperCollections = [];
			// Add placements if they exist
			if (this.items.placementsForVendor && this.items.placementsForVendor.length > 0) {
				this.wrapperCollections.push({
					type: 'placement',
					wrappers: this.items.placementsForVendor
				});
			}

			// Add professionals if they exist
			if (this.items.professionalsForVendor && this.items.professionalsForVendor.length > 0) {
				this.wrapperCollections.push({
					type: 'professional',
					wrappers: this.items.professionalsForVendor
				});
			}

			
            // Apply expanded state from tracking array
			this.numTopLevelItems = this.items.itemsForVendor.length + this.wrapperCollections.reduce((acc, collection) => acc + collection.wrappers.length, 0);
			this.processItems();

			this.wrapperCollections.forEach(collection => {
				this.processWrappers(collection.wrappers);
			});
            
            // Extract IDs for file queries
            this.dossierItemIds = this.getAllItemIds();
			let allItems = this.helper.getAllItems(this.items);
			this.dossierItemDefinitionIds = allItems.map(item => item.Dossier_item_definition__c);

            this.loading = false;
        }
        
        if (error) {
            console.error(error);
            this.loading = false;
        }
    }
    
    @wire(getFilesInfoForRecords, { 
        recordIds: '$dossierItemIds'
    })
    wiredDossierItemFiles(result) {
        this.filesResult = result;
        const { data, error } = result;
        
        if (data) {
            // Update items with file information
            this.updateItemsWithFileInfo(data);
			this.refreshCollections();
        }
        
        if (error) {
            console.error('Error loading files:', error);
        }
    }

	@wire(getFilesInfoForRecords, { 
        recordIds: '$dossierItemDefinitionIds'
    })
    wiredDossierItemDefinitionFiles(result) {
        this.dossierItemDefinitionFiles = result;
		
		const { data, error } = result;
		if (data) {
			this.updateItemsWithDossierItemDefinitionFileInfo(data);
			this.refreshCollections();
		}

		if (error) {
			console.error('Error loading files:', error);
		}
    }

    // Process items after data load
    processItems() {
        // For vendor items
        if (this.items.itemsForVendor) {
            this.items.itemsForVendor.forEach(item => {
                item.loading = false;
                item.itemExpanded = this.expandedItems.includes(item.Id);
            });
        }

		for (let collection of this.wrapperCollections) {
			for (let wrapper of collection.wrappers) {
				wrapper.expanded = this.expandedItems.includes(wrapper.itemId);
				wrapper.items.forEach(item => {
					item.loading = false;
					item.itemExpanded = this.expandedItems.includes(item.Id);
				});
			}
		}
    }

	processWrappers(wrappers) {
		if (!wrappers) return;
		
		wrappers.forEach(wrapper => {
			// Initialize expanded state and tileBodyClass
			wrapper.expanded = false;
			wrapper.tileBodyClass = 'tile-body hide';
			wrapper.tileClass = 'tile';

			// Use helper method to calculate counts
			const counts = this.helper.calculateItemCounts(wrapper.items);
			
			// Apply the counts to the wrapper
			Object.assign(wrapper, counts);

			if (this.expandedWrappers.includes(wrapper.itemId)) {
				wrapper.expanded = true;
				wrapper.tileBodyClass = 'tile-body show';
			}
		});
	}

	updateItemsWithDossierItemDefinitionFileInfo(fileInfo) {
		if (!fileInfo) return;
		
		// Helper to update a single item with its definition file
		const updateItemDefinitionFile = (item) => {
			if (item.Dossier_item_definition__c && fileInfo[item.Dossier_item_definition__c]) {
				const innerMap = fileInfo[item.Dossier_item_definition__c];
				const firstValue = Object.values(innerMap)[0];
				
				if (firstValue) {
					item.formDownloadLink = firstValue.experienceCloudDownloadUrl;
				}
			}
		};
		
		// Update direct items
		if (this.items.itemsForVendor) {
			this.items.itemsForVendor.forEach(updateItemDefinitionFile);
		}
		
		// Update items in wrapper collections
		for (let collection of this.wrapperCollections) {
			collection.wrappers.forEach(wrapper => {
				if (wrapper.items) {
					wrapper.items.forEach(updateItemDefinitionFile);
				}
			});
		}
		
		this.refreshCollections();
	}
    
	// Force UI refresh by creating new object references
	refreshCollections() {
		// Create new references to force LWC reactivity
		if (this.items.itemsForVendor) {
			this.items.itemsForVendor = JSON.parse(JSON.stringify(this.items.itemsForVendor));
		}
		
		// Create completely new collection objects to ensure reactivity
		const updatedCollections = [];
		for (const collection of this.wrapperCollections) {
			const updatedWrappers = [];
			for (const wrapper of collection.wrappers) {
				const updatedWrapper = {...wrapper};
				if (wrapper.items) {
					updatedWrapper.items = JSON.parse(JSON.stringify(wrapper.items));
				}
				updatedWrappers.push(updatedWrapper);
			}
			updatedCollections.push({
				...collection,
				wrappers: updatedWrappers
			});
		}
		
		// Assign the new array to trigger reactivity
		this.wrapperCollections = [...updatedCollections];
	}
	
    // Update items with file information
    updateItemsWithFileInfo(fileInfo) {
        if (!fileInfo) return;
        
        // Helper to update a single item with its files
        const updateItemFiles = (item) => {
            if (fileInfo[item.Id]) {
                item.files = fileInfo[item.Id];
                item.filesCount = fileInfo[item.Id].length;
            } else {
                item.files = [];
                item.filesCount = 0;
            }
        };
        
        // Update direct items
        if (this.items.itemsForVendor) {
            this.items.itemsForVendor.forEach(updateItemFiles);
        }
        
       for (let collection of this.wrapperCollections) {
			collection.wrappers.forEach(wrapper => {
				if (wrapper.items) {
					wrapper.items.forEach(updateItemFiles);
				}
			});
		}
		
		this.refreshCollections();
    }
    
    getAllItemIds() {
        return this.helper.getAllItemIds(this.items);
    }
    
    findItemById(id) {
        return this.helper.findItemById(this.items, id);
    }
    
    getOpenItems() {
        return this.helper.getOpenItems(this.items);
    }
    
    getSubmittedItems() {
        return this.helper.getSubmittedItems(this.items);
    }
    
    // Event handlers
    handleSectionToggle(event) {
		// Find the closest header element that contains our data attributes
		const headerElement = event.target.closest('.header-info-container');
		
		if (!headerElement) return; // Exit if we couldn't find the header
		
		let recordId = headerElement.dataset.collapseId;
		let expanded = headerElement.dataset.expanded === 'true' ? false : true;
		
		// Update tracking arrays and collections
		if (expanded) {
			this.expandedWrappers.push(recordId);
			this.expandedTopLevelItems++;
		} else {
			this.expandedWrappers = this.expandedWrappers.filter(id => id !== recordId);
			this.expandedTopLevelItems--;
		}

		// Update specific wrapper collections
		for (let collection of this.wrapperCollections) {
			// Find the wrapper with matching ID
			const wrapper = collection.wrappers.find(w => w.itemId === recordId);
			if (wrapper) {
				wrapper.tileBodyClass = expanded ? 'tile-body show' : 'tile-body hide';
				wrapper.expanded = expanded;
				break; // Exit once we've found and updated the wrapper
			}
		}
	}

	handleItemToggle(event) {
		const recordId = event.detail.recordId;
		const expanded = event.detail.expanded;

		this.updateExpandedItems(recordId, expanded);
		this.refreshCollections();
	}

	updateToggleState() {
		const allExpanded = this.expandedTopLevelItems === this.numTopLevelItems;
		const allCollapsed = this.expandedTopLevelItems === 0;

		if (allExpanded) {
			this.uploadModeToggleState = true;
			this.uploadModeToggleLabel = this.labels.collapseAll;
		} else if (allCollapsed) {
			this.uploadModeToggleState = false;
			this.uploadModeToggleLabel = this.labels.expandAll;
		}
	}

	updateExpandedItems(recordId, expanded) {
		let isVendorItem = this.items.itemsForVendor.some(item => item.Id === recordId);
		let isWrapperItem = this.wrapperCollections.some(collection => collection.wrappers.some(wrapper => wrapper.itemId === recordId));
		
		if (isVendorItem || isWrapperItem) {
			if (expanded) {
				this.expandedTopLevelItems++;
			} else {
				this.expandedTopLevelItems--;
			}
		}

		if (expanded) {
			this.expandedItems.push(recordId);
		} else {
			this.expandedItems = this.expandedItems.filter(id => id !== recordId);
		}

		for (let item of this.items.itemsForVendor) {
			if (item.Id === recordId) {
				item.itemExpanded = expanded;
			}
		}

		for (let collection of this.wrapperCollections) {
			for (let wrapper of collection.wrappers) {
				for (let item of wrapper.items) {
					if (item.Id === recordId) {
						item.itemExpanded = expanded;
					}
				}
			}
		}
	}
    
    handleUploadModeToggle(event) {
		const checked = event.target.checked;
		this.uploadModeToggleState = checked;
		this.uploadModeToggleLabel = checked ? this.labels.collapseAll : this.labels.expandAll;
		
		for (let item of this.items.itemsForVendor) {
			if (checked) {
				this.expandedItems.push(item.Id);
			} else {
				this.expandedItems = this.expandedItems.filter(id => id !== item.Id);
			}
			item.itemExpanded = checked;
		}

		for (let collection of this.wrapperCollections) {
			for (let wrapper of collection.wrappers) {
				if (checked) {
					this.expandedWrappers.push(wrapper.itemId);
				} else {
					this.expandedWrappers = this.expandedWrappers.filter(id => id !== wrapper.itemId);
				}
				wrapper.expanded = checked;
				wrapper.tileBodyClass = checked ? 'tile-body show' : 'tile-body hide';
			}
		}

		this.expandedTopLevelItems = checked ? this.numTopLevelItems : 0;
		this.refreshCollections();
	}
    
    // File handling
    handleFileAdded(event) {
        const { itemId } = event.detail;
        const item = this.findItemById(itemId);
        
        if (item) {
            item.filesCount = (item.filesCount || 0) + 1;
            
            // For document type items, enable submit when files are added
            if (item.Dossier_item_definition__r?.Submit_type__c === 'Document') {
                item.submitDisabled = false;
            }
            
            // Refresh files to update UI
            refreshApex(this.filesResult);
        }
    }

	handleFileSetForDeletion(event) {
        const item = this.findItemInUICollections(event.detail.itemId);

        if (item) {
            item.filesCount = (item.filesCount || 0) - 1;
		}
    }
    
    handleFileDeleted(event) {
        const { itemId } = event.detail;
        const item = this.findItemById(itemId);
        
        // Refresh files to update UI
        refreshApex(this.filesResult)
        .then(() => {
            // After refresh, check if we need to disable submit
            if (item && item.Dossier_item_definition__r?.Submit_type__c === 'Document') {
                if (!item.parsedFiles || item.parsedFiles.length === 0) {
                    item.submitDisabled = true;
                }
            }
        });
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
            console.error(JSON.stringify(error.body, null, 2));
			this.removeLoadingStateFromItem(item);
            this.loading = false;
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
            console.error(JSON.stringify(error.body, null, 2));
			this.removeLoadingStateFromItem(item);
            this.loading = false;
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
            refreshApex(this.filesResult);
        })
        .catch(error => {
            console.error(JSON.stringify(error.body, null, 2));
			this.removeLoadingStateFromItem(item);
            this.loading = false;
        });
    }

	addLoadingStateToItem(i) {
		for (let item of this.items.itemsForVendor) {
			if (item.Id === i.Id) {
				item.loading = true;
				break;
			}
		}

		for (let collection of this.wrapperCollections) {
			for (let wrapper of collection.wrappers) {
				for (let item of wrapper.items) {
					if (item.Id === i.Id) {
						item.loading = true;
						break;
					}
				}
			}
		}

		this.refreshCollections();
	}

	removeLoadingStateFromItem(i) {
		for (let item of this.items.itemsForVendor) {
			if (item.Id === i.Id) {
				item.loading = false;
				break;
			}
		}

		for (let collection of this.wrapperCollections) {
			for (let wrapper of collection.wrappers) {
				for (let item of wrapper.items) {
					if (item.Id === i.Id) {
						item.loading = false;
						break;
					}
				}
			}
		}

		this.refreshCollections();
	}

	findItemInUICollections(itemId) {
		for (let item of this.items.itemsForVendor) {
			if (item.Id === itemId) {
				return item;
			}
		}

		for (let collection of this.wrapperCollections) {
			for (let wrapper of collection.wrappers) {
				for (let item of wrapper.items) {
					if (item.Id === itemId) {
						return item;
					}
				}
			}
		}
	}
}