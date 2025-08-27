import { LightningElement, api, track } from 'lwc';
import userId from '@salesforce/user/Id';
import submit from '@salesforce/label/c.Submit';
import recall from '@salesforce/label/c.Recall';
import reasonRequestedLabel from '@salesforce/label/c.Reason_requested';
import reasonRejectionLabel from '@salesforce/label/c.Reason_rejection';
import requirementsLabel from '@salesforce/label/c.Requirements';
import sharedWithCustomerLabel from '@salesforce/label/c.Shared_with_customer';
import yesLabel from '@salesforce/label/c.Yes';
import pendingDisclaimerLabel from '@salesforce/label/c.Attention';
import pendingDisclaimerText from '@salesforce/label/c.Disclaimer_pending_specification';

export default class DossierItemTile extends LightningElement {
    @api get item() {
        return this._item;
    }
    set item(value) {
        this._item = value;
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
        pendingDisclaimer: pendingDisclaimerLabel,
        pendingDisclaimerText: pendingDisclaimerText
    };

    get isOpen() {
        return this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected';
    }

    get isRejected() {
        return this.item.Status__c === 'Rejected';
    }

    get isSubmitted() {
        return this.item.Status__c === 'Submitted';
    }

    get isApproved() {
        return this.item.Status__c === 'Approved' || this.item.Status__c === 'Completed';
    }

    
    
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
    
    get loading() {
        return this.item.loading;
    }
    
    get tileClass() {
        const baseClass = 'tile filterable';
        const config = this.statusConfig[this.item.Status__c] || this.statusConfig.default;
        return `${baseClass} ${config.cssClass}${this.loading ? ' loading' : ''}`;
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

    get showPendingDisclaimer() {
        return this.item.Status__c === 'Pending specification';
    }
    
    get showSubmitButton() {
        // Allow submission for open or rejected items with files
        return (this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected'
            && this.item.Dossier_item_definition__r.Requires_approval__c
        );
    }

    get submitDisabled() {
        return this.item.filesCount === 0;
    }
    
    get allowRecall() {
        // Allow recall for submitted items that were submitted by the current user
        return this.item.Status__c === 'Submitted' && this.item.Submitted_by__c === this.currentUserId;
    }
    
    get allowUpload() {
        // Allow upload for open or rejected items
        return this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected';
    }
    
    get allowDelete() {
        // Allow delete for open or rejected items
        return this.item.Status__c === 'Open' || this.item.Status__c === 'Rejected';
    }
    
    get showFileDownloadLink() {
        return this.item.Dossier_item_definition__r?.Has_downloadable_document__c;
    }
    
    get submitTypeIsNotDocument() {
        return this.item.Dossier_item_definition__r?.Submit_type__c !== 'Document';
    }

    get submitTypeIsForm() {
        return this.item.Dossier_item_definition__r?.Submit_type__c === 'Form';
    }

    get showMutationRequest() {
        return this.item.Mutation_request__c && this.submitTypeIsForm;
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
        this.dispatchEvent(new CustomEvent('submit', event));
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

    // handleFileUploadProgress(event) {

    //     console.log('handleFileUploadProgress in dossierItemTile', event.detail);
    // }
    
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

    handleDownloadFile(event) {
        window.open(event.target.dataset.downloadLink, '_blank');
    }
}