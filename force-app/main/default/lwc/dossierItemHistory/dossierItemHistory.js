import { LightningElement, api, wire, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';

import globalStyles from '@salesforce/resourceUrl/globalStyles';
import { NavigationMixin } from 'lightning/navigation';


import getDossierItemHistory from '@salesforce/apex/DossierItemHistoryController.getDossierItemHistory';

import submittedBy from '@salesforce/label/c.Submitted_by';
import rejectedBy from '@salesforce/label/c.Rejected_by';
import approvedBy from '@salesforce/label/c.Approved_by';	
import on from '@salesforce/label/c.On';
import requestedBy from '@salesforce/label/c.Requested_by';
import cancelledBy from '@salesforce/label/c.Cancelled_by';
import completedBy from '@salesforce/label/c.Completed_by';
import declaredNotApplicableBy from '@salesforce/label/c.Declared_not_applicable_by';
import details from '@salesforce/label/c.Details';
import version from '@salesforce/label/c.Version';
import viewItem from '@salesforce/label/c.View_item';
import notApplicableReason from '@salesforce/label/c.Reason_not_applicable';
import notApplicableReasonOther from '@salesforce/label/c.Reason_not_applicable_other';
import reasonCancelled from '@salesforce/label/c.Reason_cancelled';
import otherReasonCancelled from '@salesforce/label/c.Reason_cancelled_other';

const labels = {
    submittedBy: submittedBy,
    rejectedBy: rejectedBy,
    approvedBy: approvedBy,
    requestedBy: requestedBy,
    cancelledBy: cancelledBy,
    completedBy: completedBy,
    on: on,
    details: details,
    version: version,
    viewItem: viewItem,
    declaredNotApplicableBy: declaredNotApplicableBy,
    notApplicableReason: notApplicableReason,
    notApplicableReasonOther: notApplicableReasonOther,
    reasonCancelled: reasonCancelled,
    otherReasonCancelled: otherReasonCancelled
};

export default class DossierItemHistory extends NavigationMixin(LightningElement) {
    @api recordId;

    wiredDossierItemHistory;
    dossierItemHistory;
    selectedDossierItemId;
    selectedItem;

    labels = labels;
    itemName;
    actionFieldsByStatus = {
        'Submitted': {
            Precursor: labels.submittedBy,
            LastActionField: 'Timestamp_submitted__c',
            ActionByField: 'Submitted_by__r'
        },
        'Open': {
            Precursor: labels.requestedBy,
            LastActionField: 'CreatedDate',
            ActionByField: 'CreatedBy'
        },
        'Approved': {
            Precursor: labels.approvedBy,
            LastActionField: 'Timestamp_approval__c',
            ActionByField: 'Approved_by__r'
        },
        'Rejected': {
            Precursor: labels.rejectedBy,
            LastActionField: 'Timestamp_rejected__c',
            ActionByField: 'Rejected_by__r'
        }, 
        'Cancelled': {
            Precursor: labels.cancelledBy,
            LastActionField: 'Timestamp_cancelled__c',
            ActionByField: 'Cancelled_by__r'
        },
        'Completed': {
            Precursor: labels.completedBy,
            LastActionField: 'Timestamp_completed__c',
            ActionByField: 'Completed_by__r'
        },
        'Not applicable': {
            Precursor: labels.declaredNotApplicableBy,
            LastActionField: 'Timestamp_declared_not_applicable__c',
            ActionByField: 'Declared_not_applicable_by__r'
        }
    };

    connectedCallback() {
        loadStyle(this, globalStyles)
        .then(() => {
            console.log('global styles loaded');
        })
        .catch(error => {
            console.error('Error loading global styles:', error);
        });

        this.selectedDossierItemId = this.recordId;
    }
    
    @wire(getDossierItemHistory, { dossierItemId: '$recordId' })
    wiredDossierItemHistory(result) {
        this.wiredDossierItemHistory = result;
        const { error, data } = result;
        if (data) {
            this.dossierItemHistory = JSON.parse(JSON.stringify(data)).map(item => this.parseItem(item));
            this.selectedItem = this.dossierItemHistory.find(item => item.Id === this.selectedDossierItemId);
            console.log('data', JSON.stringify(this.dossierItemHistory, null, 2));
        } else if (error) {
            console.log('error', JSON.stringify(error, null, 2));
        }
    }

    parseItem(item) {
        let actionFieldKeys = {...this.actionFieldsByStatus[item.Status__c]};
        this.itemName = item.Dossier_item_definition__r.Name;
        
        return {
            Id: item.Id,
            createdBy: item.CreatedBy.Name,
            createdAt: item.CreatedDate,
            LastActionBy: item[actionFieldKeys.ActionByField]?.Name,
            LastActionAt: item[actionFieldKeys.LastActionField],
            Precursor: actionFieldKeys.Precursor,
            Name: item.Dossier_item_definition__r.Name,
            Status: item.Status__c,
            StatusLabel: item.statusLabel,
            Version: item.Version__c,
            isCancelled: item.Status__c === 'Cancelled',
            isNotOpen: item.Status__c !== 'Open',
            badgeClass: this.badgeClass(item.Status__c),
            computedClass: this.itemClass(item.Id),
            cancelReason: item.Cancel_reason__c,
            otherCancelReason: item.Other_cancel_reason__c,
            showNavigation: item.Id != this.recordId,
            isDeclaredNotApplicable: item.Status__c === 'Not applicable',
            reasonNotApplicable: item.Reason_not_applicable__c,
            otherReasonNotApplicable: item.Reason_not_applicable_other__c
        };
    }

    handleSelect(event) {
        console.log('handleSelect', event);
        console.log('event.currentTarget.dataset.id', event.currentTarget.dataset.id);
        const selectedId = event.currentTarget.dataset.id;
        this.selectedDossierItemId = selectedId;
        this.selectedItem = this.dossierItemHistory.find(item => item.Id === selectedId);
        this.dossierItemHistory = this.dossierItemHistory.map(item => ({
            ...item,
            computedClass: this.itemClass(item.Id), 
        }));
    }
    
    itemClass(itemId) {
        return `slds-nav-vertical__item ${this.selectedDossierItemId === itemId ? 'slds-is-active' : ''}`;
    }

    badgeClass(status) {
        const badgeMap = {
            'Submitted': 'submitted',
            'Open': 'open',
            'Approved': 'approved',
            'Rejected': 'rejected',
            'Cancelled': 'cancelled',
            'Completed': 'completed'
        };
        return `slds-col_bump-left ${badgeMap[status] || ''}`;
    }

    handleOpenItem(event) {
        console.log('handleOpenItem', event);
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }
}