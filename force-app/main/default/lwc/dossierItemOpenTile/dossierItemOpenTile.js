import { LightningElement, api, track } from 'lwc';
import userId from '@salesforce/user/Id';
import submit from '@salesforce/label/c.Submit';
import recall from '@salesforce/label/c.Recall';
import reasonRequestedLabel from '@salesforce/label/c.Reason_requested';
import reasonRejectionLabel from '@salesforce/label/c.Reason_rejection';
import requirementsLabel from '@salesforce/label/c.Requirements';
import sharedWithCustomerLabel from '@salesforce/label/c.Shared_with_customer';
import yesLabel from '@salesforce/label/c.Yes';
import notInterestedLabel from '@salesforce/label/c.Not_interested';

import { updateRecord } from "lightning/uiRecordApi";
import MUTATION_REQUEST_FIELD from '@salesforce/schema/Dossier_item__c.Mutation_request__c';
import ID_FIELD from '@salesforce/schema/Dossier_item__c.Id';
import DECLARATION_OF_TRUTH_FIELD from '@salesforce/schema/Dossier_item__c.I_declare_the_provided_info_is_true__c';

export default class DossierItemOpenTile extends LightningElement {
    layoutName = 'Dossier_item_professional_fillable_fields';
    @api get item() {
        return this._item;
    }
    set item(value) {
        this._item = value
    }
    @track _item = {};
    currentUserId = userId;
    
    labels = {
        submit: submit,
        recall: recall,
        reasonRequested: reasonRequestedLabel,
        reasonRejection: reasonRejectionLabel,
        requirements: requirementsLabel,
        sharedWithCustomer: sharedWithCustomerLabel,
        yes: yesLabel,
        notInterested: notInterestedLabel
    };
    
    // Status configuration
    statusConfig = {
        'Approved': {
            statusFlag: 'statusApproved',
            cssClass: 'status-approved'
        },
        'Submitted': {
            statusFlag: 'statusSubmitted',
            cssClass: 'status-submitted'
        },
        'Rejected': {
            statusFlag: 'statusRejected',
            cssClass: 'status-rejected',
            badgeClass: 'slds-badge slds-theme_error'
        },
        'default': {
            statusFlag: 'statusOpen',
            cssClass: 'status-open',
            badgeClass: 'slds-badge'
        }
    };
    
    @api loading = false;
    
    get tileClass() {
        const baseClass = 'tile filterable';
        const config = this.statusConfig[this.item.Status__c] || this.statusConfig.default;
        return `${baseClass} ${config.cssClass}${this.loading ? ' loading' : ''}`;
    }
    
    get isRejected() {
        return this.item.Status__c === 'Rejected';
    }
    
    get tileBodyClass() {
        return this.item.itemExpanded ? 'tile-body show' : 'tile-body hide';
    }
    
    get chevronIcon() {
        return this.item.itemExpanded ? 'utility:chevronup' : 'utility:chevrondown';
    }
    
    get statusBadgeClass() {
        const config = this.statusConfig[this.item.Status__c] || this.statusConfig.default;
        return config.badgeClass || 'slds-badge';
    }
    
    get showSubmitButton() {
        // Allow submission for open or rejected items with files
        return ((this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected')
            && this.item.Dossier_item_definition__r.Requires_approval__c
            && !this.submitTypeIsForm
        );
    }

    get showRequirements() {
        return this.item.Dossier_item_definition__r.Requirements__c || this.item.Requirements_display__c;
    }

    get submitDisabled() {
        return this.item.filesCount === 0;
    }

    get allowCancel() {
        return this.item.Dossier_item_definition__r.Assignee_can_cancel__c && this.item.Status__c === 'Open';
    }
    
    get allowRecall() {
        // Allow recall for submitted items that were submitted by the current user
        return this.item.Status__c === 'Submitted' && this.item.Submitted_by__c === this.currentUserId;
    }
    
    get allowUpload() {
        // Allow upload for open or rejected items
        return (this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected')
        && this.submitTypeIsDocument;
    }
    
    get allowDelete() {
        // Allow delete for open or rejected items
        return this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected';
    }
    
    get showFileDownloadLink() {
        return this.item.Dossier_item_definition__r?.Has_downloadable_document__c;
    }

    get submitTypeIsForm() {
        return this.item.Dossier_item_definition__r?.Submit_type__c === 'Form';
    }

    get showEditForm() {
        return this.submitTypeIsForm && !this.item.Mutation_request__c;
    }

    get showCreateForm() {
        return this.submitTypeIsForm && !this.item.Mutation_request__c;
    }

    get showMutationEditForm() {
        return this.submitTypeIsForm && this.item.Mutation_request__c;
    }

    get showFakeMutationEditForm() {
        return this.submitTypeIsForm && this.item.Mutation_request__c;
    }
    
    get submitTypeIsDocument() {
        return this.item.Dossier_item_definition__r?.Submit_type__c === 'Document';
    }
    
    get submitTypeIsNotDocument() {
        return !this.submitTypeIsDocument;
    }

    
    @api
    addLoadingState() {
        this.loading = true;
    }
    
    handleTileToggle(event) {
        // Prevent default behavior
        event.stopPropagation();
        
        // // Only handle clicks on the header, not on buttons
        if (event.target.closest('.tile-action-buttons')) {
            return;
        }

        const expanded = !(this.item.itemExpanded || this.item.itemExpanded === 'true');
        this.dispatchEvent(new CustomEvent('itemtoggle', {
            detail: {
                recordId: this.item.Id,
                tileType: 'item',
                expanded: expanded
            },
            bubbles: true,
            composed: true
        }));
    }

    handleCancel(event) {
        this.dispatchEvent(new CustomEvent('cancel', {
            detail: {
                recordId: this.item.Id
            }
        }));
    }
    
    handleSubmit(event) {
        this.dispatchEvent(new CustomEvent('submit', {
            detail: {
                target: {
                    dataset: {
                        recordId: event.target.dataset.recordId
                    }
                }
            }
        }));
    }

    handleSubmitMutation() {
        this.dispatchEvent(new CustomEvent('submit', {
            detail: {
                target: {
                    dataset: {
                        recordId: this.item.Id
                    }
                }
            }
        }));
    }
    
    handleRecall(event) {
        this.dispatchEvent(new CustomEvent('recall', {
            detail: {
                target: {
                    dataset: {
                        recordId: event.target.dataset.recordId
                    }
                }
            }
        }));
    }

    handleDownloadFile(event) {
        window.open(event.target.dataset.downloadLink, '_blank');
    }
    
    handleFileAdded(event) {
        this.dispatchEvent(new CustomEvent('fileadded', {
            detail: {
                ...event.detail,
                itemId: this.item.Id
            }
        }));
    }
    
    handleFileSetForDeletion(event) {
        this.dispatchEvent(new CustomEvent('filesetfordeletion', {
            detail: {
                ...event.detail,
                itemId: this.item.Id
            }
        }));
    }

    handleMutationRequestCreated(event) {
        const mutationRequestId = event.detail.mutationRequestId;
        console.log('mutation request created in OpenTile');

        let dossierItemFields = {
            [ID_FIELD.fieldApiName]: this.item.Id,
            [MUTATION_REQUEST_FIELD.fieldApiName]: mutationRequestId
        }

        if (this.item?.Dossier_item_definition__r?.Declaration_of_truthfulness_required__c){
            dossierItemFields[DECLARATION_OF_TRUTH_FIELD.fieldApiName] = true;
        }

        updateRecord({
            fields: dossierItemFields
        })
        .then(() => {
            this.handleSubmitMutation();
        })
        .catch((error) => {
            console.error('Error updating dossier item with mutation request', error);
        });
    }
}