import { LightningElement, api } from 'lwc';

export default class DossierApprovedItemsTable extends LightningElement {
    @api get items() {
        return this._items;
    }
    set items(value) {
        let tmp = JSON.parse(JSON.stringify(value));
        for (let item of tmp) {
            item.hasFiles = item.filesCount > 0;
        }
        this._items = tmp;
    }

    _items = [];
    @api labels = {};
    @api ampm = false;
    
    handlePreviewFile(event) {
        const documentId = event.currentTarget.dataset.documentId;
        const recordId = event.currentTarget.dataset.recordId;
        
        console.log('handlePreviewFile');
        console.log('documentId', documentId);
        console.log('recordId', recordId);
        
        this.dispatchEvent(new CustomEvent('previewfile', {
            detail: {
                documentId,
                recordId
            }
        }));
    }
}