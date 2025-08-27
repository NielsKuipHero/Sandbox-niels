import { api, LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { generateUrl } from "lightning/fileDownload";
import getDocumentationsForPlacement from '@salesforce/apex/PlacementRelatedDocumentationController.getDocumentationsForPlacement';
import INFORMATION_LABEL from '@salesforce/label/c.Information';
import DOWNLOAD_LABEL from '@salesforce/label/c.Download';
import OPEN_LINK from '@salesforce/label/c.Open_link';
import SELECT_ITEM from '@salesforce/label/c.Select_an_item_to_view';

const labels = {
    information: INFORMATION_LABEL,
    download: DOWNLOAD_LABEL,
    openLink: OPEN_LINK,
    selectItem: SELECT_ITEM
};

export default class PlacementRelatedDocumentationComponent extends NavigationMixin(LightningElement) {
    @api recordId;
    selectedItems = [];
    selectedItem = null;

    documentationItems = [];
    parsedDocumentationItems = [];

    get labels() {
        return labels;
    }

    get showComponent() {
        return this.parsedDocumentationItems && this.parsedDocumentationItems.length > 0;
    }

    @wire(getDocumentationsForPlacement, { placementId: '$recordId' })
    wiredDocumentations({ error, data }) {
        if (data) {
            this.documentationItems = data;
            this.parsedDocumentationItems = this.getParsedDocumentationItems();
        }
        else if (error) {
            console.error('Error:', error);
        }
    }
    
    getParsedDocumentationItems() {
        let parsedDocumentationItems = this.documentationItems.map(item => {
            return {
                ...item,
                isContentDocument: item.type === 'Content document',
                isUrl: item.type === 'URL',
                isRichtext: item.type === 'Richtext',
                layersBelow: 0,
                expandable: item.type === 'Richtext' ? true : false,
            };
        });

        // Group by category
        let groupedItems = {};
        groupedItems = parsedDocumentationItems.reduce((acc, item) => {
            const category = item.category || 'Other';
            if (!acc[category]) {
                acc[category] = [];
            }
            acc[category].push(item);
            return acc;
        }, {});

        // Convert to array format for template iteration
        return Object.keys(groupedItems).map(category => ({
            label: category,
            name: category,
            expanded: true,
            iconName: 'utility:chevrondown',
            isCategory: true,
            items: groupedItems[category]
        }));
    }

    findItem(items, targetId) {
        for (let item of items) {
            if (item.name === targetId) {
                return item;
            }
            if (item.items && item.items.length > 0) {
                const found = this.findItem(item.items, targetId);
                if (found) {
                    return found;
                }
            }
        }
        return null;
    }

    downloadContentDocument(event) {
        const id = event.currentTarget.dataset.id;

        const url = generateUrl(id);
        window.open(url, '_blank');
    }

    openUrl(event) {
        const url = event.currentTarget.dataset.url;
        console.log('openUrl: ', url);
        
        // Ensure URL has protocol
        let fullUrl = url;
        if (url && !url.startsWith('http://') && !url.startsWith('https://')) {
            fullUrl = 'https://' + url;
        }
        
        window.open(fullUrl, '_blank');
    }

    handleSelect(event) {
        this.selectedItems = [];
        const selectedId = event.currentTarget.dataset.id;
        this.selectedItem = this.findItem(this.parsedDocumentationItems, selectedId);
    }

    handleCategoryClick(event) {
        const categoryName = event.currentTarget.dataset.category;
        
        // Find and toggle the category's expanded state
        const category = this.parsedDocumentationItems.find(cat => cat.name === categoryName);
        if (category) {
            category.expanded = !category.expanded;
            
            // Update the icon
            const icon = event.currentTarget.querySelector('.category-icon');
            if (icon) {
                icon.iconName = category.expanded ? 'utility:chevrondown' : 'utility:chevronright';
            }
            
            // Toggle visibility of child items
            const itemsContainer = event.currentTarget.closest('.category-container').querySelector('.items-container');
            if (itemsContainer) {
                itemsContainer.style.display = category.expanded ? 'block' : 'none';
            }
        }
    }
}