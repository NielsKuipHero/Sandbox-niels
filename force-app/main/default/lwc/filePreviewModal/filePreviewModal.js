import { api } from 'lwc';
import LightningModal from 'lightning/modal';

import PreviewScreenLabel from '@salesforce/label/c.Preview_screen';
import CloseLabel from '@salesforce/label/c.Close';

const labels = {
	previewScreen: PreviewScreenLabel,
	close: CloseLabel
};

export default class FilePreviewModal extends LightningModal {
	@api recordId;
	@api selectedFile;
	labels = labels;

	handleReset(e) {
		this.close('Modal reset');
	}
}