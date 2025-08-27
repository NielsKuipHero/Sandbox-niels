import { LightningElement, track } from 'lwc';
import userId from '@salesforce/user/Id';
import FilePreviewModal from 'c/filePreviewModal';
import { loadStyle } from 'lightning/platformResourceLoader';
import globalStyles from '@salesforce/resourceUrl/globalStyles';

/**
 * Base component for dossier components
 * Provides shared functionality for both vendor and professional views
 */
export default class DossierComponentBase extends LightningElement {
    userId = userId;
    
    // Shared tracked state
    @track expandedItems = [];
    @track loading = true;
    
    // Properties to be initialized by child classes
    labels = {};
    uploadModeToggleState = false;
    uploadModeToggleLabel = '';
    
    connectedCallback() {
        // Load global styles
        loadStyle(this, globalStyles)
        .catch(error => {
            console.error('Error loading styles:', error);
        });
    }
    
    // ===== Item State Management =====
    
    /**
     * Updates the expandedItems array when an item's expansion state changes
     * @param {String} itemId - The ID of the item
     * @param {Boolean} isExpanded - Whether the item is expanded
     */
    updateExpandedItems(itemId, isExpanded) {
        if (isExpanded) {
            if (!this.expandedItems.includes(itemId)) {
                this.expandedItems.push(itemId);
            }
        } else {
            this.expandedItems = this.expandedItems.filter(id => id !== itemId);
        }
        
        this.updateExpandAllToggleState();
    }
    
    /**
     * Updates the expand all toggle state based on the current expanded items
     * Child classes should override this method
     */
    updateExpandAllToggleState() {
        // To be implemented by child classes
        // This method should check if all items are expanded and update toggle accordingly
    }
    
    /**
     * Processes the items after data is loaded
     * Applies the expanded state from expandedItems
     * Child classes should override this method
     */
    processItems() {
        // Apply expanded state
        this.items.forEach(item => {
                // Only set expansion state - other state is calculated in the tile
            item.itemExpanded = this.expandedItems.includes(item.Id);
        });
    }
    
    /**
     * Adds loading state to an item
     * @param {Object} item - The item to add loading state to
     */
    addLoadingStateToItem(item) {
        if (item) {
            item.loading = true;
            
            // // Find the tile component for this item and call its addLoadingState method
            // const tile = this.template.querySelector(`c-dossier-item--tile[data-id="${item.Id}"]`);
            // if (tile) {
            //     tile.addLoadingState();
            // }
        }
    }

    /**
     * Removes loading state from an item
     * @param {Object} item - The item to remove loading state from
     */
    removeLoadingStateFromItem(item) {
        if (item) {
            item.loading = false;
        }
    }

        
    /**
     * Gets all item IDs
     * Child classes should override this method
     * @returns {Array} - Array of item IDs
     */
    getAllItemIds() {
        // To be implemented by child classes
        return [];
    }
    
    /**
     * Finds an item by its ID
     * Child classes should override this method
     * @param {String} id - The ID of the item to find
     * @returns {Object} - The found item or null
     */
    findItemById(id) {
        // To be implemented by child classes
        return null;
    }
    
    /**
     * Gets all open items
     * Child classes should override this method
     * @returns {Array} - Array of open items
     */
    getOpenItems() {
        // To be implemented by child classes
        return [];
    }
    
    /**
     * Gets all submitted items
     * Child classes should override this method
     * @returns {Array} - Array of submitted items
     */
    getSubmittedItems() {
        // To be implemented by child classes
        return [];
    }
    
    // ===== Event Handlers =====
    
    /**
     * Handles the item toggle event
     * @param {CustomEvent} event - The event
     */
    handleItemToggle(event) {
        const { recordId, expanded } = event.detail;
        this.updateExpandedItems(recordId, expanded);
    }
    
    /**
     * Handles the upload mode toggle event
     * @param {Event} event - The event
     */
    handleUploadModeToggle(event) {
        // To be implemented by child classes
    }
    
    /**
     * Handles the preview file event
     * @param {CustomEvent} event - The event
     */
    handlePreviewFile(event) {
        const { recordId, documentId } = event.detail;
        
        FilePreviewModal.open({
            size: 'medium',
            description: '',
            recordId: recordId,
            selectedFile: documentId
        })
        .then((result) => {
            // Handle modal close if needed
        })
        .catch(error => {
            console.error('Error: ', JSON.stringify(error, null, 2));
        });
    }
    
    /**
     * Handles file added event from a tile component
     * @param {CustomEvent} event - The event
     */
    handleFileAdded(event) {
        const { itemId } = event.detail;
        
        // Find the item
        const item = this.findItemById(itemId);
        
        if (item) {
            item.filesCount = (item.filesCount || 0) + 1;
            item.submitDisabled = false;
            
            // Recalculate disableSubmitAll
            this.updateSubmitAllState();
        }
    }
    
    /**
     * Handles file deleted event from a tile component
     * Child classes should override this method
     * @param {CustomEvent} event - The event
     */
    handleFileDeleted(event) {
        // To be implemented by child classes
        // This should refresh file data
    }
    
    /**
     * Handles submit event from a tile component
     * Child classes should override this method
     * @param {CustomEvent} event - The event
     */
    handleSubmit(event) {
        // To be implemented by child classes
    }
    
    /**
     * Handles recall event from a tile component
     * Child classes should override this method
     * @param {CustomEvent} event - The event
     */
    handleRecall(event) {
        // To be implemented by child classes
    }
}