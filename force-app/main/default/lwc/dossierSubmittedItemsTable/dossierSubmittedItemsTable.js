import { LightningElement, api } from 'lwc';
import userId from '@salesforce/user/Id';

export default class DossierSubmittedItemsTable extends LightningElement {
    @api get items() {
        return this._items;
    }
    set items(value) {
        let tmp = JSON.parse(JSON.stringify(value));
        for (let item of tmp) {
            item.hasFiles = item.filesCount > 0;
            item.allowRecall = item.Submitted_by__c === userId;
            item.recallWarning = item.Submitted_by__c !== userId;
        }
        this._items = [...tmp];
    }

    _items = [];
    @api labels = {};
    @api ampm = false;

    get anyItemsHaveRecallWarning() {
        return this._items.some(item => item.recallWarning);
    }
    
    handlePreviewFile(event) {
        const documentId = event.currentTarget.dataset.documentId;
        const recordId = event.currentTarget.dataset.recordId;
        
        this.dispatchEvent(new CustomEvent('previewfile', {
            detail: {
                documentId,
                recordId
            }
        }));
    }
    
    handleRecall(event) {
        this.dispatchEvent(new CustomEvent('recall', {
            detail: {
                target: {
                    dataset: {
                        recordId: event.target.dataset.recordId
                    }
                }
            }
        }));
    }
}