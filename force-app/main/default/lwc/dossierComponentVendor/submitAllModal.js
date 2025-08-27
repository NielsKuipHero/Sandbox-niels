import { api, track } from 'lwc';
import LightningModal from 'lightning/modal';

import SomeDossierItemsDoNotHaveFilesLabel from '@salesforce/label/c.Some_dossier_items_no_files';
import TheFollowingDossierItemsDoNotHaveFilesLabel from '@salesforce/label/c.The_following_dossier_items_no_files';
import ByClickingOnSubmitYouWillNotSubmitTheseDossierItemsLabel from '@salesforce/label/c.By_clicking_you_will_not_submit_dossier_items';
import CancelLabel from '@salesforce/label/c.Cancel';
import SubmitLabel from '@salesforce/label/c.Submit';

const labels = {
	someDossierItemsDoNotHaveFiles: SomeDossierItemsDoNotHaveFilesLabel,
	theFollowingDossierItemsDoNotHaveFiles: TheFollowingDossierItemsDoNotHaveFilesLabel,
	byClickingOnSubmitYouWillNotSubmitTheseDossierItems: ByClickingOnSubmitYouWillNotSubmitTheseDossierItemsLabel,
	cancel: CancelLabel,
	submit: SubmitLabel
};

export default class SubmitAllModal extends LightningModal {
	@track itemsWithoutFiles;
	labels = labels;
	_items;
    @api get items() {
        return this._items;
    }
    set items(val) {
		try {
			const parsedVal = JSON.parse(val);

			if(parsedVal) {
				this.itemsWithoutFiles = parsedVal;
			}
		} catch (e) {
			console.log(e);
		}

		// console.log('this.itemsWithoutFiles', JSON.stringify(this.itemsWithoutFiles, null, 2));
    }
	
	handleSubmit(e) {
		this.close('Ok');
	}

	handleReset(e) {
		this.close('Modal reset');
	}
}