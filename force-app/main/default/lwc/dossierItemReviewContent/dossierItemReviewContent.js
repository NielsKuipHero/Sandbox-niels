import { LightningElement, wire, api } from 'lwc';
import getDossierItem from '@salesforce/apex/DossierItemReviewContentController.getDossierItem';
import openReviewSiteLabel from '@salesforce/label/c.Open_review_site';
import noDossierItemsLabel from '@salesforce/label/c.No_dossier_items_to_review';

export default class DossierItemReviewContent extends LightningElement {
    @api dossierItemId;

    get isURL() {
        return this._type === 'URL';
    }
    get isDocument() {
        return this._type === 'Document';
    }
    get isMutation() {
        return this._type === 'Mutation request';
    }

    _type = null;
    dossierItem = null;
    mutationRequestId = null;

    url;

    labels = {
        openReviewSite: openReviewSiteLabel,
        noDossierItems: noDossierItemsLabel
    };

    @wire(getDossierItem, {dossierItemId: '$dossierItemId'})
    wiredDossierItem(result) {
        const {data, error} = result;
        console.log('wiredDossierItem data: ' + JSON.stringify(data));

        if (data) {
            this.dossierItem = data;
            
            if (this.dossierItem.Dossier_item_definition__r.Review_type__c == 'Document') {
                this._type = 'Document';
            } else if (this.dossierItem.Dossier_item_definition__r.Review_type__c == 'External site') {
                this.url = this.dossierItem.Dossier_item_definition__r.URL__c;
                this._type = 'URL';
            }
            if (this.dossierItem.Dossier_item_definition__r.Review_type__c == 'Mutation request') {
                this.mutationRequestId = this.dossierItem.Mutation_request__c;
                this._type = 'Mutation request';
            }
        }

        if (error) {
            console.error('Error: ' + error);
        }
    }

    handleOpenURL() {
        window.open(this.url, '_blank');
    }

    @api
    async save() {
        console.log('\n\nSave in dossierItemReviewContent\n\n');
        if (this.isMutation) {
            console.log('\n\nSave in dossierItemReviewContent\n\n');
            let result = await this.refs.mutationViewForm.save();
            console.log('\n\nResult\n\n', result);
            return result.success;
        }
        else {
            return true;
        }
    }
}