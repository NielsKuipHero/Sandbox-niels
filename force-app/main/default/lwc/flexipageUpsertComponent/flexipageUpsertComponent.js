import { LightningElement, api } from 'lwc';
import upsertFlexiPageFromLWC from '@salesforce/apex/FlexiPageConfigurationController.upsertFlexiPageFromLWC';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class FlexipageUpsertComponent extends LightningElement {
    objectName = 'Dossier_item__c';
    layoutName = 'Dossier_item_fillable_fields';

    handleObjectNameChange(event) {
        this.objectName = event.target.value;
    }

    handleLayoutNameChange(event) {
        this.layoutName = event.target.value;
    }

    handleSubmit(event) {
        upsertFlexiPageFromLWC({ objectName: this.objectName, layoutName: this.layoutName })
        .then(result => {
                const event = new ShowToastEvent({
                    title: 'Success',
                    message: 'Changes are queued for upserting the flexipage.',
                    variant: 'success',
                });
                this.dispatchEvent(event);
            })
        .catch(error => {
            console.error('Error upserting flexipage: ', error);
        });
    }
}