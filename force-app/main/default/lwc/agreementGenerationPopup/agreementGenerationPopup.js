import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import generateAgreementsFromRequests from '@salesforce/apex/AgreementGenerationComponentController.generateAgreementsFromRequests';
import getAgreementTypePicklistEntries from '@salesforce/apex/AgreementGenerationComponentController.getAgreementTypePicklistEntries';


export default class AgreementGenerationPopup extends LightningElement {
    @api recordId;
    @track isModalOpen = false;
    @track modalState = {
        loading: false,
        selectAll: false,
        showGenerateScreen: true
    };

    // Core data properties
    @track startDate;
    @track endDate;
    @track rateValue;
    @track hoursValue;
    @track functionProfessionalValue;
    
    // Agreement and UI state management
    @track availableRows = [];
    @track usedOptions = new Set();
    
    // Third party related fields
    @track thirdPartySignatoryId;
    @track thirdPartyId;
    @track thirdPartyApproverId;

    picklistEntries;
    showExtensionView = false;

    labels = {
        generateExtensions: 'Generate extensions',
        generateAgreements: 'Generate agreements',
        endDate: 'End date',
        startDate: 'Start date',
        hiredRate: 'Hired rate',
        salesRate: 'Sales rate',
        hoursPerWeek: 'Hours per week',
        functionProfessional: 'Function professional',
        noExistingAgreements: 'No existing agreements',
        back: 'Back',
        agreementName: 'Agreement name',
        selectAgreementType: 'Select agreement type',
        thirdPartySignatory: 'Third party signatory',
        thirdPartyEntity: 'Third party entity',
        thirdPartyApprover: 'Third party approver'
    };

    get availableOptions() {
        return this.picklistEntries.filter(option => !this.usedOptions.has(option.value));
    }

    connectedCallback() {
        getAgreementTypePicklistEntries()
            .then(data => {
                this.picklistEntries = data;
                console.log('Picklist entries:', data);

                // Initialize with Purchase and Sales agreements using exact values from AgreementConstants
                const initialTypes = data.filter(entry => 
                    entry.value === 'Purchase agreement' || 
                    entry.value === 'Sales agreement'
                );
                
                this.usedOptions = new Set(initialTypes.map(entry => entry.value));
                this.availableRows = initialTypes.map((entry, index) => ({
                    id: `section${index + 1}`,
                    name: entry.value,  // This will match AgreementConstants values
                    label: entry.label,
                    isInitial: true,
                    visible: true
                }));
            })
            .catch(error => {
                console.error('Error fetching picklist entries:', error);
            });
    }
    // @wire(getAgreementTypePicklistEntries)
    // wiredPicklistEntries({ error, data }) {
    //     if (data) {
    //         this.picklistEntries = data;

    //         console.log('picklistEntries', this.picklistEntries);
    //         // Set initial used options (Purchase and Sales agreements)
    //         const initialTypes = data.filter(entry => 
    //             entry.value === 'Purchase agreement' || 
    //             entry.value === 'Sales agreement'
    //         );
    //         this.usedOptions = new Set(initialTypes.map(entry => entry.value));
    //         this.initializeRows();
    //     }
    //     else if (error) {
    //         console.error('Error fetching picklist entries:', error);
    //     }
    // }

    initializeRows() {
        if (!this.picklistEntries) return;
        
        const initialTypes = this.picklistEntries.filter(entry => 
            entry.value === 'Purchase agreement' || 
            entry.value === 'Sales agreement'
        );

        this.availableRows = initialTypes.map((entry, index) => ({
            id: `section${index + 1}`,
            name: entry.value,
            label: entry.label,
            isInitial: true,
            visible: true
        }));
    }

    get contractOptions() {
        if (!this.picklistEntries) return [];
        
        return this.picklistEntries
            .filter(entry => !this.usedOptions.has(entry.value))
            .map(entry => ({
                label: entry.label,
                value: entry.value
            }));
    }

    get visibleRows() {
        return this.availableRows.filter(row => row.visible);
    }

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleRowRemoval(event) {
        const rowName = event.target.dataset.name;
        this.availableRows = this.availableRows.map(row => 
            row.name === rowName ? {...row, fadeOut: 'fade-out'} : row
        );
        
        if (rowName === '4 party agreement') {
            this.thirdPartySignatoryId = null;
            this.thirdPartyId = null;
            this.thirdPartyApproverId = null;
        }
        
        setTimeout(() => {
            this.availableRows = this.availableRows.filter(row => row.name !== rowName);
            this.usedOptions.delete(rowName);
        }, 300);
    }

    handleDropdownChange(event) {
        if (!event.detail.value) return;
        
        const selectedEntry = this.picklistEntries.find(entry => entry.value === event.detail.value);
        const newRow = {
            id: `section${this.availableRows.length + 1}`,
            name: selectedEntry.value,
            label: selectedEntry.label,
            visible: true,
            isInitial: false,
            fadeIn: 'fade-in'
        };
        
        this.availableRows = [...this.availableRows, newRow];
        this.usedOptions.add(event.detail.value);
        this.template.querySelector('lightning-combobox').value = '';
        
        setTimeout(() => {
            this.availableRows = this.availableRows.map(row => 
                row.id === newRow.id ? {...row, fadeIn: ''} : row
            );
        }, 300);
    }

    handleFieldChange(event) {
        console.log('HANDLE FIELD CHANGE');
        const field = event.target.dataset.fieldName;
        console.log('field', field);
        const value = event.target.value;
        console.log('value', value);
        this[field] = value;
    }

    async handleGenerateNewAgreements() {
        try {
            this.modalState.loading = true;

            const requests = this.availableRows
            .filter(row => row.visible)
            .map(row => {
                return {
                    agreementType: row.name,
                    thirdPartySignatory: this.thirdPartySignatoryId || '',
                    thirdPartyEntity: this.thirdPartyId || '',
                    thirdPartyApprover: this.thirdPartyApproverId || '',
                    rate: this.rateValue ? Number(this.rateValue) : 0,
                    startDate: this.startDate || null,
                    endDate: this.endDate || null,
                    hoursPerWeek: this.hoursValue ? Number(this.hoursValue) : 0,
                    functionProfessional: this.functionProfessionalValue || '',
                    contractManager: null,
                    administration: null
                }
            })

            // Log the exact payload being sent
            const payload = { 
                placementId: this.recordId,
                rawRequests: requests
            };

            const response = await generateAgreementsFromRequests(payload);
            
            this.showToast('Success', 'Agreements generated successfully');
            this.dispatchEvent(new CloseActionScreenEvent());
        } catch (error) {
            console.error('Generate agreements error:', error);
            this.showToast('Error', error.message || 'Failed to generate agreements', 'error');
        } finally {
            this.modalState.loading = false;
        }
    }

    showToast(title, message, variant = 'success') {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    get show4PartyFields() {
        return this.availableRows.some(row => 
            row.visible && row.name === '4 party agreement'
        );
    }

    handleThirdPartySignatoryChange(event) {
        this.thirdPartySignatoryId = event.detail.value;
    }

    handleThirdPartyChange(event) {
        this.thirdPartyId = event.detail.value;
    }

    handleThirdPartyApproverChange(event) {
        this.thirdPartyApproverId = event.detail.value;
    }

    showExistingAgreementsScreen() {
        this.showExtensionView = true;
        this.modalState.showGenerateScreen = false;
    }

    showGenerateContractsScreen() {
        this.modalState.showGenerateScreen = true;
    }
}