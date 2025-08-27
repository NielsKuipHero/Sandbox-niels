import { LightningElement, wire, api } from 'lwc';
import getDocumentsAsStrings from '@salesforce/apex/DocumentViewerController.getContentVersionsAsString';
import { refreshApex } from '@salesforce/apex';
import nothingToSee from '@salesforce/label/c.Nothing_to_see_here';

const labels = {
	nothingToSee: nothingToSee
};

export default class RelatedFilesFullscreenViewer extends LightningElement {
	documentResult;
	@api recordId;
	@api selectedFile;
	loading;
	hasFiles = false;
	files = [];
	labels = labels;
	timestamp = Date.now();

	@wire(getDocumentsAsStrings, {
		recordId: '$recordId',
		timestamp: '$timestamp'
	})
	wiredSettings(result) {
		this.documentResult = result;
		this.loading = true;
		const {data, error} = this.documentResult;

		// console.log('data', JSON.stringify(data, null, 2));

		if (data) {
			if (data.length > 0) {
				this.files = data;
				this.hasFiles = true;
			} else {
				this.hasFiles = false;
			}

			this.loading = false;
		}
		
		if (error) {
			console.error(JSON.stringify(error));
			this.loading = false;
		}
	}

	connectedCallback() {
		// console.log('selectedFile in relatedFilesFullscreenViewer', this.selectedFile);
		this.refresh();
	}

	refresh() {
		this.timestamp = Date.now();
		refreshApex(this.documentResult);
	}
}