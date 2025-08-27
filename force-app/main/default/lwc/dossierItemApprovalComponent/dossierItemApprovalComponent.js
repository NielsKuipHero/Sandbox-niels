import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import STATUS_FIELD from "@salesforce/schema/Dossier_item__c.Status__c";
import approveDossierItem from '@salesforce/apex/DossierItemApprovalComponentController.approveDossierItem';
import rejectDossierItem from '@salesforce/apex/DossierItemApprovalComponentController.rejectDossierItem';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import approve from '@salesforce/label/c.Approve';
import reject from '@salesforce/label/c.Reject';
import comment from '@salesforce/label/c.Comment';
import title from '@salesforce/label/c.Dossier_item_approval_component_title';
import cancel from '@salesforce/label/c.Cancel';
import close from '@salesforce/label/c.Close';
import dossierItemApproved from '@salesforce/label/c.Dossier_item_approved';
import errorOccurredWhileApprovingDossierItem from '@salesforce/label/c.Error_occurred_while_approving_dossier_item';
import errorOccurredWhileRejectingDossierItem from '@salesforce/label/c.Error_occurred_while_rejecting_dossier_item';
import dossierItemRejected from '@salesforce/label/c.Dossier_item_rejected';

const labels = {
    approve: approve,
    reject: reject,
    comment: comment,
    title: title,
    cancel: cancel,
    close: close,
    dossierItemApproved: dossierItemApproved,
    errorOccurredWhileApprovingDossierItem: errorOccurredWhileApprovingDossierItem,
    errorOccurredWhileRejectingDossierItem: errorOccurredWhileRejectingDossierItem,
    dossierItemRejected: dossierItemRejected
};

export default class DossierItemApprovalComponent extends LightningElement {
    @api dossierItemId;
    @track _recordIdsByRelationshipToBaseObject = null;

    get recordIdsByRelationshipToBaseObject() {
        return this._recordIdsByRelationshipToBaseObject;
    }
    set recordIdsByRelationshipToBaseObject(value) {
        this._recordIdsByRelationshipToBaseObject = value;
    }

    @api
    get placementId() {
        return this._placementId;
    }
    set placementId(value) {
        if (value) {
            this.recordIdsByRelationshipToBaseObject = {
                'Dossier__r.NPlacement__c': value
            };
        }
        this._placementId = value;
    }

    loading;
    dossierItem;
    showButtons = false;
    provisionedData;
    status;
    readOnly = false;
    showRejectModal = false;
    labels = labels;

    rejectFormLayoutName = 'Dossier_item_reject_page';
    fillableFieldsLayoutName = 'Dossier_item_fillable_fields';

    @wire(getRecord, {recordId: '$dossierItemId', fields: [STATUS_FIELD]})
    wiredDossierItem(result) {
        this.provisionedData = result;
        const {data, error} = result;

        if (data) {
            this.dossierItem = data;
            this.status = getFieldValue(this.dossierItem, STATUS_FIELD);
            this.readOnly = !(this.status == 'Submitted');
            if (getFieldValue(this.dossierItem, STATUS_FIELD) == 'Submitted') {
                this.showButtons = true;
            } else {
                this.showButtons = false;
            }
        }

        if (error) {
            console.error('Error fetching dossier item:', error);
        }
    }

    get status() {
        return this.dossierItem ? getFieldValue(this.dossierItem, STATUS_FIELD) : null;
    }

    @api async save() {
        console.log('\n\nSave\n\n');

        this.loading = true;
        let comment = this.refs.comment.value;
        this.refs.comment.value = '';

        let result = await this.refs.dossierItemPage.save();
        if (!result.success) {
            console.warn('Initial save operation failed');
            this.loading = false;
            return false;
        }

        const approvalResult = await approveDossierItem({dossierItemId: this.dossierItemId, comment: comment})

        this.loading = false;

        if (approvalResult.success) {
            this.dispatchEvent(new CustomEvent('dossieritemstatuschanged', { 
                detail: {
                    status: 'Approved',
                    recordId: this.dossierItemId
                }
            }));
            
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: this.labels.dossierItemApproved,
                variant: 'success',
                mode: 'dismissable'
            }));
            this.refs.comment.value = '';

            await refreshApex(this.provisionedData);
            return true;
        }
        else {
            console.error('error', approvalResult.errorMessage);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: this.labels.errorOccurredWhileApprovingDossierItem + (error.body?.message || error.message),
                variant: 'error',
                mode: 'dismissable'
            }));
            return false;
        }
    }

    async handleApproveClick() {
        console.log('\n\nHandle approve click\n\n');
        let comment = this?.refs?.comment?.value;
        this.dispatchEvent(new CustomEvent('approveclicked', { 
            detail: {
                dossierItemId: this.dossierItemId,
                comment: comment
            }
        }));
        // this.loading = true;
        // try {
        //     let comment = this.refs.comment.value;
        //     this.refs.comment.value = '';

        //     let result = await this.refs.dossierItemPage.save();
        //     if (!result.success) {
        //         console.warn('Initial save operation failed');
        //         return;
        //     }

        //     await approveDossierItem({dossierItemId: this.dossierItemId, comment: comment})
        //         .then(async () => {
        //             try {
        //                 this.dispatchEvent(new CustomEvent('dossieritemstatuschanged', { 
        //                     detail: {
        //                         status: 'Approved',
        //                         recordId: this.dossierItemId
        //                     }
        //                 }));
                        
        //                 this.dispatchEvent(new ShowToastEvent({
        //                     title: 'Success',
        //                     message: this.labels.dossierItemApproved,
        //                     variant: 'success',
        //                     mode: 'dismissable'
        //                 }));

        //                 await refreshApex(this.provisionedData);
        //             } catch (innerError) {
        //                 console.error('innerError', innerError);
        //                 throw innerError;
        //             }
        //         })
        //         .catch(error => {
        //             console.error('error', error);
        //             this.dispatchEvent(new ShowToastEvent({
        //                 title: 'Error',
        //                 message: this.labels.errorOccurredWhileApprovingDossierItem + 
        //                     (error.body?.message || error.message || JSON.stringify(error)),
        //                 variant: 'error',
        //                 mode: 'dismissable'
        //             }));
        //         });
        // } catch (outerError) {
        //     console.error('outerError', outerError);
        //     this.dispatchEvent(new ShowToastEvent({
        //         title: 'Error',
        //         message: 'An unexpected error occurred',
        //         variant: 'error',
        //         mode: 'dismissable'
        //     }));
        // } finally {
        //     this.loading = false;
        // }
    }

    handleRejectClick() {
        this.showRejectModal = true;
    }

    closeRejectModal() {
        this.showRejectModal = false;
    }

    confirmReject() {
        this.handleReject();
    }

    async handleReject() {
        this.loading = true;
        const res = await this.refs.rejectForm.save();
        if (!res.success) {
            return;
        }

        const comment = this.refs.comment.value || '';
        this.refs.comment.value = '';

        const approvalResult = await rejectDossierItem({
            dossierItemId: this.dossierItemId, 
            comment: comment
        });

        this.loading = false;

        if (approvalResult.success) {
            this.dispatchEvent(new CustomEvent('dossieritemstatuschanged', { 
                detail: {
                    status: 'Rejected',
                    recordId: this.dossierItemId
                }
            }));

            const event = new ShowToastEvent({
                title: 'Success',
                message: this.labels.dossierItemRejected,
                variant: 'success',
                mode: 'dismissable'
            });
            this.dispatchEvent(event);

            await refreshApex(this.provisionedData);
            this.closeRejectModal();
    
        } else {
            const event = new ShowToastEvent({
                title: 'Error',
                message: this.labels.errorOccurredWhileRejectingDossierItem + (error.body?.message || error.message),
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(event);
        }
    }
}