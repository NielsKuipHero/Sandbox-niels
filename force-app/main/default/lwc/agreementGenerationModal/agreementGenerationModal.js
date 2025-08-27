import { api, wire, track } from 'lwc';
import LightningModal from 'lightning/modal';
import generateAgreementsFromRequests from '@salesforce/apex/AgreementGenerationComponentController.generateAgreementsFromRequests';
import generateExtensionsFromRequests from '@salesforce/apex/AgreementGenerationComponentController.generateExtensionsFromRequests';
import getAgreementTypePicklistEntries from '@salesforce/apex/AgreementGenerationComponentController.getAgreementTypePicklistEntries';
import getExistingAgreements from '@salesforce/apex/AgreementGenerationComponentController.getExistingAgreements';
import { refreshApex } from '@salesforce/apex';

export default class AgreementGenerationModal extends LightningModal {
    @api recordId;
    
    // Core data properties
    startDate;
    endDate;
    purchaseRate;
    salesRate;
    heroPremiumFee = 0;
    hours;
    hoursSpecification;
    minHours;
    maxHours;
    
    // Agreement and UI state management
    @track activeTab = 'new';
    
    // Third party related fields
    thirdPartySignatoryId;
    thirdPartyId;
    thirdPartyApproverId;
    
    // Loading state
    loading = false;

    picklistEntries;
    existingAgreementsResult;
    existingAgreements = [];
    selectedAgreements = [];
    selectedOptions = [];

    labels = {
        generateExtensions: 'Generate extensions',
        generateAgreements: 'Generate agreements',
        endDate: 'End date',
        startDate: 'Start date',
        purchaseRate: 'Purchase rate',
        salesRate: 'Sales rate',
        hours: 'Hours',
        hoursSpecification: 'Hours specification',
        functionProfessional: 'Function professional',
        noExistingAgreements: 'No existing agreements',
        back: 'Back',
        agreementName: 'Agreement name',
        selectAgreementType: 'Select agreement type',
        thirdPartySignatory: 'Third party signatory',
        thirdPartyEntity: 'Third party entity',
        thirdPartyApprover: 'Third party approver'
    };

    @track columns = [
        {
            label: 'Contract Type',
            fieldName: 'Type__c',
            type: 'text'
        },
        {
            label: 'Start Date',
            fieldName: 'Start_date__c',
            type: 'date',
            typeAttributes: {
                year: "numeric",
                month: "2-digit",
                day: "2-digit",
                day: "2-digit"
            }
        },
        {
            label: 'End Date',
            fieldName: 'End_date__c',
            type: 'date',
            typeAttributes: {
                year: "numeric",
                month: "2-digit",
                day: "2-digit",
                day: "2-digit"
            }
        },
        {
            label: 'Agreement Name',
            fieldName: 'Name',
            type: 'text'
        }
    ];

    @track newContractsColumns = [
        {
            label: 'Contract Type',
            fieldName: 'label',
            type: 'text'
        },
        {
            type: 'action',
            typeAttributes: {
                rowActions: [
                    {
                        label: 'Delete',
                        name: 'delete',
                        iconName: 'utility:delete'
                    }
                ]
            }
        }
    ];

    @track selectedRows = [];
    @track selectedOptions = [];

    get availableOptions() {
        if (!this.picklistEntries) return [];
        return this.picklistEntries
            .map(entry => ({
                label: entry.label,
                value: entry.value
            }))
            .filter(option => !option.value.includes('Framework'));
    }

    get show4PartyFields() {
        return this.selectedOptions.includes('4 party agreement');
    }

    get isExtensionTab() {
        return this.activeTab === 'extension';
    }

    connectedCallback() {
        getAgreementTypePicklistEntries()
            .then(data => {
                this.picklistEntries = data;

                const initialTypes = data.filter(entry => 
                    entry.value === 'Purchase agreement' || 
                    entry.value === 'Sales agreement'
                );
                
                this.selectedOptions = initialTypes.map(entry => entry.value);
            })
            .catch(error => {
                console.error('Error fetching picklist entries:', error);
            });
    }

    @wire(getExistingAgreements, {
        placementId: '$recordId'
    })
    wiredExistingAgreements(result) {
        this.existingAgreementsResult = result;
        const { data, error } = result;
   
        if (data) {
            this.existingAgreements = JSON.parse(JSON.stringify(data));
        } else if (error) {
            console.error('Error fetching existing agreements:', error);
        }
    }

    handleListboxChange(event) {
        try {
            if (!event.detail) return;
            
            const selectedValues = event.detail.value || [];
            const previousValues = this.selectedOptions || [];
            
            // Find removed values by comparing previous and new selections
            const removedValues = previousValues.filter(value => !selectedValues.includes(value));
            
            // Clear 4 party fields if that option was removed
            removedValues.forEach(value => {
                if (value === '4 party agreement') {
                    this.thirdPartySignatoryId = null;
                    this.thirdPartyId = null;
                    this.thirdPartyApproverId = null;
                }
            });

            // Update selected options
            this.selectedOptions = [...selectedValues];
        } catch (error) {
            // Maintain previous state in case of error
            this.selectedOptions = this.selectedOptions || [];
        }
    }

    handleFieldChange(event) {
        const field = event.target.dataset.fieldName;
        const value = event.target.value;
        this[field] = value;
    }

    async validateForms() {
        let allValid = true;
        const forms = this.template.querySelectorAll('lightning-record-edit-form');
        
        if (forms.length === 0) {
            return true; // No forms to validate
        }

        for (const form of forms) {
            const fields = form.querySelectorAll('lightning-input-field');
            
            for (const field of fields) {
                if (!field.reportValidity()) {
                    allValid = false;
                }
            }
        }

        return allValid;
    }

    async handleGenerateNewAgreements() {
        try {
            // First validate all visible forms
            const formsValid = await this.validateForms();
            if (!formsValid) {
                return;
            }

            this.loading = true;

            const requests = this.selectedOptions.map(value => {
                const selectedEntry = this.picklistEntries.find(entry => entry.value === value);
                return {
                    agreementType: selectedEntry.value,
                    placementId: this.recordId,
                    thirdPartySignatory: this.thirdPartySignatoryId || '',
                    thirdPartyEntity: this.thirdPartyId || '',
                    thirdPartyApprover: this.thirdPartyApproverId || ''                
                };
            });

            if (requests.length === 0) {
                this.loading = false;
                return;
            }

            await generateAgreementsFromRequests({rawRequests: requests});
            await refreshApex(this.existingAgreementsResult);
            this.close('agreements generated');
        } catch (error) {
            console.error('Generate agreements error:', error);
            this.close('error');
        } finally {
            this.loading = false;
        }
    }

    async handleGenerateExtensions() {
        try {
            // First validate all visible forms
            const formsValid = await this.validateForms();
            if (!formsValid) {
                return;
            }

            this.loading = true;

            // Get all field values from the form
            const form = this.template.querySelector('lightning-record-edit-form');
            const fields = form.querySelectorAll('lightning-input-field');
            fields.forEach(field => {
                const fieldName = field.dataset.fieldName;
                if (fieldName) {
                    this[fieldName] = field.value;
                }
            });

            const requests = this.selectedAgreements.map(agreementId => {
                return {
                    agreementId: agreementId,
                    placementId: this.recordId,
                    purchaseRate: this.purchaseRate ? Number(this.purchaseRate) : 0,
                    heroPremiumFee: this.heroPremiumFee ? Number(this.heroPremiumFee) : 0,
                    salesRate: this.salesRate ? Number(this.salesRate) : 0,
                    startDate: this.startDate || null,
                    endDate: this.endDate || null,
                    hours: this.hours ? Number(this.hours) : 0,
                    hoursSpecification: this.hoursSpecification || '',
                    minHours: this.minHours ? Number(this.minHours) : 0,
                    maxHours: this.maxHours ? Number(this.maxHours) : 0
                };
            });

            if (requests.length === 0) {
                this.loading = false;
                return;
            }

            await generateExtensionsFromRequests({rawRequests: requests});
            await refreshApex(this.existingAgreementsResult);
            this.close('extensions generated');
        } catch (error) {
            console.error('Generate extensions error:', error);
        } finally {
            this.loading = false;
        }
    }

    handleActiveTab(event) {
        this.activeTab = event.target.value;
    }

    handleAgreementSelection(event) {
        this.selectedAgreements = event.detail.selectedRows.map(row => row.Id);
    }
}