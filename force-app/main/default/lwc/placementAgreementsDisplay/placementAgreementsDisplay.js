import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import AgreementGenerationModal from 'c/agreementGenerationModal';
import getPlacementAgreements from '@salesforce/apex/PlacementController.getPlacementAgreements';
import generateExtensionsFromRequests from '@salesforce/apex/AgreementGenerationComponentController.generateExtensionsFromRequests';
import PURCHASE_AGREEMENT_LABEL from '@salesforce/label/c.Purchase_agreement';
import SALES_AGREEMENT_LABEL from '@salesforce/label/c.Sales_agreement';
import NEW_LABEL from '@salesforce/label/c.new';
import ACTIVE_LABEL from '@salesforce/label/c.Ready';
import FINISHED_LABEL from '@salesforce/label/c.Finished';
import START_DATE_LABEL from '@salesforce/label/c.Start_date';
import END_DATE_LABEL from '@salesforce/label/c.End_date';
import CREATED_DATE_LABEL from '@salesforce/label/c.Created_date';
import SHOW_MORE_LABEL from '@salesforce/label/c.Show_more';
import SHOW_LESS_LABEL from '@salesforce/label/c.Show_less';

export default class PlacementAgreementsDisplay extends NavigationMixin(LightningElement) {
    @api recordId; // Placement Id
    @track agreements = [];
    @track placement;
    @track error;
    @track currentTab = 'new';
    @track showModal = false;
    @track modalData = {
        title: '',
        agreement: null,
        loading: false
    };
    wiredAgreementsResult; // Store wire result for refresh
    labels = {
        purchase_agreement: PURCHASE_AGREEMENT_LABEL,
        sales_agreement: SALES_AGREEMENT_LABEL,
        NEW: NEW_LABEL,
        ACTIVE: ACTIVE_LABEL,
        FINISHED: FINISHED_LABEL,
        START_DATE: START_DATE_LABEL,
        END_DATE: END_DATE_LABEL,
        CREATED_DATE: CREATED_DATE_LABEL,
        SHOW_MORE: SHOW_MORE_LABEL,
        SHOW_LESS: SHOW_LESS_LABEL
    };
    initialDisplayCount = 4;
    @track displayCounts = {
        new: 4,
        active: 4,
        finished: 4
    };
    @track expandedChains = new Set();
    @track contractChains = [];

    // Hours specification options for the combobox
    hoursSpecificationOptions = [
        { label: 'Hours per week', value: 'Hours per week' },
        { label: 'Min/max per week', value: 'Min/max per week' }
    ];

    columns = [
        {
            type: 'text',
            fieldName: 'name',
            label: 'Contract Name',
            initialWidth: 300
        },
        {
            type: 'text',
            fieldName: 'type',
            label: 'Type'
        },
        {
            type: 'date',
            fieldName: 'startDate',
            label: 'Start Date',
            typeAttributes: {
                year: 'numeric',
                month: 'short',
                day: '2-digit'
            }
        },
        {
            type: 'date',
            fieldName: 'endDate',
            label: 'End Date',
            typeAttributes: {
                year: 'numeric',
                month: 'short',
                day: '2-digit'
            }
        },
        {
            type: 'text',
            fieldName: 'status',
            label: 'Status'
        },
        {
            type: 'action',
            typeAttributes: {
                rowActions: [
                    {
                        label: 'View',
                        name: 'view',
                        iconName: 'utility:preview'
                    },
                    {
                        label: 'Renew',
                        name: 'renew',
                        iconName: 'utility:refresh',
                        disabled: { fieldName: 'renewDisabled' }
                    }
                ]
            }
        }
    ];

    expandedRows = [];

    @wire(getPlacementAgreements, { placementId: '$recordId' })
    wiredAgreements(result) {
        this.wiredAgreementsResult = result;
        const { error, data } = result;
        if (data) {
            if (data.length > 0) {
                this.placement = data[0];
                this.agreements = data[0].AgreementsToPlacement__r;
                console.log('Number of agreements: ' + this.agreements.length);
                this.calculateContractChains();
            }
        } else if (error) {
            console.error('Error loading agreements:', error);
            this.error = error;
        }
    }

    calculateContractChains() {
        // Find original contracts (those without a Extension_of__c)
        const originalContracts = this.agreements.filter(agreement => !agreement.Extension_of__c);
        let today = new Date();
        today.setHours(0, 0, 0, 0);
        
        // For each original contract, build its complete chain including nested extensions
        this.contractChains = originalContracts.map(original => {
            // Build a complete linear chain recursively
            const buildChain = (rootId) => {
                const chain = [];
                
                const addToChain = (agreementId) => {
                    const agreement = this.agreements.find(a => a.Id === agreementId);
                    if (agreement) {
                        chain.push(agreement);
                        
                        // Find the single extension of this agreement (if any)
                        const extension = this.agreements.find(a => a.Extension_of__c === agreementId);
                        
                        // Recursively add the extension if it exists
                        if (extension) {
                            addToChain(extension.Id);
                        }
                    }
                };
                
                addToChain(rootId);
                return chain;
            };
            
            const agreements = buildChain(original.Id);
            
            // Reverse the order so history shows newest to oldest
            agreements.reverse();
            
            // Format each contract in the chain
            const formattedAgreements = agreements.map((agreement, index) => ({
                ...agreement,
                formattedType: this.formatAgreementType(agreement.Type__c),
                formattedCreatedDate: this.formatDate(agreement.CreatedDate),
                formattedStartDate: this.formatDate(agreement.Start_date__c),
                formattedEndDate: this.formatDate(agreement.End_date__c),
                isLatest: index === 0 // Mark the first agreement (after reverse) as the latest
            }));

            const isExpanded = this.expandedChains.has(original.Id);
            const latestAgreement = formattedAgreements[0]; // Most recent agreement (at index 0 after reverse)
            const showRenewButton = latestAgreement.Status__c === 'Signed' && (latestAgreement.Active__c === true || new Date(latestAgreement.Start_date__c) > today);
            const hasChildren = formattedAgreements.length > 1;

            // Calculate chain status
            const hasActiveSignedAgreement = formattedAgreements.some(agreement => 
                agreement.Status__c === 'Signed' && 
                agreement.Active__c === true
            );

            const placementStartDate = this.placement?.Start_date__c;
            const placementHasStarted = placementStartDate && new Date(placementStartDate) <= new Date();
            const placementHasEnded = this.placement?.End_date__c && new Date(this.placement.End_date__c) < new Date();

            let chainStatus = {
                icon: 'utility:success',
                variant: 'success',
                title: 'Valid agreement present'
            };

            if (!hasActiveSignedAgreement) {
                if (placementHasStarted) {
                    chainStatus = {
                        icon: 'utility:error',
                        variant: 'error',
                        title: 'No valid agreement for active placement'
                    };
                } else if (!placementHasEnded) {
                    chainStatus = {
                        icon: 'utility:warning',
                        variant: 'warning',
                        title: 'No valid agreement for upcoming placement'
                    };
                }
            }

            // Add chevron icon name based on expanded state
            const chevronIconName = isExpanded ? 'utility:chevrondown' : 'utility:chevronright';

            return {
                originalId: original.Id,
                agreements: formattedAgreements,
                isExpanded,
                showRenewButton,
                hasChildren,
                chainStatus,
                chevronClass: isExpanded ? 'slds-is-selected' : '',
                chevronIconName,
                latestAgreement: latestAgreement // Use the same object reference
            };
        });

        console.log('contractChains', JSON.stringify(this.contractChains));
    }

    // Add handler for agreement generation
    async handleAgreementsGenerated() {
        try {
            // Reset display counts to initial value
            this.displayCounts = {
                new: this.initialDisplayCount,
                active: this.initialDisplayCount,
                finished: this.initialDisplayCount
            };
            
            await refreshApex(this.wiredAgreementsResult);
            
            // Switch to the "New" tab
            this.currentTab = 'new';
            const tabset = this.template.querySelector('lightning-tabset');
            if (tabset) {
                tabset.activeTabValue = 'new';
            }
            
            console.log('Refreshed agreements:', this.agreements);
            console.log('New agreements count:', this.newAgreements.length);
        } catch (error) {
            console.error('Error refreshing agreements:', error);
        }
    }

    formatDate(dateString) {
        if (!dateString) return '';
        return new Date(dateString).toLocaleDateString('en-GB', {
            day: '2-digit',
            month: 'short',
            year: 'numeric'
        });
    }

    formatAgreementType(type) {
        if (!type) return '';
        return type.replace(/_/g, ' ');
    }

    formatAgreements(agreements) {
        const today = new Date();
        today.setHours(0, 0, 0, 0);

        return agreements.map(agreement => ({
            ...agreement,
            formattedType: this.formatAgreementType(agreement.Type__c),
            formattedCreatedDate: new Date(agreement.CreatedDate).toLocaleDateString('en-GB', {
                day: '2-digit',
                month: 'short',
                year: 'numeric'
            }),
            showRenewButton: agreement.Status__c === 'Signed' && (agreement.Active__c === true || agreement.Start_date__c > today)
        }));
    }

    navigateToRecord(event) {
        // Prevent navigation if clicking on buttons
        if (event.target.closest('lightning-button-icon')) {
            return;
        }
        
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Agreement__c',
                actionName: 'view'
            }
        });
    }

    handleGenerateClick() {
        const result = AgreementGenerationModal.open({
            recordId: this.recordId,
            size: 'large',
            label: 'Generate agreements'
        });
        result.then(result => {
            if (result === 'agreements generated' || result === 'extensions generated') {
                refreshApex(this.wiredAgreementsResult);
                
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Agreements generated successfully',
                    variant: 'success'
                }));
            }
        });
    }

    handleRenewClick(event) {
        event.stopPropagation();
        const agreementId = event.currentTarget.dataset.id;
        const agreement = this.agreements.find(a => a.Id === agreementId);
        if (!agreement) return;

        this.modalData = {
            title: 'Renew Agreement',
            agreement: {
                ...agreement,
                previousAgreementId: agreementId,
                Start_date__c: agreement.Start_date_extension__c,
                End_date__c: null,
                Hours_specification__c: agreement.Hours_specification__c,
                Hours__c: agreement.Hours__c,
                Min_hours__c: agreement.Min_hours__c,
                Max_hours__c: agreement.Max_hours__c,
                Rate__c: agreement.Rate__c,
                Rate_before_offsets__c: agreement.Rate_before_offsets__c,
                Hero_premium_fee__c: agreement.Hero_premium_fee__c,
                showMinMaxHours: agreement.Hours_specification__c === 'Min/max per week',
                showHours: agreement.Hours_specification__c !== 'Min/max per week',
                showHeroPremiumFee: agreement.Type__c == 'Purchase agreement'
            },
            loading: false
        };

        console.log('agreement', JSON.stringify(this.modalData));
        this.showModal = true;
    }

    handleChange(event) {
        const fieldName = event.target.fieldName;
        const value = event.target.value;
        
        // Update the agreement object in modalData
        this.modalData.agreement = {
            ...this.modalData.agreement,
            [fieldName]: value
        };
        
        // Update showMinMaxHours and showHours based on Hours_specification__c
        if (fieldName === 'Hours_specification__c') {
            this.modalData.agreement.showMinMaxHours = value === 'Min/max per week';
            this.modalData.agreement.showHours = value !== 'Min/max per week';
        }
    }

    async handleRenew() {
        this.modalData.loading = true;
        const isValid = this.validateRenewalForm();
        if (!isValid) {
            this.modalData.loading = false;
            return;
        }

        console.log('modalData', JSON.stringify(this.modalData));
        const renewalRequest = {
            agreementId: this.modalData.agreement.previousAgreementId,
            placementId: this.recordId,
            startDate: this.modalData.agreement.Start_date__c,
            endDate: this.modalData.agreement.End_date__c,
            hoursSpecification: this.modalData.agreement.Hours_specification__c,
            minHours: this.modalData.agreement.Min_hours__c,
            maxHours: this.modalData.agreement.Max_hours__c,
            hours: this.modalData.agreement.Hours__c,
            rate: this.modalData.agreement.Rate__c,
            heroPremiumFee: this.modalData.agreement.Hero_premium_fee__c
        }

        await generateExtensionsFromRequests({rawRequests: [renewalRequest]});
        await refreshApex(this.wiredAgreementsResult);
        this.modalData.loading = false;
        this.closeModal();
    }

    validateRenewalForm() {
        let allValid = true;
        const fields = this.refs.renewalForm.querySelectorAll('lightning-input-field');
        
        if (fields.length === 0) {
            return true; // No forms to validate
        }

        for (const field of fields) {
            if (!field.reportValidity()) {
                allValid = false;
            }
        }

        return allValid;
    }

    closeModal() {
        this.showModal = false;
        this.modalData.agreement = {};
        this.modalData.title = '';
    }

    get sortedContractChains() {
        return this.contractChains.sort((chainA, chainB) => {
            const latestA = chainA.agreements[0];
            const latestB = chainB.agreements[0];
            
            // Sort by status first (Active > Future > Finished)
            const statusOrder = { 'Signed': 0, 'Concept': 1 };
            const statusDiff = statusOrder[latestA.Status__c] - statusOrder[latestB.Status__c];
            if (statusDiff !== 0) return statusDiff;
            
            // Then by start date (most recent first)
            return new Date(latestB.Start_date__c) - new Date(latestA.Start_date__c);
        }).map(chain => ({
            ...chain,
            isExpanded: this.expandedChains.has(chain.originalId),
            class: this.getChevronClass(chain.originalId)
        }));
    }

    toggleChain(event) {
        const chainId = event.currentTarget.dataset.chainId;
        if (this.expandedChains.has(chainId)) {
            this.expandedChains.delete(chainId);
        } else {
            this.expandedChains.add(chainId);
        }
        // Force reactivity by creating a new Set
        this.expandedChains = new Set(this.expandedChains);
    }

    isChainExpanded(chainId) {
        return this.expandedChains.has(chainId);
    }

    connectedCallback() {
        // Initialize all chains as collapsed
        setTimeout(() => {
            const contents = this.template.querySelectorAll('.contract-chain-content');
            contents.forEach(content => {
                content.classList.add('collapsed');
            });
        }, 0);
    }

    getChevronClass(chainId) {
        return this.isChainExpanded(chainId) ? 'slds-is-selected' : '';
    }
}