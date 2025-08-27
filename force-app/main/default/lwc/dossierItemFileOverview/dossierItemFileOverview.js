import { LightningElement, api, track } from 'lwc';
import { publish,subscribe,unsubscribe,createMessageContext,releaseMessageContext } from 'lightning/messageService';
import DOSSIERITEMCHANGE from "@salesforce/messageChannel/dossierItems__c";

import viewFieldsLabel from '@salesforce/label/c.View_fields';
import cancelLabel from '@salesforce/label/c.Cancel';
import closeLabel from '@salesforce/label/c.Close';
import filledFieldsLabel from '@salesforce/label/c.Filled_fields';

const labels = {
    viewFields: viewFieldsLabel,
    cancel: cancelLabel,
    close: closeLabel,
    filledFields: filledFieldsLabel
};

export default class DossierItemFileOverview extends LightningElement {
    dossierItemId;
    showFilledFieldsModal = false;
    @track _recordIdsByObjectName = null;

    get recordIdsByObjectName() {
        return this._recordIdsByObjectName;
    }
    set recordIdsByObjectName(value) {
        this._recordIdsByObjectName = value;
    }

    @api get recordId() {
        return this._recordId;
    }
    set recordId(value) {
        this._recordId = value;
        this.recordIdsByObjectName = {
            'Placement__c': value
        };
    }

    identifier = 'dossierItemFileOverview';
	subscription = null;
    context = createMessageContext();

    showFilledFieldsModal = false;

    labels = labels;

    objectApiName = 'Dossier_item__c';
    fillableFieldsLayoutName = 'Dossier_item_fillable_fields';

    openModal() {
        this.showFilledFieldsModal = true;
    }

    closeModal() {
        this.showFilledFieldsModal = false;
    }

    connectedCallback() {
		this.subscribeMC();
	}

    handleDossierItemSelected(event) {
        this.dossierItemId = event.detail.dossierItemId;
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
            if (message.identifier != this.identifier) {
                this.refresh();
            }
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

    refresh() {
        this.refs.dossierItemMenu.refresh();
    }
}