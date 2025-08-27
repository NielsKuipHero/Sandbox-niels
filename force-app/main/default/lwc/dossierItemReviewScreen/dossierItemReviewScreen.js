import { LightningElement, api } from 'lwc';
import LightningModal from 'lightning/modal';
import title from '@salesforce/label/c.Dossier_item_review_screen_title';
import closeLabel from '@salesforce/label/c.Close';
import noDossierItems from '@salesforce/label/c.No_dossier_items_to_review';
import { publish,subscribe,unsubscribe,createMessageContext,releaseMessageContext } from 'lightning/messageService';
import DOSSIERITEMCHANGE from "@salesforce/messageChannel/dossierItems__c";

const labels = {
    title: title,
    closeLabel: closeLabel,
    noDossierItems: noDossierItems
};

export default class DossierItemReviewScreen extends LightningModal {
    @api recordId;
    dossierItemId = null;
    selectableItems = true;

    labels = labels;

    identifier = 'dossierItemReviewScreen';
	subscription = null;
    context = createMessageContext();

    renderedCallback() {
		this.subscribeMC();
        this.refs.itemList.refresh();
	}

	publishMC() {
        const message = {
            dossierItemId: this.dossierItemId,
            sourceSystem: this.identifier
        };
        publish(this.context, DOSSIERITEMCHANGE, message);
    }

    subscribeMC() {
        if (this.subscription) {
            return;
        }
        this.subscription = subscribe(this.context, DOSSIERITEMCHANGE, (message) => {
        });
    }
 
    unsubscribeMC() {
        unsubscribe(this.subscription);
        this.subscription = null;
    }

    disconnectedCallback() {
        releaseMessageContext(this.context);
        this.unsubscribeMC();
    }

    handleDossierItemSelected(event) {
        if (event.detail.dossierItemId) {
            this.dossierItemId = event.detail.dossierItemId;
        }
        else {
            this.dossierItemId = null;
            this.selectableItems = false;
        }
    };

    async handleApproveClicked(event) {
        console.log('Approve clicked', JSON.stringify(event.detail, null, 2));
        let resultReviewContent = await this.refs.reviewContent.save();
        if (resultReviewContent) {
            let resultDossierItemApprovalComponent = await this.refs.dossierItemApprovalComponent.save();
            console.log('Result dossier item approval component', resultDossierItemApprovalComponent);
        }
    }

    handleDossierItemStatusChanged(evt) {
        this.publishMC();
        this.refs?.itemList?.refresh();
    }

    handleCloseClick() {
		this.close({status: 'closed'});
	}

	handleClose() {
		this.close({status: 'closed'});
	}
}