import dossierComponentLabel from '@salesforce/label/c.Dossier_component';
import nameLabel from '@salesforce/label/c.Name';
import submit from '@salesforce/label/c.Submit';
import recall from '@salesforce/label/c.Recall';
import submitAll from '@salesforce/label/c.Submit_all';
import StatusLabel from '@salesforce/label/c.Status';
import reasonRequestedLabel from '@salesforce/label/c.Reason_requested';
import reasonRejectionLabel from '@salesforce/label/c.Reason_rejection';
import submittedOnLabel from '@salesforce/label/c.Submitted_on';
import approvedOnLabel from '@salesforce/label/c.Approved_on';
import submittedLabel from '@salesforce/label/c.Submitted';
import approvedLabel from '@salesforce/label/c.Approved';
import openActionsLabel from '@salesforce/label/c.Open_actions';
import actionsLabel from '@salesforce/label/c.Actions';
import filesLabel from '@salesforce/label/c.Files';
import recallWarningLabel from '@salesforce/label/c.Some_items_cannot_be_recalled_because_they_were_submitted_by_Hero';
import requirementsLabel from '@salesforce/label/c.Requirements';
import shareWithCustomerWarningLabel from '@salesforce/label/c.Please_mind_that_this_item_is_shared_with_the_customer';
import noDossierItemsFoundLabel from '@salesforce/label/c.No_dossier_items_found';
import sharedWithCustomerLabel from '@salesforce/label/c.Shared_with_customer';
import yesLabel from '@salesforce/label/c.Yes';
import expandAllLabel from '@salesforce/label/c.Expand_all';
import collapseAllLabel from '@salesforce/label/c.Collapse_all';
import notInterestedLabel from '@salesforce/label/c.Not_interested';

const labels = {
	dossierComponent: dossierComponentLabel,
	name: nameLabel,
	submit: submit,
	recall: recall,
	submitAll: submitAll,
	status: StatusLabel,
	reasonRequested: reasonRequestedLabel,
	reasonRejection: reasonRejectionLabel,
	submittedOn: submittedOnLabel,
	approvedOn: approvedOnLabel,
	open: 'open',
	submitted: submittedLabel,
	approved: approvedLabel,
	openActions: openActionsLabel,
	actions: actionsLabel,
	files: filesLabel,
	recallWarning: recallWarningLabel,
	requirements: requirementsLabel,
	shareWithCustomerWarning: shareWithCustomerWarningLabel,
	noDossierItemsFound: noDossierItemsFoundLabel,
	sharedWithCustomer: sharedWithCustomerLabel,
	yes: yesLabel,
	expandAll: expandAllLabel,
	collapseAll: collapseAllLabel,
	notInterested: notInterestedLabel
}

export default class Helper {
	labels = labels;

	getLabels() {
		return this.labels;
	}
	
	// Process an item to set its status and UI properties
	processItem(item, userId) {
		// Reset item properties first
		this.resetItem(item);
		
		// Set expanded state
		const expanded = false; // Default to closed
		item.chevronDirection = expanded ? 'utility:chevronup' : 'utility:chevrondown';
		item.itemExpanded = expanded;
		item.tileBodyClass = expanded ? 'tile-body show' : 'tile-body hide';
		
		// Set status-specific properties
		const statusMap = {
			'Approved': {
				statusApproved: true,
				cssClass: 'status-approved'
			},
			'Submitted': {
				statusSubmitted: true,
				allowRecall: item.Submitted_by__c === userId,
				cssClass: 'status-submitted'
			},
			'Rejected': {
				statusRejected: true,
				allowUpload: true,
				allowSubmit: true,
				allowDelete: true,
				submitDisabled: true,
				cssClass: 'status-rejected'
			},
			'default': {
				statusOpen: true,
				allowUpload: true,
				allowSubmit: true,
				allowDelete: true,
				submitDisabled: true,
				cssClass: 'status-open'
			}
		};
		
		// Apply status properties
		const status = statusMap[item.Status__c] || statusMap.default;
		Object.assign(item, status);
		
		// Set CSS classes
		item.tileClass = ['tile', 'filterable', status.cssClass].join(' ');

		item.professionalId = item.NGenerated_for_placement__r?.Candidate__c || null;
		item.placementId = item.NGenerated_for_placement__c || null;
		item.status = item.Status__c || null;
		
		return item;
	}
	
	// Reset an item's properties
	resetItem(item) {
		item.filesCount = 0;
		item.files = [];
		item.parsedFiles = [];
		item.allowCancellation = item.Dossier_item_definition__r.Assignee_can_cancel__c;
		item.submitDisabled = true;
		
		return item;
	}
	
	// Expand an item
	expandItem(item) {
		item.itemExpanded = true;
		item.tileBodyClass = 'tile-body show';
		return item;
	}

	// Collapse an item
	collapseItem(item) {
		item.itemExpanded = false;
		item.tileBodyClass = 'tile-body hide';
		return item;
	}
	
	// Add loading state to an item
	addLoadingState(item) {
		let classes = item.tileClass.split(' ');
		classes.push('loading');
		item.tileClass = classes.join(' ');
		item.loading = true;
		return item;
	}
	
	// Check if an item matches the applied filters
	itemMatchesFilters(item, selectedPlacement, selectedProfessional, selectedStatus, skipPlacementCheck = false, skipProfessionalCheck = false) {
		// Functionality removed
		return true;
	}
	
	// Apply filters to the items
	applyFilters(originalItems, selectedPlacement, selectedProfessional, selectedStatus) {
		// Functionality removed
		return { filteredItems: originalItems, isFiltered: false };
	}
	
	// Helper method to filter an array of items
	filterItems(items, selectedPlacement, selectedProfessional, selectedStatus, skipPlacementCheck = false, skipProfessionalCheck = false) {
		// Functionality removed
		return items;
	}
	
	// Helper method to filter placement wrappers
	filterPlacementWrappers(wrappers, selectedPlacement, selectedProfessional, selectedStatus) {
		// Functionality removed
		return wrappers;
	}
	
	// Helper method to filter professional wrappers
	filterProfessionalWrappers(wrappers, selectedPlacement, selectedProfessional, selectedStatus) {
		// Functionality removed
		return wrappers;
	}
	
	// Helper method to update wrapper counts
	updateWrapperCounts(wrapper) {
		let openCount = wrapper.items.filter(item => 
			item.statusOpen === true || item.statusRejected === true
		).length;
		
		wrapper.openItems = openCount + ' open';
		wrapper.openItemsBadgeVisible = openCount > 0;
		wrapper.rejectedItems = openCount + ' rejected';
		wrapper.rejectedItemsBadgeVisible = openCount > 0;
	}
	
	// Get all open items from the provided items object
	getOpenItems(items) {
		return this.getAllItems(items).filter(item => item.allowSubmit === true);
	}
	
	// Get all submitted items from the provided items object
	getSubmittedItems(items) {
		return this.getAllItems(items).filter(item => item.statusSubmitted === true);
	}
	
	// Set upload mode toggle to true state
	setUploadModeToggleTrue(component) {
		component.uploadModeToggleState = true;
		component.uploadModeToggleLabel = this.labels.collapseAll;
	}
	
	// Set upload mode toggle to false state
	setUploadModeToggleFalse(component) {
		component.uploadModeToggleState = false;
		component.uploadModeToggleLabel = this.labels.expandAll;
	}

	// Get all item IDs from all collections
	getAllItemIds(items) {
		return [
			...(items.itemsForVendor || []).map(item => item.Id),
			...(items.placementsForVendor || []).flatMap(wrapper => wrapper.items.map(item => item.Id)),
			...(items.professionalsForVendor || []).flatMap(wrapper => wrapper.items.map(item => item.Id))
		];
	}

	/**
	 * Handle tile toggle events from both direct clicks and child components
	 */
	handleGenericTileToggle(event, component) {
		// Check if click originated from action buttons
		if (event.target.closest('.tile-action-buttons')) {
			return;
		}

		// Get the clicked element or find nearest h4 parent
		const titleElement = event.target.tagName === 'H4' ? event.target : event.target.closest('h4');
		if (!titleElement) {
			// Check if this is an event from the child component
			if (event.detail && event.detail.recordId) {
				const recordId = event.detail.recordId;
				const tileType = event.detail.tileType;
				
				// Find the item in the appropriate collection
				let item;
				
				if (tileType === 'item') {
					// Find the item in all collections
					item = this.findItemById(component.items, recordId);
					
					if (item) {
						this.toggleItemExpanded(item, component);
					}
				} else {
					// Handle wrapper toggle (placement or professional)
					const wrapperCollection = component.wrapperCollections.find(c => c.type === tileType);
					if (wrapperCollection) {
						const wrapper = wrapperCollection.wrappers.find(w => w.itemId === recordId);
						
						if (wrapper) {
							this.toggleWrapperExpanded(wrapper, component);
						}
					}
				}
				
				return;
			}
			return;
		}
		
		// Get the collapse ID and tile type from data attributes
		const collapseId = titleElement.dataset.collapseId;
		const tileType = titleElement.dataset.tileType; // 'item', 'placement', or 'professional'
		
		if (!collapseId || !tileType) {
			return;
		}
		
		// Find the item in the appropriate collection
		let item;
		
		if (tileType === 'item') {
			// Find the item in all collections
			item = this.findItemById(component.items, collapseId);
			
			if (item) {
				this.toggleItemExpanded(item, component);
			}
		} else {
			// Handle wrapper toggle (placement or professional)
			const wrapperCollection = component.wrapperCollections.find(c => c.type === tileType);
			if (wrapperCollection) {
				const wrapper = wrapperCollection.wrappers.find(w => w.itemId === collapseId);
				
				if (wrapper) {
					this.toggleWrapperExpanded(wrapper, component);
				}
			}
		}
		
		// Force component to re-render
		component.items = {...component.items};
	}

	/**
	 * Toggle item expanded state
	 */
	toggleItemExpanded(item, component) {
		item.itemExpanded = !item.itemExpanded;
		item.tileBodyClass = item.itemExpanded ? 'tile-body show' : 'tile-body hide';
		
		if (!component.expandedItems) {
			component.expandedItems = [];
		}
		
		if (item.itemExpanded) {
			component.expandedItems.push(item.Id);
		} else {
			component.expandedItems = component.expandedItems.filter(id => id !== item.Id);
		}
	}

	/**
	 * Toggle wrapper expanded state
	 */
	toggleWrapperExpanded(wrapper, component) {
		wrapper.expanded = !wrapper.expanded;
		wrapper.tileBodyClass = wrapper.expanded ? 'tile-body show' : 'tile-body hide';
	}

	/**
	 * Find an item by ID in any collection
	 */
	findItemById(items, recordId) {
		if (!items || !recordId) {
			console.warn('findItemById called with invalid parameters', { items, recordId });
			return null;
		}
		
		// Check in itemsForVendor
		if (items.itemsForVendor) {
			const item = items.itemsForVendor.find(item => item.Id === recordId);
			if (item) return item;
		}
		
		// Check in placementsForVendor
		if (items.placementsForVendor) {
			for (const placement of items.placementsForVendor) {
				if (placement.items) {
					const item = placement.items.find(item => item.Id === recordId);
					if (item) return item;
				}
			}
		}
		
		// Check in professionalsForVendor
		if (items.professionalsForVendor) {
			for (const professional of items.professionalsForVendor) {
				if (professional.items) {
					const item = professional.items.find(item => item.Id === recordId);
					if (item) return item;
				}
			}
		}
		
		return null;
	}

	calculateItemCounts(items) {
		let counts = {
			open: 0,
			submitted: 0,
			approved: 0,
			total: items.length,
			submittable: 0
		};

		for (let i = 0; i < items.length; i++) {
			const item = items[i];

			if (item.Status__c === 'Open' || item.Status__c === 'Rejected') {
				counts.open++;
			}

			if (item.Status__c === 'Submitted') {
				counts.submitted++;
			}

			if (item.Status__c === 'Approved' || item.Status__c === 'Completed') {
				counts.approved++;
			}

			counts.total++;
		}
		
		// Check if all items are approved
		const allApproved = counts.approved === counts.total && counts.total > 0;
		
		return {
			openCount: counts.open,
			submittedCount: counts.submitted,
			approvedCount: counts.approved,
			openItems: counts.open + ' ' + labels.open,
			submittedItems: counts.submitted + ' ' + labels.submitted,
			approvedItems: counts.approved + ' ' + labels.approved,
			openItemsBadgeVisible: counts.open > 0,
			submittedItemsBadgeVisible: counts.submitted > 0,
			approvedItemsBadgeVisible: counts.approved > 0,
			allItemsApproved: allApproved
		};
	}

	getAllItems(items) {
		const allItems = [];
		
		// Add items from itemsForVendor
		if (items.itemsForVendor) {
			allItems.push(...items.itemsForVendor);
		}
		
		// Add items from placementsForVendor
		if (items.placementsForVendor) {
			for (const placement of items.placementsForVendor) {
				if (placement.items) {
					allItems.push(...placement.items);
				}
			}
		}
		
		// Add items from professionalsForVendor
		if (items.professionalsForVendor) {
			for (const professional of items.professionalsForVendor) {
				if (professional.items) {
					allItems.push(...professional.items);
				}
			}
		}
		
		return allItems;
	}
}