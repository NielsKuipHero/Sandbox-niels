import { LightningElement, api, wire } from 'lwc';
import { getRecord, updateRecord } from 'lightning/uiRecordApi';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { notifyRecordUpdateAvailable } from "lightning/uiRecordApi";

import REASON_NOT_APPLICABLE_FIELD from '@salesforce/schema/Dossier_item__c.Reason_not_applicable__c';
import REASON_NOT_APPLICABLE_OTHER_FIELD from '@salesforce/schema/Dossier_item__c.Reason_not_applicable_other__c';
import STATUS_FIELD from '@salesforce/schema/Dossier_item__c.Status__c';
import declareNotApplicableLabel from '@salesforce/label/c.Declare_dossier_item_not_applicable';
import cancelLabel from '@salesforce/label/c.Cancel';
import confirmLabel from '@salesforce/label/c.Confirm';

const labels = {
    title: declareNotApplicableLabel,
    cancel: cancelLabel,
    confirm: confirmLabel
};

export default class DeclareDossierItemNotApplicable extends LightningElement {
    @api recordId;
    saving = false;
    @wire(getRecord, { recordId: '$recordId', fields: [REASON_NOT_APPLICABLE_FIELD, REASON_NOT_APPLICABLE_OTHER_FIELD] })
    dossierItem;

    layoutName = 'Dossier_item_declare_not_applicable';
    objectApiName = 'Dossier_item__c';

    labels = labels;

    async handleConfirm() {
        this.saving = true;
        let saved = await this.refs.notApplicableForm.save();

        console.log('saved', saved);
        this.saving = false;

        if (saved) {
            // Update the status field
            try {
                const fields = {};
                fields.Id = this.recordId;
                fields[STATUS_FIELD.fieldApiName] = 'Not Applicable';
                
                await updateRecord({ fields });
                await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
                
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Dossier item declared not applicable',
                    variant: 'success'
                }));
                this.dispatchEvent(new CloseActionScreenEvent());
            } catch (error) {
                console.error('Error updating status field:', error);
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: 'Failed to update status: ' + error.body.message,
                    variant: 'error'
                }));
            }
        }

        this.saving = false;
    }

    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}