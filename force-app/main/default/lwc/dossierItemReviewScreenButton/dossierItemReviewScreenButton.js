import { LightningElement, api } from 'lwc';
import DossierItemReviewScreen from 'c/dossierItemReviewScreen';
import reviewDossier from '@salesforce/label/c.Review_dossier';

const labels = {
    reviewDossier: reviewDossier
};

export default class DossierItemButton extends LightningElement {
	@api recordId;

    labels = labels;

	handleClick() {    	
		DossierItemReviewScreen.open({
            recordId: this.recordId,
			size: 'large'
        })
        .then ((result) => {
            // TODO: check for unsaved work?
        })
        .catch((err) => {

        })
    }
}