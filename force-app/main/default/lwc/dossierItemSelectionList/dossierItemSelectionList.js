import { LightningElement, wire, api, track } from 'lwc';
import getDossierItems from '@salesforce/apex/DossierItemMenuController.getDossierItems';
import submittedBy from '@salesforce/label/c.Submitted_by';
import rejectedBy from '@salesforce/label/c.Rejected_by';
import approvedBy from '@salesforce/label/c.Approved_by';	
import on from '@salesforce/label/c.On';
import requestedBy from '@salesforce/label/c.Requested_by';
import cancelledBy from '@salesforce/label/c.Cancelled_by';
import completedBy from '@salesforce/label/c.Completed_by';
import declaredNotApplicableBy from '@salesforce/label/c.Declared_not_applicable_by';
import { refreshApex } from '@salesforce/apex';

const labels = {
    submittedBy: submittedBy,
    rejectedBy: rejectedBy,
    approvedBy: approvedBy,
    declaredNotApplicableBy: declaredNotApplicableBy,
    requestedBy: requestedBy,
    cancelledBy: cancelledBy,
    completedBy: completedBy,
    on: on
};

export default class DossierItemSelectionList extends LightningElement {
    @api recordId;
    @api isOverview;
    @track dossierItemsPerPhase;

    provisionedDossierItems;
    selectedDossierItemId;
    
    labels = labels;

    classesByStatus = {
        'Submitted': { 
            Class: 'status-submitted menuItem'
        },
        'Open': {
            Class: 'status-open menuItem'
        },
        'Withdrawn': {
            Class: 'status-open menuItem'
        },
        'Approved': {
            Class: 'status-approved menuItem'
        },
        'Rejected': {
            Class: 'status-rejected menuItem'
        },
        'Cancelled': {
            Class: 'status-cancelled menuItem'
        },
        'Completed': {
            Class: 'status-approved menuItem'
        },
        'Not applicable': {
            Class: 'status-not-applicable menuItem'
        },
        'Pending specification': {
            Class: 'status-pending-specification menuItem'
        }
    };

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
        'Pending specification': {
            Precursor: labels.pendingSpecificationBy,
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
        this.template.addEventListener('click', (event) => {
            this.handleDossierItemSelected(event)
        });
    }

    @wire(getDossierItems, { recordId: '$recordId', isOverview: '$isOverview' })
    provisionedDossierItems(result) {
        this.provisionedDossierItems = result;
        const { error, data } = result;
        if (error) {
        } else if (data) {
            this.setSelectedDossierItem(data);
            this.setupStyling(data);
        }

        if (error) {
            console.error(error);
        }
    }

    setSelectedDossierItem(data) {
        let firstItem = true;
        let dossierItemId = null;
        let found = false;
    
        if (!data || !Array.isArray(data)) {
            return;
        }
    
        for (let phase of data) {
            if (!phase.dossierItems || !Array.isArray(phase.dossierItems)) {
                continue;
            }
    
            for (let item of phase.dossierItems) {
                if (firstItem) {
                    dossierItemId = item.Id;
                    firstItem = false;
                }
                if (item.Status__c === 'Submitted') {
                    dossierItemId = item.Id;
                    found = true;
                    break;
                }
            }
            if (found) break;
        }
    
        this.selectedDossierItemId = dossierItemId;
        this.dispatchEvent(new CustomEvent('dossieritemselected', { detail: { dossierItemId: this.selectedDossierItemId } }));

    }

    setupStyling(data) {
        // Create a deep copy of the data
        let updatedPhases = JSON.parse(JSON.stringify(data));
        
        updatedPhases.forEach(phase => {
            phase.dossierItems.forEach(item => {
                let styling = {...this.classesByStatus[item.Status__c]};
                let actionFieldKeys = {...this.actionFieldsByStatus[item.Status__c]};

                item.styling = styling || {
                    Class: '',
                    Icon: 'utility:help',
                    IconClass: 'slds-icon-text-default'
                };

                if (item.Id === this.selectedDossierItemId) {
                    item.styling.Class += ' itemSelected';
                }
                
                if (actionFieldKeys) {
                    item.actions = {
                        LastActionBy: item[actionFieldKeys.ActionByField]?.Name,
                        LastActionAt: item[actionFieldKeys.LastActionField],
                        Precursor: actionFieldKeys.Precursor
                    };
                    item.hasActions = true;
                } else {
                    item.actions = null;
                    item.hasActions = false;
                }
            });
        });

        // Assign the modified copy back to the tracked property
        this.dossierItemsPerPhase = updatedPhases;

        console.log('dossierItemsPerPhase', JSON.stringify(this.dossierItemsPerPhase, null, 2));
    }

    handleDossierItemSelected(event) {
        const menuItem = event.target.closest('.menuItem');

        if (menuItem) {
            // Remove selected class from all items
            this.selectedDossierItemId = menuItem.dataset.dossierItemId;
            this.template.querySelectorAll('.menuItem').forEach(item => {
                item.classList.remove('itemSelected');
            });
            // Add selected class to clicked item
            menuItem.classList.add('itemSelected');
        }
        this.dispatchEvent(new CustomEvent('dossieritemselected', { detail: { dossierItemId: this.selectedDossierItemId } }));
    }

    @api
    refresh() {
        refreshApex(this.provisionedDossierItems);
    }
}